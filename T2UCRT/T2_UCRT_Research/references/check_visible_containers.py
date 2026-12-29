"""현재 계정에서 보이는 macOS 컨테이너의 최상위 폴더와 사용 흔적을 집계한다.
컨테이너 안에 들어가지 않으며 집계에는 개별 경로, 프로세스 번호, 앱 식별자를 출력하지 않는다.
--local-list 옵션은 최종 측정의 최상위 경로만 사용자 전용 파일에 별도로 남긴다.
일반 사용자 세션에서 python3 -B references/check_visible_containers.py 로 실행한다.
"""
from pathlib import Path
from datetime import datetime
import errno
import json
import os
import re
import subprocess as sp
import time

ROOTS = ('~/Library/Containers', '~/Library/Group Containers', '~/Library/Daemon Containers')
EXTRA = ('~/Library/GroupContainersAlias', '/private/var/containers')
TARGET = {'mobileactivationd', 'com.apple.mobileactivationd'}
UUID = re.compile(r'(?i)[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}')
BASES = {k: os.path.expanduser(k) + '/' for k in ROOTS}
JXA = """
ObjC.import('AppKit')
let a = $.NSWorkspace.sharedWorkspace.runningApplications, ids = []
for (let i=0; i<a.count; i++) {
  let id=ObjC.unwrap(a.objectAtIndex(i).bundleIdentifier)
  if (id) ids.push(id)
}
JSON.stringify([Number(a.count),ids])
"""

def stamp():
    return datetime.now().astimezone().isoformat(timespec='milliseconds')

def run(args):
    return sp.run(args, capture_output=True, timeout=40)

def catalog(root):
    # 바로 아래 항목만 집계한다. 심볼릭 링크는 따라가지 않는다.
    names = set()
    links = 0
    other = 0
    try:
        with os.scandir(os.path.expanduser(root)) as dirs:
            for entry in dirs:
                if entry.is_symlink():
                    links += 1
                elif entry.is_dir(follow_symlinks=False):
                    names.add(entry.name)
                else:
                    other += 1
    except OSError as ex:
        return dict(status=errno.errorcode.get(ex.errno,'FAILED'), directories=None), None
    plain = {s for s in names if not s.startswith('.')}
    return dict(status='OK', directories=len(names), non_dot=len(plain),
                dot_directories=len(names-plain), links=links, other=other,
                uuid_format=sum(bool(UUID.fullmatch(s)) for s in names),
                exact_daemon_name=sum(s.lower() in TARGET for s in names),
                marker_in_name=sum('mobileactivation' in s.lower() or 'ucrt' in s.lower() for s in names)), names

def daemon():
    r = run(['/usr/bin/pgrep','-x','mobileactivationd'])
    if r.returncode not in (0,1) or r.stderr:
        raise RuntimeError('프로세스 확인 실패')
    return set(r.stdout.splitlines())

def normalize(path):
    if path.startswith('/System/Volumes/Data/'):
        return path[len('/System/Volumes/Data'):]
    return path

def check_ownership():
    result = dict(observed=stamp())
    before = daemon()
    if before:
        ps = run(['/bin/ps', '-p', ','.join(x.decode() for x in before),'-o','uid='])
        users = {int(s) for s in ps.stdout.split()}
        if ps.returncode == 0 and users and before == daemon():
            result['mac_daemon_same_account'] = os.geteuid() in users
            try:
                with os.scandir(os.path.expanduser(ROOTS[2])) as items:
                    owners = [d.stat(follow_symlinks=False).st_uid for d in items if d.is_dir(follow_symlinks=False)]
                result.update(daemon_dirs=len(owners), caller_owned=owners.count(os.geteuid()),
                              mac_daemon_account_owned=sum(x in users for x in owners))
            except OSError as exc:
                result['top_level_stat_error'] = errno.errorcode.get(exc.errno,'FAILED')
    counts = {}
    for folder in ('~/Library/Logs/DiagnosticReports', '/Library/Logs/DiagnosticReports',
                   '/Library/Logs/DiagnosticReports/ProxiedDevice-Bridge'):
        try:
            with os.scandir(os.path.expanduser(folder)) as items:
                counts[folder] = sum(any(s in d.name.lower() for s in ('mobileactivation','containermanager','ucrt')) for d in items)
        except OSError:
            counts[folder] = None
    result['diagnostic_basename_matches'] = counts
    return result

def snapshot(known):
    out = dict(start=stamp())
    apps = run(['/usr/bin/osascript','-l','JavaScript','-e',JXA])
    apps.check_returncode()
    n_apps, ids = json.loads(apps.stdout)
    bundle = {(ROOTS[0],s) for s in set(ids) & known[ROOTS[0]]}
    before = daemon()
    with Path(__file__).open('rb') as control:
        r = run(['/usr/sbin/lsof', '-nP', '-Fpfnt0'])
        r.check_returncode()
        expected = str(Path(control.name).resolve())
    after = daemon()
    out['end'] = stamp()
    own = str(os.getpid()).encode()
    seen = set()
    active, unmatched, hits, suffix, by_target = (set() for _ in range(5))
    numeric = set()
    cwd, mapped, other = set(), set(), set()
    fd = b""
    pid = None
    control_found = False
    for item in r.stdout.split(b'\0'):
        item = item.lstrip(b'\n')
        if item.startswith(b'p'):
            pid = item[1:]
            seen.add(pid)
            fd = b""
        elif item.startswith(b"f"):
            fd = item[1:]
        if not item.startswith(b'n/'):
            continue
        path = normalize(os.fsdecode(item[1:]))
        if pid == own and path == expected:
            control_found = True
        path = re.sub(r' \(deleted\)$','',path)
        if path.lower().endswith('/ucrt.pem'):
            hits.add(path)
            if path.lower().endswith('/library/activation_records/ucrt.pem'):
                suffix.add(path)
        for root, prefix in BASES.items():
            if not path.startswith(prefix):
                continue
            name = path[len(prefix):].partition('/')[0]
            if name:
                pair = (root,name)
                if name in known[root]:
                    active.add(pair)
                    if fd.isdigit():
                        numeric.add(pair)
                    elif fd == b'cwd':
                        cwd.add(pair)
                    elif fd in (b'txt', b'mem'):
                        mapped.add(pair)
                    else:
                        other.add(pair)
                    if pid in (before & after):
                        by_target.add(pair)
                else:
                    unmatched.add(pair)
            break
    if not control_found:
        raise RuntimeError('열린 파일 대조군을 찾지 못함')
    observed = seen & before & after
    out.update(lsof_pids=len(seen), lsof_warning_lines=len(r.stderr.splitlines()),
               control=control_found, mac_daemon_before=len(before),mac_daemon_after=len(after),
               mac_daemon_stable=len(before & after),mac_daemon_lsof_visible=len(observed),
               mac_daemon_visible_container_dirs=len(by_target) if observed else None,
               visible_ucrt_pem=len(hits),visible_ucrt_suffix=len(suffix),
               noncatalogued_components=len(unmatched),
               workspace_apps=n_apps,unique_bundle_ids=len(set(ids)),
               app_id_matches=len(bundle),app_id_and_open=len(bundle & active),
               app_id_only=len(bundle-active),either_signal=len(active|bundle),
               cwd_dirs=len(cwd), mapped_or_text_dirs=len(mapped),other_dirs=len(other),
               cwd_only=len(cwd - numeric - mapped - other),
               mapped_or_text_only=len(mapped - numeric - cwd - other),
               numeric_fd_dirs=len(numeric), numeric_fd_per_root={k:sum(b==k for b,s in numeric) for k in ROOTS},
               opened_dirs=len(active),opened_dot_dirs=sum(s.startswith('.') for _,s in active),
               opened_per_root={k:sum(b==k for b,s in active) for k in ROOTS})
    return out,active,bundle,dict(numeric=numeric,cwd=cwd,mapped=mapped,other=other)

def local_list(destination, observed, active, types):
    # 폴더 경로만 저장한다. 사용자의 홈 디렉터리 이름은 ~로 표시한다.
    if destination is None:
        return
    flags = os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW
    with os.fdopen(os.open(destination, flags, 0o600), 'w', encoding='utf-8') as f:
        print('macOS 사용자 컨테이너의 열린 경로  ·  ' + observed, file=f)
        print('총 %d개  ·  ~는 현재 사용자의 홈 폴더입니다.' % len(active), file=f)
        print('열린 파일이나 폴더, 작업 디렉터리, 매핑 등 참조가 관찰된 최상위 경로입니다.', file=f)
        print('이 목록에는 T2 내부 경로가 없습니다. 앱 이름이 드러날 수 있으므로 공유에 유의하세요.', file=f)
        print('관찰 유형\t최상위 폴더',file=f)
        labels = dict(numeric='번호가 있는 파일 디스크립터',cwd='작업 디렉터리',mapped='실행 파일 또는 매핑',other='기타 참조')
        for root in ROOTS:
            for k,s in sorted(active):
                if k != root:
                    continue
                kinds = ' · '.join(labels[tag] for tag,group in types.items() if (k,s) in group)
                safe = ''.join(c if c.isprintable() else ascii(c)[1:-1] for c in s)
                print(kinds + '\t' + root + '/' + safe, file=f)

def measure(destination=None):
    if os.geteuid()==0:
        raise RuntimeError('일반 사용자 세션에서 실행하세요')
    rows, known = {}, {}
    for root in ROOTS + EXTRA:
        rows[root],known[root] = catalog(root)
    if any(known[k] is None for k in ROOTS):
        raise RuntimeError('사용자 컨테이너의 전체 목록을 읽을 수 없음')
    rounds, opened, combined = [], [], []
    for i in range(3):
        if i:
            time.sleep(4)
        row, active, apps, types = snapshot(known)
        rounds.append(row)
        opened.append(active)
        combined.append(apps|active)
    any_open, always = set.union(*opened), set.intersection(*opened)
    for root in ROOTS:
        rows[root].update(stable_catalog=(catalog(root)[1]==known[root]),
                          open_any=sum(b==root for b,s in any_open),
                          open_every=sum(b==root for b,s in always),
                          open_last=rounds[-1]['opened_per_root'][root])
    spotlight = {}
    for name in ('ucrt.pem','Safari.app','ucrt.cer'):
        result=run(['/usr/bin/mdfind','-0','kMDItemFSName == "'+name+'"cd'])
        spotlight[name] = dict(exit=result.returncode, matches=result.stdout.count(b'\0') if result.returncode==0 else None)
    mounts=run(['/sbin/mount'])
    mounts.check_returncode()
    bridge_labels = sum(bool(re.search(rb'(?i) on (?:/System/Volumes/|/Volumes/)(?:bridgeos|ibridge|bridge os|apple t2)(?:/| |\()',s)) for s in mounts.stdout.splitlines())
    local_list(destination, rounds[-1]['end'], opened[-1], types)
    return dict(source_ids=['CENS34-1','CENS34-2','CENS34-3','CENS34-4','CONT31-1','CONT31-2','CONT31-3'],
                roots=rows, measured_roots=ROOTS, samples=rounds, crosscheck=check_ownership(),
                totals=dict(non_dot=sum(rows[k]['non_dot'] for k in ROOTS),
                            including_dot=sum(rows[k]['directories'] for k in ROOTS),
                            any_open=len(any_open),every_open=len(always),last_open=len(opened[-1]),
                            any_signal=len(set.union(*combined)),last_signal=len(combined[-1])),
                spotlight=spotlight,mount_name_matches=bridge_labels,
                bridgeOS=dict(status='UNKNOWN',active_count=None,absolute_ucrt_path=None,leaf_der=None,leaf_der_sha256=None))

if __name__ == '__main__':
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--local-list',metavar='FILE',type=Path,help='마지막 측정의 사용자 폴더 목록을 새 파일로 저장')
    print(json.dumps(measure(parser.parse_args().local_list), ensure_ascii=False, indent=2))


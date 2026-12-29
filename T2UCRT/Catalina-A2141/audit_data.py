"""Local read-only comparison of two Data trees. Outputs counts, never file names.
Uses lstat, never traverses links or nested mounts, and skips dataless placeholders.
"""
from collections import Counter, defaultdict
from pathlib import Path
import datetime
import json
import os
import plistlib
import queue
import stat
import subprocess
import threading
import time

HERE=Path(__file__).resolve().parent
START=datetime.datetime.fromisoformat('2026-12-23T01:21:38+09:00').timestamp()
DATALESS=0x40000000
PERSONAL={'Desktop','Documents','Downloads','Movies','Pictures','Music','Public'}
USER=Path.home().name


def category(rel):
    x=rel.split('/',3)
    if x[0]=='Users' and len(x)>=3 and x[1]==USER:
        return 'home.'+x[2] if x[2] in PERSONAL or x[2]=='Library' else 'home.other'
    if x[0] in ('Users','Applications','Library','private','System','usr','opt'):
        return x[0]
    return 'other'


def compare(a,b,workers=5):
    roots=(os.fspath(a),os.fspath(b))
    dev=tuple(os.stat(t).st_dev for t in roots)
    jobs=queue.Queue()
    jobs.put('')
    counts=defaultdict(Counter)
    lock=threading.Lock()
    started=time.monotonic()
    last=started
    def listing(side,rel,c):
        out={}
        try:
            with os.scandir(os.path.join(roots[side],rel)) as entries:
                for f in entries:
                    try:
                        s=f.stat(follow_symlinks=False)
                        if s.st_dev!=dev[side]:
                            out[f.name]=None
                            c['other_mount_entries']+=1
                        else:
                            out[f.name]=s
                    except OSError:
                        c['source_stat_failed' if not side else 'target_stat_failed']+=1
                        out[f.name]=None
            return out
        except OSError:
            c['source_dir_unreadable' if not side else 'target_dir_unreadable']+=1
            return None

    def folder(rel):
        c=Counter()
        left=listing(0,rel,c)
        right=listing(1,rel,c)
        if left is None or right is None:
            return c
        c['folders_compared']=1
        for name,x in left.items():
            if name not in right:
                if x is not None:
                    recent=max(x.st_mtime,x.st_ctime)>=START
                    c['source_only_recent' if recent else 'source_only_older']+=1
                    if stat.S_ISDIR(x.st_mode):c['unpaired_source_dirs']+=1
                continue
            y=right.pop(name)
            if x is None or y is None: continue
            if stat.S_IFMT(x.st_mode)!=stat.S_IFMT(y.st_mode):
                c['different_type']+=1
                continue
            if (getattr(x,'st_flags',0)|getattr(y,'st_flags',0))&DATALESS:
                c['cloud_placeholder']+=1
                continue
            if stat.S_ISDIR(x.st_mode):
                jobs.put(os.path.join(rel,name))
            elif stat.S_ISREG(x.st_mode):
                if x.st_size!=y.st_size:
                    recent=max(x.st_mtime,x.st_ctime)>=START
                    c['size_diff_recent' if recent else 'size_diff_older']+=1
                else:
                    c['same_size_files']+=1
                    c['same_size_bytes']+=x.st_size
                    if x.st_mtime_ns!=y.st_mtime_ns: c['mtime_diff_same_size']+=1
            elif stat.S_ISLNK(x.st_mode):
                c['links_same_type']+=1
            else:
                c['special_same_type']+=1
        c['target_only']+=len(right)
        c['unpaired_target_dirs']+=sum(1 for y in right.values() if y and stat.S_ISDIR(y.st_mode))
        return c

    def work():
        nonlocal last
        while True:
            rel=jobs.get()
            try:
                if rel is None: return
                group=category(rel)
                try:
                    partial=folder(rel)
                except Exception:
                    partial=Counter(folder_error=1)
                with lock:
                    counts[group].update(partial)
                    if time.monotonic()-last>75:
                        print('Compared files',sum(c['same_size_files'] for c in counts.values()),
                              'elapsed',round(time.monotonic()-started),flush=True)
                        last=time.monotonic()
            finally:jobs.task_done()
    threads=[threading.Thread(target=work,daemon=True) for _ in range(workers)]
    for t in threads:t.start()
    jobs.join()
    for t in threads:jobs.put(None)
    for t in threads:t.join()
    total=Counter()
    for c in counts.values():total.update(c)
    return {'seconds':round(time.monotonic()-started),'total':total,'groups':counts}


def info(path):
    return plistlib.loads(subprocess.check_output(['/usr/sbin/diskutil','info','-plist',str(path)]))


if __name__=='__main__':
    src=Path('/System/Volumes/Data')
    other=info('disk12s2')
    if (info(src)['DeviceIdentifier']!='disk1s5' or other['Internal'] or
        other['ParentWholeDisk']!='disk12' or not other.get('MountPoint') or
        other['BusProtocol']!='Thunderbolt' or other['TotalSize']!=966999998464
        or other.get('APFSVolumeGroupID')!=info('disk12s1').get('APFSVolumeGroupID')
        or not other.get('APFSVolumeGroupID') or other.get('FileVault') is not False):
        raise SystemExit('Expected two separate data volumes')
    dst=Path(other['MountPoint'])
    if dst.stat().st_dev!=os.stat('/dev/disk12s2').st_rdev or not (dst/'Users'/USER).is_dir():
        raise SystemExit('Data mount or account home not confirmed')
    result=compare(src,dst)
    print(json.dumps(result['total'],sort_keys=True),flush=True)
    (HERE/'Replica-counts.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')

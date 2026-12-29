"""One WD EFI only. Save and verify a local file backup before removing the inspected OpenCore files."""
from pathlib import Path
from contextlib import contextmanager
import datetime, fcntl, hashlib, json, os, runpy, stat, subprocess as sp, sys, tempfile
os.umask(0o077)
here=Path(__file__).resolve().parent
disk='disk2s2'
log=here/'wd-action.txt'
result=here/'wd-result.json'
def stamp():
    return datetime.datetime.now().astimezone().isoformat(timespec='seconds')
def say(s):
    print(s,flush=True)
    with log.open('a') as f:print(stamp(),s,file=f,flush=True)
def check(ok,err):
    if not ok:raise RuntimeError(err)
def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
for name,expected in (
 ('inspect.py','1c999b424f6236fe736fb5ca4e38984e5d2f1034f350a55c8c4c1fd82652dca9'),
 ('WD-EFI.json','181b2fe53e57c88c0b32287db1350d85e118628d08a116f62841d4964e593d0d'),
 ('identity.json','5f28900d4b0763a72a1b945d7f86b84573a7dc83a2a43bc17925f838386555fa'),
 ('comparison.json','a65b5d761eb64520b4748d1cf34e20ffa2e64b51b522318127bec0aa8b833ad9')):
    check(sha(here/name)==expected,'기준 기록 변경')
tools=runpy.run_path(str(here/'inspect.py'))
load=lambda name:json.loads((here/name).read_bytes())
pins=load('identity.json')
ref=load('WD-EFI.json')
files=ref['files']
dirs=ref['directories']
allowed=('EFI/BOOT/','EFI/OC/')
check(len(files)==74 and all(k.startswith(allowed) and '..' not in Path(k).parts for k in files),'파일 범위 확인 필요')
check(all(k in ['EFI','EFI/BOOT','EFI/OC'] or k.startswith('EFI/OC/') for k in dirs),'폴더 범위 확인 필요')
def validate():
    q=tools['guard'](disk,pins)
    check(q['PartitionMapPartitionOffset']==874340417536 and q['WritableMedia'] and q['FilesystemName']=='MS-DOS FAT16','대상 확인 필요')
def layout():
    validate()
    values={}
    for n in ['disk2s1','disk2s2','disk2s3','disk2s4','disk2s5']:
        obj=tools['info'](n)
        rec=load('comparison.json')['WDPartitions'][n]
        check(obj['TotalSize']==rec['bytes'] and obj['PartitionMapPartitionOffset']==rec['offset'] and obj['Content']==rec['type'] and obj['ParentWholeDisk']=='disk2','외장하드 구성 변경')
        values[n]=(obj['TotalSize'],obj['PartitionMapPartitionOffset'],tools['tag'](obj))
    return values
def media():
    out={}
    for name,boot in load('installer-boot.json').items():
        vol=Path('/Volumes')/('Install macOS '+name)
        p=vol/'System/Library/CoreServices/boot.efi'
        ok=sp.check_output(['/usr/sbin/bless','--info',str(vol)],timeout=30,text=True)
        check('Blessed System File is '+str(p) in ok and sha(p)==boot['bootEFISHA256'] and (vol/'.IAPhysicalMedia').is_file(),'설치 볼륨 확인 필요')
        out[name]=sha(p)
    for k,v in load('verification.json')['results'].items():
        name,rel=k.split('/',1)
        p=Path('/Volumes')/('Install macOS '+name)/('Install macOS '+name+'.app/Contents')/rel
        s=p.stat()
        check(v['matches'] and s.st_size==v['bytes'],'설치 파일 크기 변경')
        out[k]=(s.st_size,s.st_mtime_ns,s.st_ino)
    return out
@contextmanager
def attach(ro):
    validate()
    m=Path(tempfile.mkdtemp(prefix='WD-ESP-',dir='/private/tmp')).resolve()
    mode='rdonly' if ro else 'rw'
    try:
        check(not any(m.iterdir()) and m.stat().st_uid==os.getuid(),'임시 폴더 오류')
        opt=mode+',nobrowse,noexec,nosuid,nodev'
        sp.run(['/usr/bin/sudo','-n','/sbin/mount_msdos','-o',opt,'-u',str(os.getuid()),'-g',str(os.getgid()),'-m','700','/dev/'+disk,str(m)],check=True,timeout=40)
        row=tools['mounted'](disk,m)
        check(row and ('read-only' in row)==ro and bool(os.statvfs(m).f_flag & os.ST_RDONLY)==ro and m.stat().st_dev!=m.parent.stat().st_dev,'마운트 상태 확인 필요')
        yield m
    finally:
        if tools['mounted'](disk,m):
            sp.run(['/usr/bin/sudo','-n','/sbin/umount',str(m)],check=True,timeout=50)
        check(not os.path.ismount(m),'마운트 해제 확인 필요')
        m.rmdir()
def verify(root):
    inv=tools['inventory'](root)
    check(inv['counts']==ref['counts'] and sorted(inv['directories'])==sorted(dirs) and inv['files'].keys()==files.keys(),'대상 목록 변경')
    check(all(inv['files'][k]['sha256']==v['sha256'] for k,v in files.items()),'SHA-256 불일치')
    for k in dirs:
        p=root/k
        check(p.is_dir() and not p.is_symlink() and p.stat().st_dev==root.stat().st_dev,'폴더 확인 필요')
    return inv
def backup(root):
    verify(root)
    app=Path.home()/'Library/Application Support'
    base=app/'T2UCRT'
    base.mkdir(mode=0o700,exist_ok=True)
    check(base.resolve()==base and base.stat().st_dev==Path.home().stat().st_dev and base.stat().st_uid==os.getuid(),'로컬 백업 경로 확인 필요')
    dst=Path(tempfile.mkdtemp(prefix='WD-EFI-20261227-',dir=str(base)))
    for name in sorted(dirs,key=lambda x:x.count('/')):(dst/name).mkdir(mode=0o700)
    for name,v in files.items():
        p=root/name
        data=p.read_bytes()
        check(hashlib.sha256(data).hexdigest()==v['sha256'],'원본 변경')
        with (dst/name).open('xb') as out:
            out.write(data)
            out.flush()
            os.fsync(out.fileno())
        ns=p.stat().st_mtime_ns
        os.utime(dst/name,ns=(ns,ns))
    verify(dst)
    say('로컬 백업 74개 SHA-256 모두 일치 · '+str(dst))
    (here/'wd-backup.json').write_text(json.dumps({'path':str(dst),'verified':stamp(),'sha256Matches':len(files),'bytes':ref['counts']['bytes']},indent=2)+'\n')
    return dst
def remove_verified(root,dst):
    verify(root)
    verify(dst)
    check(tools['mounted'](disk,root) and os.access(root/'EFI/BOOT',os.W_OK) and os.access(root/'EFI/OC',os.W_OK),'외장 EFI 파일 권한 확인 필요')
    device=root.stat().st_dev
    for name in sorted(files,key=lambda x:(x!='EFI/BOOT/BOOTx64.efi',x)):
        p=root/name
        st=p.lstat()
        check(stat.S_ISREG(st.st_mode) and st.st_dev==device and p.resolve()==p and sha(p)==files[name]['sha256'],'파일 변경')
        p.unlink()
    for name in sorted((k for k in dirs if k!='EFI'),key=lambda x:-x.count('/')):
        p=root/name
        if p.is_dir() and not any(p.iterdir()):p.rmdir()
    say('기존 목록과 해시가 일치한 WD OpenCore 파일만 제거했습니다.')
def main():
    check(os.geteuid()!=0 and not result.exists(),'완료된 작업이거나 실행 계정이 다릅니다.')
    lock=(here/'.lock').open('a')
    fcntl.flock(lock.fileno(),fcntl.LOCK_EX|fcntl.LOCK_NB)
    pre=layout()
    before=media()
    if sys.argv[1:]==['check']:
        print('WD 식별, 파티션 5개 및 설치 볼륨 2개 검사 통과')
        return
    check(sys.argv[1:]==['remove-wd-oc'] and sys.stdin.isatty(),'승인된 터미널에서만 실행 가능')
    say('WD Elements 1TB의 199.2MB EFI만 처리합니다. 파티션 구성은 유지합니다.')
    say('파일 74개를 로컬에 백업하고 검증한 뒤 외장 EFI에서 OpenCore만 제거합니다.')
    say('Password가 나오면 이 Mac의 로그인 암호를 입력하세요.')
    sp.run(['/usr/bin/sudo','-v'],check=True)
    with attach(True) as m:
        dst=backup(m)
    check(layout()==pre,'외장하드 식별 확인 필요')
    with attach(False) as m:
        remove_verified(m,dst)
    with attach(True) as m:
        after=tools['inventory'](m)
        check(after['counts']['errors']==0 and after['counts']['files']==0 and all(not (m/k).exists() for k in files) and not any(after['checks'].values()),'제거 후 확인 필요')
        after.update({'readOnly':True,'time':stamp(),'disk':disk,'partitionBytes':199229440})
        (here/'WD-EFI-after.json').write_text(json.dumps(after,indent=2)+'\n')
    verify(dst)
    check(layout()==pre and media()==before,'설치 미디어 또는 파티션 상태 확인 필요')
    result.write_text(json.dumps({'finished':stamp(),'backupFiles':74,'backupHashesRechecked':True,'removedFiles':74,'partitionCount':5,'layoutAndIdentifiersUnchanged':True,'installersBlessedAndBootHashesUnchanged':True,'installerFileSizesTimesAndInodesUnchanged':True,'WD_EFI_unmounted':True,'firmwareOrStartupChanges':False},indent=2)+'\n')
    say('완료 · WD EFI에 OpenCore가 남아 있지 않고 외장하드의 파티션 5개와 설치 볼륨 2개를 재확인했습니다.')
if __name__=='__main__':
    try:main()
    except Exception as exc:
        say('작업 중단 · '+str(exc)[:240])
        sys.exit(1)


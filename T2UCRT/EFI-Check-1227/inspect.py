"""Read-only file inventory of the two verified EFI partitions. No file bodies are exported."""
import os, stat, hashlib, subprocess as sp, json, plistlib, tempfile, datetime, sys, fcntl, re
from pathlib import Path
here = Path(__file__).resolve().parent
def msg(s):
    print(s,flush=True)
    with (here/'status.txt').open('a') as f:print(datetime.datetime.now().strftime('%H:%M:%S'),s,file=f)
def require(ok,reason):
    if not ok:raise RuntimeError(reason)
def info(n):
    return plistlib.loads(sp.check_output(['/usr/sbin/diskutil','info','-plist',n],timeout=35))
def tag(q):
    return hashlib.sha256(repr([q.get('DiskUUID'),q.get('VolumeUUID')]).encode()).hexdigest()
def guard(n,pins):
    q=info(n)
    wd=n=='disk2s2'
    whole='disk2' if wd else 'disk0'
    d=info(whole)
    require(q['DeviceIdentifier']==n and q['ParentWholeDisk']==whole and q['Content']=='EFI'
            and q['FilesystemType']=='msdos' and q['VolumeName']=='EFI' and q['DiskUUID']
            and q['TotalSize']==(199229440 if wd else 314572800) and tag(q)==pins[n]
            and not q.get('MountPoint') and d['Internal']==(not wd),'EFI 대상 상태 변경')
    if wd:require(d['MediaName']=='Elements 2620' and d['BusProtocol']=='USB' and d['TotalSize']==1000170586112,'외장하드 변경')
    else:require(d['MediaName']=='APPLE SSD AP0512M' and d['TotalSize']==500277792768 and info('/')['Internal'],'원본 맥 변경')
    return q
def mounted(n,path):
    expected='/dev/'+n+' on '+str(path)+' ('
    return next((line for line in sp.check_output(['/sbin/mount'],text=True).splitlines() if line.startswith(expected)),None)
def inventory(root):
    counts={'directories':0,'files':0,'bytes':0,'skipped':0,'errors':0}
    files={}
    dirs=[]
    omitted={'.fseventsd','.trashes','.spotlight-v100','.temporaryitems','.documentrevisions-v100','system volume information','$recycle.bin'}
    def fail(exc):counts['errors']+=1
    for curr,children,names in os.walk(root,followlinks=False,onerror=fail):
        children[:]=[d for d in children if d.lower() not in omitted and not (Path(curr)/d).is_symlink()]
        for folder in children:
            dirs.append((Path(curr)/folder).relative_to(root).as_posix())
            counts['directories']+=1
        for name in names:
            if name.lower() in {'.ds_store','.metadata_never_index'} or name.startswith('._'):continue
            p=Path(curr)/name
            rel=p.relative_to(root).as_posix()
            try:
                s=p.lstat()
                if not stat.S_ISREG(s.st_mode) or s.st_dev!=root.stat().st_dev:
                    counts['skipped']+=1
                    continue
                counts['files']+=1
                counts['bytes']+=s.st_size
                rec={'bytes':s.st_size,'modified':datetime.datetime.fromtimestamp(s.st_mtime).astimezone().isoformat(timespec='seconds')}
                files[rel]=rec
                if p.suffix.lower() in ('.key','.pem','.p12','.pfx','.kdbx','.auth','.p8') or any(x in name.lower() for x in ['privatekey','password','secret']):
                    counts['skipped']+=1
                    continue
                digest=hashlib.sha256()
                with p.open('rb') as f:
                    while True:
                        chunk=f.read(1024*1024)
                        if not chunk:break
                        digest.update(chunk)
                rec['sha256']=digest.hexdigest()
            except OSError:counts['errors']+=1
    items={k.lower():v for k,v in files.items()}
    return {'counts':counts,'directories':sorted(dirs),'files':files,'checks':{s:s.lower() in items for s in
      ['EFI/OC/OpenCore.efi','EFI/OC/config.plist','EFI/BOOT/BOOTx64.efi','EFI/CLOVER/CLOVERX64.efi','EFI/Microsoft/Boot/bootmgfw.efi','System/Library/CoreServices/boot.efi','boot.efi']}}
def inspect(n,pins,label):
    q=guard(n,pins)
    tmp=Path(tempfile.mkdtemp(prefix='EFI-readonly-',dir='/private/tmp')).resolve()
    try:
        require(tmp.stat().st_uid==os.getuid() and not any(tmp.iterdir()),'임시 마운트 지점 확인 필요')
        guard(n,pins)
        res=sp.run(['/usr/bin/sudo','-n','/sbin/mount_msdos','-o','rdonly,nobrowse,noexec,nosuid,nodev','-m','700','/dev/'+n,str(tmp)],capture_output=True,text=True,timeout=50)
        if res.returncode:
            msg(label+' 마운트 실패 '+res.stderr[:220])
            return
        row=mounted(n,tmp)
        require(row and 'read-only' in row and os.statvfs(tmp).f_flag & os.ST_RDONLY,'읽기 전용 마운트 확인 필요')
        out=inventory(tmp)
        out.update({'disk':n,'readOnly':True,'type':q['FilesystemName'],'partitionBytes':q['TotalSize'],'time':datetime.datetime.now().astimezone().isoformat(timespec='seconds')})
        (here/(label+'.json')).write_text(json.dumps(out,indent=2,sort_keys=True,ensure_ascii=False)+'\n')
        msg(label+' 읽기 전용 목록 확인 · 파일 '+str(out['counts']['files'])+'개, 오류 '+str(out['counts']['errors'])+'건')
    finally:
        if mounted(n,tmp):
            sp.run(['/usr/bin/sudo','-n','/sbin/umount',str(tmp)],check=True,timeout=50)
        require(not os.path.ismount(tmp),'임시 EFI 마운트 확인 필요')
        tmp.rmdir()
def main():
    require(os.geteuid()!=0,'일반 계정으로 실행하세요.')
    lock=(here/'.lock').open('a')
    fcntl.flock(lock.fileno(),fcntl.LOCK_EX|fcntl.LOCK_NB)
    pins=json.loads((here/'identity.json').read_text())
    targets=[('disk2s2','WD-EFI'),('disk0s1','Host-EFI')]
    for n,label in targets:guard(n,pins)
    if sys.argv[1:]==['check']:return
    require(sys.argv[1:]==['read'] and sys.stdin.isatty(),'터미널에서 인증 필요')
    msg('WD Elements 및 작업용 맥의 EFI 파일을 읽기 전용으로 비교합니다. 부팅 설정은 변경하지 않습니다.')
    msg('Password가 표시되면 작업용 맥의 로그인 암호를 터미널에 입력하세요.')
    sp.run(['/usr/bin/sudo','-v'],check=True)
    for n,label in targets:inspect(n,pins,label)
    msg('검사 종료. 이번 검사에서 연 임시 EFI 마운트를 닫았습니다.')
if __name__=='__main__':
    try:main()
    except Exception as exc:
        msg('확인 필요 · '+str(exc)[:240])
        sys.exit(1)


from pathlib import Path
import os, sys, json, subprocess as sp, runpy, hashlib, datetime, tempfile, time, struct, binascii, fcntl, shutil, plistlib, uuid
os.umask(0o077)
here=Path(__file__).resolve().parent
old=here.parent/'EFI-Check-1227'
n='disk2s2'
disk='disk2'
start=874340417536
total=1000170586112
original=199999488
prior=199229440
N=total//512
refdir=Path.home()/'Library/Application Support/T2UCRT'
sudo=['/usr/bin/sudo','-n']
def stamp():return datetime.datetime.now().astimezone().isoformat(timespec='seconds')
def msg(s):
    with (here/'status.txt').open('a') as f:
        print(stamp(),s,file=f,flush=True)
    print(s,flush=True)
def require(ok,why):
    if not ok:raise RuntimeError(why)
def put(p,v):
    with p.open('x') as f:
        json.dump(v,f,indent=2,ensure_ascii=False)
        f.write('\n')
        f.flush()
        os.fsync(f.fileno())
def sha(s):return hashlib.sha256(s).hexdigest()
def filehash(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1048576),b''):h.update(b)
    return h.hexdigest()
for p,digest in [(here/'before.json','3cb1d01d5e594a01a94f475babf5426740746f242f761c2aa90a5c309ff4d7b0'),(here/'trial.json','ebd2383696ef4d3f9516373f7aab15df582e0f6adebfc6aceb189270cac71ddd'),(old/'inspect.py','1c999b424f6236fe736fb5ca4e38984e5d2f1034f350a55c8c4c1fd82652dca9'),(old/'installer-boot.json','8dc4514b3bcb1b98da673b99d0e92b872a53817928dc826d563ec5481baac342')]:
    require(filehash(p)==digest,'비교 기준 변경')
helpers=runpy.run_path(str(old/'inspect.py'))
info=helpers['info']
tag=helpers['tag']
ref=json.loads((here/'before.json').read_bytes())
def guard():
    w=info(disk)
    require(w['DeviceIdentifier']==disk and w['WholeDisk'] and w['Content']=='GUID_partition_scheme' and w['Size']==total and not w['Internal'] and w['BusProtocol']=='USB' and w['MediaName']=='Elements 2620' and w['DeviceBlockSize']==512 and w['WritableMedia'] and w['VirtualOrPhysical']=='Physical','WD Elements 1TB 식별 실패')
def check_layout(stage):
    guard()
    parts=plistlib.loads(sp.check_output(['/usr/sbin/diskutil','list','-plist',disk],timeout=30))['AllDisksAndPartitions'][0]['Partitions']
    require([p['DeviceIdentifier'] for p in parts]==['disk2s'+str(i) for i in ([1,3,4,5] if stage=='gap' else [1,2,3,4,5])],'예상과 다른 파티션 목록')
    for name in ['disk2s1','disk2s3','disk2s4','disk2s5']:
        x=info(name)
        r=ref[name]
        require(x['ParentWholeDisk']==disk and x['BusProtocol']=='USB' and not x['Internal'] and all(x[k]==r[k] for k in ['Size','PartitionMapPartitionOffset','Content']) and tag(x)==r['tag'],name+' 변경 감지')
    require(ref['disk2s1']['Size']+ref['disk2s1']['PartitionMapPartitionOffset']==start and start+original==ref['disk2s3']['PartitionMapPartitionOffset'],'연속 공간 확인 필요')
    if stage=='gap':return
    q=info(n)
    require(q['ParentWholeDisk']==disk and q['Content']=='EFI' and not q['Internal'] and q['BusProtocol']=='USB' and q['PartitionMapPartitionOffset']==start and q['DeviceIdentifier']==n and q['WritableMedia'] and q['Size']==(prior if stage=='before' else original),'EFI 크기 또는 위치 확인 필요')
    if stage=='before':
        require(not q.get('MountPoint') and tag(q)==ref[n]['tag'] and q.get('FilesystemName')=='MS-DOS FAT16' and q['VolumeName']=='EFI','이전 EFI와 다름')
    return q
def media():
    for name in ['disk2s1','disk2s3','disk2s5','disk3s1']:
        q=info(name)
        require(tag(q)==ref[name]['tag'] and q.get('MountPoint')==ref[name]['MountPoint'] and q['VolumeName']==ref[name]['VolumeName'],'기존 볼륨 상태 확인 필요 '+name)
    checked={}
    for osname,prev in json.loads((old/'installer-boot.json').read_bytes()).items():
        p=Path('/Volumes')/('Install macOS '+osname)
        b=p/'System/Library/CoreServices/boot.efi'
        bl=sp.check_output(['/usr/sbin/bless','--info',str(p)],text=True,timeout=25)
        require(('Blessed System File is '+str(b)) in bl and (p/'.IAPhysicalMedia').is_file() and filehash(b)==prev['bootEFISHA256'],'설치 볼륨 시동 파일 확인 필요 '+osname)
        checked[osname]=filehash(b)
    return checked
def execute(cmd,t=80):
    x=sp.run(cmd,capture_output=True,text=True,timeout=t)
    if x.returncode:
        raise RuntimeError(Path(cmd[2] if cmd[0]==sudo[0] else cmd[0]).name+' 오류 '+str(x.returncode)+' '+(x.stdout+x.stderr)[-310:].strip())
    return x.stdout+x.stderr
def inventory():
    require(not info(n).get('MountPoint'),'EFI 사용 중')
    tmp=Path(tempfile.mkdtemp(prefix='WD-check-',dir='/private/tmp')).resolve()
    try:
        execute(sudo+['/sbin/mount_msdos','-o','rdonly,nobrowse,noexec,nosuid,nodev','-m','700','/dev/'+n,str(tmp)])
        row=helpers['mounted'](n,tmp)
        require(row and 'read-only' in row and os.statvfs(tmp).f_flag & os.ST_RDONLY,'읽기 전용 확인 필요')
        inv=helpers['inventory'](tmp)
        require(inv['counts']['errors']==0 and inv['counts']['files']==0 and inv['counts']['skipped']==0 and inv['directories'] in [[],['EFI']],'기존 EFI에 새 파일이 있습니다. 중단합니다.')
        return inv['counts']
    finally:
        if helpers['mounted'](n,tmp):execute(sudo+['/sbin/umount',str(tmp)])
        if not os.path.ismount(tmp):tmp.rmdir()
def readblocks(dev,skip,count,bs=512):
    require((dev=='rdisk2' and (skip,count,bs) in [(0,34,512),(N-33,33,512)]) or (dev=='rdisk2s2' and skip==0 and (count,bs) in [(1,512),(3040,65536)]),'백업 범위 오류')
    r=sp.run(sudo+['/bin/dd','if=/dev/'+dev,'bs='+str(bs),'skip='+str(skip),'count='+str(count)],capture_output=True,timeout=100)
    require(r.returncode==0 and len(r.stdout)==count*bs,'읽기 전용 백업 실패 '+r.stderr[:135].decode(errors='replace'))
    return r.stdout
def checkgpt(efiSize):
    guard()
    front=readblocks('rdisk2',0,34)
    back=readblocks('rdisk2',N-33,33)
    def crc(b):return binascii.crc32(b)&0xffffffff
    def validate(header,table,sector,other,tab):
        ln,checksum=struct.unpack_from('<II',header,12)
        require(header[:8]==b'EFI PART' and 92<=ln<=512 and crc(header[:16]+bytes(4)+header[20:ln])==checksum,'GPT 헤더 CRC 확인 필요')
        require(struct.unpack_from('<QQ',header,24)==(sector,other) and struct.unpack_from('<QIII',header,72)==(tab,128,128,crc(table)),'GPT 파티션 표 CRC 확인 필요')
    entries=front[1024:]
    validate(front[512:1024],entries,1,N-1,2)
    validate(back[-512:],back[:-512],N-1,1,N-33)
    sec=back[:-512]
    require(front[510:512]==b'\x55\xaa','MBR 서명 확인 필요')
    require(front[568:584]==back[-456:-440],'기본·보조 디스크 식별 불일치')
    if entries!=sec:
        diff=[i for i in range(128) if entries[i*128:(i+1)*128]!=sec[i*128:(i+1)*128]]
        onlyType=entries[:128]==sec[:128] and entries[144:]==sec[144:]
        basic=sec[128:144]==uuid.UUID('EBD0A0A2-B9E5-4433-87C0-68B6B72699C7').bytes_le
        esp=entries[128:144]==uuid.UUID('C12A7328-F81F-11D2-BA4B-00A0C93EC93B').bytes_le
        msg('기본·보조 GPT 차이 · 항목 번호 '+str([i+1 for i in diff])+' · 두 번째 유형만 다름 '+str(onlyType)+' · 주 EFI '+str(esp)+' · 보조 Basic Data '+str(basic))
        require(efiSize==prior and onlyType and basic and esp and diff==[1],'시험한 범위와 다른 GPT 불일치')
        require(filehash(here/'trial-secondary.json')=='9e050d868cad78d2c3dc8ad80f84dba8509dece1f40b7d508e4ef40637bc6e33','두 번째 시험 결과 확인 필요')
    peers={}
    used={}
    for i in range(128):
        e=entries[i*128:i*128+128]
        if not any(e[:16]):continue
        a,b=struct.unpack_from('<QQ',e,32)
        used[a*512]=(b-a+1)*512
        if a*512==start:
            require(e[:16]==uuid.UUID('C12A7328-F81F-11D2-BA4B-00A0C93EC93B').bytes_le and i==1,'GPT EFI 종류 또는 순서 확인 필요')
        else:peers[str(a*512)]=sha(e)
    expected={ref['disk2s'+i]['PartitionMapPartitionOffset']:ref['disk2s'+i]['Size'] for i in '1345'}
    if efiSize:expected[start]=efiSize
    require(used==expected and len(peers)==4,'실제 GPT 구성이 다릅니다')
    return front,back,peers
def backup():
    require(refdir.resolve()==refdir and refdir.is_dir() and refdir.stat().st_uid==os.getuid() and refdir.stat().st_dev==Path.home().stat().st_dev and shutil.disk_usage(refdir).free>1000000000,'로컬 백업 공간 확인 필요')
    f,b,other=checkgpt(prior)
    folder=Path(tempfile.mkdtemp(prefix='WD-PreFAT32-',dir=refdir))
    image=readblocks('rdisk2s2',0,3040,65536)
    require(len(image)==prior and image[510:512]==b'\x55\xaa' and image[54:62].strip()==b'FAT16','기존 EFI FAT16 확인 필요')
    hashes={}
    for file,data in [('GPT-primary.bin',f),('GPT-secondary.bin',b),('EFI-FAT16.img',image)]:
        with (folder/file).open('xb') as out:
            out.write(data)
            out.flush()
            os.fsync(out.fileno())
        hashes[file]=sha(data)
        require(filehash(folder/file)==hashes[file],'백업 체크섬 확인 필요')
    put(folder/'checksums.json',hashes)
    put(here/'backup.json',dict(path=str(folder),time=stamp(),hashes=hashes,peerEntries=other))
    return other
def main():
    lock=(here/'.lock').open('a')
    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    require(os.geteuid()!=0 and not (here/'backup.json').exists() and not (here/'success.json').exists(),'이미 시작되었거나 인증 상태 확인 필요')
    check_layout('before')
    pre=media()
    if sys.argv[1:]==['check']:
        print('기기, 5개 파티션, 설치용 시동 파일 및 볼륨 확인 완료')
        return
    require(sys.argv[1:]==['restore'] and sys.stdin.isatty(),'사용자 터미널이 필요합니다')
    msg('WD Elements 1TB · 비어 있는 두 번째 EFI만 200MB FAT32로 다시 만듭니다.')
    msg('기존 EFI와 GPT 백업 검증 후 진행합니다. 케이블을 유지하세요.')
    msg('Password가 표시되면 Mac 로그인 암호를 이 터미널에만 입력하세요.')
    sp.run(['/usr/bin/sudo','-v'],check=True)
    beforeCount=inventory()
    check_layout('before')
    msg('EFI에 보존할 새 파일이 없습니다. 로컬 백업 중입니다.')
    peers=backup()
    msg('EFI 190MiB 전체 및 GPT 기본·보조 표 백업 검증 완료')
    check_layout('before')
    require(checkgpt(prior)[2]==peers,'GPT 변경 확인 필요')
    msg('WD의 기존 EFI 한 개만 제거하고 동일한 시작 위치에서 원래 크기로 재생성합니다.')
    execute(sudo+['/usr/sbin/diskutil','eraseVolume','free','none',n],t=150)
    check_layout('gap')
    require(checkgpt(0)[2]==peers,'나머지 파티션 GPT 확인 필요')
    execute(sudo+['/usr/sbin/diskutil','addPartition','disk2s1','%EFI%','%noformat%','0'],t=150)
    q=check_layout('new')
    require(not q.get('MountPoint') and checkgpt(original)[2]==peers,'재생성된 EFI 확인 필요')
    msg('199,999,488바이트와 인접 파티션 경계를 확인했습니다. FAT32 포맷 중입니다.')
    dry=execute(sudo+['/sbin/newfs_msdos','-N','-F','32','-v','EFI','/dev/rdisk2s2'])
    require('bsec=390624' in dry and 'hid=1707696128' in dry,'FAT32 포맷 범위 확인 필요')
    require(not check_layout('new').get('MountPoint'),'EFI 마운트 상태 확인 필요')
    execute(sudo+['/sbin/newfs_msdos','-F','32','-v','EFI','/dev/rdisk2s2'])
    fs=execute(sudo+['/sbin/fsck_msdos','-n','/dev/rdisk2s2'])
    boot=readblocks('rdisk2s2',0,1)
    require(boot[510:512]==b'\x55\xaa' and boot[82:90].strip()==b'FAT32' and boot[71:82].strip()==b'EFI' and struct.unpack_from('<I',boot,32)[0]==390624 and struct.unpack_from('<H',boot,11)[0]==512,'FAT32 부트 섹터 검사 필요')
    msg('FAT32 검사 통과. EFI를 읽기 전용으로 다시 열어 검증합니다.')
    afterCount=inventory()
    q=check_layout('new')
    require(checkgpt(original)[2]==peers,'기존 네 파티션 표 확인 필요')
    diskcheck=execute(['/usr/sbin/diskutil','verifyDisk',disk],t=150)
    require(media()==pre,'부팅 미디어 비교 실패')
    out={'finished':stamp(),'type':q['Content'],'bootSectorFormat':'FAT32','bootSectorName':'EFI','observedFormat':q.get('FilesystemName'),'observedName':q.get('VolumeName'),'size':q['Size'],'offset':q['PartitionMapPartitionOffset'],'sectors':390624,'otherGPTEntriesIdentical':True,'partitionMapVerified':True,'fsckVerified':True,'before':beforeCount,'after':afterCount,'originalVolumesSameIDsAndMounts':True,'bootFiles':pre}
    put(here/'success.json',out)
    msg('완료 · 200MB FAT32 EFI, 기존 데이터 파티션 및 설치 볼륨 2개 확인 완료')
if __name__=='__main__':
    try:main()
    except Exception as e:
        import traceback
        msg('확인 필요 · '+type(e).__name__+' '+str(e)[:340])
        with (here/'issues.txt').open('a') as f:traceback.print_exc(file=f)
        sys.exit(1)


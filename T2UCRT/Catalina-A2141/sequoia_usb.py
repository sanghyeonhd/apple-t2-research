"""Single-session helper. Only the two Apple tools run with administrator rights."""
import hashlib
import fcntl
import json
import os
from pathlib import Path
import plistlib
import subprocess as sp
import sys
import time

here = Path(__file__).resolve().parent
data = Path('/Volumes/CatalinaExternal')
cat = Path('/Volumes/Install macOS Catalina')
target = Path('/Volumes/SequoiaSetup')
result = Path('/Volumes/Install macOS Sequoia')
pkg = data / 'Sequoia-15.8.5-24H350/InstallAssistant.pkg'
app = data / 'Applications/Install macOS Sequoia.app'
tool = app / 'Contents/Resources/createinstallmedia'
support = app / 'Contents/SharedSupport/SharedSupport.dmg'
log = here / 'Sequoia-USB-progress.txt'


def record(s):
    print(s,flush=True)
    with log.open('a') as f:
        print(s,file=f,flush=True)


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def disk(*args):
    return plistlib.loads(sp.check_output(['/usr/sbin/diskutil',*map(str,args)],timeout=45))


def info(thing):
    return disk('info','-plist',thing)


def guard():
    old = json.loads((here/'Elements-before-sequoia.json').read_bytes())
    wd = info('disk9')
    require(wd.get('MediaName')=='Elements 2620' and wd['BusProtocol']=='USB'
            and wd['TotalSize']==1000170586112 and wd['WholeDisk'] is True
            and wd['Internal'] is False and info('/')['Internal'] is True,'USB 디스크 변경')
    parts = disk('list','-plist','disk9')['AllDisksAndPartitions'][0]['Partitions']
    require([(p['Content'],p['Size']) for p in parts]==[('Microsoft Basic Data',874339368960),
        ('EFI',199999488),('Apple_HFS',15865782272),('Apple_APFS',75999997952),
        ('Apple_HFS',33495932928)], '파티션 구성 변경')
    for ident,(offset,total,prev) in old.items():
        i = info(ident)
        key = hashlib.sha256(repr([i.get('DiskUUID'),i.get('VolumeUUID')]).encode()).hexdigest()
        require(key==prev and offset==i.get('PartitionMapPartitionOffset') and
                (total==i['TotalSize'] or ident in ('disk9s4','disk10s1')),ident+' 기존 영역 확인 필요')
    for mp,ident in [(data,'disk10s1'),(cat,'disk9s3'),(target,'disk9s5')]:
        i = info(mp)
        require(i['Internal'] is False and i['DeviceIdentifier']==ident and
                i['MountPoint']==str(mp) and os.path.ismount(mp) and mp.resolve()==mp and
                mp.stat().st_dev==os.stat('/dev/'+ident).st_rdev, '마운트 경로 변경')
    t = info(target)
    require(t['ParentWholeDisk']=='disk9' and t['FilesystemType']=='hfs' and
            t['PartitionMapPartitionOffset']==966540414976 and t['TotalSize']==33495932928
            and t['WritableVolume'] is True and t['VolumeName']=='SequoiaSetup','설치 대상 변경')
    require(not os.path.lexists(result) and set(os.listdir(target)) <=
            {'.DS_Store','.TemporaryItems','.Spotlight-V100','.Trashes','.fseventsd'},
            '대상 볼륨이 비어 있지 않거나 이미 만들어진 미디어가 있음')
    require(pkg.resolve()==pkg and pkg.stat().st_dev==data.stat().st_dev
            and pkg.stat().st_size==15653327810 and pkg.stat().st_ino==232
            and int(pkg.stat().st_mtime)==1797953200,'검증된 원본이 바뀜')
    require(app.resolve()==app and not (data/'Applications').is_symlink(), '앱 경로 확인 필요')
    return t['VolumeUUID']


def apple_command(args):
    p = sp.Popen(['/usr/bin/sudo',*map(str,args)],stdout=sp.PIPE,text=True,errors='replace')
    for line in p.stdout:
        record(line.rstrip())
    if p.wait()!=0:
        raise RuntimeError('Apple 도구 종료 코드 '+str(p.returncode))


def validate_app():
    require(tool.resolve()==tool and tool.is_file() and support.is_file() and
            support.stat().st_size==pkg.stat().st_size and support.stat().st_dev==data.stat().st_dev,
            '외장 볼륨의 설치 앱 또는 SharedSupport 확인 필요')
    meta = plistlib.loads((app/'Contents/Info.plist').read_bytes())
    require(meta['CFBundleIdentifier']=='com.apple.InstallAssistant.macOSSequoia'
            and str(meta['CFBundleVersion'])=='20822','설치 앱 버전 불일치')
    sp.run(['/usr/bin/codesign','--verify','--strict','-R','=anchor apple',str(tool)],check=True)
    record('Apple createinstallmedia 서명과 Sequoia 설치 앱 확인 완료')


def main():
    require(os.geteuid()!=0,'일반 사용자로 시작하세요.')
    identity = guard()
    record('검사 통과. 새 USB 파티션 SequoiaSetup 33.5GB · disk9s5')
    if sys.argv[1:]==['check']:
        return
    require(sys.argv[1:]==['make'] and sys.stdin.isatty(), '대화형 터미널 필요')
    lock = (here/'.make-sequoia.lock').open('a')
    fcntl.flock(lock.fileno(),fcntl.LOCK_EX | fcntl.LOCK_NB)
    if not app.exists() and any(data.glob('.Sequoia-stage-*')):
        record('Apple 설치 앱을 준비하고 있습니다. 이 창을 유지해 주세요. 준비 후 암호를 요청합니다.')
        end=time.monotonic()+1800
        while not app.exists() and any(data.glob('.Sequoia-stage-*')) and time.monotonic()<end:
            time.sleep(4)
        require(app.exists(),'설치 앱 준비 상태 확인 필요')
    require(guard()==identity,'대기 중 대상 변경')
    if app.exists():
        validate_app()
    record('작업용 Mac의 관리자 암호를 터미널에 직접 입력하세요. 입력 글자는 표시되지 않습니다.')
    sp.run(['/usr/bin/sudo','-v'],check=True)
    require(guard()==identity,'인증 중 디스크 변경')
    if not app.exists():
        record('검증된 Apple 패키지에서 CatalinaExternal에 Sequoia 설치 앱을 준비합니다.')
        apple_command(['/usr/sbin/installer','-pkg',pkg,'-target',str(data)+'/'])
    validate_app()
    require(guard()==identity,'설치 전 USB 재확인 실패')
    record('새 빈 SequoiaSetup 파티션에만 설치 미디어를 만듭니다.')
    apple_command([tool,'--volume',target,'--nointeraction'])
    record('Apple 설치 미디어 생성 명령 완료. 자동 추출하지 않습니다.')


if __name__=='__main__':
    try:
        main()
    except Exception as exc:
        record('중단 · '+str(exc))
        sys.exit(1)

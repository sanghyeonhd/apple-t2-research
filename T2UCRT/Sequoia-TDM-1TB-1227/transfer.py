"""Run the chosen, single-session operation for the A2141 1TB Target Disk Mode Mac."""
import runpy
from pathlib import Path
globals().update({k:v for k,v in runpy.run_path(str(Path(__file__).resolve().with_name('guard.py'))).items() if not k.startswith('__')})
LOG=HERE/'progress.txt'
MODE=HERE/'selection.txt'
SEED=HERE/'setup.json'


def note(s):
    print(s,flush=True)
    with LOG.open('a') as out:
        print(datetime.datetime.now().astimezone().isoformat(timespec='seconds'),s,file=out)


def auth():
    if sp.run(['/usr/bin/sudo','-n','-v'],stderr=sp.DEVNULL).returncode:
        note('이 터미널에서 작업용 맥의 로그인 암호를 입력하세요. 입력한 글자는 표시되지 않습니다.')
        sp.run(['/usr/bin/sudo','-v'],check=True)


def mode():
    name=MODE.read_text().strip()
    check(name=='with-media','승인된 구성이 필요합니다.')
    return name


def media(ready):
    m=info('disk2s3')
    check(m['DeviceIdentifier']=='disk2s3' and m['ParentWholeDisk']=='disk2' and not m['Internal']
          and m['BusProtocol']=='Thunderbolt' and m['FilesystemType']=='hfs' and 32.8e9<m['TotalSize']<33.3e9,
          '보조 영역 장치 변경')
    p=mount(m,not ready)
    if not ready:
        check(p==Path('/Volumes')/LABEL and m['VolumeName']==LABEL and m['WritableVolume']
              and identity(m)==json.loads(SEED.read_text())['identity'],'새 보조 파티션 경로 변경')
    else:
        check(m['VolumeName']=='Install macOS Sequoia' and
              (p/'.IAPhysicalMedia').is_file() and (p/'System/Library/CoreServices/boot.efi').is_file()
              and (p/'Install macOS Sequoia.app/Contents/SharedSupport/SharedSupport.dmg').stat().st_size==15653327810,
              '시동 미디어의 이미지 또는 시동 파일 확인 필요')
    return p


def restoredisk(with_media):
    auth()
    check(blank()==with_media,'대상 구성이 달라짐')
    if with_media:media(True)
    check(mode()==('with-media' if with_media else 'full'),'작업 모드가 달라짐')
    active=current_system_snapshot()
    check(model() and identity(info('disk3s1'))==json.loads((HERE/'devices.json').read_text())['disk3s1'],'대상 식별 정보 재확인 필요')
    note('Apple Software Restore 시작 · 원본은 작업용 맥의 macOS와 Data, 교체 대상은 A2141의 빈 disk3s1입니다.')
    rc=sp.run(['/usr/bin/sudo','-n','/usr/sbin/asr','restore','--source','/dev/disk1s7','--toSnapshot',active,'--target',
               '/dev/disk3s1','--erase','--noprompt','--verbose']).returncode
    note('Apple Software Restore 종료 코드 '+str(rc))
    check(rc==0,'복제 도구 결과 확인 필요. 다시 실행하거나 추출하지 마세요.')
    note('복제 명령 완료. 연결과 전원을 그대로 유지해 주세요.')


def start():
    check(os.geteuid()!=0,'일반 사용자로만 실행합니다.')
    lock=(HERE/'.active').open('a')
    fcntl.flock(lock.fileno(),fcntl.LOCK_EX|fcntl.LOCK_NB)
    cmd=sys.argv[1:]
    if cmd==['check']:
        print('1TB 대상 빈 볼륨 검사 · 보조 영역 있음',blank(),flush=True)
        check_app()
        current_system_snapshot()
        return
    check(cmd==['run'] and sys.stdin.isatty(),'사용자가 승인한 터미널에서만 실행 가능합니다.')
    with_media=mode()=='with-media'
    note('A2141 MacBookPro16,1 · 1TB Thunderbolt 대상 맥을 확인합니다.')
    split=blank()
    check(split==with_media,'승인한 대상 크기와 다름')
    if with_media:
        check_app()
        p=media(False)
        note('약 33GB의 새 TDM-1TB-Setup에 Sequoia 설치 미디어를 만든 뒤 967GB에 작업용 맥을 복제합니다.')
        auth()
        check(blank() and mode()=='with-media' and media(False)==p,'인증 중 대상 변경')
        check_app()
        note('Apple 설치 미디어 제작 시작')
        rc=sp.run(['/usr/bin/sudo','-n',str(TOOL),'--volume',str(p),'--nointeraction']).returncode
        note('Apple createinstallmedia 종료 코드 '+str(rc))
        check(rc==0,'시동 미디어 제작이 중단되었습니다.')
        check(hardware()[1],'새 보조 영역 확인 필요')
        media(True)
        note('새 시동 미디어 파일 확인 완료')
    restoredisk(with_media)


if __name__=='__main__':
    try:start()
    except Exception as exc:
        note('작업 보류 · '+str(exc))
        sys.exit(1)


"""One approved restore, from the running Mac to the originally empty 967 GB TDM volume."""
import fcntl
import hashlib
import json
import os
from pathlib import Path
import runpy
import subprocess as sp
import sys
import time

folder = Path(__file__).resolve().parent
ck = runpy.run_path(str(folder / 'check.py'))
disk,info,require = ck['disk'],ck['info'],ck['require']
dst = 'disk12s1'


def note(msg):
    print(msg,flush=True)
    with (folder/'Replica-progress.txt').open('a') as f:
        print(time.strftime('%H:%M:%S'),msg,file=f)


def check():
    _,media = ck['target']('after')
    identities=json.loads((folder/'Replica-devices.json').read_text())
    require(set(identities)=={'disk1s7','disk1s5','disk11s2',dst,'disk11s3'}, '대상 확인 자료가 다릅니다.')
    for dev,expected in identities.items():
        v=info(dev)
        key=hashlib.sha256(repr([v.get('DiskUUID'),v.get('VolumeUUID'),
                                 v.get('APFSVolumeGroupID')]).encode()).hexdigest()
        require(key==expected,dev+' 이전 장치 정보와 다릅니다.')
    root=info('/')
    g,=disk('apfs','listVolumeGroups','-plist','disk1')['Containers'][0]['VolumeGroups']
    require(root['Internal'] and root['ParentWholeDisk']=='disk1' and root['Sealed']=='Yes'
            and root['APFSVolumeGroupID']==g['APFSVolumeGroupUUID']
            and root['APFSSnapshot'] and not root['WritableVolume']
            and {(v['DeviceIdentifier'],v['Role']) for v in g['Volumes']}==
            {('disk1s5','Data'),('disk1s7','System')}
            and info('/System/Volumes/Data')['DeviceIdentifier']=='disk1s5',
            '작업용 맥의 시동 볼륨 그룹이 변경됐습니다.')
    require(sp.check_output(['/usr/bin/sw_vers','-productVersion'],text=True).strip()=='15.7.4',
            '원본 OS 버전 확인 필요')
    t=info(dst)
    require(t['DeviceIdentifier']==dst and not t['Internal'] and t['BusProtocol']=='Thunderbolt'
            and t['ParentWholeDisk']=='disk12' and t['TotalSize']==966999998464
            and t['WritableVolume'] and t['FilesystemType']=='apfs'
            and not t.get('APFSVolumeGroupID') and t['VolumeName']=='Macintosh HD'
            and t['MountPoint']=='/Volumes/Macintosh HD 1'
            and set(os.listdir(t['MountPoint']))<=ck['METADATA'],'대상이 비어 있지 않거나 경로가 변경됐습니다.')
    cont,=[c for c in disk('apfs','list','-plist')['Containers'] if c['ContainerReference']=='disk12']
    require([v['DeviceIdentifier'] for v in cont['PhysicalStores']]==['disk11s2']
            and len(cont['Volumes'])==1 and cont['Volumes'][0]['DeviceIdentifier']==dst
            and cont['CapacityFree']>965000000000,'대상 컨테이너의 내용이 달라졌습니다.')
    require(info('disk11')['MediaName']=='Target Disk Mode' and info('disk11')['TotalSize']==1000555581440
            and info(media)['DeviceIdentifier']=='disk11s3' and (media/'.IAPhysicalMedia').is_file()
            and (media/'System/Library/CoreServices/boot.efi').is_file()
            and info('disk9')['MediaName']=='Elements 2620'
            and info('/Volumes/Install macOS Catalina')['DeviceIdentifier']=='disk9s3'
            and info('/Volumes/Install macOS Sequoia')['DeviceIdentifier']=='disk9s5',
            '복구 파티션 또는 외장하드 확인 필요')
    print('원본 시동 시스템과 Data 그룹 확인 · 작업용 맥 Sequoia 15.7.4')
    print('교체할 빈 볼륨 확인 · 대상 맥 967GB disk12s1 / Thunderbolt',flush=True)


def main():
    require(os.geteuid()!=0,'일반 사용자로 시작하세요.')
    lock=(folder/'.replica-lock').open('a')
    fcntl.flock(lock.fileno(),fcntl.LOCK_EX|fcntl.LOCK_NB)
    check()
    if sys.argv[1:]==['check']:
        return
    require(sys.argv[1:]==['copy'] and sys.stdin.isatty(),'터미널에서 실행하세요.')
    note('대상 맥의 967GB 빈 볼륨만 교체합니다. 사용자 계정과 개인 파일이 포함됩니다.')
    note('작업용 맥 암호를 터미널에 입력하세요. 취소하려면 Control+C를 누르세요.')
    sp.run(['/usr/bin/sudo','-v'],check=True)
    check()
    note('Apple Software Restore 복제 시작. 전원과 두 맥의 연결을 유지하세요.')
    # The source is the startup volume group. The destination is one APFS
    # volume, never the USB disk, the TDM physical disk or the installer.
    result=sp.run(['/usr/bin/sudo','-n','/usr/sbin/asr','restore',
                   '--source','/','--target','/dev/'+dst,'--erase','--noprompt','--verbose'])
    note('Apple Software Restore 종료 코드 '+str(result.returncode))
    sys.exit(result.returncode)


if __name__=='__main__':
    try:
        main()
    except Exception as exc:
        note('복제 보류 · '+str(exc))
        sys.exit(1)

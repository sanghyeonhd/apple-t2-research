"""Stage the Apple installer on an already-created empty TDM partition only."""
import fcntl
import os
from pathlib import Path
import runpy
import shlex
import subprocess as sp
import sys

here = Path(__file__).resolve().parent
v = runpy.run_path(str(here/'check.py'))
usb = runpy.run_path(str(here/'sequoia_usb.py'))
require, info, record = v['require'], v['info'], usb['record']
label = 'A2141-Sequoia'
mp = Path('/Volumes')/label


def guard():
    uid,vol = v['target']('blank',seed=label)
    require(vol==mp and uid and info(mp)['DeviceIdentifier']=='disk11s3'
            and info(mp)['ParentWholeDisk']=='disk11'
            and info('disk11')['MediaName']=='Target Disk Mode'
            and info('disk11')['TotalSize']==1000555581440
            and info('disk11s2')['TotalSize'] in range(966999900000,967000100000)
            and info('/')['Internal'] is True, '대상 맥의 임시 파티션 정보가 바뀜')
    require(info(usb['data'])['DeviceIdentifier']=='disk10s1'
            and info(usb['cat'])['DeviceIdentifier']=='disk9s3'
            and info(usb['result'])['DeviceIdentifier']=='disk9s5'
            and info('disk9')['MediaName']=='Elements 2620'
            and usb['tool'].stat().st_dev==usb['data'].stat().st_dev!=mp.stat().st_dev,
            '외장하드 또는 원본이 바뀜')
    return uid


def main():
    require(os.geteuid()!=0,'일반 사용자로 실행하세요.')
    lock=(here/'.make-target.lock').open('a')
    fcntl.flock(lock.fileno(),fcntl.LOCK_EX|fcntl.LOCK_NB)
    initial=guard()
    usb['validate_app']()
    if sys.argv[1:]==['check']:
        print('대상 맥의 별도 임시 파티션 확인. 검사만 수행했습니다.',flush=True)
        return
    args=[str(usb['tool']),'--volume',str(mp),'--nointeraction']
    record('A2141 대상 맥용 시동 미디어 · 새 임시 파티션 /Volumes/A2141-Sequoia만 사용')
    if sys.argv[1:]==['terminal'] and sys.stdin.isatty():
        sp.run(['/usr/bin/sudo','-v'],check=True)
        require(guard()==initial,'인증 중 파티션 변경')
        usb['apple_command'](args)
    elif sys.argv[1:]==['mac-prompt']:
        require(guard()==initial,'인증 전 파티션 변경')
        script = ('on run argv\nwith timeout of 7200 seconds\n'
                  'set commandText to item 1 of argv\n'
                  'do shell script commandText with administrator privileges\n'
                  'end timeout\nend run')
        result=sp.run(['/usr/bin/osascript','-e',script,shlex.join(args)],capture_output=True,text=True)
        record((result.stdout+result.stderr)[-1100:])
        require(result.returncode==0,'Apple 설치 미디어 도구 상태 확인 필요')
    else:
        sys.exit('검사 모드는 check입니다.')
    record('A2141 임시 시동 미디어 생성 명령 완료. 대상 맥은 연결을 유지합니다.')


if __name__=='__main__':
    try:
        main()
    except Exception as exc:
        record('A2141 작업 중단 · '+str(exc))
        sys.exit(1)

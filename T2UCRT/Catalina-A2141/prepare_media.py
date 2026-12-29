"""Manual, interactive handoff for Apple createinstallmedia on the empty third partition."""
import os
from pathlib import Path
import plistlib
import runpy
import subprocess
import sys

check = runpy.run_path(str(Path(__file__).with_name('check.py')))


def main():
    check['require'](os.geteuid() != 0, '일반 사용자로 실행하세요.')
    identity = check['target']('blank')
    check['require'](identity[0] and sys.stdin.isatty(), '빈 임시 파티션과 대화형 터미널이 필요합니다.')
    print('설치 파일을 다시 검사합니다. 케이블은 그대로 두세요.',flush=True)
    check['local']()
    print('위에 확인된 대상 맥의 A2141-Catalina-Setup만 지우고 Catalina 설치 미디어를 만듭니다.')
    print('관리자 암호는 이 Mac 터미널에서만 입력합니다. Apple 도구의 대상 경로를 다시 확인하세요.')
    if input('계속하려면 A2141을 입력하세요. 취소는 Return입니다. ').strip() != 'A2141':
        sys.exit('취소했습니다.')
    subprocess.run(['/usr/bin/sudo','-v'],check=True)
    check['local'](False)
    check['require'](identity == check['target']('blank'), '준비 중 설치 파티션이 바뀌었습니다.')
    # Apple prompts the operator for Y. No erase flags, no source OS install,
    # no custom boot policy, no startup disk selection, no whole-device eject.
    subprocess.run(['/usr/bin/sudo','-n',str(check['TOOL']),'--volume',str(identity[1])],check=True)
    print('Apple 도구 종료. 원본과 대상의 설치 이미지 두 개를 비교합니다.',flush=True)
    check['target']('verify')
    print('연결 유지 중입니다. 시동 파일과 디스크 검사가 끝날 때까지 분리하지 마세요.')


if __name__ == '__main__':
    try:
        main()
    except (ValueError,KeyError,OSError,subprocess.SubprocessError,plistlib.InvalidFileException,EOFError) as e:
        sys.exit('중단했습니다. 케이블을 유지하고 메시지를 확인하세요. ' + str(e))

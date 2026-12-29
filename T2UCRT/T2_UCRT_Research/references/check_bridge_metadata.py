"""설치된 Apple 프로그램과 공개 이름을 읽기 전용으로 대조한다.
코드 서명과 알려진 이름의 존재, 25번 보고서의 직접 호출 수를 다시 확인한다.
이 도구는 브리지에 연결하지 않는다. 실행 중인 프로세스나 로그를 읽지 않는다.
"""
import hashlib,json,plistlib,subprocess as sp,sys
from pathlib import Path

def check():
    here=Path(__file__).resolve().parent
    name='com.apple.mobileactivationd.bridge'
    host=Path('/usr/libexec/mobileactivationd')
    daemon=Path('/usr/libexec/remoted')
    plist=Path('/System/Library/LaunchDaemons/com.apple.mobileactivationd.plist')
    p=plistlib.loads(plist.read_bytes())
    for f in (host,daemon):
        sp.run(['/usr/bin/codesign','--verify','-R=anchor apple',str(f)],check=True)
    ids=plistlib.loads(sp.check_output(['/usr/bin/codesign','-d','--entitlements',':-',str(host)],stderr=sp.DEVNULL))
    data=sp.check_output(['/usr/bin/strings','-arch','x86_64','-a',str(host)]).splitlines()
    calls=json.loads(sp.check_output([sys.executable,'-B',str(here/'check_ucrt_calls.py')]))
    return dict(file_sha256=hashlib.sha256(host.read_bytes()).hexdigest(),
        apple_signature=True,remoted_apple_signature=True,
        host_label=p['Label'],bridge_name_in_local_MachServices=name in p.get('MachServices',{}),
        name_in_signed_metadata=name in ids,name_in_x86_64_strings=name.encode() in data,
        marker_in_x86_64_strings=b'1.2.840.113635.100.10.1' in data,
        direct_calls=calls['counts']['evaluateUCRTTrustWithCerts']['direct_calls'])
if __name__=='__main__':
    print(json.dumps(check(),ensure_ascii=False))

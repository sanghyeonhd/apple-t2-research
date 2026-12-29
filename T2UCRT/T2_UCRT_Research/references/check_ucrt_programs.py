# 연구용 표본과 Apple 서명된 프로그램을 대조한다. 프로세스 메모리나 인증 정보에는 접근하지 않는다.
from pathlib import Path
import hashlib,json,subprocess as sp,plistlib
def call(*args):
    return sp.check_output(args,stderr=sp.STDOUT,text=True)
def inspect():
    rows={}
    for name,label in [('mobileactivationd','com.apple.mobileactivationd'),('findmydeviced','com.apple.icloud.findmydeviced'),('trustd','com.apple.trustd')]:
        launch=Path('/System/Library/LaunchDaemons/'+label+'.plist')
        props=plistlib.loads(launch.read_bytes())
        path=props.get('Program') or props['ProgramArguments'][0]
        if path!='/usr/libexec/'+name:raise ValueError('프로그램 위치가 달라졌다')
        call('/usr/bin/codesign','--verify','-R=anchor apple',path)
        ident=next(s[11:] for s in call('/usr/bin/codesign','-dv',path).splitlines() if s.startswith('Identifier='))
        meta=call('/usr/bin/nm','-m','-arch','x86_64',path).splitlines()
        arch=call('/usr/bin/lipo','-archs',path).strip().split()
        markers=['CTEvaluateUcrt','CTEvaluateUcrtTestRoot','SecTrustCreateWithCertificates','SecTrustEvaluate','SecTrustSetAnchorCertificates']
        defined=[w for w in markers if any('(__TEXT,__text)' in s and s.endswith(' _'+w) for s in meta)]
        imported=[w for w in markers if any('(undefined)' in s and ' _'+w+' ' in s for s in meta)]
        public_text=call('/usr/bin/strings','-arch','x86_64','-a',path)
        checks=['UniqueDeviceCertificate','1.2.840.113635.100.10.1','Failed to verify UCRT.', 'UCRT reissue requested by','Failed to copy UCRT.', 'Failed to store UCRT.','FDRDC-UCRT-SUBCA','SEP Root CA']
        rows[name]=dict(label=label,program=path,identifier=ident,apple_signature=True,architectures=arch,
            file_sha256=hashlib.sha256(Path(path).read_bytes()).hexdigest(),definitions=defined,imports=imported,
            markers=[k for k in checks if k in public_text])
    return rows
if __name__=='__main__':print(json.dumps(inspect()))

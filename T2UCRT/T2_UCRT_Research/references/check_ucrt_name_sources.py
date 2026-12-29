# Intel용 공유 캐시에서 두 함수의 정확한 이름만 계수한다.
from pathlib import Path
import json
def survey_cache():
    base=Path('/System/Cryptexes/OS/System/Library/dyld')
    stem='dyld_shared_cache_x86_64h'
    names=['evaluateUCRTTrustWithCerts','evaluateUCRTTrust','CTEvaluateUcrtTestRoot','CTEvaluateUcrt','SecCertificateCopyData']
    needles={key:key.encode()+b'\0' for key in names}
    needles['target_ascii']=names[0].encode()
    needles['target_utf16le']=names[0].encode('utf-16le')
    overlap=max(map(len,needles.values()))-1
    files=[base/stem]+sorted(base.glob(stem+'.[0-9][0-9]'))
    stats=[]
    for item in files:
        counts=dict.fromkeys(needles,0)
        prev=b''
        done=0
        with item.open('rb') as f:
            while True:
                block=f.read(8388608)
                if not block:break
                data=prev+block
                for name,tag in needles.items():
                    counts[name]+=data.count(tag)-prev.count(tag)
                prev=data[-overlap:]
                done+=len(block)
        if done!=item.stat().st_size:raise IOError('캐시 변경')
        stats.append(dict(file=item.name,bytes=done,markers=counts))
    return stats

import subprocess as sp
import hashlib
def named_files():
    base=[
        '/usr/libexec/mobileactivationd','/usr/libexec/findmydeviced',
        '/usr/libexec/trustd','/usr/sbin/securityd','/usr/libexec/fairplaydeviceidentityd',
        '/System/Library/PrivateFrameworks/BridgeOSSoftwareUpdate.framework/Support/bosUpdateProxy']
    name='evaluateUCRTTrustWithCerts'
    files=[]
    for path in base:
        sp.run(['/usr/bin/codesign','--verify','-R=anchor apple',path],check=True)
        raw=Path(path).read_bytes()
        row=dict(program=Path(path).name,apple_signature=True,sha256=hashlib.sha256(raw).hexdigest(),
            target_ascii=raw.count(name.encode()),target_utf16le=raw.count(name.encode('utf-16le')))
        files.append(row)
    return files

def check_roles():
    program='/usr/libexec/mobileactivationd'
    name='evaluateUCRTTrustWithCerts'
    out={}
    for flag in ('-exports','-imports','-fixups','-symbolic_fixups','-objc','-inits','-function_starts'):
        b=sp.check_output(['/usr/bin/xcrun','dyld_info','-arch','x86_64',flag,program])
        out[flag]={'target':b.count(name.encode()),'control':b.count(b'SecCertificateCopyData')}
    return out

if __name__=='__main__':
    print(json.dumps(dict(files=named_files(),roles=check_roles(),cache=survey_cache())))

"""공개 bridgeOS 배포본에서 읽어 둔 mobileactivationd 두 파일의 지문·CA·함수 참조를 대조한다.
실행 파일을 직접 실행하지 않는다. 통신, 다운로드, 이미지 연결, 활성화 요청은 수행하지 않는다.
"""
import base64, hashlib, json, re, struct, subprocess as sp, sys
from pathlib import Path
base=Path(__file__).resolve().parent
expected={'23P3120':'b5fee9f64831eb2019d88fc11d95b36bbbeb30aadd8677cb2fa86510ae38c009',
          '24P6005':'26a218e981dc9dee789ac1167bc608c38f8a9264158e7701aeff538cd13aae72'}
def publicpem(p):
 data=p.read_bytes()
 r={}
 for target in ['FDRDC-UCRT-SUBCA.der','SEP-Root-CA.der']:
  der=(base/'public'/target).read_bytes()
  matches=[m[0] for m in re.finditer(rb'-----BEGIN CERTIFICATE-----\s+([a-zA-Z0-9+/=\r\n]+)-----END CERTIFICATE-----',data) if base64.b64decode(m[1])==der]
  assert len(matches)==1
  raw=sp.check_output(['/usr/bin/openssl','x509','-inform','PEM','-outform','DER'],input=matches[0]+b'\n')
  assert raw==der
  r[target]=dict(bytes=len(raw),sha256=hashlib.sha256(raw).hexdigest(),PEM_occurrences=len(matches),matches_reference=True)
 return r
def group_rows(a):
    groups={}
    current=None
    for l in a.splitlines():
        m=re.match(r'^([0-9a-fA-F]+):\s+',l)
        if not m:
            if l.endswith(':') and not l[0].isdigit(): current=l[:-1]
        elif current: groups.setdefault(current,[]).append(l)
    return groups
def calls_to(rows,n):
    return [i for i,l in enumerate(rows) if re.search(r'\b(?:callq?|jmpq?|b|bl)\s+_'+n+r'\s*$',l)]

def inspect(path,build):
    p=path.resolve()
    data=p.read_bytes()
    assert hashlib.sha256(data).hexdigest()==expected[build]
    sp.run(['/usr/bin/codesign','--verify',str(p)],check=True)
    code=sp.check_output(['/usr/bin/xcrun','llvm-objdump','--macho','--arch=arm64','--disassemble','--no-show-raw-insn',str(p)],text=True,errors='replace')
    g=group_rows(code)
    [reply]=[k for k in g if k.startswith('-[MobileActivationDaemon copyUCRTMacOS:')]
    assert all('_'+name in g for name in ('verify_ucrt','copyRootCertificate','evaluateUCRTTrustWithCerts','copyUCRT','storeUCRT'))
    check=lambda a,n:len(calls_to(g[a],n))
    evidence=dict(store_to_verify=check('_storeUCRT','verify_ucrt'),
        verify_to_three=check('_verify_ucrt','evaluateUCRTTrustWithCerts'),
        verify_to_CA_loader=check('_verify_ucrt','copyRootCertificate'),
        response_to_copy=check(reply,'copyUCRT'),
        copy_to_verifier=check('_copyUCRT','verify_ucrt'),
        response_to_verifier=check(reply,'verify_ucrt'),
        response_DER=sum('symbol stub for: _SecCertificateCopyData' in l for l in g[reply]),
        copy_X509=sum('symbol stub for: _SecCertificateCreateWithData' in l for l in g['_copyUCRT']),
        service_name_in_listener=any('com.apple.mobileactivationd.bridge' in l for l in g['_bridge_init_server']))
    return dict(build=build,sha256=expected[build],arch='arm64',bytes=len(data),verify_ucrt_defined=True,public_CA=publicpem(p),static=evidence)

if __name__=='__main__':
    if len(sys.argv)!=3:raise SystemExit('23P3120, 24P6005 순서로 배포본의 프로그램 파일 두 개를 지정해야 합니다.')
    print(json.dumps({b:inspect(Path(x),b) for b,x in zip(expected,sys.argv[1:])},indent=2))


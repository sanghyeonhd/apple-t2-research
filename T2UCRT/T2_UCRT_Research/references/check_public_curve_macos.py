# T2_UCRT_Research 폴더에서 일반 사용자로 실행한다.
# 공개 인증서만 메모리에 읽고 검사 건수만 출력한다.
import os,subprocess as sp,base64,tempfile,json,re,ssl,datetime
from pathlib import Path
if os.geteuid()==0: raise SystemExit('일반 사용자로 실행하세요.')
def run(cmd,data=None):
    return sp.check_output(cmd,input=data,stderr=sp.DEVNULL,timeout=30)
def b64(b):
    return base64.b64encode(b).decode('ascii')
root=Path('references')
src=root/'verify_public_curve.m'
stores={'login':Path.home()/'Library/Keychains/login.keychain-db','system':Path('/Library/Keychains/System.keychain'),'roots':Path('/System/Library/Keychains/SystemRootCertificates.keychain')}
out={'timestamp':datetime.datetime.now().astimezone().isoformat(timespec='seconds'),'observations':{}}
with tempfile.TemporaryDirectory(dir=os.getcwd(),prefix='.public_curve_') as work:
    exe=work+'/public_cert_check'
    sp.run(['/usr/bin/clang','-fno-modules','-fobjc-arc','-framework','Foundation','-framework','Security',str(src),'-o',exe],check=True,env=dict(os.environ,TMPDIR=work),timeout=25)
    for name in ['A','B']+list(stores):
        if name=='A':
            der=[ssl.PEM_cert_to_DER_cert((root/'originals/iPhone7-UCRT.pem').read_text())]
        elif name=='B':
            der=[(root/'public/ucrt.cer').read_bytes()]
        else:
            pem=run(['/usr/bin/security','find-certificate','-a','-p',str(stores[name])])
            der=[ssl.PEM_cert_to_DER_cert(p.decode('ascii')) for p in re.findall(rb'-----BEGIN CERTIFICATE-----.*?-----END CERTIFICATE-----',pem,re.S)]
        meta=json.loads(run([exe],json.dumps([b64(item) for item in der]).encode()))
        meta['count']=len(der)
        meta['openssl_256']=0
        meta['openssl_256_CA_true']=0
        for item in der:
            t=run(['/usr/bin/openssl','x509','-inform','DER','-noout','-text'],item)
            if b'prime256v1' in t or b'NIST CURVE: P-256' in t:
                meta['openssl_256']+=1
                if b'CA:TRUE' in t:meta['openssl_256_CA_true']+=1
        out['observations'][name]=meta
print(json.dumps(out))
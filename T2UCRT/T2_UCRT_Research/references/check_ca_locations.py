"""macOS 15 Intel에서 공개 CA 두 장의 원문 및 SHA-256을 대조한다.
python3 -B references/check_ca_locations.py
쓰기, 인증서 설치, 네트워크 요청, 비공개 API 호출은 없다. 결과는 표준 출력으로만 보낸다.
"""
import base64
import ctypes as ct
import hashlib
import json
from pathlib import Path
import plistlib
import re
import struct
import subprocess as sp

def sha(b):
    return hashlib.sha256(b).digest()

def pem_certs(data):
    return [base64.b64decode(b) for b in re.findall(
        rb'-----BEGIN CERTIFICATE-----(.*?)-----END CERTIFICATE-----',data,re.S)]

pub = Path(__file__).resolve().parent / 'public'
expected = {
    'AR': ('SEP-Root-CA','SEP Root CA','d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7'),
    'AI': ('FDRDC-UCRT-SUBCA','FDRDC-UCRT-SUBCA','cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d')
}
control = bytes.fromhex('18ce6cfe7bf14e60b2e347b8dfe868cb31d02ebb3ada271569f50343b46db3a4')
der,refs,patterns = {},{},{}
for key,(file,cn,pin) in expected.items():
    cert = (pub/(file+'.der')).read_bytes()
    digest = sha(cert)
    if digest.hex()!=pin:
        raise ValueError('기준 DER 지문 불일치')
    der[key] = cert
    refs[key] = dict(cn=cn,bytes=len(cert),sha256=digest.hex())
    for kind,needle in [('der',cert), ('sha256',digest), ('hex',pin.encode()),
                        ('HEX',pin.upper().encode()), ('b64sha',base64.b64encode(digest)),
                        ('b64der',base64.b64encode(cert)), ('cn',cn.encode())]:
        patterns[key,kind] = needle

def summary(blobs):
    digests = {sha(b) for b in blobs}
    return dict(count=len(blobs),unique=len(digests),amazon3=control in digests,
                matches=[k for k,b in der.items() if b in blobs and sha(b) in digests])

def anchors():
    # Security.framework의 공개 기본 앵커 조회와 CoreFoundation의 자료형 함수.
    cf = ct.CDLL('/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation')
    sec = ct.CDLL('/System/Library/Frameworks/Security.framework/Security')
    P,N = ct.c_void_p,ct.c_long
    def api(lib,name,ret,*args):
        f = getattr(lib,name)
        f.argtypes,f.restype = args,ret
        return f
    copy = api(sec,'SecTrustCopyAnchorCertificates',ct.c_int32,ct.POINTER(P))
    data = api(sec,'SecCertificateCopyData',P,P)
    count = api(cf,'CFArrayGetCount',N,P)
    get = api(cf,'CFArrayGetValueAtIndex',P,P,N)
    size = api(cf,'CFDataGetLength',N,P)
    ptr = api(cf,'CFDataGetBytePtr',P,P)
    release = api(cf,'CFRelease',None,P)
    arr = P()
    status = copy(ct.byref(arr))
    if status!=0 or not arr:
        raise RuntimeError('SecTrustCopyAnchorCertificates 오류 %d'%status)
    blobs = []
    try:
        for i in range(count(arr)):
            d = data(get(arr,i))
            if not d:
                raise RuntimeError('앵커 DER 조회 실패')
            try:
                blobs.append(ct.string_at(ptr(d),size(d)))
            finally:
                release(d)
    finally:
        release(arr)
    return blobs

def public_keychains():
    result = {}
    unique = set()
    for path in [Path.home()/'Library/Keychains/login.keychain-db',
                 Path('/Library/Keychains/System.keychain'),
                 Path('/System/Library/Keychains/SystemRootCertificates.keychain')]:
        blocks = pem_certs(sp.check_output(['/usr/bin/security','find-certificate','-a','-p',str(path)]))
        result[path.name] = summary(blocks)
        unique.update(blocks)
    return dict(chains=result,unique=len(unique))

def inspect_file(data):
    hits = [(k,t) for (k,t),v in patterns.items() if v in data]
    if b'-----BEGIN CERTIFICATE-----' in data:
        for k in summary(pem_certs(data))['matches']:
            hits.append((k,'pem'))
    return hits

def trust_files():
    lib = Path('/System/Library')
    roots = [lib/'Security/Certificates.bundle/Contents/Resources']
    assets = sorted((lib/'AssetsV2/com_apple_MobileAsset_PKITrustStore').glob('purpose_auto/*.asset/.AssetData'))
    rows = []
    for root in roots+assets:
        version = plistlib.loads((root/'AssetVersion.plist').read_bytes())
        files = [p for p in sorted(root.iterdir()) if p.is_file() and not p.is_symlink()]
        certfiles = sorted((root/'Anchors').glob('*.cer'))
        blobs = [p.read_bytes() for p in certfiles]
        hits = []
        for p in files+certfiles:
            b = p.read_bytes()
            hits.extend([p.name,k,t] for k,t in inspect_file(b))
            if p.suffix=='.plist':
                # 이진 또는 XML plist의 data 항목과 16진수 문자열을 별도 확인.
                def walk(x):
                    if isinstance(x,dict):
                        for v in list(x.keys())+list(x.values()):
                            walk(v)
                    elif isinstance(x,list):
                        for v in x:
                            walk(v)
                    elif isinstance(x,(str,bytes)):
                        y = x.encode() if isinstance(x,str) else x
                        for k,c in der.items():
                            if y in (c,sha(c),sha(c).hex().encode(),sha(c).hex().upper().encode()):
                                hits.append([p.name,k,'plist_value'])
                walk(plistlib.loads(b))
        rows.append(dict(root=str(root),version=version.get('VersionNumber'),
            files=[p.name for p in files],cert_files=summary(blobs),
            matches=hits))
    other = [lib/'Keychains/X509Anchors',lib/'Keychains/SystemTrustSettings.plist',
             lib/'Keychains/EVRoots.plist',lib/'SoftwareUpdateCertificates/iPhoneSoftwareUpdate.pem',
             Path('/etc/ssl/cert.pem'),Path('/usr/libexec/trustd'),Path('/usr/sbin/securityd')]
    return dict(stores=rows,other={str(p):inspect_file(p.read_bytes()) for p in other})

def cache_matches():
    # Apple dyld 공개 형식과 설치본의 .map을 대조한다. 출력에는 주소나 주변 바이트를 남기지 않는다.
    folder = Path('/System/Cryptexes/OS/System/Library/dyld')
    stem = 'dyld_shared_cache_x86_64h'
    layout = (folder/(stem+'.map')).read_bytes()
    segments = []
    for line in layout.decode().splitlines():
        if line.startswith('/'):
            image = line
        m = re.fullmatch(r'\s+(__\w+) (0x\w+) -> (0x\w+)\s*',line)
        if m:
            segments.append((image,m[1],int(m[2],16),int(m[3],16)))
    paths = [folder/stem]+sorted(folder.glob(stem+'.[0-9][0-9]'))
    rows = []
    overlap = max(map(len,patterns.values()))-1
    for path in paths:
        hits = []
        with path.open('rb') as f:
            hdr = f.read(24)
            if not hdr.startswith(b'dyld_v1'):
                raise ValueError('dyld 형식 확인 필요')
            offset,count = struct.unpack_from('<II',hdr,16)
            if count>256:
                raise ValueError('dyld 매핑 수 확인 필요')
            f.seek(offset)
            mappings = [struct.unpack('<QQQII',f.read(32)) for _ in range(count)]
            f.seek(0)
            prev,done = b'',0
            while True:
                block = f.read(8*1024*1024)
                if not block:
                    break
                data = prev+block
                for (key,kind),needle in patterns.items():
                    loc = data.find(needle)
                    while loc!=-1:
                        pos = done-len(prev)+loc
                        if pos+len(needle)>done:
                            owners = []
                            for a,n,o,_,_ in mappings:
                                if o<=pos and pos+len(needle)<=o+n:
                                    owners = [[lib,seg] for lib,seg,l,h in segments
                                              if l<=a+pos-o and a+pos-o+len(needle)<=h]
                            val = data[loc:loc+len(needle)]
                            hits.append(dict(id=key,kind=kind,images=owners,
                                observed_sha256=val.hex() if kind=='sha256' else None))
                        loc = data.find(needle,loc+1)
                prev,done = data[-overlap:],done+len(block)
        if done!=path.stat().st_size:
            raise IOError('파일 길이 변경')
        rows.append(dict(file=path.name,bytes=done,matches=hits))
    return dict(folder=str(folder),map_sha256=sha(layout).hex(),files=rows)

if __name__=='__main__':
    out = dict(references=refs,keychains=public_keychains(),
               SecTrustCopyAnchorCertificates=summary(anchors()),trust_files=trust_files(),
               dyld=cache_matches())
    print(json.dumps(out,indent=2,ensure_ascii=False))

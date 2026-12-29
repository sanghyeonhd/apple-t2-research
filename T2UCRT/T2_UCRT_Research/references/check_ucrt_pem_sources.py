"""Apple 서명 파일의 공개 CA 두 장을 확인한다. 프로그램·서비스를 실행하거나 호출하지 않는다."""
import base64, hashlib, json, re, struct, subprocess as sp
from pathlib import Path

base=Path(__file__).resolve().parent
app=Path('/usr/libexec/mobileactivationd')
def sha(b):
    return hashlib.sha256(b).hexdigest()
def run(*args):
    return sp.check_output([*args,str(app)],text=True,errors='replace')
def mapped(arch):
    whole=app.read_bytes()
    magic,count=struct.unpack_from('>II',whole)
    assert magic==0xcafebabe
    entries=[struct.unpack_from('>5I',whole,8+20*i) for i in range(count)]
    [(cpu,sub,start,size,align)]=[row for row in entries if row[0]=={'x86_64':0x01000007,'arm64e':0x0100000c}[arch]]
    assert arch!='arm64e' or sub&255==2
    part=whole[start:start+size]
    assert len(part)==size and struct.unpack_from('<I',part)[0]==0xfeedfacf
    segments=[]
    at=32
    for _ in range(struct.unpack_from('<I',part,16)[0]):
        kind,n=struct.unpack_from('<II',part,at)
        if kind==0x19:
            vm,vs,offset,fs=struct.unpack_from('<4Q',part,at+24)
            if fs: segments.append((vm,vm+fs,offset))
        at+=n
    def read(va,length):
        [pos]=[off+(va-start) for start,end,off in segments if start<=va and va+length<=end]
        b=part[pos:pos+length]
        assert len(b)==length
        return b
    names={k:int(v,16) for v,k in re.findall(r'^([0-9a-fA-F]+)\s+\w\s+(_\w+)$',run('/usr/bin/nm','-arch',arch),re.M)}
    return part, names, read

certs={'UCRTSubCAPEM':('FDRDC-UCRT-SUBCA.der','cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d'),
       'UCRTRootCAPEM':('SEP-Root-CA.der','d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7')}
def check_certificates(arch):
    part,names,read=mapped(arch)
    verified={}
    for key,(filename,digest) in certs.items():
        length=struct.unpack('<I',read(names['_'+key+'Len'],4))[0]
        assert 0<length<4096
        raw=read(names['_'+key],length)
        pem=raw.removesuffix(b'\0')
        block=re.fullmatch(rb'-----BEGIN CERTIFICATE-----\s+([A-Za-z0-9+/=\r\n]+)-----END CERTIFICATE-----\s*',pem)
        assert block
        der=base64.b64decode(b''.join(block[1].split()),validate=True)
        independent=sp.check_output(['/usr/bin/openssl','x509','-inform','PEM','-outform','DER'],input=pem+b'\n')
        public=(base/'public'/filename).read_bytes()
        assert der==independent==public and sha(der)==digest
        verified[key]=dict(reference=filename,buffer_bytes=length,pem_bytes=len(pem),der_bytes=len(der),
            der_sha256=sha(der),pem_sha256=sha(pem),equals_public_der=True,openssl_der_equal=True,
            exact_pem_count=part.count(pem),contiguous_der_count=part.count(der))
    return verified

def check_calls(arch):
    # 호출 위치가 아닌 공개 인증서 처리 함수 사이의 직접 호출 수만 기록한다.
    code=run('/usr/bin/xcrun','llvm-objdump','--macho','--arch='+arch,'--disassemble','--no-show-raw-insn')
    funcs={}
    current=None
    targets=('storeUCRT','verify_ucrt','copyUCRT','copyRootCertificate','evaluateUCRTTrustWithCerts')
    for line in code.splitlines():
        if line.endswith(':') and not line[0].isdigit():
            current=line[:-1]
            funcs.setdefault(current,[])
        elif current and re.match(r'^[0-9a-fA-F]+:\s+',line):
            funcs[current].append(line)
    def direct(lines,name):
        rule=re.compile(r'\b(?:callq?|jmpq?|b|bl)\s+_'+name+r'\s*$')
        return sum(bool(rule.search(l)) for l in lines)
    callers={n:{k:v for k,rows in funcs.items() if (v:=direct(rows,n))} for n in targets}
    accepted=('SecCertificateCreateWithData','SecCertificateCopyData','SecCertificateCopyKey','lockcrypto_decode_pems',
              'lockcrypto_cert_from_pem_data','copyRootCertificate','verify_ucrt','evaluateUCRTTrustWithCerts','evaluateUCRTTrust')
    path={}
    for fn in targets:
        if '_'+fn not in funcs:continue
        rows=funcs['_'+fn]
        seq=[]
        for line in rows:
            if not re.search(r'\b(?:callq?|bl)\s+',line):continue
            seq.extend(k for k in accepted if re.search(r'\b_'+k+r'\b',line))
        path[fn]=seq
    return dict(verify_ucrt_defined='_verify_ucrt' in funcs,
        direct_entry_count=sum(callers['evaluateUCRTTrustWithCerts'].values()),
        verifier_to_three=callers['evaluateUCRTTrustWithCerts'].get('_verify_ucrt',0),
        store_to_verifier=callers['verify_ucrt'].get('_storeUCRT',0),
        copy_to_three=callers['evaluateUCRTTrustWithCerts'].get('_copyUCRT',0),
        copy_to_verifier=callers['verify_ucrt'].get('_copyUCRT',0),
        copy_and_store_common_callers=len(set(callers['storeUCRT'])&set(callers['copyUCRT'])),
        copy_and_three_common_callers=len(set(callers['copyUCRT'])&set(callers['evaluateUCRTTrustWithCerts'])),
        copy_callers=len(callers['copyUCRT']),selected_certificate_calls=path)

def main():
    sp.run(['/usr/bin/codesign','--verify','--all-architectures','-R=anchor apple',str(app)],check=True)
    d=sha(app.read_bytes())
    result=dict(program=str(app),sha256=d,apple_signature_all_architectures=True,architectures={})
    for arch in ('x86_64','arm64e'):
        result['architectures'][arch]=dict(certificates=check_certificates(arch),calls=check_calls(arch))
    assert d==sha(app.read_bytes())
    print(json.dumps(result,ensure_ascii=False,indent=2))
if __name__=='__main__':
    main()

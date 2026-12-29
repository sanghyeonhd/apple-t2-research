"""설치된 Apple 프로그램의 Intel 코드에 네 이름으로 표시되는 직접 호출이 있는지 센다.
주소·명령어·원문은 출력하지 않는다. 실행 기록이나 간접 호출을 검사하지 않는다.
"""
import hashlib, json, re, subprocess as sp
from pathlib import Path

program = '/usr/libexec/mobileactivationd'
names = ('CTEvaluateUcrt','CTEvaluateUcrtTestRoot','evaluateUCRTTrust','evaluateUCRTTrustWithCerts')

def collect(cmd):
    lines=sp.check_output(cmd+[program],text=True,errors='replace').splitlines()
    counts={}
    for name in names:
        counts[name]={'definition':sum(s.strip()=='_'+name+':' for s in lines),
                      'direct_calls':sum(bool(re.search(r'\bcallq?\s+_'+name+r'\s*$',s)) for s in lines),
                      'direct_jumps':sum(bool(re.search(r'\bjmpq?\s+_'+name+r'\s*$',s)) for s in lines)}
    return counts,lines

def main():
    sp.run(['/usr/bin/codesign','--verify','-R=anchor apple',program],check=True)
    digest=hashlib.sha256(Path(program).read_bytes()).hexdigest()
    left,_=collect(['/usr/bin/otool','-arch','x86_64','-tvV'])
    right,lines=collect(['/usr/bin/xcrun','llvm-objdump','--macho','--arch=x86_64','--disassemble'])
    if left!=right or not all(c['definition']==1 for c in left.values()):
        raise ValueError('두 도구의 결과 또는 설치 버전을 확인해야 한다.')
    starts=sp.check_output(['/usr/bin/xcrun','dyld_info','-arch','x86_64','-function_starts',program],text=True)
    functions={int(s.split()[0],16):s.split(maxsplit=1)[1].strip() if len(s.split())>1 else ''
               for s in starts.splitlines() if s.strip().startswith('0x')}
    if not all('_'+n in functions.values() for n in names):
        raise ValueError('대상 함수 경계를 확인할 수 없다.')
    results={n:[] for n in names}
    current=None
    for line in lines:
        row=re.match(r'^\s*([0-9a-fA-F]+):',line)
        if not row: continue
        address=int(row[1],16)
        if address in functions:
            current=functions[address].lstrip('_')
        if current not in results or not re.search(r'\bcallq?\b',line):continue
        for k in (*names,'SecCertificateCopyData'):
            if re.search(r'\b_'+k+r'\b',line):results[current].append(k)
        if 'Objc message:' in line and 'appendData:' in line:results[current].append('appendData')
    return {'file_sha256':digest,'arch':'x86_64','apple_signature':True,
            'tools':['otool','llvm-objdump'],'counts':left,'selected_calls_in_code_order':results}

if __name__=='__main__':
    print(json.dumps(main()))

"""설치된 Intel용 Apple mobileactivationd에서 ucrt.pem 이름과 확장자 없는 경로를 구분한다.
프로그램을 실행하지 않고 코드와 상수의 참조 수를 조사한다. 실제 인증서·레코드는 열지 않는다.
"""
import hashlib, json, os, re, struct, subprocess as sp
from pathlib import Path

PROGRAM='/usr/libexec/mobileactivationd'
def run(*args):
    return sp.check_output(args,encoding='utf8',errors='replace',stderr=sp.DEVNULL)

def check():
    run('/usr/bin/codesign','--verify','-R=anchor apple',PROGRAM)
    raw=Path(PROGRAM).read_bytes()
    if hashlib.sha256(raw).hexdigest()!='367d0930ec2212629b33cbfeb430f046569e0a28f50e3776dea3881cc972e50d':
        raise ValueError('대상 빌드가 달라졌다. 현재 설치본에 맞춰 참조를 다시 확인해야 한다.')
    assert raw[:4]==bytes.fromhex('cafebabe')
    for i in range(struct.unpack_from('>I',raw,4)[0]):
        kind,sub,off,n,align=struct.unpack_from('>5I',raw,8+20*i)
        if kind==0x1000007:
            image=raw[off:off+n]
            break
    else:
        raise ValueError('Intel 아키텍처가 없다.')
    def dyld(option):
        return run('/usr/bin/xcrun','dyld_info','-arch','x86_64',option,PROGRAM)
    def otool(option):
        return run('/usr/bin/otool','-arch','x86_64',option,PROGRAM)
    nm=run('/usr/bin/nm','-arch','x86_64','-n',PROGRAM)
    symbols={name:int(addr,16) for addr,name in re.findall(r'^([0-9a-f]+) [a-zA-Z] (\S+)$',nm,re.M)}
    fix=dyld('-fixups')
    ptr={int(a,16):int(b,16) for a,b in re.findall(r'(0x[\da-fA-F]+)\s+rebase\s+(0x[\da-fA-F]+)',fix)}
    starts={int(addr,16):name.strip() for addr,name in re.findall(r'^[ \t]*(0x[0-9a-fA-F]+)[ \t]+([^\n]+)',dyld('-function_starts'),re.M)}
    exports=dyld('-exports')
    metadata=otool('-l')
    base=int(re.search(r'segname __TEXT\s+vmaddr (0x[0-9a-fA-F]+)',metadata)[1],16)
    text,size,offset=re.search(r'sectname __text\s+segname __TEXT\s+addr (0x[0-9a-fA-F]+)\s+size (0x[0-9a-fA-F]+)\s+offset (\d+)',metadata).groups()
    text,size=int(text,16),int(size,16)
    assert int(offset)==text-base
    def cstr(v):
        i=v-base
        assert 0<=i<len(image)
        return image[i:image.index(b'\0',i)].decode()
    def cfstr(v): return cstr(ptr[v+16])
    constant=symbols['_UCRT_FILENAME']
    obj=ptr[constant]
    literal=ptr[obj+16]
    assert cfstr(obj)=='ucrt.pem' and image.count(b'ucrt.pem\0')==1
    assert cfstr(ptr[symbols['_kMAApplicationID']])=='com.apple.mobileactivationd'
    path=symbols['_copy_ucrt_path']
    block=symbols['___copy_ucrt_path_block_invoke']
    assert starts[path]=='_copy_ucrt_path' and starts[block]=='___copy_ucrt_path_block_invoke'
    # otool에서 기호로 치환하기 전의 명령과 LLVM이 내놓은 실제 명령 바이트의 길이를 비교한다.
    simple=otool('-tv')
    lines=[(int(a,16),s) for a,s in re.findall(r'^([\da-fA-F]{16})[ \t]+(.+)$',simple,re.M)]
    asm=run('/usr/bin/xcrun','llvm-objdump','--macho','--arch=x86_64','--disassemble',PROGRAM)
    llvm={}
    for line in asm.splitlines():
        fields=line.split('\t')
        if len(fields)>=3 and re.fullmatch('[0-9a-fA-F]+:',fields[0]):
            llvm[int(fields[0][:-1],16)]=(bytes.fromhex(fields[1]),'\t'.join(fields[2:]))
    assert lines[0][0]==text and list(llvm)[0]==text
    names=('_copy_ucrt_path','___copy_ucrt_path_block_invoke','_copy_ucrt_path.cold.1','_copyUCRT','_storeUCRT')
    parts={}
    # 두 도구가 관심 함수의 명령 경계와 원래 바이트에 동의하는지 먼저 확인한다.
    for f in names:
        begin=symbols[f]
        assert starts[begin]==f
        end=min(a for a in starts if a>begin)
        items=[a for a,s in lines if begin<=a<end]
        assert items==[a for a in llvm if begin<=a<end]
        assert b''.join(llvm[a][0] for a in items)==image[begin-base:end-base]
        parts[f]='\n'.join(llvm[a][1] for a in items)
    refs={}
    branches={}
    for (a,code),(end,_) in zip(lines,lines[1:]+[(text+size,'')]):
        if '(%rip)' in code:
            m=re.search(r'(-?0x[0-9a-fA-F]+)?\(%rip\)',code)
            assert m
            delta=int(m[1] or '0',16)
            if delta>=2**31: delta-=2**32
            refs.setdefault(end+delta,[]).append(a)
        jump=re.match(r'(?:callq?|j\w+)\s+(0x[0-9a-fA-F]+)\b',code)
        if jump: branches.setdefault(int(jump[1],16),[]).append(a)
    def hits(addr):
        return dict(code_rip=len(refs.get(addr,[])),rebase=sum(t==addr for t in ptr.values()),
                    direct_branches=len(branches.get(addr,[])),absolute_in_text=image[text-base:text-base+size].count(struct.pack('<Q',addr)))
    checks={key:hits(addr) for key,addr in [('ucrt.pem',literal),('NSString',obj),('UCRT_FILENAME',constant),('copy_ucrt_path',path)]}
    # 별도의 검산. 명령 경계에 의존하지 않고 관심 대상에 도달할 수 있는 상대 참조 후보를 집계한다.
    targets={literal:'text',obj:'string',constant:'symbol',path:'path'}
    candidates=[]
    lo,hi=min(targets),max(targets)
    import bisect
    addresses=sorted(llvm)
    for i in range(text-base,text-base+size-3):
        dest=base+i+4+struct.unpack_from('<i',image,i)[0]
        if dest+8<lo or dest>hi: continue
        for trailing in (0,1,2,4,8):
            if dest+trailing not in targets: continue
            pos=addresses[bisect.bisect_right(addresses,base+i)-1]
            binary,instruction=llvm[pos]
            candidates.append((targets[dest+trailing],instruction.split()[0],pos+len(binary)==base+i+4+trailing,'(%rip)' in instruction))
    assert candidates==[('symbol','cmpl',False,False)],candidates
    assert ptr[constant]==obj and sum(k==obj for k in ptr.values())==1
    assert all(re.search(r'\s'+n+'$',exports,re.M) for n in ('_UCRT_FILENAME','_copy_ucrt_path'))
    assert all(checks[k]['rebase']==1 for k in ('ucrt.pem','NSString'))
    assert not any(x['code_rip'] or x['direct_branches'] or x['absolute_in_text'] for x in checks.values())
    assert not checks['UCRT_FILENAME']['rebase'] and not checks['copy_ucrt_path']['rebase']
    control={}
    for name in ('_copyUCRT','_storeUCRT','_copy_ucrt_path'):
        count=len(branches.get(symbols[name],[]))
        assert count==len(re.findall(r'\b(?:callq?|jmpq?)\s+'+name+r'\s*$',asm,re.M))
        control[name.lstrip('_')]=count
    wrapper,fn,cold,read,write=names
    assert '_copy_ucrt_path.cold.1' in parts[wrapper] and '_dispatch_once' in parts[cold]
    cold_end=min(t for t in starts if t>symbols[cold])
    block_objects=[p-16 for p,t in ptr.items() if t==block]
    assert len(block_objects)==1 and any(symbols[cold]<=a<cold_end for a in refs.get(block_objects[0],[]))
    block_end=min(k for k in starts if k>block)
    strings=[]
    selectors=[]
    for k,positions in refs.items():
        for a in positions:
            if not block<=a<block_end: continue
            comment=llvm[a][1]
            if 'Objc cfstring ref:' in comment:
                assert '"'+cfstr(k)+'"' in comment
                strings.append(cfstr(k))
            if 'Objc selector ref:' in comment:
                assert cstr(ptr[k]) in comment
                selectors.append(cstr(ptr[k]))
    assert strings==['ucrt','MobileActivation/ucrt'],strings
    assert selectors.count('lastObject')==1 and selectors.count('stringByAppendingPathComponent:')==2
    assert any(block<=a<block_end for a in refs[symbols['_kMAApplicationID']])
    assert parts[fn].index('_isRunningInRecovery') < parts[fn].index('_NSTemporaryDirectory') < parts[fn].index('@"ucrt"') < parts[fn].index('_NSSearchPathForDirectoriesInDomains') < parts[fn].index('lastObject') < parts[fn].index('@"MobileActivation/ucrt"')
    args=re.findall(r'movl\s+\$(0x[0-9a-f]+), %(edi|esi|edx)',parts[fn])
    assert args==[('0xd','edi'),('0x8','esi'),('0x1','edx')],args
    assert all(parts[n].count('_bridge_call_and_response')==1 for n in (read,write))
    assert parts[read].index('_bridge_call_and_response')<parts[read].index('_SecCertificateCreateWithData')
    selectors_to_check=['dataWithContentsOfFile:','initWithContentsOfFile:','writeToFile:','writeToURL:','dataWithContentsOfURL:','stringByAppendingPathComponent:','contentsAtPath:']
    assert not any(s in parts[n] for s in selectors_to_check for n in (read,write))
    assert not any(re.search(r'\b_(?:open|openat|fopen|read|write|close|fread|fwrite)\b',parts[n]) for n in (read,write))
    assert all('_copy_ucrt_path' not in parts[n] and '_UCRT_FILENAME' not in parts[n] for n in (read,write))
    js="""ObjC.import("Foundation");
    const dirs = $.NSSearchPathForDirectoriesInDomains(13,8,true);
    JSON.stringify([Number($.NSCachesDirectory), Number($.NSSystemDomainMask),ObjC.unwrap(dirs.lastObject.stringByAppendingPathComponent('MobileActivation/ucrt'))])"""
    parameters=json.loads(run('/usr/bin/osascript','-l','JavaScript','-e',js))
    assert parameters[:2]==[13,8]
    actual=Path(parameters[-1])
    assert str(actual)=='/System/Library/Caches/MobileActivation/ucrt'
    observed={}
    for p in [actual,actual.parent/'ucrt.pem',actual/'ucrt.pem']:
        try:
            p.lstat()
            observed[str(p)]='ENTRY_PRESENT'
        except OSError as error:
            observed[str(p)]=error.errno
    try:
        with os.scandir(actual.parent) as items:
            names_seen=[x.name for x in items]
        folder=dict(entries=len(names_seen),ucrt_in_name=sum('ucrt' in v.lower() for v in names_seen))
    except OSError as error: folder=dict(errno=error.errno)
    return dict(file_sha256=hashlib.sha256(raw).hexdigest(),intel_sha256=hashlib.sha256(image).hexdigest(),
                apple_signature=True,architecture='x86_64',byte_count=n,code_size=size,
                checked_function_instructions={k:len(v.splitlines()) for k,v in parts.items()},
                references=checks,exported=['UCRT_FILENAME','copy_ucrt_path'],direct_call_controls=control,
                literal_count=1,filename_constant='UCRT_FILENAME',literal='ucrt.pem',raw_candidates=len(candidates),
                unmatched_comparison_operands=1,code_references_to_filename=0,
                path_builder=dict(once=True,recovery_temp_suffix='com.apple.mobileactivationd/ucrt',
                                  standard_components=strings[1],domain=8,directory=13,expand_tilde=True,
                                  selectors=selectors,standard_path=str(actual)),
                bridge_calls={n.lstrip('_'):parts[n].count('_bridge_call_and_response') for n in (read,write)},
                copy_creates_certificate_from_data=True,local_file_selectors_checked=selectors_to_check,
                cache_parent=folder,cache_lstat=observed)
if __name__=='__main__':
    print(json.dumps(check(),ensure_ascii=False))


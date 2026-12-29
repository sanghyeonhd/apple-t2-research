"""현재 Mac의 Intel용 mobileactivationd에 한정해 두 UCRT 이름의 정적 참조와 호출 관계를 집계한다.
Apple 프로그램을 실행하거나 이름을 직접 조회하지 않는다. 로더 메타데이터와 설치 파일만 확인한다.
"""
import collections,hashlib,json,os,re,struct,subprocess as sp
from pathlib import Path
p='/usr/libexec/mobileactivationd'
targets=('UCRT_FILENAME','copy_ucrt_path')
def output(*args):
    return sp.check_output(args,encoding='utf8',errors='replace',stderr=sp.DEVNULL)
def dyld(flag,where=p):
    return output('/usr/bin/xcrun','dyld_info','-arch','x86_64',flag,where)
def count(s):
    return {t:s.count(t) for t in targets}
def inspect_daemon():
    output('/usr/bin/codesign','--verify','-R=anchor apple',p)
    raw=Path(p).read_bytes()
    digest=hashlib.sha256(raw).hexdigest()
    if digest!='367d0930ec2212629b33cbfeb430f046569e0a28f50e3776dea3881cc972e50d':
        raise ValueError('프로그램이 바뀌었으므로 빌드를 다시 확인해야 한다.')
    for i in range(struct.unpack_from('>I',raw,4)[0]):
        cpu,sub,a,n,align=struct.unpack_from('>5I',raw,8+i*20)
        if cpu==0x1000007:
            image=raw[a:a+n]
            break
    header=output('/usr/bin/otool','-arch','x86_64','-hv',p)
    assert 'EXECUTE' in header and 'TWOLEVEL' in header
    lc=output('/usr/bin/otool','-arch','x86_64','-l',p)
    st=lc.split('cmd LC_SYMTAB\n')[1]
    pos,length=[int(re.search(k+r'\s+([0-9]+)',st)[1]) for k in ('stroff','strsize')]
    strings=image[pos:pos+length]
    names={}
    for t in targets:
        encoded=t.encode()
        names[t]=dict(total=image.count(encoded),symbol_table=strings.count(encoded),
                      outside=image.count(encoded)-strings.count(encoded),
                      symbols=[x.decode() for x in strings.split(b'\0') if encoded in x])
    flags=('-imports','-exports','-fixups','-inits','-objc','-function_starts')
    table={f:dyld(f) for f in flags}
    markers={k:count(v) for k,v in table.items()}
    starts={int(a,16):f.strip() for a,f in re.findall(r'^[ \t]*(0x[\da-fA-F]+)[ \t]+([^\n]+)',table['-function_starts'],re.M)}
    pointers=[(int(a,16),int(b,16)) for a,b in re.findall(r'(0x[\da-fA-F]+)\s+rebase\s+(0x[\da-fA-F]+)',table['-fixups'])]
    nm=output('/usr/bin/nm','-arch','x86_64',p)
    syms={f:int(a,16) for a,f in re.findall(r'^([0-9a-fA-F]+) [A-Za-z] (\S+)$',nm,re.M)}
    exported={t:syms['_'+t] for t in targets}
    inner=syms['___copy_ucrt_path_block_invoke']
    state={k:syms['_copy_ucrt_path.'+k] for k in ('retval','onceToken')}
    internal=[a for a,b in pointers if b==inner]
    assert len(internal)==1
    # 64비트 블록의 invoke 필드는 블록 시작에서 16바이트 뒤에 있다.
    block=internal[0]-16
    targets_by_address={**exported,'block':block,**state}
    ref={k:[] for k in targets_by_address}
    rawasm=output('/usr/bin/otool','-arch','x86_64','-tv',p)
    code=[(int(a,16),s) for a,s in re.findall(r'^([0-9a-fA-F]{16})[ \t]+(.+)$',rawasm,re.M)]
    current=None
    for (a,s),(end,_) in zip(code,code[1:]):
        if a in starts: current=starts[a]
        m=re.search(r'(-?0x[0-9a-fA-F]+)\(%rip\)',s)
        if m:
            disp=int(m[1],16)
            if disp>=2**31: disp-=2**32
            for key,target in targets_by_address.items():
                if end+disp==target:ref[key].append(current)
    llvm=output('/usr/bin/xcrun','llvm-objdump','--macho','--arch=x86_64','--disassemble',p)
    ops=[(int(row[0][:-1],16),'\t'.join(row[2:])) for row in (s.split('\t') for s in llvm.splitlines()) if len(row)>=3 and re.fullmatch('[0-9a-f]+:',row[0])]
    uses=collections.Counter()
    calls={k:[] for k in ('copy_ucrt_path','copyUCRT','storeUCRT','copyUCRTVersionInformation')}
    version={'method_calls_version':0,'version_calls_bridge':0,'version_calls_filename_helper':0}
    f=None
    for i,(a,s) in enumerate(ops):
        if a in starts:f=starts[a]
        if 'symbol stub for: _dlsym' in s:
            assert 'movq\t%rax, %rdi' in ops[i-1][1]
            m=re.search(r'leaq\s+[^,]+,\s*%rsi\s+## literal pool for: "([^"]+)"',ops[i-2][1])
            assert m
            helper=ops[i-3][1]
            category=next((x for x in ('AppleVirtualPlatform','AuthKit') if '_'+x+'Library' in helper),'other')
            uses[category]+=1
            if m[1].lstrip('_') in targets:uses['matches']+=1
        call=re.match(r'(?:callq?|jmpq?)\s+_(\w+)$',s)
        if not call:continue
        target=call[1]
        if target in calls: calls[target].append(f)
        if f=='-[MobileActivationMacOSDaemon copyUCRTVersionInfoWithCompletionBlock:]' and target=='copyUCRTVersionInformation':
            version['method_calls_version']+=1
        if f=='_copyUCRTVersionInformation':
            if target=='bridge_call_and_response':version['version_calls_bridge']+=1
            if target=='copy_ucrt_path':version['version_calls_filename_helper']+=1
    direct=output('/usr/bin/otool','-arch','x86_64','-tvV',p)
    assert direct.count('symbol stub for: _dlsym')==sum(uses.get(k,0) for k in ('AppleVirtualPlatform','AuthKit','other'))
    for k,v in calls.items():
        assert len(v)==len(re.findall(r'\b(?:callq?|jmpq?)\s+_'+k+r'$',direct,re.M))
    deps=re.findall(r'^\s*(?:weak-link\s+)?(/[^\n]+)$',dyld('-dependents'),re.M)
    dep_rows=[]
    for lib in deps:
        if lib.endswith('[x86_64]:'):continue
        assert lib.startswith(('/usr/lib/','/System/Library/'))
        text=dyld('-imports',lib)
        assert '-imports:' in text
        dep_rows.append(dict(library=Path(lib).name,rows=sum('(from ' in s for s in text.splitlines()),markers=count(text)))
    return dict(arch='x86_64',sha256=digest,intel_sha256=hashlib.sha256(image).hexdigest(),
                apple_signature=True,mach_type='MH_EXECUTE',twolevel=True,names=names,table_markers=markers,
                dlsym=dict(by_library=dict(uses),matches=uses.get('matches',0)),
                pointers=dict(rebases=len(pointers),to_function_starts=sum(b in starts for a,b in pointers),
                              target_hits={t:sum(b==addr for a,b in pointers) for t,addr in targets_by_address.items()},
                              to_inner_block=len(internal)),
                code_refs={k:dict(collections.Counter(v)) for k,v in ref.items()},calls=calls,version=version,dependencies=dep_rows)
if __name__=='__main__':
    print(json.dumps(inspect_daemon(),ensure_ascii=False,indent=2))


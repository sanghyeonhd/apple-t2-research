"""Apple 시스템의 지정된 프로그램 경로와 Intel 공유 캐시에서 UCRT 관련 이름만 집계한다.
보호된 데이터 저장소나 사용자 영역을 조사하지 않는다. 프로그램 실행과 동적 로드도 하지 않는다.
"""
from pathlib import Path
import collections, json, os, stat, struct
ROOTS=('/bin','/sbin','/usr/bin','/usr/sbin','/usr/lib','/usr/libexec',
       '/System/Applications','/System/Library/CoreServices','/System/Library/Frameworks',
       '/System/Library/PrivateFrameworks','/System/Library/ExtensionKit',
       '/System/Library/Extensions','/System/Library/PreferencePanes','/System/Library/SystemExtensions',
       '/System/Library/Services','/System/Library/Screen Savers')
PROG='/usr/libexec/mobileactivationd'
TARGETS=['UCRT_FILENAME','copy_ucrt_path','ucrt.pem','MobileActivation/ucrt']
CONTROL='SecCertificateCreateWithData'
NEEDLES={s:s.encode() for s in TARGETS+[CONTROL]}
NEEDLES.update({s+'_utf16le':s.encode('utf-16le') for s in TARGETS})
OVERLAP=max(map(len,NEEDLES.values()))-1
def intel(f,total):
    head=f.read(8)
    if len(head)<8: return None
    if head[:4]==b'\xcf\xfa\xed\xfe':
        if struct.unpack_from('<I',head,4)[0]==0x1000007: return (0,total)
    if head[:4] in (b'\xca\xfe\xba\xbe',b'\xca\xfe\xba\xbf'):
        number=struct.unpack_from('>I',head,4)[0]
        if not 0<number<64: return None
        fmt='>IIIII' if head[3]==190 else '>IIQQII'
        size=struct.calcsize(fmt)
        for _ in range(number):
            buf=f.read(size)
            if len(buf)!=size: return None
            cpu,sub,start,n,*_=struct.unpack(fmt,buf)
            if cpu==0x1000007 and start+n<=total:
                f.seek(start)
                if f.read(8)==b'\xcf\xfa\xed\xfe\x07\x00\x00\x01':
                    return (start,n)
    return None

def measure(f,start,n):
    f.seek(start)
    result=collections.Counter()
    prev=b''
    while n:
        b=f.read(min(8388608,n))
        if not b: raise OSError('파일이 바뀌었다.')
        full=prev+b
        for name,key in NEEDLES.items():
            if key in full:
                count=full.count(key)-prev.count(key)
                if count: result[name]+=count
        prev=full[-OVERLAP:]
        n-=len(b)
    return result

def inventory():
    cache_root=Path('/System/Cryptexes/OS/System/Library/dyld')
    stem='dyld_shared_cache_x86_64h'
    cache=[]
    for path in [cache_root/stem]+sorted(cache_root.glob(stem+'.[0-9][0-9]')):
        size=path.stat().st_size
        with path.open('rb') as f:
            assert f.read(16).startswith(b'dyld_v1')
            marks=measure(f,0,size)
            cache.append(dict(file=path.name,size=size,control=marks.pop(CONTROL,0),matches=marks))
    seen=set()
    programs=[]
    hits=[]
    for root in ROOTS:
        row=collections.Counter()
        def failed(ex):row['errors']+=1
        if os.path.islink(root) or not os.path.isdir(root):
            programs.append(dict(root=root,status='absent_or_link'))
            continue
        for folder,dirs,files in os.walk(root,followlinks=False,onerror=failed):
            for name in files:
                path=os.path.join(folder,name)
                try:
                    st=os.lstat(path)
                    if not stat.S_ISREG(st.st_mode) or not (st.st_mode & 0o111 or name.endswith(('.dylib','.bundle','.so'))): continue
                    if (st.st_dev,st.st_ino) in seen: continue
                    seen.add((st.st_dev,st.st_ino))
                    with open(path,'rb') as f:
                        sl=intel(f,st.st_size)
                        if not sl: continue
                        counts=measure(f,*sl)
                    row['intel']+=1
                    row['bytes']+=sl[1]
                    if counts.pop(CONTROL,0): row['control_files']+=1
                    if counts: hits.append(dict(program=path,markers=counts))
                except OSError as ex: failed(ex)
        programs.append(dict(root=root,status='checked',**row))
    return dict(files=programs,cache=cache,matched=sorted(hits,key=lambda v:v['program']),
                count=sum(r.get('intel',0) for r in programs),errors=sum(r.get('errors',0) for r in programs),
                cache_bytes=sum(i['size'] for i in cache),positive_controls=sum(r.get('control_files',0) for r in programs))
if __name__=='__main__':
    print(json.dumps(inventory(),indent=2,ensure_ascii=False))


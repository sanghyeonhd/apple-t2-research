"""기존 macOS 로그에서 호스트 프로그램의 빌드가 일치하는 코드 위치만 함수별로 집계한다.
메시지, 기기·시동 식별자와 프로세스 번호는 보관하지 않는다."""
from pathlib import Path
import bisect,collections,datetime,hashlib,json,re,subprocess as sp
p='/usr/libexec/mobileactivationd'
def cmd(*args):
    return sp.check_output(args,encoding='utf8',stderr=sp.DEVNULL)
def uid(s):
    return str(s).replace('-','').lower()
def main():
    cmd('/usr/bin/codesign','--verify','-R=anchor apple',p)
    h=hashlib.sha256(Path(p).read_bytes()).hexdigest()
    lc=cmd('/usr/bin/otool','-arch','x86_64','-l',p)
    image=uid(re.search(r'\buuid\s+([0-9A-Fa-f-]+)',lc)[1])
    base=int(re.search(r'segname __TEXT\s+vmaddr (0x[0-9a-fA-F]+)',lc)[1],16)
    text,size=re.search(r'sectname __text\s+segname __TEXT\s+addr (0x[0-9a-fA-F]+)\s+size (0x[0-9a-fA-F]+)',lc).groups()
    lo=int(text,16)-base
    hi=lo+int(size,16)
    s=cmd('/usr/bin/xcrun','dyld_info','-arch','x86_64','-function_starts',p)
    labels={int(a,16)-base:f.strip() for a,f in re.findall(r'^[ \t]*(0x[0-9a-fA-F]+)[ \t]+([^\n]+)',s,re.M)}
    offsets=sorted(labels)
    assert offsets[0]==lo and len(image)==32
    def owner(q):
        if not isinstance(q,int) or q<lo or q>=hi:return None
        return labels[offsets[bisect.bisect_right(offsets,q)-1]]
    boot=uid(cmd('/usr/sbin/sysctl','-n','kern.bootsessionuuid').strip())
    pid=int(cmd('/usr/bin/pgrep','-x','mobileactivationd').strip())
    selected={'_copy_ucrt_path','_copy_ucrt_path.cold.1','___copy_ucrt_path_block_invoke',
              '_copyUCRT','_storeUCRT','_bridge_call_and_response','_copyUCRTVersionInformation'}
    assert selected.issubset(labels.values())
    query=['/usr/bin/log','show','--last','30d','--style','ndjson','--info','--debug','--backtrace','--predicate','process == "mobileactivationd"']
    output=sp.run(query,capture_output=True,timeout=100)
    stats=collections.Counter()
    relevant,active,framehit=collections.Counter(),collections.Counter(),collections.Counter()
    words=['UCRT_FILENAME','copy_ucrt_path','ucrt.pem','MobileActivation/ucrt','/Library/activation_records/']
    markers={k:0 for k in words}
    for line in output.stdout.splitlines():
        try:r=json.loads(line)
        except ValueError:stats['invalid']+=1;continue
        if r.get('processImagePath')!=p:continue
        stats['events']+=1
        msg=r.get('eventMessage','').lower()
        related='ucrt' in msg or 'uniquedevicecertificate' in msg
        if related:stats['related']+=1
        for key in words:markers[key]+=int(key.lower() in msg)
        if uid(r.get('processImageUUID'))!=image:continue
        stats['same_image_events']+=1
        running=uid(r.get('bootUUID'))==boot and r.get('processID')==pid
        if running: stats['current_boot_and_pid']+=1
        frames=(r.get('backtrace') or {}).get('frames',[])
        if frames: stats['with_frames']+=1
        if len(frames)>1:stats['multiple_frames']+=1
        hits=set()
        for f in frames:
            if uid(f.get('imageUUID'))!=image:continue
            fun=owner(f.get('imageOffset'))
            if fun in selected:hits.add(fun)
        if uid(r.get('senderImageUUID'))==image:
            fun=owner(r.get('senderProgramCounter'))
            if fun: stats['mapped_sender']+=1
            if fun in selected:hits.add(fun)
            if fun and related:
                stats['mapped_related']+=1
                if len(frames)==1:stats['related_single_frame']+=1
                if any(uid(f.get('imageUUID'))==image and owner(f.get('imageOffset'))==fun for f in frames):
                    stats['related_frame_agrees']+=1
                if 'UCRT' not in fun and fun!='_createAndLogError' and fun not in selected:fun='other'
                relevant[fun]+=1
                if running:active[fun]+=1
        framehit.update(hits)
    return dict(date=datetime.datetime.now().astimezone().isoformat(timespec='seconds'),file_sha256=h,
                requested_days=30,exit=output.returncode,clock_warning=b'clock' in output.stderr.lower(),
                counts=dict(stats),related_sender_functions=dict(relevant),current_boot_pid_related=dict(active),
                named_event_counts={k:framehit[k] for k in sorted(selected)},markers=markers,
                same_pid_after=pid==int(cmd('/usr/bin/pgrep','-x','mobileactivationd').strip()))
if __name__=='__main__': print(json.dumps(main(),ensure_ascii=False))


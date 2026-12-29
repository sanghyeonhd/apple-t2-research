"""macOS가 공개하는 디렉터리 자체의 속성만 읽는다. 해당 디렉터리 내부를 나열하거나 열지 않는다."""
import ctypes as ct
from pathlib import Path
import os, sys, datetime, struct, json, tempfile, time, stat
if sys.platform!='darwin' or os.geteuid()==0:
    raise SystemExit('macOS의 일반 사용자 계정에서만 검사한다.')
GET = ct.CDLL('/usr/lib/libSystem.B.dylib', use_errno=True).getattrlist
GET.argtypes=[ct.c_char_p, ct.c_void_p, ct.c_void_p, ct.c_size_t, ct.c_ulong]
GET.restype=ct.c_int
ATTR_CMN_RETURNED_ATTRS=0x80000000
ATTR_CMN_OBJTYPE=8
ATTR_DIR_ENTRYCOUNT=2
FSOPT_NOFOLLOW=1
VDIR=2
def measure(path):
    path=os.fsencode(path)
    request=ct.create_string_buffer(struct.pack('=HH5I',5,0,ATTR_CMN_RETURNED_ATTRS|ATTR_CMN_OBJTYPE,0,ATTR_DIR_ENTRYCOUNT,0,0))
    buf=ct.create_string_buffer(128)
    result=dict(time=datetime.datetime.now().astimezone().isoformat(timespec='milliseconds'), count=None)
    ct.set_errno(0)
    if GET(path,request,buf,len(buf),FSOPT_NOFOLLOW)!=0:
        result['errno']=ct.get_errno()
        return result
    size,common,vol,directory,file,fork=struct.unpack_from('=6I',buf.raw)
    result.update(length=size,common_bits=hex(common),directory_bits=hex(directory))
    if (size,common,vol,directory,file,fork)!=(32,ATTR_CMN_RETURNED_ATTRS|ATTR_CMN_OBJTYPE,0,ATTR_DIR_ENTRYCOUNT,0,0):
        return result
    vtype,count=struct.unpack_from('=II',buf.raw,24)
    result.update(directory=vtype==VDIR,count=count if vtype==VDIR else None)
    return result
def main():
    root=Path('/private/var/containers')
    reportdir=Path(__file__).resolve().parent.parent/'reports'
    if not reportdir.is_dir(): raise SystemExit('연구 폴더가 필요하다.')
    obs=[measure(root)]
    stats=root.lstat()
    meta=dict(mode=oct(stat.S_IMODE(stats.st_mode)),directory=stat.S_ISDIR(stats.st_mode),owner_root=stats.st_uid==0)
    with tempfile.TemporaryDirectory(prefix='dir-control-',dir=reportdir.parent) as d:
        base=Path(d)
        same_device=(base.stat().st_dev==stats.st_dev==reportdir.stat().st_dev)
        checks=[measure(base)]
        (base/'visible').mkdir()
        (base/'.hidden').touch()
        (base/'regular').touch()
        checks.append(measure(base))
        (base/'visible').rmdir()
        (base/'.hidden').unlink()
        (base/'regular').unlink()
        checks.append(measure(base))
    control=measure(reportdir)
    report_items=len(list(reportdir.iterdir()))
    for i in range(2):
        time.sleep(1)
        obs.append(measure(root))
    ok=same_device and [v['count'] for v in checks]==[0,3,0] and control['count']==report_items
    print(json.dumps(dict(path=str(root),effective_root=False,metadata=meta,same_device=same_device,control_pass=ok,synthetic_control=checks,report_folder=control,report_items=report_items,observations=obs),ensure_ascii=False))
if __name__=='__main__':
    main()


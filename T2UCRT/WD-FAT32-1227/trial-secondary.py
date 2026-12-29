from pathlib import Path
import os, json, plistlib, struct, uuid, binascii, subprocess as sp, tempfile, time, hashlib, re, sys
os.umask(0o077)
here=Path(__file__).resolve().parent
ref=json.loads((here/'before.json').read_bytes())
total=1000170586112
starts=[ref['disk2s'+str(i)]['PartitionMapPartitionOffset']//512 for i in range(1,6)]
sizes=[ref['disk2s'+str(i)]['Size']//512 for i in range(1,6)]
types=['EBD0A0A2-B9E5-4433-87C0-68B6B72699C7','C12A7328-F81F-11D2-BA4B-00A0C93EC93B','48465300-0000-11AA-AA11-00306543ECAC','7C3457EF-0000-11AA-AA11-00306543ECAC','48465300-0000-11AA-AA11-00306543ECAC']
N=total//512
assert sizes[1]==389120 and starts[2]-starts[1]==390624
def crc(v):return binascii.crc32(v)&0xffffffff
def make_mock(path):
    entries=bytearray(16384)
    for i in range(5):
        struct.pack_into('<16s16sQQQ72s',entries,i*128,uuid.UUID(types[i]).bytes_le,uuid.uuid4().bytes_le,starts[i],starts[i]+sizes[i]-1,0,('Sim'+str(i+1)).encode('utf-16-le'))
    guid=uuid.uuid4().bytes_le
    secondary=bytearray(entries)
    secondary[128:144]=uuid.UUID(types[0]).bytes_le
    def header(a,b,c):
        buf=bytearray(512)
        struct.pack_into('<8sIIIIQQQQ16sQIII',buf,0,b'EFI PART',65536,92,0,0,a,b,34,N-34,guid,c,128,128,crc(entries if a==1 else secondary))
        struct.pack_into('<I',buf,16,crc(buf[:92]))
        return buf
    m=bytearray(512)
    struct.pack_into('<B3sB3sII',m,446,0,b'\x00\x02\x00',238,b'\xff\xff\xff',1,N-1)
    m[510:]=b'\x55\xaa'
    with path.open('xb') as f:
        f.write(m+header(1,N-1,2)+entries)
        f.seek((N-33)*512)
        f.write(secondary+header(N-1,1,N-33))
        f.flush()
    assert path.stat().st_size==total and path.stat().st_blocks<10000
def plist(*cmd):return plistlib.loads(sp.check_output(cmd,timeout=60))
def query(n):return plist('/usr/sbin/diskutil','info','-plist',n)
def attach(p):
    dt=plist('/usr/bin/hdiutil','attach','-imagekey','diskimage-class=CRawDiskImage','-nomount','-nobrowse','-noverify','-plist',str(p))
    return next(e['dev-entry'][5:] for e in dt['system-entities'] if re.fullmatch('/dev/disk[0-9]+',e.get('dev-entry','')))
def guard(p,d):
    a=query(d)
    assert d not in ['disk0','disk1','disk2','disk3'] and a['BusProtocol']=='Disk Image' and a['VirtualOrPhysical']=='Virtual' and a['Size']==total,(d,a.get('BusProtocol'),a.get('VirtualOrPhysical'))
    assert any(Path(x.get('image-path','')).resolve()==p and any(y.get('dev-entry')=='/dev/'+d for y in x['system-entities']) for x in plist('/usr/bin/hdiutil','info','-plist')['images'])
def run(p,d,stage,cmd):
    guard(p,d)
    r=sp.run(cmd,capture_output=True,text=True,timeout=90)
    print(stage, r.returncode,(r.stdout+r.stderr).strip()[-330:],flush=True)
    r.check_returncode()
def verify(p,d,stage):
    guard(p,d)
    data=plist('/usr/sbin/diskutil','list','-plist',d)['AllDisksAndPartitions'][0]['Partitions']
    result={}
    for part in data:
        n=part['DeviceIdentifier']
        q=query(n)
        result[q['PartitionMapPartitionOffset']//512]=(q['Size']//512,q['Content'],n,q.get('DiskUUID'))
    print(stage, {k:v[:3] for k,v in result.items()},flush=True)
    for i in [0,2,3,4]:
        assert result[starts[i]][0]==sizes[i]
    return result
def main():
    with tempfile.TemporaryDirectory(prefix='WD-layout-',dir='/private/tmp') as tmp:
        p=Path(tmp).resolve()/'Trial.raw'
        make_mock(p)
        d=attach(p)
        print('image',d,flush=True)
        try:
            a=verify(p,d,'before')
            q=a[starts[1]]
            assert q[0]==389120 and q[1]=='EFI' and q[2]==d+'s2'
            run(p,d,'remove-test-esp',['/usr/sbin/diskutil','eraseVolume','free','none',d+'s2'])
            b=verify(p,d,'gap')
            assert starts[1] not in b and b[starts[0]][2]==d+'s1'
            run(p,d,'add-test-esp',['/usr/sbin/diskutil','addPartition',d+'s1','%EFI%','%noformat%','0'])
            c=verify(p,d,'restored')
            assert c[starts[1]][0]==390624 and c[starts[1]][1]=='EFI' and c[starts[1]][2]==d+'s2'
            assert all(a[starts[i]]==c[starts[i]] for i in [0,2,3,4])
            run(p,d,'FAT32-test',['/sbin/newfs_msdos','-F','32','-v','EFI','/dev/r'+d+'s2'])
            run(p,d,'FAT32-verify',['/sbin/fsck_msdos','-n','/dev/r'+d+'s2'])
            with p.open('rb') as f:
                f.seek(1024)
                prim=f.read(16384)
                f.seek((N-33)*512)
                sec=f.read(16384)
                assert prim==sec and prim[128:144]==uuid.UUID(types[1]).bytes_le
            print('TEST PASS, GPT MATCH',flush=True)
            (here/'trial-secondary.json').write_text(json.dumps(dict(efiBytes=390624*512,unchangedNeighbors=True,afterGPTEqual=True,fsck=True,method='diskutil fill'),indent=2)+'\n')
        finally:
            if d not in ('disk0','disk1','disk2','disk3') and query(d)['BusProtocol']=='Disk Image':
                sp.run(['/usr/bin/hdiutil','detach','/dev/'+d],timeout=50,check=True)
if __name__=='__main__':main()


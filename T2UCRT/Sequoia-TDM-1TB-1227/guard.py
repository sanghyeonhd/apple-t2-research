"""Checks tied to the 1 TB Thunderbolt Mac only. Default mode is read-only."""
import datetime
import fcntl
import hashlib
import json
import os
from pathlib import Path
import plistlib
import subprocess as sp
import sys
import time

HERE=Path(__file__).resolve().parent
WD=Path('/Volumes/CatalinaExternal')
APP=WD/'Applications/Install macOS Sequoia.app'
TOOL=APP/'Contents/Resources/createinstallmedia'
DMG=APP/'Contents/SharedSupport/SharedSupport.dmg'
EXPECTED='545eaf52ee93ba09f5a6be082736d8f92ee6cd65062fd7a471e1e4434125e4ad'
LABEL='TDM-1TB-Setup'
ALLOWED={'.DS_Store','.Spotlight-V100','.TemporaryItems','.Trashes','.fseventsd'}
STORE=1000240963584
SMALL=967000000000
IDENTIFIERS=('disk0s2','disk0s3','disk1s5','disk1s7','disk4s3','disk4s5','disk5s1','disk2s1','disk2s2','disk3s1')


def check(condition, explanation):
    if not condition:raise RuntimeError(explanation)


def disk(*args):
    return plistlib.loads(sp.check_output(['/usr/sbin/diskutil',*map(str,args)],timeout=45))


def info(d):return disk('info','-plist',d)


def identity(v):
    check(bool(v.get('DiskUUID') or v.get('VolumeUUID')),'장치 식별 자료 부족')
    return hashlib.sha256(repr([v.get(k) for k in ('DiskUUID','VolumeUUID','APFSVolumeGroupID')]).encode()).hexdigest()


def model():
    found=[]
    def walk(record,mid=None):
        if isinstance(record,list):
            for child in record:walk(child,mid)
        elif isinstance(record,dict):
            mid=record.get('MacModelID',mid)
            if record.get('BSD Name')=='disk2':found.append(mid)
            walk(record.get('IORegistryEntryChildren',[]),mid)
    walk(plistlib.loads(sp.check_output(['/usr/sbin/ioreg','-a','-r','-c','AppleTDMType00','-l'],timeout=20)))
    if unit_pin()!=(HERE/'target-pin.txt').read_text().strip():return False
    return len(found)==1 and (found[0]==b'MacBookPro16,1' or str(found[0]).strip('\x00')=='MacBookPro16,1'
                           or (isinstance(found[0],bytes) and found[0].rstrip(b'\x00')==b'MacBookPro16,1'))


def mount(v,empty=False):
    p=Path(v.get('MountPoint') or '')
    check(p.parent==Path('/Volumes') and p.resolve()==p and os.path.ismount(p)
          and p.stat().st_dev==os.stat('/dev/'+v['DeviceIdentifier']).st_rdev,'볼륨 경로 불일치')
    if empty:check(set(os.listdir(p))<=ALLOWED,'대상에 기존 파일 발견')
    return p


def source():
    main=info('/')
    check(main['Internal'] and main['DeviceIdentifier']=='disk1s7s1' and main['ParentWholeDisk']=='disk1'
          and main['APFSSnapshot'] and not main['WritableVolume'] and main['FileVault'] is False
          and info('/System/Volumes/Data')['DeviceIdentifier']=='disk1s5','작업용 시동 디스크 변경')
    table=sp.check_output(['/sbin/mount'],text=True)
    check(any(s.startswith('/dev/disk1s7s1 on / (apfs, sealed,') and 'read-only' in s for s in table.splitlines()),
          '현재 시동 스냅샷 확인 실패')
    groups=disk('apfs','listVolumeGroups','-plist','disk1')['Containers'][0]['VolumeGroups']
    check(len(groups)==1 and main['APFSVolumeGroupID']==groups[0]['APFSVolumeGroupUUID']
          and {(x['DeviceIdentifier'],x['Role']) for x in groups[0]['Volumes']}==
          {('disk1s7','System'),('disk1s5','Data')},'작업용 시동 그룹 확인 실패')
    root=Path('/System/Library/CoreServices')
    v=plistlib.loads((root/'SystemVersion.plist').read_bytes())
    check((v['ProductVersion'],v['ProductBuildVersion'])==('15.7.4','24G517') and
          'MacBookPro16,1' in plistlib.loads((root/'PlatformSupport.plist').read_bytes())['SupportedModelProperties'],
          '원본 macOS 또는 모델 지원 확인 실패')


def hardware():
    check(model(),'Thunderbolt 대상 모델이 바뀜')
    t=info('disk2')
    check(t['DeviceIdentifier']=='disk2' and t['MediaName']=='Target Disk Mode' and t['BusProtocol']=='Thunderbolt'
          and t['WholeDisk'] and not t['Internal'] and t['TotalSize']==1000555581440 and t['WritableMedia']
          and t['DeviceBlockSize']==4096, '1TB 대상 맥 불일치')
    rows=disk('list','-plist','external','physical')['AllDisksAndPartitions']
    row,=[r for r in rows if r['DeviceIdentifier']=='disk2']
    parts=row['Partitions']
    check(row['Content']=='GUID_partition_scheme' and len(parts) in (2,3)
          and parts[0]['DeviceIdentifier']=='disk2s1' and parts[0]['Content']=='EFI' and parts[0]['Size']==314572800
          and parts[1]['DeviceIdentifier']=='disk2s2' and parts[1]['Content']=='Apple_APFS','대상 파티션 구성 변경')
    c,=[v for v in disk('apfs','list','-plist')['Containers'] if v['ContainerReference']=='disk3']
    check([p['DeviceIdentifier'] for p in c['PhysicalStores']]==['disk2s2']
          and c['CapacityCeiling']==parts[1]['Size'],'대상 APFS 물리 저장소 불일치')
    if len(parts)==2:check(c['CapacityCeiling']==STORE,'대상 원래 크기 변경')
    else:
        check(abs(c['CapacityCeiling']-SMALL)<1_000_000 and parts[2]['DeviceIdentifier']=='disk2s3'
              and parts[2]['Content']=='Apple_HFS' and 32.8e9<parts[2]['Size']<33.3e9,'보조 파티션 구성 불일치')
    return c,len(parts)==3


def verify_devices(after=False):
    expected=json.loads((HERE/'devices.json').read_bytes())
    check(set(expected)==set(IDENTIFIERS),'초기 식별 정보 확인 필요')
    for n in IDENTIFIERS:
        if after and n=='disk3s1':continue
        d=info(n)
        check(identity(d)==expected[n] and d['DeviceIdentifier']==n,n+' 장치 식별 정보 변경')
    wd=info('disk4')
    check(wd['MediaName']=='Elements 2620' and wd['BusProtocol']=='USB' and wd['TotalSize']==1000170586112
          and info(WD)['DeviceIdentifier']=='disk5s1','외장하드 확인 필요')


def blank():
    source()
    verify_devices()
    c,split=hardware()
    v,=c['Volumes']
    check(v['DeviceIdentifier']=='disk3s1' and v['Name']=='Macintosh HD' and not v['Roles'] and
          not v['Locked'] and not v['FileVault'] and not v['CryptoMigrationOn'] and v['CapacityInUse']<100_000_000
          and c['CapacityFree']>c['CapacityCeiling']-1_000_000_000,'대상은 원래 빈 볼륨이어야 함')
    dest=info('disk3s1')
    check(dest['BusProtocol']=='Thunderbolt' and dest['ParentWholeDisk']=='disk3' and not dest['Internal']
          and dest['WritableVolume'] and not dest.get('APFSVolumeGroupID') and dest['FilesystemType']=='apfs'
          and dest['FileVault'] is False,'대상 볼륨 변경')
    mount(dest,True)
    check(not disk('apfs','listSnapshots','disk3s1','-plist').get('Snapshots'),'대상에 스냅샷 있음')
    return split


def check_app():
    meta=DMG.stat()
    check(APP.resolve()==APP and TOOL.resolve()==TOOL and DMG.resolve()==DMG and TOOL.is_file()
          and (meta.st_size,meta.st_ino,int(meta.st_mtime),int(meta.st_ctime))==(15653327810,1301,1797953200,1797954973)
          and TOOL.stat().st_dev==meta.st_dev==WD.stat().st_dev,
          'Apple 설치 도구 경로 확인 필요')
    v=plistlib.loads((APP/'Contents/Info.plist').read_bytes())
    check(v['CFBundleIdentifier']=='com.apple.InstallAssistant.macOSSequoia' and str(v['CFBundleVersion'])=='20822',
          '설치 앱 버전 불일치')
    sp.run(['/usr/bin/codesign','--verify','--strict','-R','=anchor apple',str(TOOL)],check=True,timeout=60)



def unit_pin():
    n,=plistlib.loads(sp.check_output(['/usr/sbin/ioreg','-a','-r','-c','AppleTDMType00','-l'],timeout=20))
    raw=n.get('Serial Number','')
    raw=(raw.decode('ascii','ignore') if isinstance(raw,bytes) else str(raw)).strip().strip(chr(0))
    check(len(raw)==12,'대상 식별 정보 없음')
    return hashlib.sha256(raw.encode()).hexdigest()


def current_system_snapshot():
    main=info('/')
    check(main['DeviceIdentifier']=='disk1s7s1' and main['APFSSnapshot'] and main['Internal'],'작업용 시동 환경 변경')
    sn,=[s for s in disk('apfs','listSnapshots','disk1s7','-plist')['Snapshots']
         if s['SnapshotUUID']==main['APFSSnapshotUUID'] and s['SnapshotName']==main['APFSSnapshotName']]
    check(sn['SnapshotName'].startswith('com.apple.os.update-') and not sn['SnapshotName'].endswith('MSUPrepareUpdate'),
          '실행 중인 macOS 스냅샷 확인 필요')
    check(not any(s['SnapshotUUID']==sn['SnapshotUUID'] for s in disk('apfs','listSnapshots','disk1s5','-plist').get('Snapshots',[])),
          '시스템 및 Data 스냅샷 구분 실패')
    plist=Path('/System/Volumes/Preboot')/main['APFSVolumeGroupID']/'System/Library/CoreServices/SystemVersion.plist'
    check(plistlib.loads(plist.read_bytes()).get('ProductBuildVersion')=='24G517','Preboot 빌드 변경')
    return sn['SnapshotUUID']

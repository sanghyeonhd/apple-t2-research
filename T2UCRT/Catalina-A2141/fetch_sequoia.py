"""Manually stage Apple's signed installer package on a separate data volume.
Never partitions, installs, overwrites an existing package, or selects a disk.
"""
from pathlib import Path
import hashlib
import json
import os
import plistlib
import shutil
import struct
import subprocess
import sys

folder = Path(__file__).resolve().parent
spec = json.loads((folder/'Sequoia-24H350.json').read_text())
source = 'https://swcdn.apple.com/content/downloads/22/47/142-82567-A_VLNBW2YORC/8j0gj24j4tvu2yj5flu5uw1989rs4i4yjc/InstallAssistant.pkg'
size = 15653327810


def require(ok, msg):
    if not ok:
        raise ValueError(msg)


def disk(*args):
    return plistlib.loads(subprocess.check_output(['/usr/sbin/diskutil',*args],timeout=45))


def resolve(path):
    m = Path(path)
    require(m.parent == Path('/Volumes') and m.resolve() == m and os.path.ismount(m),
            '직접 연결된 별도 데이터 볼륨을 지정해야 합니다.')
    v = disk('info','-plist',str(m))
    require(v.get('Internal') is False and v.get('MountPoint') == str(m)
            and v.get('WritableVolume') is True and v.get('FilesystemType') in ('apfs','hfs','exfat'),
            '외장 데이터 볼륨의 포맷 또는 쓰기 상태를 확인하세요.')
    require(not (m/'System').exists() and not list(m.glob('Install macOS*.app'))
            and not (m/'.IABootFiles').exists() and not (m/'Backups.backupdb').exists(),
            '설치 미디어, 시스템 볼륨 또는 백업 볼륨은 사용하지 않습니다.')
    part = v['DeviceIdentifier']
    if v['FilesystemType']=='apfs':
        c, = [c for c in disk('apfs','list','-plist')['Containers']
              if c['ContainerReference']==v['ParentWholeDisk']]
        apfsvol, = [a for a in c['Volumes'] if a['DeviceIdentifier']==part]
        require(not apfsvol['Roles'],'역할이 지정된 APFS 볼륨은 제외합니다.')
        store, = c['PhysicalStores']
        part = store['DeviceIdentifier']
    row, = [q for q in disk('list','-plist','external','physical')['AllDisksAndPartitions']
            if any(t['DeviceIdentifier']==part for t in q.get('Partitions',[]))]
    d = disk('info','-plist',row['DeviceIdentifier'])
    require(d.get('Internal') is False and d.get('WholeDisk') is True and
            d.get('MediaName') and d['MediaName']!='Target Disk Mode' and
            d['TotalSize']!=1000555581440 and d['BusProtocol'] in ('USB','Thunderbolt'),
            '별도 외장하드와 대상 맥을 구분할 수 없습니다.')
    part_id = v.get('VolumeUUID')
    require(part_id and v['DeviceIdentifier'] and
            os.stat('/dev/'+v['DeviceIdentifier']).st_rdev==m.stat().st_dev, '장치 일치 확인 실패')
    return (part_id,m.stat().st_dev,d['DeviceIdentifier'])


def verify_download(path):
    # For this build Apple's catalog Digest matches the compressed XAR TOC.
    # Verify all package bytes separately against the Apple CDN chunk list.
    m = subprocess.check_output(['/usr/bin/curl','-q','--proto','=https','-fsS',
                                '--max-time','45','--max-filesize','53816',source+'.integrityDataV1'])
    require(len(m)==53816 and struct.unpack_from('<4sIBBBBQQQ',m)==
            (b'CNKL',36,1,1,2,0,1493,36,53784) and hashlib.sha256(m[:-32]).digest()==m[-32:],
            'Apple 무결성 목록 확인 필요')
    chunks = list(struct.iter_unpack('<I32s',m[36:-32]))
    require(sum(n for n,_ in chunks)==size and all(0<n<=10485760 for n,_ in chunks),
            '무결성 목록의 크기 불일치')
    full = hashlib.sha256()
    with path.open('rb') as f:
        s = os.fstat(f.fileno())
        require(f.read(28)==struct.pack('>4sHHQQI',b'xar!',28,1,4329,9147,1)
                and hashlib.sha1(f.read(4329)).hexdigest()==spec['apple_catalog_sha1'],
                'Apple 카탈로그와 XAR 파일 목록 불일치')
        f.seek(0)
        for i,(n,digest) in enumerate(chunks,1):
            b = f.read(n)
            require(len(b)==n and hashlib.sha256(b).digest()==digest, '파일 구간 불일치 '+str(i))
            full.update(b)
        require(not f.read(1) and os.path.samestat(s,path.stat())
                and s.st_mtime_ns==path.stat().st_mtime_ns,'검사 중 파일 변경')
    print('Apple 카탈로그와 1493개 구간 일치 · 파일 SHA-256',full.hexdigest(),flush=True)


def main():
    require(len(sys.argv)==3 and sys.argv[1] in ('check','download'),
            '읽기 전용 확인은 check, 다운로드는 download 뒤에 외장 데이터 볼륨의 절대경로를 지정합니다.')
    require(spec['package']==source and spec['bytes']==size and
            spec['apple_catalog_sha1']=='46cf10e6c3962c2a2fad3458d58fb3bc4192b7c0',
            'Apple 배포 목록과 저장 파일 불일치')
    m = Path(sys.argv[2])
    ident = resolve(m)
    space = shutil.disk_usage(m).free
    print('확인한 외장 데이터 볼륨',ident[2],round(space/1e9,2),'GB 사용 가능',flush=True)
    root = m/'Sequoia-15.8.5-24H350'
    pkg = root/'InstallAssistant.pkg'
    temp = root/'InstallAssistant.part.pkg'
    require(not root.is_symlink() and not temp.is_symlink() and not os.path.lexists(pkg),
            '기존 패키지 또는 링크 확인 필요')
    if root.exists():
        require(root.is_dir() and root.stat().st_dev==ident[1] and set(root.iterdir()) <= {temp},
                '기존 폴더 내용 확인 필요')
    if temp.exists():
        require(temp.is_file() and temp.stat().st_nlink==1,'기존 임시 파일 확인 필요')
    old = temp.stat().st_size if temp.exists() else 0
    require(0<=old<=size and space>size-old+2_000_000_000,'남은 공간 또는 이어받기 파일 크기 확인 필요')
    if sys.argv[1]=='check':
        print('읽기 전용 확인 완료. 다운로드와 설치를 실행하지 않았습니다.')
        return
    require(ident==resolve(m),'다운로드 전 디스크가 바뀌었습니다.')
    root.mkdir(mode=0o700,exist_ok=True)
    os.chdir(root)
    require(os.stat('.').st_dev==ident[1],'저장 위치가 바뀌었습니다.')
    if old < size:
        subprocess.run(['/usr/bin/curl','-q','--proto','=https','--fail','--silent','--show-error',
                        '--connect-timeout','30','--speed-limit','512','--speed-time','120',
                        '--continue-at','-','--output',temp.name,source],check=True)
    require(temp.stat().st_size==size,'전체 크기 불일치')
    print('다운로드 완료. 배포 목록과 Apple 서명을 확인합니다.',flush=True)
    verify_download(temp)
    signed = subprocess.check_output(['/usr/sbin/pkgutil','--check-signature',str(temp)],
                                     text=True,env=dict(os.environ,LC_ALL='C',LANG='C'))
    require('Apple Root CA' in signed and 'Apple Software Update Certification Authority' in signed
            and 'signed Apple Software' in signed, 'Apple 패키지 서명 확인 필요')
    require(ident==resolve(m) and not os.path.lexists(pkg),'대상 경로 재확인 필요')
    temp.rename(pkg)
    print('Apple 설치 패키지 저장 완료',pkg,'· 설치 및 추출은 실행하지 않았습니다.')


if __name__=='__main__':
    try:
        main()
    except (OSError,ValueError,KeyError,subprocess.SubprocessError) as error:
        sys.exit('보류 · '+str(error))

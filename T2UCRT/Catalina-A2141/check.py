"""Read-only checks for the specific empty A2141 seen before Internet Recovery.

No device IDs are hardcoded. Never mount, resize, erase or eject anything here.
"""
import datetime
import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import subprocess
import sys

BASE = Path('/Applications/Install macOS Catalina.app/Contents')
TOOL = BASE / 'Resources/createinstallmedia'
SEED = 'A2141-Catalina-Setup'
CAPACITY = 1000555581440
BIRTH = '2026-12-19T22:31:16+09:00'
METADATA = {'.fseventsd', '.Spotlight-V100', '.Trashes', '.TemporaryItems', '.DS_Store'}
HERE = Path(__file__).resolve().parent


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def disk(*args):
    raw = subprocess.check_output(['/usr/sbin/diskutil', *args], timeout=40)
    return plistlib.loads(raw)


def info(name):
    return disk('info', '-plist', name)


def checksum(p):
    h = hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda: f.read(4 * 1024 * 1024), b''):
            h.update(b)
    return h.hexdigest()


def local(full=True):
    record = json.loads((HERE / 'apple-files.sha256.json').read_text())
    required = {'Resources/createinstallmedia', 'Info.plist',
                'SharedSupport/InstallInfo.plist', 'SharedSupport/InstallESD.dmg',
                'SharedSupport/BaseSystem.dmg', 'SharedSupport/AppleDiagnostics.dmg',
                'SharedSupport/BaseSystem.chunklist', 'SharedSupport/AppleDiagnostics.chunklist'}
    require(set(record) == required, '설치 파일 목록이 변경됨')
    for rel, digest in record.items():
        p = BASE / rel
        require(p.is_file() and p.resolve() == p and p.stat().st_uid == 0
                and not (p.stat().st_mode & 0o022), '설치 파일 경로 또는 권한 변경 ' + rel)
        if full or p.suffix != '.dmg':
            require(checksum(p) == digest, '저장한 원본과 다름 ' + rel)
    subprocess.run(['/usr/bin/codesign','--verify','--strict','-R','=anchor apple',str(TOOL)],
                   check=True,timeout=30)
    meta = plistlib.loads((BASE / 'SharedSupport/InstallInfo.plist').read_bytes())
    require(all(meta[s + ' Image Info']['version'] == '10.15.7'
                for s in ('System','Payload','Diagnostics')), 'Catalina 버전 불일치')
    print('Catalina 10.15.7 · createinstallmedia Apple 서명 확인' +
          (' · 원본 8개 SHA-256 일치' if full else ''), flush=True)


def one(items, message):
    require(len(items) == 1, message)
    return items[0]


def identify(rows, get):
    candidates = []
    for row in rows:
        if row.get('Size') != CAPACITY:
            continue
        d = get(row['DeviceIdentifier'])
        if (d.get('MediaName') == 'Target Disk Mode' and d.get('BusProtocol') == 'Thunderbolt'
                and d.get('WholeDisk') is True and d.get('Internal') is False
                and d.get('TotalSize') == CAPACITY and d.get('DeviceBlockSize') == 4096
                and d.get('DeviceIdentifier') == row['DeviceIdentifier']):
            candidates.append(row)
    return one(candidates, '1TB Thunderbolt 대상 디스크를 하나로 확정할 수 없음')


def layout(row, containers, boot, stage):
    whole = row['DeviceIdentifier']
    require(re.fullmatch(r'disk[0-9]+',whole) and row['Content'] == 'GUID_partition_scheme',
            '디스크 식별자 또는 GUID 불일치')
    parts = row['Partitions']
    require(len(parts) == (2 if stage == 'before' else 3), '파티션 구성이 바뀜')
    efi, store = parts[:2]
    require(efi['Content'] == 'EFI' and efi['DeviceIdentifier'] == whole+'s1'
            and efi['Size'] == 314572800, 'EFI 구조 불일치')
    require(store['DeviceIdentifier'] == whole+'s2' and store['Content'] == 'Apple_APFS',
            '기존 APFS 위치 불일치')
    c = one([k for k in containers if [s['DeviceIdentifier'] for s in k['PhysicalStores']]
             == [store['DeviceIdentifier']]], 'APFS 물리 저장소 불일치')
    ct = c['ContainerReference']
    require(boot['Internal'] is True and boot['ParentWholeDisk'] not in (whole,ct)
            and ct != whole, '작업용 맥과 대상 분리 실패')
    size = c['CapacityCeiling']
    require(size == store['Size'] and size - c['CapacityFree'] < 1_000_000_000,
            'APFS 용량 또는 사용량이 바뀜')
    v = one(c['Volumes'], '복구 또는 시스템 볼륨 등 APFS 구성이 바뀜')
    require(v['DeviceIdentifier'] == ct+'s1' and v['Name'] == 'Macintosh HD'
            and not v['Roles'] and v['Locked'] is False and v['FileVault'] is False
            and not v.get('CryptoMigrationOn',False) and v['CapacityInUse'] < 100_000_000,
            '시스템 또는 데이터가 있거나 기존 빈 볼륨과 다름')
    if stage == 'before':
        require(size == 1000240963584, '초기 APFS 크기 불일치')
    else:
        p = parts[2]
        # Allow a small Catalina-only partition or enough space for a newer installer.
        valid_size = any(abs(size - main * 10**9) <= 100_000_000 and
                         abs(p['Size'] - extra * 10**9) <= 500_000_000
                         for main,extra in ((980,20),(967,33)))
        require(p['DeviceIdentifier'] == whole+'s3' and p['Content'] == 'Apple_HFS'
                and valid_size,
                '분리한 설치 파티션 크기 또는 형식 불일치')
    return whole, ct, v['DeviceIdentifier']


def mount_check(dev, parent, empty):
    i = info(dev)
    m = i.get('MountPoint') or ''
    p = Path(m)
    require(i['DeviceIdentifier'] == dev and i['ParentWholeDisk'] == parent
            and i['Internal'] is False and p.parent == Path('/Volumes')
            and p.resolve() == p and os.path.ismount(m)
            and p.stat().st_dev == os.stat('/dev/'+dev).st_rdev, '마운트 경로 불일치')
    if empty:
        require(set(os.listdir(p)) <= METADATA, '새 파일이 있어 작업 보류')
    return i,p


def target(stage='before', seed=SEED):
    rows = disk('list','-plist','external','physical')['AllDisksAndPartitions']
    r = identify(rows,info)
    whole,ct,vol = layout(r,disk('apfs','list','-plist')['Containers'],info('/'),stage)
    vi,m = mount_check(vol,ct,True)
    # T2 can report encryption at rest even with FileVault off. Require an
    # unlocked, writable APFS volume on the identified Thunderbolt target.
    require(vi.get('WritableVolume') is True and vi.get('BusProtocol') == 'Thunderbolt'
            and vi.get('FileVault') is False, '대상 쓰기 상태 또는 FileVault 확인 필요')
    kst = datetime.timezone(datetime.timedelta(hours=9))
    birth = datetime.datetime.fromtimestamp(m.stat().st_birthtime,kst).isoformat(timespec='seconds')
    require(birth == BIRTH and vi['FilesystemType'] == 'apfs', '원래 볼륨 생성 시각 또는 형식 불일치')
    require(not info(whole+'s1').get('MountPoint'), 'EFI 사용 중')
    print('대상 맥 확인', whole, ct, vol, '· 원래 빈 Macintosh HD 유지', flush=True)
    if stage == 'before':
        subprocess.run(['/usr/sbin/diskutil','apfs','resizeContainer',ct,'limits'],
                       check=True,timeout=100)
        return
    si,mp = mount_check(whole+'s3',whole,stage == 'blank')
    require(si['FilesystemType'] == 'hfs' and si['BusProtocol'] == 'Thunderbolt',
            '설치 파티션 경로 불일치')
    if stage == 'blank':
        require(mp == Path('/Volumes') / seed and si['VolumeName'] == seed
                and si.get('WritableVolume') is True, '새 설치 파티션 이름 또는 쓰기 상태 불일치')
        print('빈 임시 설치 파티션 확인',mp,round(si['TotalSize']/10**9,1),'GB',flush=True)
    if stage == 'verify':
        a = mp / 'Install macOS Catalina.app/Contents/SharedSupport'
        table = json.loads((HERE / 'apple-files.sha256.json').read_text())
        for name in ('BaseSystem.dmg','InstallESD.dmg'):
            f = a / name
            require(f.is_file() and f.resolve() == f and f.stat().st_dev == mp.stat().st_dev
                    and checksum(f) == table['SharedSupport/'+name], '미디어 파일 재확인 필요 '+name)
        print('복사된 설치 이미지 2개 해시 일치. 시동 및 실제 설치는 대상 맥에서 확인해야 합니다.')
    return si.get('VolumeUUID'),mp


if __name__ == '__main__':
    try:
        mode = sys.argv[1] if len(sys.argv) == 2 else 'help'
        if mode == 'local':
            local()
        elif mode in ('before','blank','verify'):
            target(mode)
        else:
            sys.exit('사용법  /usr/bin/python3 -I -B check.py local|before|blank|verify')
    except (ValueError,KeyError,OSError,subprocess.SubprocessError,plistlib.InvalidFileException) as e:
        print('검사 보류 ·',e,file=sys.stderr)
        sys.exit(2)

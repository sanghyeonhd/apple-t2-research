"""Post-restore boot checks, with temporary read-only mounts. Never eject a disk."""
from pathlib import Path
import tempfile
import stat
import runpy
globals().update({k:v for k,v in runpy.run_path(str(Path(__file__).resolve().with_name('guard.py'))).items() if not k.startswith('__')})


def cmd(*args):
    return sp.check_output([str(i) for i in args],text=True,timeout=75)


def version(base):
    q=plistlib.loads((base/'System/Library/CoreServices/SystemVersion.plist').read_bytes())
    return [q['ProductVersion'],q['ProductBuildVersion']]


def compare(left,right):
    if not (left.is_file() and right.is_file()):return None
    return sp.run(['/usr/bin/cmp','-s',str(left),str(right)]).returncode==0


def current_mounts():
    return cmd('/sbin/mount').splitlines()


def main():
    check('Apple Software Restore 종료 코드 0' in (HERE/'progress.txt').read_text(),'복제 성공 기록 없음')
    verify_devices(after=True)
    c,split=hardware()
    ids={v['Roles'][0]:v['DeviceIdentifier'] for v in c['Volumes'] if v['Roles']}
    check(set(ids)>={'System','Data','Preboot','Recovery'},'볼륨 역할 확인 필요')
    mounted=[]
    snappath=None
    try:
        for r in ('Preboot','Recovery'):
            d=ids[r]
            if not info(d).get('MountPoint'):
                cmd('/usr/sbin/diskutil','mount','readOnly','nobrowse',d)
                mounted.append(d)
        volumes={r:info(d) for r,d in ids.items()}
        target=volumes['System']
        src=info('/')
        group=target['APFSVolumeGroupID']
        check(group and group==volumes['Data']['APFSVolumeGroupID'] and group!=src['APFSVolumeGroupID'],'시동 볼륨 그룹 확인 필요')
        system=mount(target)
        db=mount(volumes['Data'])
        pre=mount(volumes['Preboot'])/group
        recovery=mount(volumes['Recovery'])/group
        hostpre=Path('/System/Volumes/Preboot')/src['APFSVolumeGroupID']
        bi=cmd('/usr/sbin/bless','--info',system)
        snaps=disk('apfs','listSnapshots',ids['System'],'-plist')['Snapshots']
        sn,=[i for i in snaps if i['SnapshotUUID'].lower() in bi.lower()]
        snappath=Path(tempfile.mkdtemp(prefix='TDM500-Snapshot-')).resolve()
        cmd('/sbin/mount_apfs','-o','rdonly,nobrowse','-s',sn['SnapshotName'],system,snappath)
        line=next(row for row in current_mounts() if sn['SnapshotName']+'@/dev/'+ids['System']+' on '+str(snappath)+' (' in row)
        check('read-only' in line and bool(os.statvfs(snappath).f_flag&os.ST_RDONLY),'임시 스냅샷 마운트 상태 확인 필요')
        q={'checked':datetime.datetime.now().astimezone().isoformat(timespec='seconds'),'tdmModel':'MacBookPro15,1',
           'system':ids['System'],'data':ids['Data'],'systemDataPaired':True,'snapshotSelected':True,
           'snapshotSealed':', sealed,' in line,'snapshotReadOnly':True,'baseSeal':target.get('Sealed'),
           'activeSourceSnapshotNameMatches':sn['SnapshotName']==src.get('APFSSnapshotName'),
           'prebootEFIBlessed':str(pre/'System/Library/CoreServices/boot.efi') in bi,
           'version':{'source':version(Path('/')),'targetSnapshot':version(snappath),'targetPreboot':version(pre)},
           'supported':{},'matches':{},'rolesBytes':{v['Roles'][0]:v['CapacityInUse'] for v in c['Volumes'] if v['Roles']},
           'freeBytes':c['CapacityFree'],'fileVault':{r:k['FileVault'] for r,k in volumes.items()},
           'cryptoMigration':any(v['CryptoMigrationOn'] for v in c['Volumes']),
           'recoveryImage':(recovery/'BaseSystem.dmg').is_file(),'homePresent':(db/'Users'/Path.home().name).is_dir(),
           'setupMarker':(db/'private/var/db/.AppleSetupDone').is_file()}
        folders=['Desktop','Documents','Downloads','Pictures','Music','Movies','Public','Library']
        q['homeFolders']={f:(db/'Users'/Path.home().name/f).is_dir() for f in folders}
        for which,base in [('snapshot',snappath),('preboot',pre)]:
            meta=plistlib.loads((base/'System/Library/CoreServices/PlatformSupport.plist').read_bytes())
            q['supported'][which]='MacBookPro15,1' in meta['SupportedModelProperties']
        for label,a,b,items in [('preboot',hostpre,pre,['usr/standalone/OS.dmg.root_hash','System/Library/CoreServices/boot.efi','boot/System/Library/KernelCollections/BootKernelExtensions.kc','System/Library/CoreServices/SystemVersion.plist']),
                ('system',Path('/'),snappath,['System/Library/CoreServices/boot.efi','System/Library/Kernels/kernel','System/Library/CoreServices/SystemVersion.plist','usr/lib/dyld','bin/launchctl','System/Library/CoreServices/loginwindow.app/Contents/MacOS/loginwindow','System/Library/CoreServices/Finder.app/Contents/MacOS/Finder'])]:
            for item in items:q['matches'][label+' '+item]=compare(a/item,b/item)
        if split:
            v=info('disk14s3')
            m=mount(v)
            q['installer']={'size':v['TotalSize'],'marker':(m/'.IAPhysicalMedia').is_file(),
                            'bootEFI':(m/'System/Library/CoreServices/boot.efi').is_file(),
                            'imageBytes':(m/'Install macOS Sequoia.app/Contents/SharedSupport/SharedSupport.dmg').stat().st_size}
        (HERE/'boot-check.json').write_text(json.dumps(q,indent=2)+'\n')
        print(json.dumps(q),flush=True)
    finally:
        if snappath:
            if any('@/dev/'+ids['System']+' on '+str(snappath)+' (' in row and 'read-only' in row for row in current_mounts()):
                sp.run(['/sbin/umount',str(snappath)],check=True,timeout=60)
            if not os.path.ismount(snappath) and not any(snappath.iterdir()):snappath.rmdir()
        for d in reversed(mounted):
            vi=info(d)
            if vi['ParentWholeDisk']=='disk15' and not vi['WritableVolume'] and vi.get('MountPoint'):
                cmd('/usr/sbin/diskutil','unmount',d)


if __name__=='__main__':main()


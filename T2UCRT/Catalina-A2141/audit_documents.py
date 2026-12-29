"""Compare bytes of locally resident ordinary documents and media, reporting only totals."""
from collections import Counter
from pathlib import Path
import datetime
import json
import os
import plistlib
import stat
import subprocess
import time

START = datetime.datetime.fromisoformat('2026-12-23T01:21:38+09:00').timestamp()
DATALESS = 0x40000000
FOLDERS = ('Documents', 'Pictures', 'Music', 'Movies', 'Public', 'Downloads', 'Desktop')
EXTENSIONS = set('pdf ppt pptx doc docx xls xlsx pages keynote numbers keynotes hwp hwpx odt '
                 'ods odp rtf jpg jpeg heic png tiff tif webp gif bmp raw dng cr2 nef psd ai '
                 'wav aiff mp3 m4a flac ogg mp4 m4v mov avi mkv webm'.split())
EXCLUDE = {'node_modules','vendor','build','dist','venv','__pycache__','target','deriveddata',
           't2ucrt','cloudstorage','mobile documents','icloud drive','pods'}
PRIVATE = ('비밀','암호','인증서','키체인','복구키','로그인','개인키','패스워드','비번','지갑',
           'password','passwd','secret','credential','login','keychain','wallet','recovery key',
           'private key','token','certificate','backup code','authenticator','passkey','mnemonic')
DFLAGS = os.O_RDONLY | os.O_NOFOLLOW | os.O_DIRECTORY
FFLAGS = os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK


def disk_info(disk):
    return plistlib.loads(subprocess.check_output(['/usr/sbin/diskutil','info','-plist',disk]))


def roots():
    src, dst, sys, tdm = map(disk_info, ('/System/Volumes/Data','disk12s2','disk12s1','disk11'))
    if (src['DeviceIdentifier']!='disk1s5' or not src['Internal'] or dst['Internal']
            or dst['BusProtocol']!='Thunderbolt' or dst['ParentWholeDisk']!='disk12'
            or dst['FileVault'] or dst['TotalSize']!=966999998464
            or not sys.get('APFSVolumeGroupID') or sys['APFSVolumeGroupID']!=dst.get('APFSVolumeGroupID')
            or tdm['MediaName']!='Target Disk Mode' or tdm['TotalSize']!=1000555581440):
        raise SystemExit('Expected source and target are not attached')
    handles=[]
    for side in (src,dst):
        fd=os.open(side['MountPoint'],DFLAGS)
        for elem in ('Users',Path.home().name):
            child=os.open(elem,DFLAGS,dir_fd=fd)
            os.close(fd)
            fd=child
        if os.fstat(fd).st_dev!=os.stat('/dev/'+side['DeviceIdentifier']).st_rdev:
            raise SystemExit('Home on unexpected volume')
        handles.append(fd)
    return handles


def stamp(s):
    return (s.st_dev,s.st_ino,s.st_size,s.st_mtime_ns,s.st_ctime_ns,s.st_flags)


def content(fds,name,meta,c):
    reads=[]
    try:
        for d,s in zip(fds,meta):
            h=os.open(name,FFLAGS,dir_fd=d)
            reads.append(h)
            if stamp(os.fstat(h))!=stamp(s):
                c['changed_during_check']+=1
                return
        remaining=meta[0].st_size
        equal=True
        while remaining:
            n=min(remaining,1024*1024)
            left,right=(os.read(h,n) for h in reads)
            if len(left)!=n or left!=right:
                equal=False
                break
            remaining-=n
        if any(stamp(os.fstat(h))!=stamp(s) for h,s in zip(reads,meta)):
            c['changed_during_check']+=1
        elif equal:
            c['equal_files']+=1
            c['equal_bytes']+=meta[0].st_size
        else:
            c['content_diff']+=1
    finally:
        for h in reads:os.close(h)


def visit(parents,name,c,depth):
    global last
    low=name.casefold()
    if (low.startswith('.') or low in EXCLUDE or any(word in low for word in PRIVATE)
            or low.endswith(('.app','.bundle','.framework','.plugin','.pkg','.sparsebundle','.icloud'))):
        return
    try:
        a=os.stat(name,dir_fd=parents[0],follow_symlinks=False)
        isdir=stat.S_ISDIR(a.st_mode)
        if not isdir and (not stat.S_ISREG(a.st_mode) or low.rsplit('.',1)[-1] not in EXTENSIONS):
            return
        if a.st_flags&DATALESS or a.st_dev!=devices[0] or (not isdir and not a.st_size):
            c['placeholder_empty_or_mount']+=1
            return
        if not isdir and max(a.st_ctime,a.st_mtime)>=START:
            c['recent_skipped']+=1
            return
        try:b=os.stat(name,dir_fd=parents[1],follow_symlinks=False)
        except FileNotFoundError:
            c['no_target_directory' if isdir else 'no_target_file']+=1
            return
        if b.st_flags&DATALESS or b.st_dev!=devices[1] or stat.S_IFMT(a.st_mode)!=stat.S_IFMT(b.st_mode):
            c['other_target_type_mount_or_placeholder']+=1
            return
        if isdir:
            if depth>90:
                c['depth_limit']+=1
                return
            dirs=[]
            try:
                for parent in parents:dirs.append(os.open(name,DFLAGS,dir_fd=parent))
                if any(os.fstat(fd).st_dev!=dev for fd,dev in zip(dirs,devices)):return
                for filename in os.listdir(dirs[0]):visit(dirs,filename,c,depth+1)
            finally:
                for fd in dirs:os.close(fd)
        elif a.st_size!=b.st_size:
            c['size_diff']+=1
        else:
            content(parents,name,(a,b),c)
        if time.monotonic()-last>90:
            last=time.monotonic()
            print('Files',sum(q['equal_files'] for q in groups.values()),
                  'bytes',sum(q['equal_bytes'] for q in groups.values()),flush=True)
    except OSError:
        c['unreadable']+=1


if __name__=='__main__':
    homes=roots()
    devices=[os.fstat(fd).st_dev for fd in homes]
    started=last=time.monotonic()
    groups={f:Counter() for f in FOLDERS}
    total=Counter()
    for folder,counts in groups.items():
        visit(homes,folder,counts,0)
        total.update(counts)
    for home in homes:os.close(home)
    report=dict(seconds=round(time.monotonic()-started),groups=groups,total=total)
    Path(__file__).with_name('Replica-documents.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(total))

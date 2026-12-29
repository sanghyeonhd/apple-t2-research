"""Read this Mac's retained incident logs and APFS metadata. Output a filtered JSON summary only."""
import collections
import json
import os
import plistlib
import re
import subprocess as sp
import sys
from datetime import datetime

EXT = '/System/Library/ExtensionKit/Extensions/InternetAccountsSettingsExtension.appex/Contents/MacOS/InternetAccountsSettingsExtension'
APP = os.path.basename(EXT)
SERVICE = 'com.apple.storagekitd.dm'
START = '2026-12-22 18:20:43'
END = '2026-12-22 18:23:09'
PRED = '''(process == "InternetAccountsSettingsExtension" AND (senderImagePath ENDSWITH "/DiskManagement" OR senderImagePath ENDSWITH "/FindMyMac" OR eventMessage CONTAINS "FMMCanBeEnabled" OR eventMessage CONTAINS[c] "storagekitd.dm")) OR ((process == "kernel" OR process == "launchd" OR process == "sandboxd") AND eventMessage CONTAINS "storagekitd.dm") OR ((process == "mobileactivationd" OR process == "findmydeviced") AND (eventMessage CONTAINS[c] "UCRT" OR eventMessage CONTAINS[c] "403"))'''


def read_events():
    result = sp.run(['/usr/bin/log', 'show', '--start', START, '--end', END, '--info', '--debug',
                     '--style', 'ndjson', '--predicate', PRED], capture_output=True, timeout=90, check=True)
    records = []
    for line in result.stdout.splitlines():
        try:
            event = json.loads(line)
        except ValueError:
            continue
        if event.get('eventMessage') and event.get('machTimestamp'):
            records.append(event)
    if not records or len({event['bootUUID'] for event in records}) != 1:
        sys.exit('Cannot compare these logs within one boot. Check the local date and log retention.')
    if any(not e['timestamp'].endswith(('+0900', '+09:00')) for e in records):
        sys.exit('This report expects the original UTC+9 incident time.')
    return sorted(records, key=lambda e: e['machTimestamp'])


def process(e):
    return os.path.basename(e['processImagePath'])


def source(e):
    return os.path.basename(e['senderImagePath'])


def time_of(e):
    return e['timestamp'][11:26]


def delta_ms(a, b):
    return round((datetime.fromisoformat(b['timestamp']) - datetime.fromisoformat(a['timestamp'])).total_seconds()*1000, 3)


def local_disk():
    def info(path):
        return plistlib.loads(sp.check_output(['/usr/sbin/diskutil', 'info', '-plist', path]))
    snapshot = info('/')
    data = info('/System/Volumes/Data')
    system = info(snapshot.get('APFSSnapshotOf') or snapshot['DeviceIdentifier'].rsplit('s', 1)[0])
    devices = [{k: d.get(k) for k in ('DeviceIdentifier', 'BooterDeviceIdentifier', 'RecoveryDeviceIdentifier', 'Internal')}
               for d in (snapshot, system, data)]
    recovery = info(snapshot['RecoveryDeviceIdentifier'])
    return {'checked_at': datetime.now().astimezone().isoformat(timespec='seconds'), 'devices': devices,
            'same_recovery': all(d['RecoveryDeviceIdentifier'] == recovery['DeviceIdentifier'] for d in devices),
            'recovery_mounted': bool(recovery.get('MountPoint'))}


def analyze(events):
    parts = [
        ('FindMyMac', 'FMMIsWipeSupported in Framework'),
        ('libxpc.dylib', 'activating connection:'),
        ('DiskManagement', 'beginXPCSessionWithAuthorizati DMErr=-69812'),
        ('DiskManagement', 'startSession DMErr=-69812 XPC initialization with storagekitd failed'),
        ('DiskManagement', 'copyRecoveryDiskForDisk DMErr=-69812 retDADR=0x0=(null) err=-69812'),
        ('FindMyMac', 'could not copy the booter disk for disk, error: -69812'),
        ('FindMyMac', 'FMMIsWipeSupported returning: 0'),
        ('FindMyMac', 'FMMCanBeEnabled returning NO due to no recovery partition'),
        ('AOSUI', 'FMMCanBeEnabled returned NO with reason 2')]
    stages = ['capability_check', 'open_dm_connection', 'xpc_begin_error', 'xpc_init_error',
              'recovery_null', 'fmm_disk_error', 'capability_false', 'recovery_warning', 'ui_reason_2']
    counts = collections.Counter()
    per_thread = collections.defaultdict(list)
    kernel, launch, duplicate, reissue, http, failed = [], [], [], [], [], []
    for e in events:
        p, msg = process(e), e['eventMessage']
        if p == APP:
            for idx, (sender, marker) in enumerate(parts):
                if source(e) == sender and marker in msg and (idx != 1 or SERVICE in msg):
                    counts[stages[idx]] += 1
                    per_thread[e['processID'], e['threadID']].append((idx, e))
                    break
        elif p == 'kernel' and 'deny(1) mach-lookup '+SERVICE in msg and 'InternetAccountsSettings' in msg:
            (duplicate if 'duplicate report' in msg else kernel).append(e)
        elif p == 'launchd' and 'denied lookup: name = '+SERVICE in msg and '159: Sandbox restriction' in msg:
            launch.append(e)
        elif p == 'mobileactivationd' and 'UCRT' in msg and 'reissue' in msg and 'request' in msg:
            reissue.append(e)
        elif p == 'mobileactivationd' and source(e) == 'CFNetwork' and 'received' in msg and 'response' in msg and re.search(r'\b403\b',msg):
            http.append(e)
        elif p == 'findmydeviced' and 'UCRT' in msg and 'Code=-5' in msg and 'ServerErrorDomain' in msg and 'Code=403' in msg:
            failed.append(e)
    if not per_thread or not (reissue and http and failed):
        sys.exit('Incident incomplete in retained logs. No new request was made.')
    pids = {pid for pid, thread in per_thread}
    if len(pids) != 1:
        sys.exit('Expected one settings process in this incident.')
    pid = str(next(iter(pids)))
    kernel = [e for e in kernel if '('+pid+')' in e['eventMessage']]
    duplicate = [e for e in duplicate if '('+pid+')' in e['eventMessage']]
    launch = [e for e in launch if 'InternetAccount['+pid+']' in e['eventMessage']]
    rows = []
    for sequence in per_thread.values():
        for i in range(len(sequence)):
            if [n for n, _ in sequence[i:i+8]] != list(range(8)):
                continue
            chain = [e for n, e in sequence[i:i+8]]
            def between(e):
                return chain[1]['machTimestamp'] < e['machTimestamp'] < chain[2]['machTimestamp']
            ks, ls = list(filter(between,kernel)), list(filter(between,launch))
            rows.append((chain[-1]['machTimestamp'], {
                'check':time_of(chain[0]), 'connection': time_of(chain[1]),
                'kernel_deny': [time_of(e) for e in ks], 'launchd_159': [time_of(e) for e in ls],
                'xpc_failure':time_of(chain[3]), 'null_recovery':time_of(chain[4]),
                'warning': time_of(chain[-1]), 'null_to_warning_ms':delta_ms(chain[4],chain[-1])}))
    rows.sort(key=lambda row: row[0])
    duplicate_total = sum(int(re.search(r'(\d+) duplicate report',e['eventMessage'])[1]) for e in duplicate)
    return {
        'scope':{'date':START[:10], 'start':START[11:], 'end':END[11:], 'timezone':'Asia/Seoul',
                 'one_boot':True, 'ordering':'machTimestamp', 'display_time':'local wall time', 'settings_process':APP},
        'markers':dict(counts), 'complete_same_thread_sequences':len(rows),
        'sandbox':{'service':SERVICE,'kernel_direct':len(kernel), 'kernel_duplicates_reported':duplicate_total,
                   'launchd_159':len(launch),'sequences_with_both_direct_records':sum(bool(d['kernel_deny'] and d['launchd_159']) for _,d in rows)},
        'ucrt':{'reissue':list(map(time_of,reissue)),'http_403':list(map(time_of,http)),
                'client_error_minus5_server_403':list(map(time_of,failed)),
                'failed_request_flag_false':any(re.search(r'activationLock\s*=\s*false',e['eventMessage'],re.I) for e in failed),
                'warnings_before_first_reissue':sum(t < reissue[0]['machTimestamp'] for t,_ in rows),
                'warnings_before_http_403':sum(t < http[0]['machTimestamp'] for t,_ in rows),
                'reason_for_403':'UNKNOWN', 'final_activation_lock_state':'UNKNOWN'},
        'sequences':[d for _,d in rows]}


if __name__ == '__main__':
    result = analyze(read_events())
    result['disk'] = local_disk()
    sp.run(['/usr/bin/codesign','--verify','--strict','-R','=anchor apple',EXT],check=True)
    ent = sp.run(['/usr/bin/codesign','--display','--entitlements','-','--xml',EXT],capture_output=True,check=True)
    result['settings_apple_signature_verified'] = True
    result['settings_app_sandbox'] = plistlib.loads(ent.stdout).get('com.apple.security.app-sandbox')
    result['source_ids'] = ['DISK41-1', 'DISK41-2', 'FMM40-1']
    print(json.dumps(result, indent=2))


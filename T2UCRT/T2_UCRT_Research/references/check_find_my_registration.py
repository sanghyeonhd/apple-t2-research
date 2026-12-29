"""Read signed macOS settings permissions, APFS boot metadata and filtered December 22 observations.
No network requests, UI actions, keychain reads or system changes. Stdout contains selected fields only.
"""
from datetime import datetime
import json
import os
import plistlib
import re
import subprocess as sp

APPS = ('AppleIDSettings','InternetAccountsSettingsExtension')
SERVICE = 'com.apple.storagekitd.dm'
START = '2026-12-22 18:41:00'
END = '2026-12-22 18:46:42'


def signed_permissions(app):
    exe = f'/System/Library/ExtensionKit/Extensions/{app}.appex/Contents/MacOS/{app}'
    sp.run(['/usr/bin/codesign','--verify','--strict','-R','=anchor apple',exe], check=True)
    raw = sp.run(['/usr/bin/codesign','--display','--entitlements','-','--xml',exe],
                 capture_output=True, check=True).stdout
    ent = plistlib.loads(raw)
    names = [v for k,values in ent.items() if 'mach-lookup' in k and isinstance(values,list) for v in values]
    return {'verified_apple':True,'app_sandbox':ent.get('com.apple.security.app-sandbox'),
            'disk_service_listed':SERVICE in names,
            'disk_service_temporary_exception':SERVICE in ent.get('com.apple.security.temporary-exception.mach-lookup.global-name',[]),
            'diskmanagementd_listed':'com.apple.diskmanagementd' in names}


def disk_info(dev):
    return plistlib.loads(sp.check_output(['/usr/sbin/diskutil','info','-plist',dev]))


def disks():
    root = disk_info('/')
    checked = {k:root.get(k) for k in ('DeviceIdentifier','Internal','BooterDeviceIdentifier','RecoveryDeviceIdentifier')}
    ext = plistlib.loads(sp.check_output(['/usr/sbin/diskutil','list','-plist','external','physical']))
    installers = []
    for d in ext.get('AllDisksAndPartitions',[]):
        for p in d.get('Partitions',[]):
            if p.get('Content') != 'Apple_HFS':
                continue
            v = disk_info(p['DeviceIdentifier'])
            if not v.get('Internal') and v.get('VolumeName') == 'Install macOS Catalina':
                installers.append({'partition':v['DeviceIdentifier'],'bus':v['BusProtocol'],
                                   'bootable_flag':v.get('Bootable'), 'volume_label_matches_catalina':True})
    return {'current_boot':checked,'external_catalina':installers}


def observations():
    predicate = ('(process == "AppleIDSettings" OR process == "InternetAccountsSettingsExtension" '
                 'OR process == "findmydeviced" OR process == "mobileactivationd") AND '
                 '(eventMessage CONTAINS "FMMCanBeEnabled returning" OR eventMessage CONTAINS "copyRecoveryDiskForDisk" '
                 'OR eventMessage CONTAINS "XPC initialization with storagekitd failed" '
                 'OR eventMessage CONTAINS "received response with status" OR eventMessage CONTAINS "Scheduling retry" '
                 'OR eventMessage CONTAINS "Sending register" OR eventMessage CONTAINS[c] "UCRT" '
                 'OR eventMessage CONTAINS "isActivationLockedUsingCallback returned" OR eventMessage CONTAINS "403" '
                 'OR eventMessage CONTAINS "CP_IsActivationLockAllowed" OR eventMessage CONTAINS "response_status")')
    reader = sp.run(['/usr/bin/log','show','--start',START,'--end',END,'--info','--debug',
                     '--style','ndjson','--predicate',predicate], capture_output=True, check=True, timeout=105)
    result = {k:{'pass':0,'no_recovery':0,'disk_null_minus69812':0,'storage_xpc_error':0} for k in APPS}
    answers, retries, network, sent, state, callbacks = [], [], [], [], [], []
    ucrt_denied = ucrt_reissue = mdm_disallow = mdm_allows = 0
    for line in reader.stdout.splitlines():
        try:
            event = json.loads(line)
        except ValueError:
            continue
        s = event.get('eventMessage','')
        if not s:
            continue
        proc = os.path.basename(event.get('processImagePath',''))
        image = os.path.basename(event.get('senderImagePath',''))
        t = event['timestamp'][11:23]
        if proc in APPS:
            k = result[proc]
            k['pass'] += int('FMMCanBeEnabled returning with YES' in s)
            k['no_recovery'] += int('FMMCanBeEnabled returning NO due to no recovery partition' in s)
            k['disk_null_minus69812'] += int('copyRecoveryDiskForDisk' in s and 'err=-69812' in s and '(null)' in s)
            k['storage_xpc_error'] += int('XPC initialization with storagekitd failed' in s)
        if proc == 'findmydeviced':
            if 'sending register ' in s.lower():
                sent.append(t)
            # Keep only response numbers, time of day and boolean status. Never export raw messages.
            if 'register' in s.lower():
                match = re.search(r'received response with status (\d{3}),',s)
                if match:
                    answers.append({'time':t,'status':int(match[1])})
                if 'Scheduling retry' in s:
                    times = re.findall(r'\b\d\d:\d\d:\d\d\b',s)
                    retries.append({'at':t,'scheduled_for':times[-1] if times else None})
            if image == 'CFNetwork' and re.search(r'response_status\s*=\s*433\b',s):
                network.append(t)
            match = re.search(r'UCRT state - \[(\d{1,3})\]. Error getting UCRT state - \(null\)',s)
            if match:
                state.append({'at':t,'number':int(match[1]),'read_error':False})
            match = re.search(r'isActivationLockedUsingCallback returned \[([01])\]',s)
            if match:
                callbacks.append({'at':t,'value':int(match[1])})
            mdm_disallow += int('MDM Denies activation lock: 1' in s)
            mdm_allows += int('CP_IsActivationLockAllowed: 1' in s)
        if proc in ('findmydeviced','mobileactivationd'):
            ucrt_denied += int('UCRT' in s and 'ServerErrorDomain' in s and 'Code=403' in s)
            ucrt_reissue += int('UCRT' in s and 'reissue' in s and 'request' in s)
    if not sent or not answers:
        raise RuntimeError('Original registration log is no longer available')
    return {'start':START,'end':END,'time_zone':'Asia/Seoul','checks':result,
            'register_sent':sent,'register_responses':answers,'register_scheduled_retries':retries,
            'cfnetwork_status_433_times':network,'ucrt_server_403_messages':ucrt_denied,
            'ucrt_reissue_request_messages':ucrt_reissue,'ucrt_readings':state,
            'activation_locked_callbacks':callbacks,'mdm_denial_markers':mdm_disallow,
            'mdm_allowed_markers':mdm_allows}


if __name__ == '__main__':
    data = {'signed_settings':{a:signed_permissions(a) for a in APPS}, 'disks':disks(), 'events':observations()}
    hardware = json.loads(sp.check_output(['/usr/sbin/system_profiler','SPHardwareDataType','-json']))
    data['system_information'] = {'time':datetime.now().astimezone().isoformat(timespec='seconds'),
                                  'activation_lock_status':hardware['SPHardwareDataType'][0].get('activation_lock_status')}
    print(json.dumps(data,indent=2))

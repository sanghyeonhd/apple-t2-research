"""Compare recorded local Find My capability checks. This does not open either settings pane."""
from collections import Counter
import json
import os
import subprocess as sp

start = '2026-12-22 18:00:00'
end = '2026-12-22 18:30:00'
pred = '''((process == "AppleIDSettings" OR process == "InternetAccountsSettingsExtension") AND (eventMessage CONTAINS "FMMCanBeEnabled" OR (senderImagePath ENDSWITH "/FindMyMac" AND (eventMessage CONTAINS "FMMIsWipeSupported" OR eventMessage CONTAINS "booter disk" OR eventMessage CONTAINS "recovery partition")) OR eventMessage CONTAINS "copyRecoveryDiskForDisk")) OR (process == "mobileactivationd" AND eventMessage CONTAINS "403" AND eventMessage CONTAINS "received" AND eventMessage CONTAINS "response")'''
r = sp.run(['/usr/bin/log', 'show', '--start', start, '--end', end, '--info', '--debug',
            '--style', 'ndjson', '--predicate', pred], check=True, capture_output=True, timeout=90)
events = []
for line in r.stdout.splitlines():
    try:
        e = json.loads(line)
    except ValueError:
        continue
    if e.get('eventMessage') and e.get('machTimestamp'):
        events.append(e)
assert len({x['bootUUID'] for x in events}) == 1, 'Original log range unavailable or boot changed'
events.sort(key=lambda e: e['machTimestamp'])
http = [x for x in events if x['senderImagePath'].endswith('/CFNetwork') and x['processImagePath'].endswith('/mobileactivationd') and x['timestamp'][11:26] == '18:21:36.953864']
assert len(http) == 1, 'Expected original 403 response missing'
result = {'start':start, 'end':end, 'zone':'Asia/Seoul', 'order':'machTimestamp', 'one_boot':True,
          'http_403':http[0]['timestamp'][11:26], 'processes':{}, 'scope':'Local eligibility checks only, not final status'}
for proc in ('AppleIDSettings','InternetAccountsSettingsExtension'):
    checks = []
    counts = Counter()
    previous = {}
    for e in events:
        if os.path.basename(e['processImagePath']) != proc:
            continue
        msg = e['eventMessage']
        thread = (e['processID'], e['threadID'])
        if e['senderImagePath'].endswith('/DiskManagement') and 'copyRecoveryDiskForDisk' in msg and 'err=-69812' in msg and '(null)' in msg:
            counts['recovery_null_minus69812'] += 1
        if not e['senderImagePath'].endswith('/FindMyMac'):
            continue
        if 'FMMIsWipeSupported returning:' in msg:
            previous[thread] = msg.strip().endswith('1')
        if 'FMMCanBeEnabled returning' in msg:
            decision = ('eligible' if 'with YES (0)' in msg else
                        'no_recovery' if 'NO due to no recovery partition' in msg else 'other')
            counts[decision] += 1
            after = e['machTimestamp'] > http[0]['machTimestamp']
            if after:
                counts['after_http_403'] += 1
            checks.append({'time':e['timestamp'][11:26], 'supported':previous.pop(thread,None),
                           'decision':decision, 'after_http_403':after})
    result['processes'][proc] = {'counts':dict(counts), 'checks':checks}
print(json.dumps(result, indent=2))

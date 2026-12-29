"""Summarize a fixed local incident. No configuration change, outbound request or raw log export."""
from datetime import datetime
from pathlib import Path
import json
import re
import subprocess

START = '2026-12-22 18:20:15'
END = '2026-12-22 18:56:00'
MARKERS = (
    'received response, status ', 'received response with status ', 'response_status=',
    'Reprovision not allowed', 'authentication client does not want to continue load',
    'Scheduling retry of type', 'Retrying request now', 'Sending register ',
    'Not scheduling any retry', 'UCRT', 'isActivationLockedUsingCallback returned',
)
PREDICATE = ('(process == "findmydeviced" OR process == "mobileactivationd") AND ('
             + ' OR '.join('eventMessage CONTAINS[c] ' + json.dumps(s) for s in MARKERS) + ')')


def records():
    proc = subprocess.run(['/usr/bin/log','show','--start',START,'--end',END,'--style','ndjson',
                           '--info','--debug','--predicate',PREDICATE],capture_output=True,check=True,timeout=120)
    rows = []
    boots = set()
    for line in proc.stdout.splitlines():
        try:
            event = json.loads(line)
        except ValueError:
            continue
        stamp = event.get('timestamp','')
        if not START <= stamp[:19] < END or not event.get('eventMessage'):
            continue
        if not stamp.endswith(('+0900','+09:00')):
            raise SystemExit('Expected time zone Asia/Seoul.')
        boots.add(event['bootUUID'])
        rows.append((event['machTimestamp'], stamp[11:26], Path(event['processImagePath']).name,
                     Path(event['senderImagePath']).name, event['eventMessage']))
    if len(boots) != 1:
        raise SystemExit('This comparison requires retained logs from one boot session.')
    return sorted(rows,key=lambda entry:entry[0])


def classify(rows):
    events = []
    for order,t,proc,image,msg in rows:
        fmd = proc == 'findmydeviced'
        unregister = 'unregister' in msg.lower()
        register = ('register' in msg.lower() and not unregister and 'deregister' not in msg.lower())
        def add(event, **fields):
            events.append(dict(time=t, source=image, process=proc, event=event, **fields))
        if image == 'CFNetwork':
            received = re.search(r'received response, status (\d{3})\b',msg)
            summary = re.search(r'response_status=(\d{3})\b',msg)
            if received and (received[1] in ('403','433') or (fmd and received[1] in ('200','201','204'))):
                add('network_received',status=int(received[1]))
            if summary and (summary[1] in ('403','433') or (fmd and summary[1] in ('200','201','204'))):
                add('network_summary',status=int(summary[1]))
            if 'authentication client does not want to continue load' in msg:
                add('authentication_declines_continuation')
        elif image == 'AuthKit' and 'Reprovision not allowed' in msg and 'not a GS endpoint' in msg:
            add('authkit_reprovision_not_allowed_non_gs')
        elif fmd and image == 'findmydeviced':
            response = re.search(r'received response with status (\d{3})\b',msg)
            if response and (register or unregister):
                add('unregister_response' if unregister else 'register_response',
                    status=int(response[1]),error_null='error (null)' in msg)
            elif unregister and 'Not scheduling any retry' in msg:
                add('unregister_no_retry')
            elif register and 'Scheduling retry of type' in msg:
                times = re.findall(r'\b\d\d:\d\d:\d\d\b',msg)
                add('register_retry_scheduled',scheduled_for=times[-1] if times else None)
            elif 'Retrying request now' in msg:
                add('daemon_retry_now')
            elif 'Sending register ' in msg:
                add('register_send')
            elif 'Calling MobileActivation to flip the UCRT' in msg:
                add('request_ucrt_change')
            elif 'UCRT' in msg and 'ServerErrorDomain' in msg and 'Code=403' in msg:
                flag = re.search(r'activationLock\s*=\s*(false|true)',msg,re.I)
                add('ucrt_server_error',status=403,requested_lock=flag[1].lower() if flag else None)
            elif 'Error getting UCRT state - (null)' in msg:
                add('ucrt_state_read_without_error')
            elif 'isActivationLockedUsingCallback returned' in msg:
                flag = re.search(r'returned \[([01])\]', msg)
                if flag:
                    add('activation_locked_callback',value=int(flag[1]))
        elif image == 'mobileactivationd' and 'UCRT' in msg and 'reissue' in msg and 'request' in msg:
            add('ucrt_reissue_request')
    return events


def milliseconds(first,second):
    stamp = lambda s: datetime.strptime(s,'%H:%M:%S.%f')
    return round((stamp(second)-stamp(first)).total_seconds()*1000,3)


def summarize(events):
    before = [e for e in events if e['time']<'18:42:18']
    after = [e for e in events if e['time']>='18:42:18']
    def matches(evs,kind):
        return [e for e in evs if e['event']==kind]
    def pick(evs,kind):
        found = matches(evs,kind)
        return found[0]['time'] if len(found)==1 else None
    def stats(evs):
        return {key:len(matches(evs,key)) for key in ('register_response','unregister_response',
            'request_ucrt_change','ucrt_reissue_request','ucrt_server_error',
            'authkit_reprovision_not_allowed_non_gs','ucrt_state_read_without_error')}
    attempts = []
    for idx,e in enumerate(after):
        if e['event']!='register_response':
            continue
        preceding = [x for x in after[:idx] if x['process']=='findmydeviced' and 0<=milliseconds(x['time'],e['time'])<=1000]
        following = [x for x in after[idx+1:] if x['process']=='findmydeviced' and 0<=milliseconds(e['time'],x['time'])<=1000]
        response = pick([x for x in preceding if x.get('status')==e['status']],'network_received')
        auth = pick(preceding,'authkit_reprovision_not_allowed_non_gs')
        schedule = matches(following,'register_retry_scheduled')
        attempts.append({'received':response,'authkit_non_gs':auth,'response_to_authkit_ms':milliseconds(response,auth) if response and auth else None,
                         'summary':pick([x for x in preceding if x.get('status')==e['status']],'network_summary'),
                         'client_response_time':e['time'],'status':e['status'],
                         'next_retry':schedule[0]['scheduled_for'] if len(schedule)==1 else None})
    if not attempts or not matches(before,'unregister_response'):
        raise SystemExit('Required incident markers unavailable. Log retention is limited.')
    return {'start':START,'end_exclusive':END,'timezone':'Asia/Seoul','single_boot':True,
            'ordered_by':'machTimestamp','split':'18:42:18','before':stats(before),'after':stats(after),
            'registration_attempts':attempts,'observations':events}


if __name__ == '__main__':
    report = summarize(classify(records()))
    hardware = json.loads(subprocess.check_output(['/usr/sbin/system_profiler','SPHardwareDataType','-json']))
    report['activation_lock_status'] = hardware['SPHardwareDataType'][0].get('activation_lock_status')
    report['last_check'] = datetime.now().astimezone().isoformat(timespec='seconds')
    print(json.dumps(report,indent=2))

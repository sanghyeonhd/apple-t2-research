#!/usr/bin/env python3
"""T2 (T8012) DFU-session state machine - priority ladder.

Run this *after* the device is in DFU (05ac:1227, CPID:8012, no PWND).
It walks the prepared order, reads the USB state after every attempt and
branches:

    PWND   -> post-pwn: checkm9 t2 run (heap-fix + image4 sigcheck patch)
    PONGO  -> PongoOS reached (05ac:4141) -> success
    DFU    -> next method in the ladder
    IBRIDGE (05ac:8600) / ABSENT -> need the user to re-enter DFU -> stop
    OTHER  -> stop

Every run is logged under reports/dfu-test-20261219/session-logs/.
"""
import argparse
import json
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CHECKM9 = ROOT / 'checkm9'
VENV_PY = CHECKM9 / '.venv/bin/python'
RUNNER = ROOT / 'gaster-build/run_gaster.py'
ACHILLES = ROOT / 'achilles-build/build/Achilles'
ACHILLES_RETRY = ROOT / 'achilles-build/retry_until_pwned.py'
PALERA1N = ROOT / 'bin/palera1n-macos-x86_64'
PONGO_BIN = ROOT / 'bin/Pongo.bin'
CHECKRA1N = Path('/Applications/checkra1n.app/Contents/MacOS/checkra1n')
G_GOOD = ROOT / 'gaster-good/gaster-good-iokit'
G_T2FIX = ROOT / 'gaster-build/gaster-libusb-t2fix'
G_MAIN = ROOT / 'gaster-build/gaster-iokit'
LOG_DIR = CHECKM9 / 'reports/dfu-test-20261219/session-logs'

# recommended order: palera1n (untried, documented) then the ranked rest
ORDER = ['palera1n', 'achilles', 'svc64_original', 'gaster_good', 't2fix',
         'checkra1n', 'gaster_main']

# last captured stdout per step (for false-success detection)
LAST_OUTPUT = {}


def usb_state():
    """Classify the current 05ac USB state (read-only)."""
    try:
        import usb.core
        devs = list(usb.core.find(find_all=True, idVendor=0x5ac) or [])
    except Exception as exc:                       # pyusb not available -> CLI fallback
        return {'kind': 'ERROR', 'error': str(exc), 'items': []}
    items = []
    for d in devs:
        try:
            ser = d.serial_number or ''
        except Exception:
            ser = ''
        items.append({'pid': hex(getattr(d, 'idProduct', 0)), 'serial': ser})
    pids = {i['pid'] for i in items}
    if any(i['pid'] == '0x1227' and 'PWND:[' in i['serial'] for i in items):
        kind = 'PWND'
    elif '0x4141' in pids:
        kind = 'PONGO'
    elif '0x1227' in pids:
        kind = 'DFU'
    elif '0x8600' in pids:
        kind = 'IBRIDGE'
    elif items:
        kind = 'OTHER'
    else:
        kind = 'ABSENT'
    return {'kind': kind, 'items': items}



def wait_after_success_hint(timeout=20.0):
    """Poll for a late state change after a success-looking log line.

    The decompiled app's _gaster_checkm8 does not check the PWND serial: it calls
    init_usb_handle(0x5ac, 0x4141) then wait_usb_handle(checkm8_check_usb_device, &pwned),
    i.e. it waits for PongoOS (05ac:4141) to enumerate after checkm8.  Adopt the same
    idea: when a step reports Checkmate/Exploit succeeded but the current state is
    still DFU, keep polling for a short grace period for PWND or PONGO.
    """
    deadline = time.time() + timeout
    st = usb_state()
    while st['kind'] not in ('PWND', 'PONGO') and time.time() < deadline:
        time.sleep(1.0)
        st = usb_state()
    return st


def _run_with_log(cmd, timeout, tag, env=None):
    """Run cmd through the PTY runner (same as our earlier gaster/achilles logs)."""
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    log = LOG_DIR / ('%s-%s.log' % (tag, time.strftime('%H%M%S')))
    e = dict(os.environ)
    e['GASTER_TIMEOUT'] = str(timeout)
    if env:
        e.update(env)
    try:
        r = subprocess.run([str(VENV_PY), str(RUNNER), *map(str, cmd)],
                           env=e, capture_output=True, timeout=timeout + 45)
        out = r.stdout or b''
        rc = r.returncode
    except subprocess.TimeoutExpired as exc:
        out = exc.stdout or b''
        rc = -1
    log.write_bytes(out)
    text = out.decode('utf-8', 'replace')
    LAST_OUTPUT[tag] = text
    print('  [%s] rc=%s log=%s' % (tag, rc, log))
    print('  ' + text[-300:].replace('\n', ' | '))
    return rc, text, log


# ---- the ladder ----------------------------------------------------------

def step_palera1n():
    if not PALERA1N.exists() or not PONGO_BIN.exists():
        return 'unavailable'
    rc, text, log = _run_with_log(
        [PALERA1N, '-l', '-p', '-k', PONGO_BIN], 300, 'palera1n')
    return 'ran'


def step_achilles():
    """Run the already-prepared Achilles retry driver (up to 30 attempts)."""
    if not ACHILLES_RETRY.exists():
        return 'unavailable'
    log = LOG_DIR / ('achilles-%s.log' % time.strftime('%H%M%S'))
    r = subprocess.run([str(VENV_PY), str(ACHILLES_RETRY), '30'],
                       cwd=str(ROOT / 'achilles-build'),
                       capture_output=True, timeout=60 * 40)
    log.write_bytes(r.stdout or b'')
    LAST_OUTPUT['achilles'] = (r.stdout or b'').decode('utf-8', 'replace')
    print('  [achilles] rc=%s log=%s' % (r.returncode, log))
    return 'ran'


def step_svc64():
    env = dict(os.environ)
    env['CHECKM9_T2_PAYLOAD_VARIANT'] = 'original'
    return _run_with_log([VENV_PY, '-m', 'checkm9', 't2', 'run', '--attempts', '3'],
                        180, 'svc64-original', env=env)[0]


def step_good():
    return _run_with_log([G_GOOD, 'pwn'], 90, 'gaster-good')[0]


def step_t2fix():
    return _run_with_log([G_T2FIX, 'pwn'], 240, 'gaster-t2fix')[0]


def step_checkra1n():
    return _run_with_log([CHECKRA1N, '--cli', '--verbose-logging'], 200, 'checkra1n')[0]


def step_main():
    return _run_with_log([G_MAIN, 'pwn'], 90, 'gaster-main')[0]


STEPS = {'palera1n': step_palera1n, 'achilles': step_achilles,
         'svc64_original': step_svc64, 'gaster_good': step_good,
         't2fix': step_t2fix, 'checkra1n': step_checkra1n,
         'gaster_main': step_main}
TIMEOUTS = {'palera1n': 360, 'achilles': 2100, 'svc64_original': 240,
            'gaster_good': 150, 't2fix': 300, 'checkra1n': 260,
            'gaster_main': 150}


def post_pwn():
    """PWND DFU reached: run checkm9 t2 run (heap-fix + sigcheck patch)."""
    print('  -> PWND: running checkm9 t2 run (heap-fix + sigcheck) ...')
    r = subprocess.run([str(VENV_PY), '-m', 'checkm9', 't2', 'run', '--attempts', '1'],
                       cwd=str(CHECKM9), capture_output=True, timeout=300)
    print((r.stdout or b'').decode('utf-8', 'replace')[-2000:])
    print((r.stderr or b'').decode('utf-8', 'replace')[-500:])
    return r.returncode


def preflight():
    """Check every prepared artifact exists before touching the device."""
    required = [PALERA1N, PONGO_BIN, ACHILLES_RETRY, G_GOOD,
                G_T2FIX, G_MAIN, CHECKRA1N,
                CHECKM9 / 'checkm9/t2/checkm8.py']
    missing = [str(p) for p in required if not p.exists()]
    if missing:
        print('PREFLIGHT missing:', missing)
    else:
        print('PREFLIGHT ok: all ladder artifacts present')
    return not missing


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--from', dest='start', default='palera1n')
    ap.add_argument('--only', help='run just this method and stop')
    ap.add_argument('--no-post', action='store_true')
    ap.add_argument('--cycles', type=int, default=1,
                    help='repeat the ladder while DFU remains (0 = until DFU lost)')
    ap.add_argument('--probe', action='store_true',
                    help='read-only hardware-in-the-loop preflight: classify USB state, print the ladder, do nothing')
    a = ap.parse_args()

    LOG_DIR.mkdir(parents=True, exist_ok=True)
    preflight()
    st = usb_state()
    print('start state:', json.dumps(st)[:500])
    if a.probe:
        print('probe: state=%s' % st['kind'])
        print('probe: ladder would be %s' % (' -> '.join(ORDER)))
        print('probe: no exploit action taken')
        return 0 if st['kind'] in ('DFU', 'PWND', 'PONGO') else 2
    if st['kind'] == 'PWND':
        return post_pwn()
    if st['kind'] == 'PONGO':
        print('PongoOS is already present (05ac:4141) - success')
        return 0
    if st['kind'] != 'DFU':
        print('not in DFU; please re-enter DFU first')
        return 2

    ladder = ORDER[ORDER.index(a.start):] if a.start in ORDER else ORDER
    if a.only:
        ladder = [a.only]

    cycle = 0
    while True:
        cycle += 1
        for name in ladder:
            st = usb_state()
            print('\n== state before %s: %s' % (name, st['kind']))
            if st['kind'] == 'PWND':
                return post_pwn() if not a.no_post else 0
            if st['kind'] == 'PONGO':
                print('PongoOS reached'); return 0
            if st['kind'] != 'DFU':
                print('DFU lost (%s) -> re-enter DFU and rerun' % st['kind']); return 2
            print('-> %s ...' % name)
            try:
                STEPS[name]()
            except Exception as exc:
                print('  step error:', exc)
            st = usb_state()
            print('state after %s: %s' % (name, st['kind']))
            _txt = LAST_OUTPUT.get(name, '')
            _success_hint = ('Checkmate' in _txt or 'Exploit succeeded' in _txt)
            if _success_hint and st['kind'] not in ('PWND', 'PONGO'):
                # decompiled app: _gaster_checkm8 waits for 05ac:4141 (PongoOS).
                # palera1n showed ABSENT for ~4 s before PongoOS enumerated.
                st = wait_after_success_hint(20.0)
                print('state after wait_after_success_hint: %s' % st['kind'])
            if st['kind'] == 'DFU' and _success_hint:
                print('  WARNING: %s reported success (Checkmate/Exploit succeeded) but the '
                      'USB serial has NO PWND -> treat as failed; continuing.' % name)
            if st['kind'] == 'PWND' and not a.no_post:
                return post_pwn()
            if st['kind'] == 'PONGO':
                print('PongoOS reached'); return 0
            if st['kind'] not in ('DFU', 'PWND', 'PONGO'):
                print('DFU lost (%s) -> re-enter DFU and rerun' % st['kind']); return 2


        print('ladder cycle %d exhausted; state: %s' % (cycle, usb_state()['kind']))
        if a.cycles and cycle >= a.cycles:
            break
        if usb_state()['kind'] != 'DFU':
            break
    return 1

if __name__ == '__main__':
    sys.exit(main())

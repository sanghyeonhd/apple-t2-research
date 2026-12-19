#!/usr/bin/env python3
"""Loop Achilles -s -d while DFU 0x1227 remains enumerated; stop on PWND serial."""
import os, subprocess, sys, time
import usb.core

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
VENV = sys.executable
RUNNER = os.path.join(ROOT, 'gaster-build', 'run_gaster.py')
ACHILLES = './build/Achilles'
STATE = os.path.join(ROOT, 'checkm9', 'reports', 'dfu-test-20261219', 'achilles-loop-state.log')

def state():
    out = []
    for d in usb.core.find(find_all=True, idVendor=0x5ac):
        try: ser = d.serial_number or ''
        except Exception: ser = ''
        out.append((hex(d.idProduct), 'PWND' in ser))
    return out

def wait_state(timeout=15.0):
    deadline = time.time() + timeout
    while time.time() < deadline:
        st = state()
        if st: return st
        time.sleep(0.25)
    return state()


def log(msg):
    line = time.strftime('%H:%M:%S ') + msg
    print(line, flush=True)
    with open(STATE, 'a') as f: f.write(line + '\n')

def main():
    attempts = int(sys.argv[1]) if len(sys.argv) > 1 else 30
    for i in range(1, attempts + 1):
        st = state()
        log('loop %d start state=%r' % (i, st))
        if any(p for _, p in st): log('PWND FOUND'); return 0
        if not any(pid == '0x1227' for pid, _ in st):
            log('DFU 0x1227 not present; stopping'); return 2
        try:
            r = subprocess.run([VENV, RUNNER, ACHILLES, '-s', '-d'],
                               cwd=HERE,
                               env=dict(__import__('os').environ, GASTER_TIMEOUT='70'),
                               capture_output=True, timeout=110)
            log('  achilles rc=%s out=%s' % (r.returncode, r.stdout.decode('utf-8','replace')[-160:].replace('\n',' ')))
        except subprocess.TimeoutExpired as e:
            log('  achilles wrapper timeout')
        st = wait_state(15.0)
        log('loop %d end state=%r' % (i, st))
        if any(p for _, p in st): log('PWND FOUND'); return 0
        if not any(pid == '0x1227' for pid, _ in st):
            log('DFU 0x1227 not present after attempt; stopping'); return 2
    return 1

if __name__ == '__main__':
    sys.exit(main())

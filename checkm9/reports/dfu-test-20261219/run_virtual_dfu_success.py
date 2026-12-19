#!/usr/bin/env python3
"""Virtual DFU demo: scripted device states -> the real orchestration main().
Scenario: palera1n(DFU) -> achilles(DFU) -> svc64_original(PWND) -> post_pwn.
No hardware I/O.  Exit 0 = virtual success."""
import importlib.util, sys
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location('t2_session_orchestrator', ROOT / 't2_session_orchestrator.py')
orch = importlib.util.module_from_spec(spec); spec.loader.exec_module(orch)

state = {'kind': 'DFU'}
calls = []

def fake_usb_state(): return state
def make_step(name):
    def step():
        calls.append(name)
        if name == 'svc64_original': state['kind'] = 'PWND'
        return 'ran'
    return step
def fake_post(): calls.append('post_pwn'); print('*** POST_PWN: heap-fix + sigcheck -> SUCCESS ***'); return 0

combined = dict(orch.STEPS)
for n in orch.ORDER: combined[n] = make_step(n)
with patch.object(orch, 'usb_state', fake_usb_state), patch.object(orch, 'post_pwn', fake_post), \
     patch.object(orch, 'STEPS', combined), patch.object(sys, 'argv', ['virtual']):
    rc = orch.main()
print('VIRTUAL DFU:', 'SUCCESS' if rc == 0 else 'FAIL', 'calls=', calls)
sys.exit(rc)

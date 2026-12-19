"""Virtual DFU harness: run t2_session_orchestrator.py against a fake USB state.

No hardware is touched.  Each test replaces usb_state() and the ladder steps
with a scripted state sequence, so the real orchestrator main() / branch logic
runs end to end.
"""
import importlib.util
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location(
    't2_session_orchestrator', ROOT / 't2_session_orchestrator.py')
orch = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(orch)


class VirtualDFU(unittest.TestCase):
    def run_orch(self, initial, steps):
        """steps: dict name -> state-kind after that step."""
        state = {'kind': initial}
        calls = []

        def fake_usb_state():
            return state

        def make_step(name):
            def step():
                calls.append('step:' + name)
                if name in steps:
                    state['kind'] = steps[name]
                return 'ran'
            return step

        def fake_post():
            calls.append('post_pwn')
            return 0

        combined = dict(orch.STEPS)
        for name in orch.ORDER:
            combined[name] = make_step(name)

        with patch.object(orch, 'usb_state', fake_usb_state), \
             patch.object(orch, 'post_pwn', fake_post), \
             patch.object(orch, 'STEPS', combined), \
             patch.object(sys, 'argv', ['orchestrator']):
            rc = orch.main()
        return rc, calls

    def test_wait_after_success_hint_bridges_absent_to_pongo(self):
        seq = iter([{'kind': 'ABSENT'}, {'kind': 'DFU'}, {'kind': 'PONGO'}])
        with patch.object(orch, 'usb_state', lambda: next(seq)), \
             patch.object(orch.time, 'sleep'):
            st = orch.wait_after_success_hint(5.0)
        self.assertEqual(st['kind'], 'PONGO')

    def test_success_on_third_method_reaches_post_pwn(self):
        rc, calls = self.run_orch('DFU', {'palera1n': 'DFU',
                                           'achilles': 'DFU',
                                           'svc64_original': 'PWND'})
        self.assertEqual(rc, 0)
        self.assertEqual(calls, ['step:palera1n', 'step:achilles',
                                 'step:svc64_original', 'post_pwn'])

    def test_pongo_success_via_achilles(self):
        rc, calls = self.run_orch('DFU', {'palera1n': 'DFU', 'achilles': 'PONGO'})
        self.assertEqual(rc, 0)
        self.assertEqual(calls, ['step:palera1n', 'step:achilles'])

    def test_dfu_lost_after_step_stops(self):
        rc, calls = self.run_orch('DFU', {'palera1n': 'IBRIDGE'})
        self.assertEqual(rc, 2)
        self.assertEqual(calls, ['step:palera1n'])

    def test_already_pwnd_goes_straight_to_post_pwn(self):
        rc, calls = self.run_orch('PWND', {})
        self.assertEqual(rc, 0)
        self.assertEqual(calls, ['post_pwn'])

    def test_absent_returns_2_without_steps(self):
        rc, calls = self.run_orch('ABSENT', {})
        self.assertEqual(rc, 2)
        self.assertEqual(calls, [])


if __name__ == '__main__':
    unittest.main()

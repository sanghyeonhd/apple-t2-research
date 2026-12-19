import os
import unittest
from unittest.mock import patch

try:
    from checkm9.t2 import checkm8, flow, sigcheck
    HAVE_PYUSB = True
except ModuleNotFoundError:  # optional pyusb dependency not installed
    HAVE_PYUSB = False


@unittest.skipUnless(HAVE_PYUSB, 'optional pyusb dependency is not installed')
class T2RecoveryTest(unittest.TestCase):
    def test_t2_payload_builds_from_bundled_assets(self):
        payload = checkm8.payload(0x8012)
        self.assertEqual(len(payload), 2336)
        self.assertTrue(payload.startswith(bytes.fromhex('130080d2')))
        config = checkm8.exploit_config(
            'CPID:8012 CPRV:10 CPFM:03 SCEP:01 BDID:0C ECID:0000000000000000 '
            'IBFL:00 SRTG:[iBoot-3401.0.0.1.16]'
        )[1]
        self.assertEqual(config.cpid, 0x8012)
        self.assertEqual(config.overwrite_offset, 0x540)
        self.assertEqual(config.hole, 6)

    def test_t8012_original_payload_variant_is_selectable(self):
        import os
        default = checkm8.payload(0x8012)
        with patch.dict(os.environ, {'CHECKM9_T2_PAYLOAD_VARIANT': 'original'}):
            original = checkm8.payload(0x8012)
        self.assertEqual(len(original), 2336)
        self.assertNotEqual(original, default)

    def test_image4_patch_address_and_bytes_match_upstream(self):
        self.assertEqual(sigcheck.T2_IMAGE4_PATCH_ADDRESS, 0x17A0019E4)
        self.assertEqual(sigcheck.T2_IMAGE4_PATCH_BYTES, bytes.fromhex('1f2003d5190080d2'))

    def test_parse_serial(self):
        fields = flow.parse_serial('CPID:8012 CPRV:10 SRTG:[iBoot-3401.0.0.1.16]')
        self.assertEqual(fields['CPID'], '8012')
        self.assertEqual(fields['SRTG'], '[iBoot-3401.0.0.1.16]')


class FakeDevice:
    def __init__(self, serial):
        self.serial_number = serial
        self.ctrl_transfers = []
        self.reset_called = 0

    def ctrl_transfer(self, *args):
        self.ctrl_transfers.append(args)
        return 0

    def reset(self):
        self.reset_called += 1


class FakePwnedUSBDevice:
    def __init__(self):
        self.memory = {}
        self.writes = []

    def read_memory(self, address, length):
        return self.memory.get(address, b'\xaa' * length)

    def write_memory(self, address, data):
        self.writes.append((address, data))
        self.memory[address] = data


@unittest.skipUnless(HAVE_PYUSB, 'optional pyusb dependency is not installed')
class SigcheckTest(unittest.TestCase):
    def test_patch_writes_upstream_bytes_at_t2_address(self):
        dev = FakeDevice('CPID:8012 PWND:[checkm8]')
        fake = FakePwnedUSBDevice()
        with patch.object(sigcheck.usbexec, 'PwnedUSBDevice', return_value=fake), \
             patch.object(sigcheck.dfu, 'release_device') as release:
            result = sigcheck.patch_image4(dev)
        self.assertEqual(fake.writes, [(0x17A0019E4, bytes.fromhex('1f2003d5190080d2'))])
        self.assertEqual(result['after'], '1f2003d5190080d2')
        self.assertTrue(result['patched'])
        self.assertEqual(dev.ctrl_transfers[-1], (0x21, 4, 0, 0, 0, 0))
        self.assertEqual(dev.reset_called, 1)
        release.assert_called_once()

    def test_patch_refuses_unpwned_device(self):
        dev = FakeDevice('CPID:8012 SRTG:[iBoot-3401.0.0.1.16]')
        with self.assertRaises(RuntimeError):
            sigcheck.patch_image4(dev)

    def test_flow_status_without_device(self):
        with patch.object(flow, '_serial_or_none', return_value=None):
            self.assertEqual(flow.status()['present'], False)

    def test_flow_status_parses_cpid_and_pwned(self):
        serial = 'CPID:8012 CPRV:10 SRTG:[iBoot-3401.0.0.1.16] PWND:[checkm8]'
        with patch.object(flow, '_serial_or_none', return_value=serial):
            state = flow.status()
        self.assertTrue(state['is_t2'])
        self.assertTrue(state['pwned'])
        self.assertEqual(state['cpid'], 0x8012)

    def test_pwn_runs_exploit_once_then_reports_pwned(self):
        states = ['CPID:8012 SRTG:[iBoot-3401.0.0.1.16]',
                  'CPID:8012 SRTG:[iBoot-3401.0.0.1.16] PWND:[checkm8]']
        with patch.object(flow, '_serial_or_none', side_effect=states), \
             patch.object(flow.checkm8, 'exploit') as exploit:
            result = flow.pwn(progress=lambda *a: None)
        exploit.assert_called_once()
        self.assertFalse(result['already_pwned'])

    def test_pwn_skips_when_already_pwned(self):
        serial = 'CPID:8012 PWND:[checkm8]'
        with patch.object(flow, '_serial_or_none', return_value=serial), \
             patch.object(flow.checkm8, 'exploit') as exploit:
            result = flow.pwn(progress=lambda *a: None)
        exploit.assert_not_called()
        self.assertTrue(result['already_pwned'])

    def test_pwn_rejects_other_chip(self):
        with patch.object(flow, '_serial_or_none', return_value='CPID:8015 SRTG:[iBoot-3332]'):
            with self.assertRaises(flow.T2Error):
                flow.pwn(progress=lambda *a: None)


if __name__ == '__main__':
    unittest.main()


@unittest.skipUnless(HAVE_PYUSB, 'optional pyusb dependency is not installed')
class ForceRunTest(unittest.TestCase):
    def patch_dict(self):
        return {'address': sigcheck.T2_IMAGE4_PATCH_ADDRESS,
                'before': 'aaaaaaaaaaaaaaaa',
                'after': sigcheck.T2_IMAGE4_PATCH_BYTES.hex(),
                'patched': True}

    def test_ensure_sigcheck_retries_until_readback_matches(self):
        with patch.object(flow, 'apply_sigcheck',
                          side_effect=[RuntimeError('usb hiccup'), self.patch_dict()]) as apply, \
             patch.object(flow.time, 'sleep'):
            result = flow.ensure_sigcheck(progress=lambda *a: None, attempts=2)
        self.assertEqual(result['attempt'], 2)
        self.assertEqual(apply.call_count, 2)

    def test_ensure_sigcheck_raises_when_never_verified(self):
        with patch.object(flow, 'apply_sigcheck', side_effect=RuntimeError('nope')), \
             patch.object(flow.time, 'sleep'):
            with self.assertRaises(flow.T2Error):
                flow.ensure_sigcheck(progress=lambda *a: None, attempts=2)

    def test_run_always_attaches_verified_sigcheck_result(self):
        with patch.object(flow, 'pwn', return_value={'already_pwned': True}), \
             patch.object(flow.t8012_heap_fix, 'fix_heap'), \
             patch.object(flow, 'ensure_sigcheck', return_value=self.patch_dict()), \
             patch.object(flow, '_serial_or_none', return_value='CPID:8012 PWND:[checkm8]'):
            result = flow.run(progress=lambda *a: None)
        self.assertTrue(result['sigcheck']['patched'])
        self.assertTrue(result['forced'])
        self.assertEqual(result['attempt'], 1)

    def test_run_retries_whole_flow(self):
        with patch.object(flow, 'pwn', side_effect=[flow.T2Error('not ready'),
                                                     {'already_pwned': True}]) as pwn, \
             patch.object(flow.t8012_heap_fix, 'fix_heap'), \
             patch.object(flow, 'ensure_sigcheck', return_value=self.patch_dict()), \
             patch.object(flow, '_serial_or_none', return_value=None), \
             patch.object(flow.time, 'sleep'):
            result = flow.run(progress=lambda *a: None, attempts=2)
        self.assertEqual(result['attempt'], 2)
        self.assertEqual(pwn.call_count, 2)

    def test_run_sweeps_async_timeout(self):
        seen = []

        def fake_pwn(**kw):
            seen.append(os.environ.get('CHECKM9_T2_ASYNC_TIMEOUT_MS'))
            raise flow.T2Error('x')

        with patch.object(flow, 'pwn', side_effect=fake_pwn), \
             patch.object(flow.time, 'sleep'):
            with self.assertRaises(flow.T2Error):
                flow.run(progress=lambda *a: None, attempts=3)
        self.assertEqual(seen, list(flow.ASYNC_TIMEOUT_SWEEP[:3]))
        self.assertNotIn('CHECKM9_T2_ASYNC_TIMEOUT_MS', os.environ)

    def test_run_retries_after_systemexit_from_exploit(self):
        with patch.object(flow, 'pwn', side_effect=[SystemExit(1), {'already_pwned': True}]) as pwn, \
             patch.object(flow.t8012_heap_fix, 'fix_heap'), \
             patch.object(flow, 'ensure_sigcheck', return_value=self.patch_dict()), \
             patch.object(flow, '_serial_or_none', return_value='CPID:8012 PWND:[checkm8]'), \
             patch.object(flow.time, 'sleep'):
            result = flow.run(progress=lambda *a: None, attempts=2)
        self.assertEqual(result['attempt'], 2)
        self.assertEqual(pwn.call_count, 2)

    def test_run_raises_after_attempts(self):
        with patch.object(flow, 'pwn', side_effect=flow.T2Error('nope')), \
             patch.object(flow.time, 'sleep'):
            with self.assertRaises(flow.T2Error):
                flow.run(progress=lambda *a: None, attempts=2)

    def test_run_calls_heap_fix_before_sigcheck(self):
        calls = []
        with patch.object(flow, 'pwn', return_value={'already_pwned': False}), \
             patch.object(flow.t8012_heap_fix, 'fix_heap',
                          side_effect=lambda: calls.append('heap')), \
             patch.object(flow, 'ensure_sigcheck',
                          side_effect=lambda *a, **k: (calls.append('sig'), self.patch_dict())[1]), \
             patch.object(flow, '_serial_or_none', return_value='CPID:8012 PWND:[checkm8]'):
            flow.run(progress=lambda *a: None)
        self.assertEqual(calls[:2], ['heap', 'sig'])

    def test_wait_for_pongo_found(self):
        dev = FakeDevice('CPID:8012')
        with patch.object(flow.dfu, 'wait_for_device', return_value=dev) as wait, \
             patch.object(flow.dfu, 'release_device'):
            result = flow.wait_for_pongo(timeout=1.0, progress=lambda *a: None)
        self.assertTrue(result['found'])
        self.assertEqual(result['pid'], 0x4141)
        wait.assert_called_once_with(0x5AC, 0x4141, 1.0)

    def test_wait_for_pongo_timeout(self):
        with patch.object(flow.dfu, 'wait_for_device', return_value=None):
            result = flow.wait_for_pongo(timeout=1.0, progress=lambda *a: None)
        self.assertFalse(result['found'])

    def test_cli_parser_accepts_force_and_pongo(self):
        from checkm9.cli import parser
        args = parser().parse_args(['t2', 'force'])
        self.assertEqual(args.t2_command, 'force')
        args = parser().parse_args(['t2', 'pongo', '--timeout', '3'])
        self.assertEqual(args.t2_command, 'pongo')
        self.assertEqual(args.timeout, 3.0)


@unittest.skipUnless(HAVE_PYUSB, 'optional pyusb dependency is not installed')
class LocalProbeTest(unittest.TestCase):
    def test_local_probe_reports_t2_and_dfu_absence(self):
        from checkm9 import devices
        from checkm9.t2 import local
        usb = {'collection': 'complete', 'devices': [
            {'vendor_id': '0x05ac', 'product_id': '0x8233', 'name': 'Apple T2 Controller',
             'bus': 'T2Bus', 'location_id': '0x80100000', 'mode': 'host_internal'},
        ], 'host_internal_devices': 1, 'dfu_candidates': 0}
        with patch.object(local, '_system_profiler_ibridge',
                          return_value=({'ibridge_model_name': 'Apple T2 보안 칩',
                                         'ibridge_build': '23P3120',
                                         'ibridge_boot_uuid': 'X'}, None)), \
             patch.object(devices, 'scan', return_value=usb), \
             patch.object(local, '_pyusb_probe', return_value={'available': True, 'counts': {}}):
            result = local.local_probe(timeout=1)
        self.assertTrue(result['t2']['present'])
        self.assertEqual(result['usb']['t2_controller'][0]['product_id'], '0x8233')
        self.assertEqual(result['usb']['dfu_candidates'], 0)
        self.assertEqual(result['usb']['pongoos_candidates'], 0)
        self.assertIn('T2 present', result['verdict'])

    def test_local_probe_without_t2(self):
        from checkm9 import devices
        from checkm9.t2 import local
        usb = {'collection': 'complete', 'devices': [], 'host_internal_devices': 0,
               'dfu_candidates': 0}
        with patch.object(local, '_system_profiler_ibridge', return_value=({}, None)), \
             patch.object(devices, 'scan', return_value=usb), \
             patch.object(local, '_pyusb_probe', return_value={'available': False}):
            result = local.local_probe(timeout=1)
        self.assertFalse(result['t2']['present'])
        self.assertIn('no Apple T2', result['verdict'])

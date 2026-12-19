"""Static check that the ipwndfu usbexec protocol matches gaster's
handle_checkm8_request payload (for PWND states produced by gaster/Achilles).

usbexec (ipwndfu) and the gaster payload use the same EXEC/MEMC protocol.
These tests pin the magic words and the request field offsets so a future edit
cannot break that compatibility silently.  No hardware is touched.
"""
import re
import struct
import unittest
from pathlib import Path

try:
    from checkm9.t2 import usbexec
    HAVE = True
except ModuleNotFoundError:  # optional pyusb
    HAVE = False

REVERSE = Path(__file__).resolve().parents[2]
GASTER_C = REVERSE / 'gaster-build' / 'gaster.c'
PAYLOAD_CANDIDATES = [
    REVERSE / 'reference/0x7ff-gaster/payload_handle_checkm8_request.S',
    REVERSE / 'checkm8-oss/01-checkm8-implementations/0x7ff__gaster/payload_handle_checkm8_request.S',
]
PAYLOAD_S = next((p for p in PAYLOAD_CANDIDATES if p.exists()), PAYLOAD_CANDIDATES[0])


@unittest.skipUnless(HAVE, 'usbexec import requires pyusb')
class GasterUsbexecProtocolTest(unittest.TestCase):
    def test_magic_words_match_gaster(self):
        if not GASTER_C.exists():
            self.skipTest('gaster.c not found')
        src = GASTER_C.read_text()
        for name in ('EXEC_MAGIC', 'DONE_MAGIC', 'MEMC_MAGIC'):
            m = re.search(r'#define\s+%s\s+\((0x[0-9A-Fa-f]+)ULL\)' % name, src)
            self.assertIsNotNone(m, name)
            self.assertEqual(struct.unpack('<Q', getattr(usbexec, name))[0],
                             int(m.group(1), 16), name)

    def test_memcpy_request_layout_matches_payload(self):
        if not PAYLOAD_S.exists():
            self.skipTest('payload_handle_checkm8_request.S not found')
        # usbexec.cmd_memcpy(): '<8s8x3Q' = magic, pad, dest @0x10, src @0x18, len @0x20
        data = struct.pack('<8s8x3Q', usbexec.MEMC_MAGIC,
                           0x1111111122222222, 0x3333333344444444, 0x5566)
        self.assertEqual(data[:8], usbexec.MEMC_MAGIC)
        self.assertEqual(struct.unpack_from('<Q', data, 0x10)[0], 0x1111111122222222)
        self.assertEqual(struct.unpack_from('<Q', data, 0x18)[0], 0x3333333344444444)
        self.assertEqual(struct.unpack_from('<Q', data, 0x20)[0], 0x5566)
        src = PAYLOAD_S.read_text()
        self.assertIn('ldp x0, x1, [x20, #0x10]', src)
        self.assertIn('ldr x2, [x20, #0x20]', src)
        self.assertIn('memc_magic', src)

    def test_exec_request_layout_matches_payload(self):
        if not PAYLOAD_S.exists():
            self.skipTest('payload_handle_checkm8_request.S not found')
        # usbexec.execute(): request = EXEC_MAGIC + args;  arg0 -> func @0x8, arg1..8 -> x0..x7 @0x10
        args = [0xaa, 1, 2, 3, 4, 5, 6, 7, 8]
        req = usbexec.EXEC_MAGIC + b''.join(struct.pack('<Q', a) for a in args)
        self.assertEqual(struct.unpack_from('<Q', req, 0x08)[0], 0xaa)
        self.assertEqual(struct.unpack_from('<Q', req, 0x10)[0], 1)
        self.assertEqual(struct.unpack_from('<Q', req, 0x40)[0], 7)
        src = PAYLOAD_S.read_text()
        self.assertIn('ldr x8, [x20, #0x8]', src)
        self.assertIn('ldp x6, x7, [x20, #0x40]', src)


if __name__ == '__main__':
    unittest.main()

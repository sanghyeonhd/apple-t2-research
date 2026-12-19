"""T8012 (T2) image4 signature-check bypass.

Ported from checkm8-real/t8012-DTS/resources/ipwndfu8012/nop_image4.py:

    HOST2DEVICE = 0x21
    DFU_ABORT = 4

    device = dfu.acquire_device()
    d = usbexec.PwnedUSBDevice()

    base = 0x17a000000 - 0x100000000

    d.write_memory(0x1000019E4 + base, b"\\x1f\\x20\\x03\\xd5\\x19\\x00\\x80\\xd2")

    device.ctrl_transfer(HOST2DEVICE, DFU_ABORT, 0, 0, 0, 0)
    dfu.usb_reset(device)
    dfu.release_device(device)

That write replaces the image_load call with ``nop ; mov x25, #0`` so the
next iBoot stages load incoming images as raw data instead of checking the
IMG4 signature.

Additions over the original (the "부족한 부분"):
  * reads the 8 bytes before the write and reads them back afterwards
  * refuses to run when the device is not in checkm8-pwned DFU
  * returns a small result dict for logging/reporting
"""
from . import dfu
from . import usbexec

HOST2DEVICE = 0x21
DFU_ABORT = 4

T2_IMAGE4_PATCH_ADDRESS = 0x1000019E4 + (0x17A000000 - 0x100000000)  # 0x17A0019E4
T2_IMAGE4_PATCH_BYTES = bytes.fromhex('1f2003d5190080d2')           # nop; mov x25,#0


def patch_image4(device=None, verify=True):
    """Apply the T2 image4 signature-check patch and reset the DFU session.

    ``device`` may be a pyusb device already acquired in DFU mode; when
    omitted a 05ac:1227 DFU device is acquired the same way the original
    nop_image4.py script does.
    """
    if device is None:
        device = dfu.acquire_device()

    serial = getattr(device, 'serial_number', None) or ''
    if 'PWND:[' not in serial:
        raise RuntimeError('device is not in checkm8-pwned DFU mode (serial=%r)' % serial)

    d = usbexec.PwnedUSBDevice()

    before = d.read_memory(T2_IMAGE4_PATCH_ADDRESS, len(T2_IMAGE4_PATCH_BYTES))
    d.write_memory(T2_IMAGE4_PATCH_ADDRESS, T2_IMAGE4_PATCH_BYTES)
    after = d.read_memory(T2_IMAGE4_PATCH_ADDRESS, len(T2_IMAGE4_PATCH_BYTES))

    if verify and after != T2_IMAGE4_PATCH_BYTES:
        raise RuntimeError('image4 patch verification failed: %s != %s'
                           % (after.hex(), T2_IMAGE4_PATCH_BYTES.hex()))

    device.ctrl_transfer(HOST2DEVICE, DFU_ABORT, 0, 0, 0, 0)
    dfu.usb_reset(device)
    dfu.release_device(device)

    return {
        'address': T2_IMAGE4_PATCH_ADDRESS,
        'before': before.hex(),
        'after': after.hex(),
        'patched': after == T2_IMAGE4_PATCH_BYTES,
    }

"""DFU-USB helpers for the T2 (T8012) checkm8 path.

Ported to Python 3 from checkm8-real/t8012-DTS/resources/ipwndfu8012/dfu.py
(originally axi0mX/ipwndfu + LinusHenze fork; checkm8-real checkout).
The USB protocol bytes are unchanged; only Python 2 strings, pyusb 1.2
return values, and the legacy libusbfinder lookup were adapted.
"""
import os
import sys
import time

import usb.core
import usb.util
import usb.backend.libusb1

MAX_PACKET_SIZE = 0x800

_BACKEND = None


def backend():
    """Find a libusb-1 backend (the legacy libusbfinder bottle lookup is gone)."""
    global _BACKEND
    if _BACKEND is not None:
        return _BACKEND
    candidates = (None, '/usr/local/lib/libusb-1.0.dylib',
                  '/usr/local/lib/libusb-1.0.0.dylib',
                  '/opt/homebrew/lib/libusb-1.0.dylib')
    errors = []
    for path in candidates:
        try:
            if path is None:
                found = usb.backend.libusb1.get_backend()
            else:
                if not os.path.exists(path):
                    continue
                found = usb.backend.libusb1.get_backend(find_library=lambda _name, p=path: p)
            if found is not None:
                _BACKEND = found
                return found
        except Exception as exc:  # try the next candidate
            errors.append('%s: %s' % (path, exc))
    raise RuntimeError('libusb-1 backend not found (%s)' % '; '.join(errors))


def _to_bytes(value):
    if isinstance(value, bytes):
        return value
    if isinstance(value, (bytearray, memoryview)):
        return bytes(value)
    if hasattr(value, 'tobytes'):
        return value.tobytes()
    return bytes(value)


def acquire_device(timeout=5.0, match=None, fatal=True):
    """Find an Apple DFU-mode device (05ac:1227) with a bounded wait."""
    start = time.time()
    once = False
    while not once or time.time() - start < timeout:
        once = True
        for device in usb.core.find(find_all=True, idVendor=0x5AC,
                                    idProduct=0x1227, backend=backend()):
            if match is not None and match not in device.serial_number:
                continue
            return device
        time.sleep(0.001)
    if fatal:
        print('ERROR: No Apple device in DFU Mode 0x1227 detected after %0.2f second timeout. Exiting.' % timeout)
        sys.exit(1)
    return None


def find_first(vid=0x5AC, pid=0x1227):
    """Return one matching USB device, or None."""
    try:
        for device in usb.core.find(find_all=True, idVendor=vid, idProduct=pid,
                                    backend=backend()):
            return device
    except usb.core.USBError:
        return None
    return None


def wait_for_device(vid=0x5AC, pid=0x4141, timeout=30.0, poll=0.05):
    """Wait until a USB device with the given VID:PID is enumerated (or None).

    Mirrors the gaster `wait_usb_handle(handle, vid, pid)` polling loop that
    the decompiled Checkm8.info `_init_usb_handle(..., 0x5ac, 0x4141)` /
    `_wait_usb_handle` pair uses for the PongoOS stage.
    """
    deadline = time.time() + timeout
    while True:
        device = find_first(vid, pid)
        if device is not None:
            return device
        if time.time() >= deadline:
            return None
        time.sleep(poll)


def release_device(device):
    usb.util.dispose_resources(device)


def reset_counters(device):
    assert device.ctrl_transfer(0x21, 4, 0, 0, 0, 1000) == 0


def usb_reset(device):
    try:
        device.reset()
    except usb.core.USBError:
        pass


def send_data(device, data):
    index = 0
    while index < len(data):
        amount = min(len(data) - index, MAX_PACKET_SIZE)
        assert device.ctrl_transfer(0x21, 1, 0, 0, data[index:index + amount], 5000) == amount
        index += amount


def get_data(device, amount):
    data = b''
    while amount > 0:
        part = min(amount, MAX_PACKET_SIZE)
        ret = _to_bytes(device.ctrl_transfer(0xA1, 2, 0, 0, part, 5000))
        assert len(ret) == part
        data += ret
        amount -= part
    return data


def request_image_validation(device):
    assert device.ctrl_transfer(0x21, 1, 0, 0, b'', 1000) == 0
    device.ctrl_transfer(0xA1, 3, 0, 0, 6, 1000)
    device.ctrl_transfer(0xA1, 3, 0, 0, 6, 1000)
    device.ctrl_transfer(0xA1, 3, 0, 0, 6, 1000)
    usb_reset(device)

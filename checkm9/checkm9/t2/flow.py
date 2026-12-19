"""T2 (T8012) checkm8 flow: DFU -> pwned DFU -> image4 signature check bypass.

This is the t8012-DTS sequence from checkm8-real, split into the same steps
the upstream pwn.py odts.py perform for a CPID 0x8012 device:

    ipwndfu8012/ipwndfu -p         -> checkm8.exploit()
    python nop_image4.py            -> sigcheck.patch_image4()

Comparison against the decompiled Checkm8.info code (full-decomp, MAIN):

    _gaster_checkm8 -> _init_usb_handle(handle, 0x5ac, 0x4141)
                    -> _wait_usb_handle(handle, _checkm8_check_usb_device, &pwned)

The app's wait target is not 0x1227 (DFU) but 0x4141 (PongoOS USB product id).
The port therefore has the same two-stage USB view: DFU (05ac:1227) for
checkm8, PongoOS (05ac:4141) for what follows.  `wait_for_pongo` reproduces
the decompiled `_wait_usb_handle(..., 0x5ac, 0x4141)` wait loop.

`run` is the "force bypass" entry point: it always ends with the image4
signature-check patch written and read back; failures are retried, never
silently skipped.
"""
import os
import time

from . import checkm8
from . import dfu
from . import sigcheck
from . import t8012_heap_fix

ASYNC_TIMEOUT_SWEEP = ('0.0001', '0.01', '0.1', '0.5', '1.0')
T2_CPID = 0x8012
APPLE_VID = 0x05AC
DFU_PID = 0x1227
PONGOOS_PID = 0x4141
DEFAULT_ATTEMPTS = 3


class T2Error(RuntimeError):
    pass


def _serial_or_none(timeout=2.0):
    device = dfu.acquire_device(timeout=timeout, fatal=False)
    if device is None:
        return None
    try:
        return device.serial_number
    finally:
        dfu.release_device(device)


def parse_serial(serial):
    """Parse the FW-dict style DFU serial string (CPID:8012 CPRV:.. ECID:..)."""
    out = {}
    if not serial:
        return out
    for pair in serial.split(' '):
        if ':' in pair:
            key, _, value = pair.partition(':')
            out.setdefault(key, value)
    return out


def status():
    """Read-only T2 DFU status. Never runs the exploit."""
    serial = _serial_or_none()
    if serial is None:
        return {'present': False, 'cpid': None, 'pwned': False, 'serial': None}
    fields = parse_serial(serial)
    try:
        cpid = int(fields.get('CPID', ''), 16)
    except ValueError:
        cpid = None
    return {
        'present': True,
        'serial': serial,
        'cpid': cpid,
        'is_t2': cpid == T2_CPID,
        'pwned': 'PWND:[' in serial,
        'srtg': fields.get('SRTG'),
        'ecid': fields.get('ECID'),
    }


def wait_for_pongo(timeout=30.0, progress=print):
    """Wait for the PongoOS USB device (05ac:4141) as the app's wait does.

    The decompiled `_gaster_checkm8` passes 0x5ac/0x4141 to
    `_init_usb_handle` and loops in `_wait_usb_handle` until a device with
    that VID:PID enumerates.  This is a read-only wait: it does not upload
    anything and does not run code.
    """
    progress('waiting for PongoOS USB device (05ac:4141) ...')
    device = dfu.wait_for_device(APPLE_VID, PONGOOS_PID, timeout)
    if device is None:
        return {'found': False, 'vid': APPLE_VID, 'pid': PONGOOS_PID,
                'timeout': timeout}
    try:
        serial = getattr(device, 'serial_number', None)
    finally:
        dfu.release_device(device)
    return {'found': True, 'vid': APPLE_VID, 'pid': PONGOOS_PID,
            'serial': serial}


def pwn(progress=print, force=False):
    """Run the checkm8 T8012 exploit if the device is not already pwned.

    ``force`` asks for the exploit call even when the serial already shows
    PWND.  checkm8.exploit() itself returns early for an already pwned
    device, so this is harmless and simply makes the intent explicit.
    """
    serial = _serial_or_none()
    if serial is None:
        raise T2Error('no Apple DFU device (05ac:1227) found')
    if 'CPID:8012' not in serial:
        raise T2Error('not a T8012 (T2) device: %r' % serial)

    if 'PWND:[' in serial and not force:
        progress('device is already in pwned DFU mode; skipping checkm8')
        return {'already_pwned': True, 'serial': serial}

    progress('running checkm8 (T8012) ...')
    checkm8.exploit()

    serial = _serial_or_none()
    if serial is None or 'PWND:[' not in serial:
        raise T2Error('exploit did not enter pwned DFU mode')
    progress('device is now in pwned DFU mode')
    return {'already_pwned': False, 'serial': serial}


def apply_sigcheck(progress=print):
    """Apply the T8012 image4 signature-check patch (nop_image4.py)."""
    progress('applying T8012 image4 signature-check patch ...')
    result = sigcheck.patch_image4()
    progress('patched 0x%X: %s -> %s'
             % (result['address'], result['before'], result['after']))
    return result


def ensure_sigcheck(progress=print, attempts=DEFAULT_ATTEMPTS):
    """Force the image4 patch: retry until the read-back matches the patch.

    Every call writes the patch bytes again (it does not trust a previous
    run), verifies them by reading them back, and only then returns.
    """
    last = None
    for attempt in range(1, attempts + 1):
        try:
            result = apply_sigcheck(progress=progress)
            if result.get('patched') and result.get('after') == sigcheck.T2_IMAGE4_PATCH_BYTES.hex():
                result = dict(result)
                result['attempt'] = attempt
                return result
            last = T2Error('image4 patch read-back mismatch: %r' % (result,))
        except (T2Error, RuntimeError, OSError) as exc:
            last = exc
        progress('sigcheck attempt %d/%d failed: %s' % (attempt, attempts, last))
        if attempt < attempts:
            time.sleep(0.2)
    raise T2Error('image4 signature-check patch could not be applied: %s' % last)


def run(progress=print, attempts=DEFAULT_ATTEMPTS, force=False, heap_fix=True,
        async_timeout_sweep=True):
    """Forced T2 bypass: pwn (if needed) then ALWAYS apply + verify sigcheck.

    Retries the whole flow up to ``attempts`` times on failure. The return
    value's ``sigcheck`` is guaranteed to be ``patched == True``; otherwise
    T2Error is raised.

    With ``async_timeout_sweep`` (default) each retry (when the caller did not
    pin CHECKM9_T2_ASYNC_TIMEOUT_MS) uses a different pre-cancel wait from
    ASYNC_TIMEOUT_SWEEP: the T2 0x800 async transfer's cancel races the device,
    so trying more than the original 0.0001 ms gives additional chances.
    """
    last = None
    prev_async = os.environ.get('CHECKM9_T2_ASYNC_TIMEOUT_MS')
    try:
        for attempt in range(1, attempts + 1):
            if async_timeout_sweep and prev_async is None:
                os.environ['CHECKM9_T2_ASYNC_TIMEOUT_MS'] = \
                    ASYNC_TIMEOUT_SWEEP[(attempt - 1) % len(ASYNC_TIMEOUT_SWEEP)]
            try:
                first = pwn(progress=progress, force=force)
                # t8012-DTS: ipwndfu -p for CPID 8012 calls t8012_heap_fix.fix_heap()
                # immediately after checkm8.exploit().
                if heap_fix:
                    try:
                        progress('running T8012 heap fix ...')
                        t8012_heap_fix.fix_heap()
                        progress('T8012 heap fix done')
                    except (Exception, SystemExit) as exc:
                        progress('T8012 heap fix failed (continuing): %s' % exc)
                patch = ensure_sigcheck(progress=progress, attempts=1)
                post_serial = _serial_or_none(timeout=10.0)
                return {'pwn': first, 'sigcheck': patch, 'attempt': attempt,
                        'post_serial': post_serial, 'forced': True}
            except (T2Error, RuntimeError, OSError, AssertionError, SystemExit) as exc:
                last = exc
                progress('T2 bypass attempt %d/%d failed: %s'
                         % (attempt, attempts, last))
                if attempt < attempts:
                    time.sleep(0.2)
        raise T2Error('T2 bypass failed after %d attempt(s): %s' % (attempts, last))
    finally:
        if prev_async is None:
            os.environ.pop('CHECKM9_T2_ASYNC_TIMEOUT_MS', None)
        else:
            os.environ['CHECKM9_T2_ASYNC_TIMEOUT_MS'] = prev_async

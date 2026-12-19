"""Read-only local T2 connectivity probe for checkm9.

Runs on the current Mac (does NOT need an external USB cable). It answers:
  * is an Apple T2 (iBridge) present?
  * is the internal "Apple T2 Controller" (05ac:8233) enumerated on T2Bus?
  * is a checkm8 DFU device (05ac:1227) or PongoOS (05ac:4141) visible?
  * does pyusb/libusb see any of those USB IDs?

No exploit code is called from this module.
"""
import json
import platform
import subprocess
import time


def _system_profiler_ibridge(timeout=30):
    try:
        proc = subprocess.run(['/usr/sbin/system_profiler', 'SPiBridgeDataType', '-json'],
                              capture_output=True, timeout=timeout)
    except (OSError, subprocess.TimeoutExpired) as exc:
        return None, str(exc)
    if proc.returncode != 0:
        return None, proc.stderr.decode('utf-8', 'replace')[:300]
    try:
        doc = json.loads(proc.stdout.decode('utf-8', 'replace') or '{}')
    except ValueError as exc:
        return None, 'json: %s' % exc
    items = doc.get('SPiBridgeDataType') or []
    info = {}
    for item in items:
        if 'ibridge_model_name' in item:
            info = item
            break
    return info, None


def _pyusb_probe():
    """Try to enumerate the three relevant Apple USB IDs through libusb."""
    result = {'available': False}
    try:
        import usb.core
        from . import dfu
        dfu.backend()
    except Exception as exc:  # pyusb missing or libusb not found
        result['error'] = str(exc)[:200]
        return result
    result['available'] = True
    result['counts'] = {}
    for pid in (0x1227, 0x4141, 0x8233):
        try:
            result['counts']['0x%04x' % pid] = len(
                list(usb.core.find(find_all=True, idVendor=0x5AC, idProduct=pid)))
        except Exception as exc:
            result['counts']['0x%04x' % pid] = None
            result['error'] = str(exc)[:200]
    return result


def local_probe(timeout=20.0):
    """Return a dict describing the current Mac's T2 connectivity (read only)."""
    from .. import devices

    out = {'machine': platform.node(), 'platform': platform.platform(),
           'macos': platform.mac_ver()[0], 'probed_at': time.strftime('%Y-%m-%d %H:%M:%S')}

    info, err = _system_profiler_ibridge(timeout=timeout)
    if info:
        out['t2'] = {
            'present': True,
            'model_name': info.get('ibridge_model_name'),
            'firmware': info.get('ibridge_build'),
            'boot_uuid': info.get('ibridge_boot_uuid'),
        }
    else:
        out['t2'] = {'present': False, 'error': err or 'SPiBridgeDataType returned no ibridge entry'}

    try:
        usb = devices.scan(timeout=timeout)
    except Exception as exc:
        usb = None
        out['usb_error'] = str(exc)[:300]

    if usb is not None:
        ds = usb['devices']
        t2ctl = [d for d in ds if d.get('vendor_id') == '0x05ac' and d.get('product_id') == '0x8233']
        pongo = [d for d in ds if d.get('vendor_id') == '0x05ac' and d.get('product_id') == '0x4141']
        dfu = [d for d in ds if d.get('mode') in ('apple_dfu', 'dfu_reported')]
        out['usb'] = {
            'collection': usb['collection'],
            'total_devices': len(ds),
            'host_internal_devices': usb.get('host_internal_devices'),
            't2_controller': [{'name': d.get('name'), 'vendor_id': d.get('vendor_id'),
                               'product_id': d.get('product_id'), 'bus': d.get('bus'),
                               'location_id': d.get('location_id')} for d in t2ctl],
            'dfu_candidates': len(dfu),
            'pongoos_candidates': len(pongo),
        }

    out['pyusb'] = _pyusb_probe()

    t2_ok = bool(out['t2'].get('present'))
    t2_usb = bool(out.get('usb', {}).get('t2_controller'))
    out['verdict'] = (
        'T2 present; internal T2 controller enumerated' if t2_ok and t2_usb else
        'T2 present; internal T2 controller not found in USB scan' if t2_ok else
        'no Apple T2/iBridge reported (or system_profiler unavailable)')
    out['note'] = ('Read-only probe. DFU 0x1227 / PongoOS 0x4141 are external ' 
                   'exploit-state IDs; in normal macOS boot they are expected to be absent.')
    return out

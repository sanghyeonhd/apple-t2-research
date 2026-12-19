#!/usr/bin/env python3
"""Minimal PongoOS (05ac:4141) USB shell client (pongoterm control-transfer protocol).

Protocol (from checkra1n pongoOS scripts/pongoterm.c + src/shell/usbloader.c):
  read  : 0xA1/2 -> in_progress (1 byte); 0xA1/1 wLength 0x1000 -> stdout chunk
          after the output is consumed: 0x21/4 wValue 0xffff (reset)
  write : 0x21/4 wValue 1 (blocking writes), then 0x21/3 wLength=len data (<=512)
"""
import time
import usb.core

VID, PID = 0x05ac, 0x4141


def open_pongo():
    d = usb.core.find(idVendor=VID, idProduct=PID)
    if d is None:
        raise RuntimeError('PongoOS 05ac:4141 device not found')
    return d


def _read_stdout(d, timeout=3.0):
    out = b''
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            st = d.ctrl_transfer(0xA1, 2, 0, 0, 1, 1000)
        except Exception:
            break
        try:
            chunk = d.ctrl_transfer(0xA1, 1, 0, 0, 0x1000, 1000)
            if chunk:
                out += bytes(chunk)
        except Exception:
            pass
        if not st or st[0] == 0:
            break
    return out


def send_command(d, cmd, timeout=3.0):
    """Send a line (added '\n') to PongoOS and return the stdout text."""
    if isinstance(cmd, str):
        cmd = cmd.encode()
    if not cmd.endswith(b'\n'):
        cmd += b'\n'
    if len(cmd) > 512:
        raise ValueError('PongoOS command max 512 bytes')
    # discard any pending output (read loop until in_progress==0), then ack
    _read_stdout(d, timeout=1.0)
    d.ctrl_transfer(0x21, 4, 0xFFFF, 0, 0, 1000)
    # blocking writes until the async check-in
    d.ctrl_transfer(0x21, 4, 1, 0, 0, 1000)
    d.ctrl_transfer(0x21, 3, 0, 0, cmd, 1000)
    time.sleep(0.15)
    return _read_stdout(d, timeout=timeout)


def main():
    import sys
    d = open_pongo()
    print('PongoOS serial:', d.serial_number)
    if len(sys.argv) > 1:
        text = send_command(d, ' '.join(sys.argv[1:]))
    else:
        text = _read_stdout(d, timeout=2.0)
    sys.stdout.write(text.decode('utf-8', 'replace'))


if __name__ == '__main__':
    main()

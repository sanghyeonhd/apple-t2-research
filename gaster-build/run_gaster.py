#!/usr/bin/env python3
"""Run ./gaster pwn with a PTY so its stdout is unbuffered, with a timeout."""
import os, pty, select, subprocess, sys, time

cmd = sys.argv[1:] or ['./gaster', 'pwn']
timeout = float(os.environ.get('GASTER_TIMEOUT', '180'))
master, slave = pty.openpty()
proc = subprocess.Popen(cmd, stdout=slave, stderr=slave, close_fds=True)
os.close(slave)
deadline = time.time() + timeout
try:
    while True:
        r, _, _ = select.select([master], [], [], 0.25)
        if r:
            try:
                data = os.read(master, 4096)
            except OSError:
                data = b''
            if data:
                sys.stdout.write(data.decode('utf-8', 'replace')); sys.stdout.flush()
        if proc.poll() is not None:
            print('\nRC', proc.returncode); break
        if time.time() >= deadline:
            print('\nTIMEOUT after', timeout, 's'); proc.terminate()
            try: proc.wait(timeout=5)
            except Exception: proc.kill()
            break
finally:
    os.close(master)

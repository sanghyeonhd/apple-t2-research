"""Bounded, shell-free execution of fixed read-only macOS utilities."""
import os
import selectors
import subprocess
import time
from dataclasses import dataclass


@dataclass
class Capture:
    status: str
    output: bytes = b""
    error: bytes = b""
    returncode: int | None = None


def capture(argv, timeout=30, max_bytes=4 * 1024 * 1024, *, cancel=None):
    if cancel is not None and cancel.is_set():
        return Capture("cancelled")
    try:
        process = subprocess.Popen(argv, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                   stdin=subprocess.DEVNULL, shell=False)
    except OSError as exc:
        return Capture("unavailable", error=str(exc).encode())
    buffers = {"out": bytearray(), "err": bytearray()}
    status = "ok"
    deadline = time.monotonic() + timeout
    try:
        with selectors.DefaultSelector() as selector:
            selector.register(process.stdout, selectors.EVENT_READ, "out")
            selector.register(process.stderr, selectors.EVENT_READ, "err")
            while selector.get_map():
                if cancel is not None and cancel.is_set():
                    status = "cancelled"
                    break
                if time.monotonic() >= deadline:
                    status = "timeout"
                    break
                ready = selector.select(min(0.2, max(0, deadline-time.monotonic())))
                for key, _ in ready:
                    data = os.read(key.fileobj.fileno(), 65536)
                    if not data:
                        selector.unregister(key.fileobj)
                        continue
                    room = max_bytes - sum(len(v) for v in buffers.values())
                    buffers[key.data].extend(data[:room])
                    if len(data) > room:
                        status = "truncated"
                        break
                if status != "ok":
                    break
            if process.poll() is None and status != "ok":
                process.kill()
            try:
                code = process.wait(timeout=max(0.1, deadline-time.monotonic()))
            except subprocess.TimeoutExpired:
                process.kill()
                code = process.wait()
                status = "timeout"
    finally:
        if process.poll() is None:
            process.kill()
            process.wait()
        process.stdout.close()
        process.stderr.close()
    if code != 0 and status == "ok":
        status = "error"
    return Capture(status, bytes(buffers["out"]), bytes(buffers["err"]), code)

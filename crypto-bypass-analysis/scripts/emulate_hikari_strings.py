#!/usr/bin/env python3
"""Concrete emulation of _HikariGlobalStringDecryption (0x100319700)."""
import struct, sys
from unicorn import *
from unicorn.x86_const import *

BIN = '/Users/deniallee/Desktop/apple-t2-research/full-decomp/inputs/MAIN'
BASE = 0x100000000

def load_image(path):
    data = bytearray(open(path, 'rb').read())
    magic = struct.unpack_from('<I', data, 0)[0]
    assert magic == 0xfeedfacf
    ncmds = struct.unpack_from('<I', data, 16)[0]
    off = 32
    segs = []
    for _ in range(ncmds):
        cmd, cmdsize = struct.unpack_from('<II', data, off)
        if cmd == 0x19:  # LC_SEGMENT_64
            name = data[off+8:off+24].rstrip(b'\0').decode()
            vmaddr, vmsize, fileoff, filesize = struct.unpack_from('<QQQQ', data, off+24)
            segs.append((name, vmaddr, vmsize, fileoff, filesize))
        off += cmdsize
    maxend = max(s[1] + s[2] for s in segs if s[0] != '__PAGEZERO')
    size = (maxend - BASE + 0xfff) & ~0xfff
    img = bytearray(size)
    for name, vm, vs, fo, fs in segs:
        if name == '__PAGEZERO':
            continue
        img[vm-BASE:vm-BASE+fs] = data[fo:fo+fs]
    return img, size

img, size = load_image(BIN)
print('image size', hex(size))
uc = Uc(UC_ARCH_X86, UC_MODE_64)
uc.mem_map(BASE, size)
uc.mem_write(BASE, bytes(img))
STACK = 0x700000000000
uc.mem_map(STACK, 0x200000)
uc.reg_write(UC_X86_REG_RSP, STACK + 0x180000)
uc.reg_write(UC_X86_REG_RBP, STACK + 0x180000 + 0x100)

count = [0]
def hook_code(uc, address, size, user_data):
    count[0] += 1
    if count[0] > 20000000:
        print('too many instructions at', hex(address)); uc.emu_stop()

uc.hook_add(UC_HOOK_CODE, hook_code)

def hook_invalid(uc, access, address, size, value, user_data):
    rip = uc.reg_read(UC_X86_REG_RIP)
    print('INVALID memory access', access, hex(address), size, 'rip', hex(rip))
    return False
uc.hook_add(UC_HOOK_MEM_INVALID, hook_invalid)

start = 0x100319700
try:
    uc.emu_start(start, 0, count=0)
except UcError as e:
    print('emulation stopped:', e, 'rip', hex(uc.reg_read(UC_X86_REG_RIP)), 'count', count[0])

print('instructions', count[0])
after = bytes(uc.mem_read(BASE, size))
# strings newly visible
import re
before = set(m.group().decode('latin1') for m in re.finditer(rb'[ -~]{6,}', bytes(img)))
new = []
for m in re.finditer(rb'[ -~]{6,}', after):
    s = m.group().decode('latin1')
    if s not in before and len(s) < 500:
        new.append((hex(BASE+m.start()), s))
print('new strings', len(new))
for a,s in new[:200]: print(a, repr(s))

open('/Users/deniallee/Desktop/apple-t2-research/full-decomp/flatten-work/deobf/main_after_strdec.bin','wb').write(after)

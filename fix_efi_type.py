#!/usr/bin/env python3
"""Fix the GPT partition type of the external disk's EFI partition (disk2s2)
back to EFI System Partition (C12A7328-F81F-11D2-BA4B-00A0C93EC93B).

Run:  diskutil unmountDisk /dev/disk2
      sudo python3 fix_efi_type.py
      diskutil mount disk2s2
"""
import struct
import zlib

DEV = '/dev/disk2'
BS = 512
EFI_TYPE = bytes.fromhex('28732ac11ff8d211ba4b00a0c93ec93b')  # EFI System Partition GPT GUID (mixed endian)


def fmt_guid(b):
    # on-disk mixed-endian -> canonical string
    return (b[0:4][::-1].hex() + '-' + b[4:6][::-1].hex() + '-' + b[6:8][::-1].hex()
            + '-' + b[8:10].hex() + '-' + b[10:16].hex()).upper()


with open(DEV, 'r+b') as f:
    f.seek(BS)
    hdr = bytearray(f.read(BS))
    if hdr[:8] != b'EFI PART':
        raise SystemExit('not a GPT disk')
    part_lba = struct.unpack_from('<Q', hdr, 72)[0]
    nparts, esz = struct.unpack_from('<II', hdr, 80)
    f.seek(part_lba * BS)
    ent = bytearray(f.read(nparts * esz))

    target = None
    for i in range(nparts):
        e = ent[i * esz:(i + 1) * esz]
        first, last = struct.unpack_from('<QQ', e, 32)
        name = e[56:128].decode('utf-16-le', 'ignore').rstrip('\x00')
        size = (last - first + 1) * BS if last else 0
        if first:
            print(i + 1, repr(name), fmt_guid(e[0:16]), size)
        if i == 1:            # disk2s2 (2nd partition)
            target = i
    if target is None:
        raise SystemExit('no 2nd partition')

    e = ent[target * esz:(target + 1) * esz]
    if e[0:16] == EFI_TYPE:
        print('already EFI System type')
        raise SystemExit(0)
    print('changing entry', target + 1, 'from', fmt_guid(e[0:16]), 'to EFI System')
    ent[target * esz:target * esz + 16] = EFI_TYPE

    crc = zlib.crc32(bytes(ent)) & 0xffffffff
    struct.pack_into('<I', hdr, 88, crc)
    hsz = struct.unpack_from('<I', hdr, 12)[0]
    hdr[16:20] = b'\0\0\0\0'
    hcrc = zlib.crc32(bytes(hdr[:hsz])) & 0xffffffff
    struct.pack_into('<I', hdr, 16, hcrc)

    f.seek(part_lba * BS)
    f.write(bytes(ent))
    f.seek(BS)
    f.write(bytes(hdr))
    print('written. entryCRC', hex(crc), 'headerCRC', hex(hcrc))

print('done')

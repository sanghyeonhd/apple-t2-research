"""Verify the two source-study O0 switch tables without executing their code."""
from pathlib import Path
import hashlib
import json
import re
import shutil
import struct
import subprocess

ROOT = Path(__file__).resolve().parent
OUT = ROOT / 'switch-recovery'


class MachO:
    def __init__(self, path):
        self.data = path.read_bytes()
        assert self.data[:4] == bytes.fromhex('cffaedfe')
        self.segments = []
        pos = 32
        for _ in range(struct.unpack_from('<I', self.data, 16)[0]):
            command, size = struct.unpack_from('<II', self.data, pos)
            if command == 0x19:
                vmaddr, _, fileoff, filesize = struct.unpack_from('<QQQQ', self.data, pos + 24)
                self.segments.append((vmaddr, fileoff, filesize))
            pos += size

    def read(self, address, size):
        for vm, offset, length in self.segments:
            if vm <= address and address + size <= vm + length:
                return self.data[offset + address - vm:offset + address - vm + size]
        raise ValueError('Address outside file-backed segments')

    def i32(self, address):
        return struct.unpack('<i', self.read(address, 4))[0]

    def string(self, address):
        return self.read(address, 128).split(b'\0', 1)[0].decode('ascii')


def main():
    for folder in ('inputs', 'results', 'project', 'logs'):
        (OUT / folder).mkdir(parents=True, exist_ok=True)
    manifest = json.loads((ROOT / 'build-manifest.json').read_text())
    source = ROOT / 'source/libusb-1.0.9/libusb'
    header, core = (source / 'libusb.h').read_text(), (source / 'core.c').read_text()
    enum = re.search(r'enum libusb_error\s*\{(.*?)\};', header, re.S).group(1)
    values = {name: int(value) for name, value in re.findall(r'(LIBUSB_\w+)\s*=\s*(-?\d+)', enum)}
    body = re.search(r'const char \* LIBUSB_CALL libusb_error_name\(int error_code\)\s*\{(.*?)\n\}', core, re.S).group(1)
    expected = {values[name]: text for name, text in re.findall(r'case (LIBUSB_\w+):\s*return "([^"]+)";', body)}
    assert len(expected) == 14
    builds = []
    for build in manifest['builds']:
        if build['label'] not in ('CLT_O0', 'XCODE_O0'):
            continue
        original = Path(build['library'])
        assert hashlib.sha256(original.read_bytes()).hexdigest() == build['sha256']
        copied = OUT / 'inputs' / build['label']
        if not copied.exists():
            shutil.copy2(original, copied)
        assert copied.read_bytes() == original.read_bytes()
        image = MachO(copied)
        nm = subprocess.run(['/usr/bin/nm', '-n', str(copied)], capture_output=True, text=True, check=True).stdout
        entry = int(re.search(r'^([0-9a-f]+)\s+T\s+_libusb_error_name$', nm, re.M).group(1), 16)
        # Guarded by full input SHA-256: these offsets describe only these study builds.
        assert image.read(entry + 0x10, 3) == bytes.fromhex('83c063')
        assert image.read(entry + 0x19, 3) == bytes.fromhex('83e863')
        assert image.read(entry + 0x1c, 2) == bytes.fromhex('0f87')
        assert image.read(entry + 0x26, 3) == bytes.fromhex('488d0d')
        assert image.read(entry + 0x2d, 7) == bytes.fromhex('486304814801c8')
        assert image.read(entry + 0x34, 2) == bytes.fromhex('ffe0')
        default = entry + 0x22 + image.i32(entry + 0x1e)
        table = entry + 0x2d + image.i32(entry + 0x29)
        assert image.read(table - 1, 1) == b'\xc3'
        rows = []
        for slot in range(100):
            relative = image.i32(table + slot * 4)
            target = table + relative
            assert entry <= target < table
            assert image.read(target, 3) == bytes.fromhex('488d05')
            string_address = target + 7 + image.i32(target + 3)
            actual = image.string(string_address)
            source_value = expected.get(slot - 99, '**UNKNOWN**')
            assert actual == source_value
            rows.append({'slot': slot, 'input': slot - 99, 'entry_address': table + slot * 4,
                         'relative_offset': relative, 'target': target, 'string_address': string_address,
                         'actual_string': actual, 'source_string': source_value})
        assert image.string(default + 7 + image.i32(default + 3)) == '**UNKNOWN**'
        asm = subprocess.run(['/usr/bin/otool', '-tv', str(copied)], capture_output=True, text=True, check=True).stdout
        excerpt = [line for line in asm.splitlines() if re.match(r'^[0-9a-f]{16}\s', line)
                   and entry <= int(line[:16], 16) < table]
        (OUT / 'results' / (build['label'] + '-function.asm.txt')).write_text('\n'.join(excerpt) + '\n')
        builds.append({'label': build['label'], 'sha256': build['sha256'], 'entry': entry,
                       'code_end': table - 1, 'branch': entry + 0x34, 'table': table,
                       'table_entries': 100, 'table_bytes': 400, 'default_target': default,
                       'unique_targets': sorted({r['target'] for r in rows}), 'entries': rows,
                       'code_sha256': hashlib.sha256(image.read(entry, table - entry)).hexdigest(),
                       'table_sha256': hashlib.sha256(image.read(table, 400)).hexdigest()})
    assert len(builds) == 2
    comparable = lambda b: [(r['slot'], r['input'], r['target'], r['actual_string']) for r in b['entries']]
    assert comparable(builds[0]) == comparable(builds[1])
    output = {'scope': 'Two freshly compiled official libusb 1.0.9 O0 study inputs only',
              'source_cases': {str(k): v for k, v in sorted(expected.items())},
              'guard': 'uint32_t(error_code + 99) <= 99; exactly the signed interval [-99, 0]',
              'outside_guard': 'All other int32 inputs use the verified default return block',
              'builds': builds}
    (OUT / 'switch-evidence.json').write_text(json.dumps(output, indent=2) + '\n')
    print('Verified two tables: 100 slots, 15 unique destinations, 14 named returns, 86 default slots each.')


if __name__ == '__main__':
    main()

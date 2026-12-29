"""Check library-family anchors without running the imported program."""
from pathlib import Path
import hashlib
import json
import re
import struct

ROOT = Path(__file__).resolve().parent
PARENT = ROOT.parent


def main():
    binary = (PARENT / 'inputs/D15').read_bytes()
    marker_names = sorted({x[:-1].decode() for x in re.findall(rb'\bLIBUSB_(?:SUCCESS|ERROR_[A-Z_]+)\x00', binary)})
    anchor_rows = json.loads((PARENT / 'results/D15-return-anchors.json').read_text())
    returned = {x['string_sha256'] for f in anchor_rows if f['function_index'] == 59 for x in f['constant_return_objects'] if x['kind'] == 'ascii_string'}
    matched = [s for s in marker_names if hashlib.sha256(s.encode()).hexdigest() in returned]
    fallback = [s for s in ['**UNKNOWN**', 'UNKNOWN'] if hashlib.sha256(s.encode()).hexdigest() in returned]
    metadata = json.loads((PARENT / 'metadata.json').read_text())['D15']
    function = metadata['functions'][60]
    start, length = function['file_offset'], function['end_exclusive'] - function['start']
    code = binary[start:start + length]
    locations = []
    for i in range(len(code) - 6):
        if code[i:i + 3] == bytes.fromhex('488d05'):
            locations.append(function['start'] + i + 7 + struct.unpack_from('<i', code, i + 3)[0])
    if len(locations) != 1:
        raise ValueError('Expected the previously verified one-address getter')

    def file_offset(address, size):
        section = next((s for s in metadata['sections'] if s['address'] <= address and address + size <= s['address'] + s['size']), None)
        if section is None:
            raise ValueError('Address outside recorded file section')
        return section['offset'] + address - section['address']

    def short_string(address):
        if not address:
            return None
        offset = file_offset(address, 1)
        end = binary.find(b'\0', offset, offset + 80)
        if end < 0:
            return None
        value = binary[offset:end]
        return value.decode('ascii') if all(32 <= b < 127 for b in value) else None

    offset = file_offset(locations[0], 24)
    major, minor, micro, nano, rc, describe = struct.unpack_from('<HHHHQQ', binary, offset)
    version = {'major': major, 'minor': minor, 'micro': micro, 'nano': nano, 'rc': short_string(rc), 'describe': short_string(describe),
               'source': 'Static data referenced by candidate 60; documented libusb_version layout; not runtime execution'}
    evidence = {'candidate_59_libusb_error_name_return_matches': matched, 'candidate_59_fallback_matches': fallback,
                'candidate_59_total_return_strings': len(returned), 'candidate_60_version_structure': version,
                'official_references': ['https://libusb.sourceforge.io/api-1.0/group__libusb__misc.html', 'https://libusb.sourceforge.io/api-1.0/structlibusb__version.html'],
                'limits': ['Library-family attribution, not exact source or an upstream commit proof', 'A stored version field can be modified and does not prove an unmodified release']}
    (ROOT / 'libusb-family-evidence.json').write_text(json.dumps(evidence, indent=2) + '\n')
    print(json.dumps({'named_error_returns': len(matched), 'fallback': fallback, 'embedded_version': version}, indent=2))


if __name__ == '__main__':
    main()

"""Search the installed application copies for the reviewed irecovery2 library routines."""
from pathlib import Path
from collections import Counter
import json
import struct

ROOT = Path(__file__).resolve().parent


def main():
    meta = json.loads((ROOT / 'metadata.json').read_text())
    inputs = json.loads((ROOT / 'inputs.json').read_text())
    signatures = [s for s in json.loads((ROOT / 'signatures/D15-signatures.json').read_text()) if s['contiguous_instructions']]
    prepared = [(s, bytes.fromhex(s['code_hex']), bytes.fromhex(s['mask_hex'])) for s in signatures]
    matches = []
    versions = []
    for item in inputs:
        bid = item['id']
        if bid == 'D15' or bid.startswith('REF_'):
            continue
        data = Path(item['source']).read_bytes()
        for i, f in enumerate(meta[bid]['functions']):
            span = f['end_exclusive'] - f['start']
            for sig, code, mask in prepared:
                if len(code) > span:
                    continue
                candidate = data[f['file_offset']:f['file_offset'] + len(code)]
                exact = candidate == code
                if not exact and (candidate[0] & mask[0]) != (code[0] & mask[0]):
                    continue
                masked = not exact and all((a & m) == (b & m) for a, b, m in zip(candidate, code, mask))
                if not (exact or masked):
                    continue
                row = {'id': bid, 'function_index': i, 'source_function': sig['name'], 'matched_bytes': len(code),
                       'match': 'exact_instruction_bytes' if exact else 'relocation_masked_candidate',
                       'short_pattern': len(code) < 32 or sig['instruction_count'] < 10}
                matches.append(row)
                if sig['name'] == 'libusb_get_version':
                    offsets = [j for j in range(len(candidate) - 6) if candidate[j:j+3] == bytes.fromhex('488d05')]
                    fields = None
                    if len(offsets) == 1:
                        j = offsets[0]
                        address = f['start'] + j + 7 + struct.unpack_from('<i', candidate, j + 3)[0]
                        section = next((s for s in meta[bid]['sections'] if s['offset'] and s['address'] <= address and address + 24 <= s['address'] + s['size']), None)
                        if section:
                            at = section['offset'] + address - section['address']
                            fields = list(struct.unpack_from('<HHHH', data, at))
                    versions.append({'id': bid, 'function_index': i, 'first_four_uint16_fields': fields,
                                     'matches_libusb_1_0_9_0_version_fields': fields == [1, 0, 9, 0]})
    summary = {'reviewed_D15_routines': 18, 'contiguous_D15_signatures_scanned': len(signatures),
               'installed_function_entries_scanned': sum(len(meta[i['id']]['functions']) for i in inputs if i['id'] != 'D15' and not i['id'].startswith('REF_')),
               'match_count': len(matches), 'non_short_matches': sum(not m['short_pattern'] for m in matches),
               'match_counts_by_pattern': dict(Counter(m['source_function'] for m in matches)),
               'version_return_candidates_checked': len(versions),
               'matching_version_objects': sum(v['matches_libusb_1_0_9_0_version_fields'] for v in versions)}
    (ROOT / 'historical-comparison.json').write_text(json.dumps({'summary': summary, 'matches': matches, 'version_object_checks': versions,
        'limits': ['One noncontiguous routine excluded from byte-pattern scanning',
                   'No match is not proof of absence under different compilers, inlining, or transformations',
                   'Short shared instruction idioms do not establish libusb inclusion']}, indent=2) + '\n')
    print(json.dumps(summary, indent=2))


if __name__ == '__main__':
    main()

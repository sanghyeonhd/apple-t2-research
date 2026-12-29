"""Independently validate the source/target reference-counter signature and callees."""
from pathlib import Path
import hashlib
import json
import struct

ROOT = Path(__file__).resolve().parent


def main():
    meta = json.loads((ROOT / 'metadata.json').read_text())
    stubs = json.loads((ROOT / 'import-stubs.json').read_text())
    inputs = {x['id']: Path(x['source']) for x in json.loads((ROOT / 'inputs.json').read_text())}
    signature = next(x for x in json.loads((ROOT / 'signatures/REF_O2-signatures.json').read_text()) if x['name'] == 'libusb_ref_device')
    reference = bytes.fromhex(signature['code_hex'])
    mask = bytes.fromhex(signature['mask_hex'])
    masked_ranges = []
    i = 0
    while i < len(mask):
        if mask[i] == 255:
            i += 1
            continue
        start = i
        while i < len(mask) and mask[i] != 255:
            i += 1
        masked_ranges.append((start, i))
    records = []
    for bid, start in [('D15', meta['D15']['functions'][25]['start']), ('REF_O2', signature['entry'])]:
        function = next(x for x in meta[bid]['functions'] if x['start'] == start)
        data = inputs[bid].read_bytes()
        code = data[function['file_offset']:function['file_offset'] + len(reference)]
        lookup = {x['address']: x['symbol'].lstrip('_') for x in stubs[bid]}
        calls = []
        for a, b in masked_ranges:
            assert b - a == 4 and code[a - 1] == 0xe8
            destination = start + b + struct.unpack_from('<i', code, a)[0]
            calls.append(lookup.get(destination, 'unresolved'))
        records.append({'id': bid, 'instruction_bytes': len(code), 'masked_instruction_bytes_match':
                        all((a & m) == (b & m) for a, b, m in zip(code, reference, mask)),
                        'masked_fields_are_only_two_rel32_calls': len(calls) == 2,
                        'resolved_call_sequence': calls, 'last_byte_is_ret': code[-1] == 0xc3,
                        'sha256_of_instruction_bytes': hashlib.sha256(code).hexdigest()})
    assert all(r['masked_instruction_bytes_match'] and r['masked_fields_are_only_two_rel32_calls'] and r['last_byte_is_ret'] for r in records)
    assert all(r['resolved_call_sequence'] == ['pthread_mutex_lock', 'pthread_mutex_unlock'] for r in records)
    output = {'function': 'libusb_ref_device', 'D15_function_index': 25, 'records': records,
              'interpretation': 'All 35 instruction bytes agree after relocating only the two direct calls; both callees independently resolve to the same pthread functions. Shared standard-library implementation strongly supported, not exact release attribution.'}
    (ROOT / 'ref-device-proof.json').write_text(json.dumps(output, indent=2) + '\n')
    print(json.dumps(output, indent=2))


if __name__ == '__main__':
    main()

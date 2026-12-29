"""Compare documented generic-library signatures against recorded function entries."""
from pathlib import Path
from collections import Counter
from difflib import SequenceMatcher
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parent


def read(path):
    return json.loads(path.read_text())


def cosine(a, b):
    keys = set(a) | set(b)
    aa = sum(a.get(k, 0) ** 2 for k in keys)
    bb = sum(b.get(k, 0) ** 2 for k in keys)
    return sum(a.get(k, 0) * b.get(k, 0) for k in keys) / (aa * bb) ** .5 if aa and bb else float(not aa and not bb)


def main():
    meta = read(ROOT / 'metadata.json')
    inputs = {r['id']: r for r in read(ROOT / 'inputs.json')}
    references = []
    for path in sorted((ROOT / 'signatures').glob('REF_*-signatures.json')):
        bid = path.name.split('-')[0]
        for row in read(path):
            if row['contiguous_instructions'] and row['instruction_count'] >= 3 and row['byte_length'] >= 6:
                code, mask = bytes.fromhex(row['code_hex']), bytes.fromhex(row['mask_hex'])
                references.append((bid, row, code, mask, bytes(a & b for a, b in zip(code, mask))))
    matches = []
    for bid, entry in inputs.items():
        if bid.startswith('REF_'):
            continue
        data = Path(entry['source']).read_bytes()
        for index, function in enumerate(meta[bid]['functions']):
            span = function['end_exclusive'] - function['start']
            offset = function['file_offset']
            for ref, signature, code, mask, masked_code in references:
                length = len(code)
                if length > span:
                    continue
                candidate = data[offset:offset + length]
                exact = candidate == code
                if not exact and (candidate[0] & mask[0]) != masked_code[0]:
                    continue
                masked = not exact and bytes(a & b for a, b in zip(candidate, mask)) == masked_code
                if exact or masked:
                    matches.append({'target_id': bid, 'function_index': index, 'reference_build': ref,
                                    'source_function': signature['name'], 'bytes': length, 'instructions': signature['instruction_count'],
                                    'fixed_bits': signature['fixed_bits'], 'metadata_span': span,
                                    'match': 'exact_instruction_bytes' if exact else 'relocation_masked_candidate',
                                    'short_pattern': length < 32 or signature['instruction_count'] < 10,
                                    'candidate_sha256': hashlib.sha256(candidate).hexdigest()})
    target = read(ROOT / 'results/D15-structure.json')['functions']
    ranked = {}
    for p in sorted((ROOT / 'results').glob('REF_*-structure.json')):
        for ref in read(p)['functions']:
            name = ref['reference_name']
            for candidate in target:
                sequence = SequenceMatcher(None, ref['operation_sequence'], candidate['operation_sequence'], autojunk=False).ratio()
                pcode = cosine(ref['raw_pcode_histogram'], candidate['raw_pcode_histogram'])
                cfg = ref['cfg_shape_sha256'] == candidate['cfg_shape_sha256']
                size = min(ref['instruction_count'], candidate['instruction_count']) / max(ref['instruction_count'], candidate['instruction_count'], 1)
                score = .35 * sequence + .30 * pcode + .20 * cfg + .15 * size
                row = {'target_function_index': candidate['function_index'], 'reference_build': p.name.split('-')[0],
                       'score': round(score, 6), 'same_cfg_shape': cfg, 'sequence_similarity': round(sequence, 6),
                       'pcode_cosine': round(pcode, 6), 'source_instructions': ref['instruction_count'], 'target_instructions': candidate['instruction_count']}
                key = (name, candidate['function_index'])
                if key not in ranked or ranked[key]['score'] < row['score']:
                    ranked[key] = row
    ranks = {name: sorted([r for (n, i), r in ranked.items() if n == name], key=lambda r: -r['score'])[:3]
             for name in sorted({n for n, i in ranked})}
    reference_bytes = (ROOT / 'build/O2/REF_O2').read_bytes()
    reference_meta = meta['REF_O2']
    cstrings = next(s for s in reference_meta['sections'] if s['name'] == '__cstring')
    strings = set(s.decode('ascii') for s in reference_bytes[cstrings['offset']:cstrings['offset'] + cstrings['size']].split(b'\0')
                  if len(s) >= 16 and all(32 <= x < 127 or x in (9, 10, 13) for x in s))
    markers = []
    for bid, entry in inputs.items():
        if bid.startswith('REF_'):
            continue
        data = Path(entry['source']).read_bytes()
        hits = sorted(s for s in strings if s.encode() + b'\0' in data)
        identifiers = sorted(set(s.decode() for s in re.findall(rb'\blibusb_[A-Za-z0-9_]+\b', data)))
        markers.append({'id': bid, 'long_reference_string_matches': hits, 'libusb_identifiers': identifiers})
    summary = {'reference_signature_count': len(references), 'source_functions_with_rankings': len(ranks),
               'scanned_function_entries': {bid: len(meta[bid]['functions']) for bid in inputs if not bid.startswith('REF_')},
               'match_pairs_by_target': dict(Counter(r['target_id'] for r in matches)),
               'long_reference_strings': len(strings)}
    output = {'summary': summary, 'signature_matches': matches, 'structural_rankings_D15': ranks,
              'literal_marker_results': markers,
              'limits': ['Entry-aligned signature matches need full-function and reference-object validation',
                         'Short patterns and masked addresses do not establish library provenance',
                         'Rankings are prioritization heuristics, not probabilities',
                         'Current compiler and four optimization configurations do not cover all historical code generation']}
    (ROOT / 'comparison.json').write_text(json.dumps(output, indent=2) + '\n')
    print(json.dumps(summary, indent=2))
    for name, rows in ranks.items():
        print(name, rows[0])


if __name__ == '__main__':
    main()

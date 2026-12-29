"""Summarize bounded structural comparison and verify the three original inputs."""
from pathlib import Path
import hashlib
import json

ROOT = Path(__file__).resolve().parent
WORKSPACE = ROOT.parent.parent


def read(path):
    return json.loads(path.read_text())


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    structural = {bid: read(ROOT / 'results' / f'{bid}-structure.json')['functions'] for bid in ['D15', 'F03', 'U05']}
    semantics = {bid: read(ROOT / 'results' / f'{bid}-semantic.json') for bid in structural}
    anchors = {bid: read(ROOT / 'results' / f'{bid}-return-anchors.json') for bid in structural}
    error_hashes = {}
    for bid, rows in anchors.items():
        row = next(x for x in rows if (bid == 'D15' and x['function_index'] == 59) or x.get('reference_name') == 'irecv_strerror')
        error_hashes[bid] = {x['string_sha256'] for x in row['constant_return_objects'] if x['kind'] == 'ascii_string'}
    ranking = read(ROOT / 'rankings.json')
    calibration = ranking['calibration_same_named_reference_pairs']
    manifest = {x['id']: x for x in read(WORKSPACE / 'ghidra-audit/manifest.json')['files']}
    app = Path('/Applications/Checkm8.info [iCloud Bypass MacOS T2].app')
    originals = {'D15': WORKSPACE / 'checkm8-real/t8012-DTS/resources/bin/irecovery2',
                 'F03': app / manifest['F03']['bundle_path'], 'U05': app / manifest['U05']['bundle_path']}
    integrity = []
    for row in read(ROOT / 'inputs.json'):
        bid = row['id']
        integrity.append({'id': bid, 'original_sha256': digest(originals[bid]),
                          'all_copies_and_original_match': digest(originals[bid]) == digest(Path(row['source_copy'])) == digest(Path(row['analysis_copy'])) == row['sha256']})
    summary = {
        'target_functions_structurally_fingerprinted': len(structural['D15']),
        'diagnostic_reference_functions_per_library': {'F03': len(structural['F03']), 'U05': len(structural['U05'])},
        'same_named_reference_pairs_with_equal_cfg_fingerprint': sum(x['same_cfg_shape'] for x in calibration),
        'same_named_reference_pairs_with_different_cfg_fingerprint': sum(not x['same_cfg_shape'] for x in calibration),
        'target_candidates_semantically_checked': len(semantics['D15']),
        'decompiler_returned_results': {bid: sum(x['completed'] for x in rows) for bid, rows in semantics.items()},
        'warning_flag_counts': {bid: sum(x.get('warning_present', False) for x in rows) for bid, rows in semantics.items()},
        'target_candidates_with_bad_instruction_or_unrecovered_switch_flag': [x['function_index'] for x in semantics['D15'] if x.get('bad_instruction_or_unrecovered_switch', False)],
        'error_return_string_counts': {bid: len(hashes) for bid, hashes in error_hashes.items()},
        'reference_error_string_intersection': len(error_hashes['F03'] & error_hashes['U05']),
        'target_error_string_intersections': {bid: len(error_hashes['D15'] & error_hashes[bid]) for bid in ['F03', 'U05']},
        'new_library_reuse_confirmations': 0,
        'all_original_inputs_unchanged': all(x['all_copies_and_original_match'] for x in integrity),
    }
    output = {'summary': summary, 'build_metadata': read(ROOT / 'build-metadata.json'), 'input_integrity': integrity,
              'interpretation': 'General getter and error-selector shapes occur, but no new attributable libirecovery implementation reuse is established in this bounded comparison.',
              'limitations': ['Eight diagnostic/lookup reference functions per library, not all libirecovery functions',
                              'Rankings and CFG hashes are not semantic equivalence proofs',
                              'Build metadata does not establish compiler flags or an exact upstream release',
                              'Warnings and incomplete switch recovery limit some candidate results',
                              'Negative findings do not prove the absence of shared ancestry or modified code']}
    (ROOT / 'summary.json').write_text(json.dumps(output, indent=2) + '\n')
    print(json.dumps(summary, indent=2))
    assert summary['all_original_inputs_unchanged']


if __name__ == '__main__':
    main()

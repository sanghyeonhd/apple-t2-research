"""Validate the bounded recheck and distinguish coarse matches from attribution."""
from pathlib import Path
from collections import Counter
import hashlib
import json

ROOT = Path(__file__).resolve().parent
BASE = ROOT.parent
WORKSPACE = BASE.parent.parent
IDS = ('D15', 'F03', 'U05')


def read(path):
    return json.loads(path.read_text())


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def warning_counts(rows):
    comments = [w for r in rows for w in r.get('warning_comments', [])]
    return {'contexts_with_warnings': sum(bool(r.get('warning_comments')) for r in rows),
            'global_overlap_comments': sum('overlap smaller symbols' in w for w in comments),
            'unrecovered_jumptable_comments': sum('Could not recover jumptable' in w for w in comments),
            'indirect_jump_as_call_comments': sum('Treating indirect jump as call' in w for w in comments),
            'nonreturn_notices': sum('Subroutine does not return' in w for w in comments)}


def fingerprint(row):
    fields = ('high_pcode_histogram', 'return_shapes', 'modeled_global_copy_outputs',
              'recognized_standard_calls', 'high_cfg_blocks')
    return json.dumps({k: row.get(k) for k in fields}, sort_keys=True)


def main():
    before = {bid: read(ROOT / f'results/before/{bid}-warnings.json') for bid in IDS}
    after = {bid: read(ROOT / f'results/rechecked/{bid}-semantic.json') for bid in IDS}
    corrections = {bid: read(ROOT / f'results/{bid}-annotations.json') for bid in IDS}
    indexed = read(ROOT / 'results/D15-indexed-widths.json')
    tails = read(ROOT / 'results/D15-wrapper-tails.json')
    family = read(ROOT / 'libusb-family-evidence.json')
    comparisons = []
    for bid in ('F03', 'U05'):
        for target in after['D15']:
            for reference in after[bid]:
                if fingerprint(target) == fingerprint(reference):
                    comparisons.append({'target_function_index': target['function_index'],
                                        'reference_file': bid, 'reference_name': reference['reference_name'],
                                        'interpretation': 'Coarse feature equality only; compare return-object content and library-family evidence before attribution'})
    reference_pairs = []
    for left in after['F03']:
        right = next(r for r in after['U05'] if r['reference_name'] == left['reference_name'])
        reference_pairs.append({'reference_name': left['reference_name'], 'same_coarse_features': fingerprint(left) == fingerprint(right)})
    manifest = {x['id']: x for x in read(WORKSPACE / 'ghidra-audit/manifest.json')['files']}
    app = Path('/Applications/Checkm8.info [iCloud Bypass MacOS T2].app')
    originals = {'D15': WORKSPACE / 'checkm8-real/t8012-DTS/resources/bin/irecovery2',
                 'F03': app / manifest['F03']['bundle_path'], 'U05': app / manifest['U05']['bundle_path']}
    integrity = []
    for item in read(BASE / 'inputs.json'):
        paths = [originals[item['id']], Path(item['source_copy']), Path(item['analysis_copy'])]
        integrity.append({'id': item['id'], 'original_path': str(paths[0]),
                          'sha256': digest(paths[0]),
                          'original_and_copies_match_recorded_sha256': all(digest(p) == item['sha256'] for p in paths)})
    totals_before = sum((Counter(warning_counts(rows)) for rows in before.values()), Counter())
    totals_after = sum((Counter(warning_counts(rows)) for rows in after.values()), Counter())
    summary = {'rechecked_contexts': {bid: len(rows) for bid, rows in after.items()},
               'completed_contexts': sum(r['completed'] for rows in after.values() for r in rows),
               'contexts_within_recorded_boundaries': sum(r['body_within_metadata_boundary'] for rows in after.values() for r in rows),
               'before_warning_counts': {k: totals_before[k] for k in warning_counts([])},
               'after_warning_counts': {k: totals_after[k] for k in warning_counts([])},
               'bad_instruction_or_unrecovered_switch_count': sum(r['bad_instruction_or_unrecovered_switch'] for rows in after.values() for r in rows),
               'linked_import_thunks': {bid: len(corrections[bid]['import_thunks']) for bid in IDS},
               'direct_access_width_annotations': sum('applied_type' in r for c in corrections.values() for r in c['data_width_evidence']),
               'indexed_access_width_annotations': sum('applied_type' in r for r in indexed),
               'computed_wrapper_tail_annotations': sum(r['computed_tail_annotations'] for r in tails),
               'all_originals_and_copies_unchanged': all(r['original_and_copies_match_recorded_sha256'] for r in integrity)}
    output = {'summary': summary, 'coarse_feature_matches': comparisons,
              'reference_pair_calibration': reference_pairs,
              'remaining_warning_contexts': [{'file': bid, 'function_index': r['function_index'], 'comments': r['warning_comments'],
                                              'recognized_standard_calls': r['recognized_standard_calls']}
                                             for bid, rows in after.items() for r in rows if r['warning_comments']],
              'library_family_evidence': family, 'input_integrity': integrity,
              'analyst_conclusion': 'No additional attributable libirecovery reuse confirmed in these 18 target candidates against 8 diagnostic/query APIs per reference file; candidates 59 and 60 have strong libusb-family evidence.',
              'limits': ['No whole-program semantic equivalence proof',
                         'Coarse feature equality does not establish identical code or source provenance',
                         'Absence of a confirmed match is not proof of independent ancestry',
                         'Embedded version 1.0.9 does not establish an unmodified official release',
                         'Nonreturn notices are expected annotations, not hidden or suppressed failures']}
    (ROOT / 'summary.json').write_text(json.dumps(output, ensure_ascii=False, indent=2) + '\n')
    print(json.dumps(summary, indent=2))
    print('Coarse matches:', json.dumps(comparisons))
    assert summary['completed_contexts'] == 34
    assert summary['contexts_within_recorded_boundaries'] == 34
    assert summary['bad_instruction_or_unrecovered_switch_count'] == 0
    assert totals_after['global_overlap_comments'] == 0
    assert summary['all_originals_and_copies_unchanged']


if __name__ == '__main__':
    main()

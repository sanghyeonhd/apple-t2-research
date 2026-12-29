"""Validate and aggregate this study's own builds, IR and decompiler observations."""
from collections import Counter
from pathlib import Path
import csv
import hashlib
import json

ROOT = Path(__file__).resolve().parent
OPTIONS = ('O0', 'O1', 'O2', 'O3', 'Os', 'Oz', 'O2_NOINLINE')


def read(relative):
    return json.loads((ROOT / relative).read_text())


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def event_counts(build):
    return Counter((r['caller'], r['callee']) for r in build['all_unit_inline_events'])


def main():
    manifest, sources = read('build-manifest.json'), read('source-manifest.json')
    ir, verified, source_types = read('results/ir-comparison.json'), read('results/source-verification.json'), read('results/source-types.json')
    assert len(manifest['builds']) == 14
    assert all(r['equal'] for r in verified['files'])
    for item in sources['files']:
        assert sha(ROOT / 'source/libusb-1.0.9' / item['relative']) == item['sha256']
        assert sha(Path(sources['source']) / item['relative']) == item['sha256']
    for b in manifest['builds']:
        assert sha(Path(b['library'])) == b['sha256']
        assert all(c['exit_code'] == 0 for c in b['commands'])
    types = {b['label']: read('results/' + b['label'] + '-types.json') for b in manifest['builds']}
    rows, type_rows, warnings = [], [], []
    for b in manifest['builds']:
        label = b['label']
        data = ir['builds'][label]
        current = types[label]['baseline']
        assert len(current) == 8 and all(r['completed'] for r in current)
        assert set(r['function'] for r in current) == set(manifest['studied_functions'])
        rows.append({'build': label, 'compiler': b['compiler'], 'optimization': b['optimization'],
                     'object_text_bytes': data['total_text_bytes'],
                     'inline_events': data['all_unit_inline_event_count']})
        for t in current:
            f = data['functions'][t['function']]
            assert f and f['edges'] == len(f['cfg_edges'])
            if t['warnings']:
                warnings.append({'build': label, 'function': t['function'], 'warnings': t['warnings'],
                                 'cfg_comparison_eligible': False})
            type_rows.append({'build': label, 'function': t['function'],
                              'ir_blocks': f['basic_blocks'], 'ir_edges': f['edges'],
                              'ir_instructions': f['instructions'],
                              'decompiler_blocks': int(t['decompiled_basic_blocks']),
                              'decompiler_cfg_usable': not bool(t['warnings']),
                              'inferred_signature': t['inferred_signature'],
                              'warnings': ' | '.join(t['warnings'])})
    control = types['CLT_O2']['source_prototypes_supplied']
    assert len(control) == 8 and all(r['completed'] and not r['warnings'] for r in control)
    a, b = event_counts(ir['builds']['CLT_Os']), event_counts(ir['builds']['XCODE_Os'])
    differences = {'XCODE_extra': [{'caller': k[0], 'callee': k[1], 'count': v} for k, v in (b-a).items()],
                   'CLT_extra': [{'caller': k[0], 'callee': k[1], 'count': v} for k, v in (a-b).items()]}
    summary = {'scope': 'Official libusb 1.0.9 source and these freshly built laboratory files only',
               'validation': {'builds': len(rows), 'source_copy_files_unchanged': len(sources['files']),
                              'original_source_files_unchanged': len(sources['files']),
                              'official_reference_files_equal': len(verified['files']),
                              'compiled_input_hashes_unchanged': len(rows),
                              'baseline_function_build_contexts': len(type_rows),
                              'baseline_decompile_completed': len(type_rows),
                              'baseline_contexts_with_warnings': len(warnings),
                              'source_type_control_contexts': len(control),
                              'source_type_control_contexts_with_warnings': 0,
                              'runtime_device_tests': 0},
               'builds': rows, 'compiler_comparisons': ir['compiler_comparisons'],
               'Os_inline_event_differences': differences, 'warnings': warnings,
               'source_types': source_types, 'function_observations': type_rows,
               'source_type_control': control}
    recovery_file = ROOT / 'switch-recovery/validation.json'
    if recovery_file.exists():
        recovery = json.loads(recovery_file.read_text())
        hashes = {b['label']: b['sha256'] for b in manifest['builds']}
        assert all(r['input_sha256'] == hashes[r['build']] for r in recovery['builds'])
        summary['switch_recovery_followup'] = {
            'details': 'switch-recovery/validation.json',
            'reconstruction_failure_contexts': recovery['reconstruction_failure_contexts'],
            'manual_annotation_contexts': recovery['manual_annotation_contexts'],
            'source_validated_repaired_cfgs': len(recovery['builds']),
            'total_cfg_usable_contexts_with_manual_provenance': recovery['total_cfg_usable_contexts_with_manual_provenance'],
            'note': 'Original baseline observations and their warnings are preserved. Repaired results retain manual-override provenance.'}
    (ROOT / 'results/summary.json').write_text(json.dumps(summary, indent=2, ensure_ascii=False) + '\n')
    for name, data in (('build-summary.csv', rows), ('function-observations.csv', type_rows)):
        with (ROOT / 'results' / name).open('w', newline='') as out:
            writer = csv.DictWriter(out, fieldnames=list(data[0]))
            writer.writeheader()
            writer.writerows(data)
    print(json.dumps(summary['validation'], indent=2))
    print('Os extra events:', json.dumps(differences))


if __name__ == '__main__':
    main()

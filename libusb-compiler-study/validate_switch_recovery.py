"""Cross-check source, raw switch entries, recovered CFG and inferred declarations."""
from pathlib import Path
import csv
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parent
OUT = ROOT / 'switch-recovery'
MANUAL_NOTICE = '/* WARNING: Switch is manually overridden */'


def read(path):
    return json.loads(path.read_text())


def ir_graph(label):
    text = (ROOT / 'build' / label / 'core.ll').read_text()
    globals_ = dict(re.findall(r'^@([\w.]+) = [^\n]*?c"([^"\n]*)"', text, re.M))
    body = re.search(r'^define [^\n]*@libusb_error_name\([^\n]*\{\n(.*?)^\}', text, re.M | re.S).group(1)
    parts = re.split(r'(?m)^(\w+):[^\n]*\n', body)
    blocks = {'entry': parts[0], **dict(zip(parts[1::2], parts[2::2]))}
    names = {}
    edges = set()
    for label_, content in blocks.items():
        constant = re.search(r'store ptr @([\w.]+)', content)
        if constant:
            names[label_] = 'return:' + globals_[constant.group(1)].replace('\\00', '')
        elif 'switch i32' in content:
            names[label_] = 'switch'
        else:
            assert re.search(r'\bret ptr\b', content)
            names[label_] = 'join'
        for target in re.findall(r'label %(\w+)', content):
            edges.add((label_, target))
    semantic_edges = {(names[a], names[b]) for a, b in edges}
    return set(names.values()), semantic_edges


def main():
    evidence = read(OUT / 'switch-evidence.json')
    expected = {int(k): v for k, v in evidence['source_cases'].items()}
    source_types = {r['function']: r['signature_type'] for r in read(ROOT / 'results/source-types.json')}
    report, case_rows, type_rows = [], [], []
    for build in evidence['builds']:
        label = build['label']
        for path in (ROOT / 'inputs' / label, OUT / 'inputs' / label):
            assert hashlib.sha256(path.read_bytes()).hexdigest() == build['sha256']
        result = read(OUT / 'results' / label / 'recovery.json')
        stages = {r['stage']: r for r in result['stages']}
        recovered = stages['verified_switch_override']
        assert recovered['completed'] and recovered['warnings'] == [MANUAL_NOTICE]
        assert len(stages['baseline']['warnings']) == 2
        assert stages['limit_4096_only']['warnings'] == stages['baseline']['warnings']
        assert stages['table_body_and_flow_refs']['warnings'] == stages['baseline']['warnings']
        assert len(recovered['jump_tables']) == 1
        table = recovered['jump_tables'][0]
        actual = {i: int(addr, 16) for i, addr in zip(table['labels'], table['destinations'])}
        assert set(actual) == set(range(100))
        for row in build['entries']:
            assert actual[row['slot']] == row['target']
            assert row['actual_string'] == expected.get(row['input'], '**UNKNOWN**')
            case_rows.append({'build': label, 'input': row['input'], 'slot': row['slot'],
                              'recovered_target': hex(actual[row['slot']]),
                              'source_return': row['source_string'], 'binary_return': row['actual_string'],
                              'match': True})
        # Verify the displayed C, not just the table metadata. This is a bounded static parser.
        for stage in ('verified_switch_override', 'source_prototype_control'):
            code = (OUT / 'results' / label / stage / 'libusb_error_name.c').read_text()
            cases = {int(n, 0)-99: value for n, value in re.findall(
                r'case (0x[0-9a-f]+|\d+):\s*\w+ = "([^"]+)";', code)}
            assert cases == expected
            assert re.search(r'default:\s*goto (\w+);', code)
            default_label = re.search(r'default:\s*goto (\w+);', code).group(1)
            assert re.search(re.escape(default_label) + r':\s*\w+ = "\*\*UNKNOWN\*\*";', code)
            assert '(code *)' not in code
        cfg = recovered['cfg']
        start_to_block = {int(b['start'],16): b for b in cfg}
        guard = start_to_block[build['entry']]
        dispatch = next(b for b in cfg if int(b['stop'],16) == build['branch'])
        default = start_to_block[build['default_target']]
        assert set(guard['successors']) == {dispatch['index'],default['index']}
        targets = {row['target']: row['actual_string'] for row in build['entries']}
        names = {}
        for b in cfg:
            start = int(b['start'],16)
            if b['index'] == guard['index']:
                names[b['index']] = 'guard'
            elif b['index'] == dispatch['index']:
                names[b['index']] = 'switch'
            elif start in targets:
                names[b['index']] = 'return:' + targets[start]
            else:
                assert not b['successors']
                names[b['index']] = 'join'
        assert len(names) == 18
        # Source-level switch includes the range rejection implicitly. Remove only that proven guard.
        normalized_nodes = set(names.values()) - {'guard'}
        normalized_edges = {(names[b['index']],names[t]) for b in cfg for t in b['successors']
                            if names[b['index']] != 'guard'}
        reference_nodes, reference_edges = ir_graph(label)
        assert (normalized_nodes,normalized_edges) == (reference_nodes,reference_edges)
        baseline = {r['function']: r for r in read(ROOT / 'results' / (label+'-types.json'))['baseline']}
        assert len(result['rechecked_functions']) == 8
        for function in result['rechecked_functions']:
            name = function['function'].lstrip('_')
            old = baseline[name]
            assert function['completed']
            assert old['inferred_signature'] == function['signature']
            if name != 'libusb_error_name':
                assert not function['warnings']
                assert function['basic_blocks'] == old['decompiled_basic_blocks']
            type_rows.append({'build':label,'function':name,'source_type':source_types[name],
                              'baseline_signature':old['inferred_signature'],
                              'rechecked_signature':function['signature'],
                              'signature_unchanged':True,
                              'baseline_blocks':int(old['decompiled_basic_blocks']),
                              'rechecked_blocks':function['basic_blocks']})
        report.append({'build':label,'input_sha256':build['sha256'],
                       'baseline_blocks':stages['baseline']['basic_blocks'],'baseline_edges':stages['baseline']['edges'],
                       'recovered_blocks':recovered['basic_blocks'],'recovered_edges':recovered['edges'],
                       'normalized_blocks':len(normalized_nodes),'normalized_edges':len(normalized_edges),
                       'source_ir_graph_equal_after_guard_normalization':True,
                       'table_labels_and_targets_checked':100,'source_case_returns_checked':14,
                       'table_default_entries_checked':86,'reconstruction_failures':0,
                       'remaining_annotation_notice':MANUAL_NOTICE,
                       'inferred_signature':recovered['signature'],
                       'const_return_qualifier_recovered':False,
                       'normalization_rule':'Fold the verified unsigned range guard into the source switch default semantics',
                       'normalized_cfg_edges':[list(edge) for edge in sorted(normalized_edges)]})
    source_manifest = read(ROOT / 'source-manifest.json')
    for file in source_manifest['files']:
        for source in (ROOT/'source/libusb-1.0.9',Path(source_manifest['source'])):
            assert hashlib.sha256((source/file['relative']).read_bytes()).hexdigest() == file['sha256']
    output = {'builds':report,'verified_table_slots_total':len(case_rows),'rechecked_function_contexts':len(type_rows),
              'input_files_unchanged':2,'original_and_copied_source_files_unchanged':len(source_manifest['files']),
              'reconstruction_failure_contexts':0,'manual_annotation_contexts':2,
              'automatic_warning_free_contexts_from_original_study':110,
              'total_cfg_usable_contexts_with_manual_provenance':112,
              'limits':['Static source/table/CFG checks, no native execution.',
                        'Unsigned 32-bit range partition covers inputs outside the 100 slots by the default block.',
                        'The two repaired CFGs require explicit, byte-verified destination annotations.',
                        'Source const qualifiers and enum spelling are not automatically recovered.']}
    (OUT/'validation.json').write_text(json.dumps(output,indent=2)+'\n')
    for filename,rows in (('table-source-check.csv',case_rows),('type-revalidation.csv',type_rows)):
        with (OUT/filename).open('w',newline='') as f:
            writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)
    with (ROOT/'results/function-observations.csv').open() as f:
        merged=list(csv.DictReader(f))
    repairs={row['build']:row for row in report}
    for row in merged:
        row['baseline_decompiler_blocks']=row['decompiler_blocks']
        row['baseline_warnings']=row['warnings']
        row['cfg_evidence']='automatic_no_warning'
        if row['build'] in repairs and row['function']=='libusb_error_name':
            row['decompiler_blocks']=repairs[row['build']]['recovered_blocks']
            row['decompiler_cfg_usable']=True
            row['warnings']=MANUAL_NOTICE
            row['cfg_evidence']='manually_bounded_and_source_validated'
    with (ROOT/'results/function-observations-recovered.csv').open('w',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=list(merged[0]));writer.writeheader();writer.writerows(merged)
    print(json.dumps({k:v for k,v in output.items() if k not in ('builds','limits')},indent=2))


if __name__=='__main__':
    main()

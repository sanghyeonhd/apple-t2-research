"""Rank aggregate CFG and operation similarity; scores are not probabilities."""
from pathlib import Path
import difflib
import json
import math

ROOT = Path(__file__).resolve().parent


def read(bid):
    return json.loads((ROOT / 'results' / f'{bid}-structure.json').read_text())['functions']


def cosine(a, b):
    keys = set(a) | set(b)
    num = sum(a.get(k, 0) * b.get(k, 0) for k in keys)
    denom = math.sqrt(sum(x*x for x in a.values()) * sum(x*x for x in b.values()))
    return num / denom if denom else 0


def compare(a, b):
    graph = a['cfg_shape_sha256'] == b['cfg_shape_sha256']
    ratio = min(a['instruction_count'], b['instruction_count']) / max(a['instruction_count'], b['instruction_count'], 1)
    seq = difflib.SequenceMatcher(None, a['operation_sequence'], b['operation_sequence'], autojunk=False).ratio()
    pcode = cosine(a['raw_pcode_histogram'], b['raw_pcode_histogram'])
    classes = cosine(a['operation_classes'], b['operation_classes'])
    score = 0.25 * graph + 0.30 * seq + 0.25 * pcode + 0.10 * classes + 0.10 * ratio
    return {'ranking_score': round(score, 6), 'same_cfg_shape': graph, 'instruction_count_ratio': round(ratio, 6),
            'operation_sequence_ratio': round(seq, 6), 'pcode_histogram_cosine': round(pcode, 6),
            'operation_class_cosine': round(classes, 6)}


def main():
    target = read('D15')
    refs = {bid: read(bid) for bid in ['F03', 'U05']}
    calibration = []
    b = {x['reference_name']: x for x in refs['U05']}
    for a in refs['F03']:
        calibration.append({'name': a['reference_name'], **compare(a, b[a['reference_name']]),
                            'F03_blocks': a['blocks'], 'U05_blocks': b[a['reference_name']]['blocks']})
    rankings = []
    for bid, functions in refs.items():
        for reference in functions:
            rows = []
            for candidate in target:
                rows.append({'target_index': candidate['function_index'], 'target_entry': candidate['entry'],
                             'target_blocks': candidate['blocks'], 'target_instruction_count': candidate['instruction_count'],
                             'target_computed_transfers': candidate['computed_transfers'], **compare(reference, candidate)})
            rows.sort(key=lambda x: x['ranking_score'], reverse=True)
            rankings.append({'reference_id': bid, 'reference_name': reference['reference_name'],
                             'reference_blocks': reference['blocks'], 'reference_instruction_count': reference['instruction_count'],
                             'top_candidates': rows[:5]})
    output = {'calibration_same_named_reference_pairs': calibration, 'rankings': rankings,
              'limitations': ['Ranking scores are heuristic ordering, not identity probabilities',
                              'Tiny wrappers and getters share common shapes',
                              'Computed branches can make a recovered CFG incomplete',
                              'Version/compiler differences may change CFG topology']}
    (ROOT / 'rankings.json').write_text(json.dumps(output, indent=2) + '\n')
    print('Known-name reference calibration')
    for x in calibration: print(x['name'], x['ranking_score'], x['same_cfg_shape'])
    print('Candidate rankings')
    for x in rankings:
        print(x['reference_id'], x['reference_name'], [(r['target_index'], r['ranking_score'], r['target_blocks'], r['target_instruction_count']) for r in x['top_candidates'][:3]])


if __name__ == '__main__':
    main()

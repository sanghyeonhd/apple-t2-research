from pathlib import Path
from datetime import datetime
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parent
manifest = json.loads((ROOT / 'manifest.json').read_text())
installation = json.loads((ROOT / 'installation.json').read_text())
log_names = ['main-analysis-console.log', 'libraries-analysis-console.log',
             'main-focused-console.log', 'libraries-focused-console.log']
logs = {name: (ROOT / 'logs' / name).read_text(errors='replace') for name in log_names}
rows = []
for item in manifest['files']:
    file_id = item['id']
    path = ROOT / 'results' / (file_id + '.json')
    result = json.loads(path.read_text())
    assert result['program'] == file_id
    assert result['decompiler_opened']
    assert result['decompiled_success'] <= result['reviewed_function_count']
    origin = next((name for name in reversed(log_names)
                   if f'PRIVACY_RESULT {file_id} ' in logs[name]), None)
    assert origin is not None, file_id
    related = [line for line in logs[origin].splitlines()
               if re.search(r'/' + re.escape(file_id) + r'(?:\s|$)', line)]
    analysis_status = 'not_confirmed'
    if any('Analysis succeeded for file:' in line for line in related):
        analysis_status = 'completed_with_selected_options'
    if any('Analysis timed out' in line for line in related):
        analysis_status = 'partial_timeout'
    if file_id == 'MAIN':
        assert result['reviewed_function_count'] > 0
    found_calls = {}
    constants = []
    for function in result['reviewed_functions']:
        for api, count in function.get('decompiled_api_calls', {}).items():
            found_calls[api] = found_calls.get(api, 0) + count
        for entry in function.get('selected_constant_arguments', []):
            constants.append({'function_id': function['id'], **entry})
    markers_path = ROOT / 'markers' / (file_id + '-markers.json')
    markers = json.loads(markers_path.read_text()) if markers_path.exists() else None
    rows.append({**item, 'ghidra_functions': result['functions'],
                 'ghidra_thunks': result['thunks'],
                 'selected_functions': result['reviewed_function_count'],
                 'decompiled_success': result['decompiled_success'],
                 'matched_standard_apis': result['matched_standard_apis'],
                 'decompiled_api_call_counts': found_calls,
                 'selected_constants': constants,
                 'url_host_literals': result['url_host_literals'],
                 'analysis_status': analysis_status,
                 'analysis_log': 'ghidra-audit/logs/' + origin,
                 'result_sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
                 'markers': markers})
summary = {
    'generated_at': datetime.now().astimezone().isoformat(),
    'tool': installation,
    'input_file_count': len(rows),
    'ghidra_function_count_including_thunks': sum(row['ghidra_functions'] for row in rows),
    'selected_function_count': sum(row['selected_functions'] for row in rows),
    'successfully_decompiled_function_count': sum(row['decompiled_success'] for row in rows),
    'files': rows,
    'script_sha256': {path.name: hashlib.sha256(path.read_bytes()).hexdigest()
                      for path in sorted((ROOT / 'scripts').glob('*.java'))},
    'scope': ['Static analysis of installed host application copies',
              'No target execution or product-server communication',
              'No authentication, activation, or exploit-flow reconstruction',
              'No full decompiled C export',
              'API presence and string indicators do not establish actual transmission']
}
(ROOT / 'summary.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n')
print(json.dumps({key: summary[key] for key in ['input_file_count',
      'ghidra_function_count_including_thunks', 'selected_function_count',
      'successfully_decompiled_function_count']}, ensure_ascii=False))
for row in rows:
    print(row['id'], row['analysis_status'], row['selected_functions'], row['decompiled_success'])

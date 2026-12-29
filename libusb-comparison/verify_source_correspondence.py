"""Cross-check source-defined error mapping, reviewed correspondences and input integrity."""
from pathlib import Path
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parent
WORKSPACE = ROOT.parent


def read(path):
    return json.loads(path.read_text())


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    source = ROOT / 'source/libusb-1.0.9/libusb'
    core = (source / 'core.c').read_text()
    header = (source / 'libusb.h').read_text()
    values = {name: int(value) for name, value in re.findall(r'\b(LIBUSB_(?:SUCCESS|ERROR_[A-Z_]+))\s*=\s*(-?\d+)', header)}
    body = core[core.index('libusb_error_name(int error_code)'):core.index('libusb_get_version(void)')]
    source_map = {values[name]: label for name, label in re.findall(r'case\s+(LIBUSB_\w+)\s*:\s*return\s+"([^"]+)"', body)}
    target_detail = read(ROOT / 'detail/D15.json')
    error = next(r for r in target_detail if r['function_index'] == 59)
    decompiled = (ROOT / 'decompiled' / error['decompiled_file']).read_text()
    target_map = {int(value, 0): label for value, label in re.findall(r'case\s+(-?(?:0x[0-9a-f]+|\d+))\s*:\s*return\s+"([^"]+)"', decompiled)}
    other = re.search(r'if\s*\(param_1\s*==\s*(-99)\)\s*\{\s*return\s+"([^"]+)"', decompiled)
    assert other is not None
    target_map[int(other.group(1))] = other.group(2)
    assert source_map == target_map and len(source_map) == 14
    assert 'return "**UNKNOWN**";' in body and 'return "**UNKNOWN**";' in decompiled
    source_version = [int(re.search(r'#define\s+' + name + r'\s+(\d+)', (source / 'version.h').read_text()).group(1))
                      for name in ('LIBUSB_MAJOR', 'LIBUSB_MINOR', 'LIBUSB_MICRO', 'LIBUSB_NANO')]
    observed = read(WORKSPACE / 't8012-binary-audit/irecovery-cfg/corrections/libusb-family-evidence.json')['candidate_60_version_structure']
    target_version = [observed[k] for k in ('major', 'minor', 'micro', 'nano')]
    assert source_version == target_version == [1, 0, 9, 0]
    mutex = next(r for r in target_detail if r['function_index'] == 138)
    mutex_calls = [c['name'] for c in mutex['direct_calls'] if c.get('name', '').startswith('pthread_')]
    assert mutex_calls == ['pthread_mutexattr_init', 'pthread_mutexattr_settype', 'pthread_mutex_init', 'pthread_mutexattr_destroy']
    locations = {
        25: ('libusb_ref_device', 'core.c', 839, 'relocation_equivalent_35_bytes_and_callees'),
        31: ('libusb_free_device_list', 'core.c', 665, 'reviewed_control_flow_and_cleanup'),
        33: ('libusb_get_bus_number', 'core.c', 686, 'exact_short_instruction_bytes'),
        34: ('libusb_get_device_address', 'core.c', 696, 'exact_short_instruction_bytes'),
        35: ('libusb_get_device_speed', 'core.c', 707, 'exact_short_instruction_bytes'),
        36: ('libusb_get_max_packet_size', 'core.c', 753, 'reviewed_nested_lookup_and_return_values'),
        37: ('libusb_get_max_iso_packet_size', 'core.c', 802, 'reviewed_nested_lookup_and_bit_calculation'),
        43: ('libusb_get_device', 'core.c', 1172, 'exact_short_instruction_bytes'),
        54: ('libusb_set_debug', 'core.c', 1559, 'reviewed_default_context_and_debug_fixed_guard'),
        57: ('libusb_has_capability', 'core.c', 1697, 'reviewed_simple_capability_predicate_weak_alone'),
        59: ('libusb_error_name', 'core.c', 1831, 'exact_14_code_to_name_mapping_and_fallback'),
        60: ('libusb_get_version', 'core.c', 1872, 'reviewed_version_object_layout_and_values'),
        61: ('usbi_parse_descriptor', 'descriptor.c', 42, 'reviewed_byte_word_parser_alignment_and_length'),
        66: ('usbi_get_config_index_by_value', 'descriptor.c', 595, 'reviewed_lookup_loop_error_propagation_and_missing_index'),
        67: ('libusb_get_config_descriptor_by_value', 'descriptor.c', 635, 'reviewed_inlined_lookup_and_not_found_return'),
        68: ('libusb_free_config_descriptor', 'descriptor.c', 656, 'reviewed_nested_cleanup_and_null_guard'),
        70: ('clear_interface', 'descriptor.c', 158, 'reviewed_nested_cleanup_and_pointer_clear'),
        138: ('usbi_mutex_init_recursive', 'os/threads_posix.c', 33, 'reviewed_conditions_calls_and_error_returns_with_added_stack_guard'),
    }
    rows = []
    for index, (name, file, line, evidence) in locations.items():
        detail = next(r for r in target_detail if r['function_index'] == index)
        rows.append({'D15_function_index': index, 'source_function': name, 'source_file': file, 'source_line': line,
                     'evidence_level': evidence, 'decompiled_file': detail['decompiled_file'], 'warnings': detail['warnings'],
                     'review_method': 'manual source and decompiler correspondence, supplemented by separate byte and mapping checks; not formal equivalence'})
    manifest = read(ROOT / 'inputs.json')
    integrity = [{'id': r['id'], 'matches_recorded_sha256': digest(Path(r['source'])) == r['sha256']} for r in manifest]
    original_target = WORKSPACE / 'checkm8-real/t8012-DTS/resources/bin/irecovery2'
    recorded_target = next(r['sha256'] for r in manifest if r['id'] == 'D15')
    target_unchanged = digest(original_target) == recorded_target
    installed = read(ROOT / 'installed-inventory.json')
    app = Path('/Applications/Checkm8.info [iCloud Bypass MacOS T2].app')
    installed_unchanged = all(digest(app / r['bundle_path']) == r['sha256'] for r in installed['regular_macho_files'])
    assert all(r['matches_recorded_sha256'] for r in integrity) and target_unchanged and installed_unchanged
    details = {bid: read(ROOT / f'detail/{bid}.json') for bid in ('D15', 'REF_O2', 'REF_Os')}
    assert all(r['completed'] and not r['bad_flow_warning'] for data in details.values() for r in data)
    output = {'reviewed_correspondences': rows, 'error_mapping': {'source': source_map, 'target': target_map, 'all_14_match': True, 'fallback_matches': True},
              'version': {'source_version_fields': source_version, 'target_version_fields': target_version, 'exact_release_identity_proven': False},
              'recursive_mutex_pthread_call_sequence': mutex_calls,
              'decompiled_context_count': sum(len(x) for x in details.values()),
              'remaining_warnings': [{'id': bid, 'source_function': r['source_function'], 'warnings': r['warnings']} for bid, data in details.items() for r in data if r['warnings']],
              'input_integrity': integrity, 'original_irecovery2_unchanged': target_unchanged, 'installed_application_unchanged': installed_unchanged,
              'limitations': ['Reviewed correspondences are not an assertion that every function is unique to libusb',
                             'Same source behavior can exist across releases; exact historical commit and compiler remain unknown',
                             'Decompiler C has inferred types and may omit arguments for unresolved internal calls',
                             'No device-operation or authentication-bypass flows were reconstructed']}
    (ROOT / 'verified-correspondences.json').write_text(json.dumps(output, indent=2) + '\n')
    print(json.dumps({'reviewed_correspondences': len(rows), 'code_name_pairs_equal': len(source_map), 'decompiled_contexts': output['decompiled_context_count'],
                      'remaining_warning_contexts': len(output['remaining_warnings']), 'inputs_unchanged': target_unchanged and installed_unchanged}, indent=2))


if __name__ == '__main__':
    main()

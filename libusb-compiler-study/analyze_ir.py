"""Measure compiler-produced IR and inlining remarks for this source-only experiment."""
from pathlib import Path
from collections import Counter
import hashlib
import json
import re
import struct

ROOT = Path(__file__).resolve().parent
OPCODES = set('ret br switch indirectbr invoke callbr resume unreachable cleanupret catchret catchswitch fneg add fadd sub fsub mul fmul udiv sdiv fdiv urem srem frem shl lshr ashr and or xor extractelement insertelement shufflevector extractvalue insertvalue alloca load store fence cmpxchg atomicrmw getelementptr trunc zext sext fptrunc fpext fptoui fptosi uitofp sitofp ptrtoint inttoptr bitcast addrspacecast icmp fcmp phi select freeze call va_arg landingpad catchpad cleanuppad'.split())


def functions(text):
    result = {}
    for match in re.finditer(r'^define\s+([^\n]+)\{\n(.*?)^\}', text, re.M | re.S):
        signature, body = match.groups()
        name = re.search(r'@([\w.$]+)\(', signature).group(1)
        blocks = {'entry': []}
        block = 'entry'
        for line in body.splitlines():
            label = re.match(r'^([\w.$-]+):', line)
            if label:
                block = label.group(1)
                blocks[block] = []
            else:
                blocks[block].append(line)
        ops = Counter()
        calls = []
        edges = set()
        for label, lines in blocks.items():
            for line in lines:
                stripped = line.strip()
                if not stripped or stripped.startswith(';'):
                    continue
                instruction = re.sub(r'^%[^=]+\s*=\s*', '', stripped)
                instruction = re.sub(r'^(?:tail|musttail|notail)\s+', '', instruction)
                opcode = instruction.split()[0]
                if opcode in OPCODES:
                    ops[opcode] += 1
                if opcode in ('call', 'invoke'):
                    callee = re.search(r'@([\w.$]+)\(', instruction)
                    if callee:
                        calls.append(callee.group(1))
                if opcode in ('br', 'switch', 'indirectbr', 'invoke', 'callbr') or re.match(r'^i\d+\s+', instruction):
                    for target in re.findall(r'label\s+%([\w.$-]+)', instruction):
                        edges.add((label, target))
        result[name] = {'ir_signature': signature.strip(), 'basic_blocks': len(blocks), 'edges': len(edges),
                        'instructions': sum(ops.values()), 'operations': dict(ops), 'direct_callees': calls,
                        'cfg_edges': [list(x) for x in sorted(edges)]}
    return result


def remarks(text):
    rows = []
    for block in re.split(r'(?m)^--- ', text)[1:]:
        kind = block.splitlines()[0].strip().lstrip('!')
        def field(name):
            found = re.search(r'(?m)^(?:  - )?' + name + r':\s+([^\n]+)', block)
            return found.group(1).strip().strip("'\"") if found else None
        if field('Pass') == 'inline':
            rows.append({'kind': kind, 'reason': field('Name'), 'function': field('Function'),
                         'caller': field('Caller'), 'callee': field('Callee')})
    return rows


def text_section(path):
    data = path.read_bytes()
    assert data[:4] == bytes.fromhex('cffaedfe')
    pos = 32
    for _ in range(struct.unpack_from('<I', data, 16)[0]):
        cmd, length = struct.unpack_from('<II', data, pos)
        if cmd == 0x19:
            for i in range(struct.unpack_from('<I', data, pos + 64)[0]):
                off = pos + 72 + i * 80
                name = data[off:off+16].split(b'\0')[0]
                if name == b'__text':
                    size, offset = struct.unpack_from('<QI', data, off + 40)
                    code = data[offset:offset+size]
                    return {'bytes': size, 'sha256': hashlib.sha256(code).hexdigest()}
        pos += length
    raise ValueError('Missing source-object text section')


def main():
    manifest = json.loads((ROOT / 'build-manifest.json').read_text())
    studied = set(manifest['studied_functions'])
    helpers = {'find_endpoint', 'clear_configuration', 'clear_interface', 'clear_endpoint',
               'libusb_get_device_descriptor', 'libusb_get_active_config_descriptor', 'libusb_get_config_descriptor'}
    results = {}
    for build in manifest['builds']:
        folder = ROOT / 'build' / build['label']
        all_functions = {}
        all_remarks = []
        text_sizes = {}
        for unit in manifest['source_units']:
            stem = Path(unit).stem
            all_functions.update(functions((folder / (stem + '.ll')).read_text()))
            all_remarks.extend(remarks((folder / (stem + '.opt.yaml')).read_text()))
            text_sizes[unit] = text_section(folder / (stem + '.o'))
        selected = {name: all_functions.get(name) for name in sorted(studied | helpers)}
        relevant = [r for r in all_remarks if r['caller'] in studied or r['callee'] in helpers]
        results[build['label']] = {'functions': selected, 'inline_remarks': relevant,
                                   'all_unit_inline_events': [r for r in all_remarks if r['kind'] == 'Passed' and r['reason'] == 'Inlined'],
                                   'object_text': text_sizes, 'total_text_bytes': sum(x['bytes'] for x in text_sizes.values()),
                                   'all_unit_inline_event_count': sum(r['kind'] == 'Passed' and r['reason'] == 'Inlined' for r in all_remarks)}
    comparisons = []
    for optimization in ('O0', 'O1', 'O2', 'O3', 'Os', 'Oz', 'O2_NOINLINE'):
        a, b = results['CLT_' + optimization], results['XCODE_' + optimization]
        comparisons.append({'optimization': optimization,
                            'object_text_byte_equal_units': [u for u in a['object_text'] if a['object_text'][u]['sha256'] == b['object_text'][u]['sha256']],
                            'same_selected_ir_metrics': [n for n in sorted(studied) if all(a['functions'][n][k] == b['functions'][n][k] for k in ('basic_blocks', 'edges', 'instructions', 'operations', 'direct_callees'))]})
    output = {'builds': results, 'compiler_comparisons': comparisons,
              'metric_notes': ['CFG counts refer to optimized LLVM IR, not recovered machine-code CFGs',
                               'Instruction totals count IR operations, not executed instructions or timings',
                               'Inlining is confirmed with compiler remarks, not inferred solely from missing symbols',
                               'Object text equality is limited to these controlled source builds']}
    (ROOT / 'results/ir-comparison.json').write_text(json.dumps(output, indent=2) + '\n')
    for label, row in results.items():
        print(label, 'text', row['total_text_bytes'], 'inline events', row['all_unit_inline_event_count'],
              'error blocks', row['functions']['libusb_error_name']['basic_blocks'],
              'max_packet blocks', row['functions']['libusb_get_max_packet_size']['basic_blocks'])
    print('COMPILER COMPARISONS', json.dumps(comparisons))


if __name__ == '__main__':
    main()

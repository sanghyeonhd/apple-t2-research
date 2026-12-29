#!/usr/bin/env python3
"""Recover Hikari CFF state-machine transitions for selected checkm8 USB helpers.

Static analysis only (capstone over the original MAIN Mach-O bytes).
"""
import json, pathlib
from capstone import *
from capstone.x86 import *

ROOT = pathlib.Path('/Users/deniallee/Desktop/apple-t2-research')
BIN = ROOT / 'full-decomp/inputs/MAIN'
OUT = ROOT / 'crypto-bypass-analysis/evidence'

SPANS = {
    '_gaster_checkm8': (0x100370730, 0x1003709b0),
    '_init_usb_handle': (0x1003709b0, 0x100370c80),
    '_wait_usb_handle': (0x100370c80, 0x100376e80),
    '_checkm8_check_usb_device': (0x100376e80, 0x100378a40),
}
NAMES = {}


def load_names():
    d = json.loads((ROOT / 'full-decomp/index/MAIN.json').read_text())
    return {int(f['entry'], 16): f['name'] for f in d['functions']}


def analyze(name, start, end):
    data = BIN.read_bytes()
    code = data[start - 0x100000000:end - 0x100000000]
    md = Cs(CS_ARCH_X86, CS_MODE_64)
    md.detail = True
    ins = list(md.disasm(code, start))
    amap = {x.address: i for i, x in enumerate(ins)}

    # state -> dispatcher target: from "sub eax, imm" followed by "je"
    state_target = {}
    for k in range(len(ins) - 1):
        a, b = ins[k], ins[k + 1]
        if a.mnemonic == 'sub' and 'eax' in a.op_str and b.mnemonic == 'je' and b.op_str.startswith('0x'):
            try:
                imm = a.operands[1].imm & 0xffffffff
            except Exception:
                continue
            state_target[imm] = int(b.op_str, 16)

    start_state = None
    for x in ins[:40]:
        if (x.mnemonic == 'mov' and x.operands and x.operands[0].type == X86_OP_MEM
                and x.operands[1].type == X86_OP_IMM):
            start_state = x.operands[1].imm & 0xffffffff
            break

    states = []
    for st, tgt in state_target.items():
        k = amap.get(tgt)
        calls, nexts, ret = [], [], False
        if k is not None:
            i = k
            while i < len(ins):
                x = ins[i]
                if x.mnemonic == 'ret':
                    ret = True
                    break
                if x.mnemonic == 'jmp':
                    break
                if x.mnemonic == 'call':
                    t = x.op_str
                    if t.startswith('0x'):
                        tv = int(t, 16)
                        calls.append(NAMES.get(tv, hex(tv)))
                    else:
                        calls.append('indirect')
                # state store: mov dword ptr [rbp - 4], imm
                if x.mnemonic == 'mov' and len(x.operands) == 2:
                    o0, o1 = x.operands
                    if (o0.type == X86_OP_MEM and o0.mem.base == X86_REG_RBP
                            and o1.type == X86_OP_IMM and (o1.imm & 0xffffffff) == 0):
                        pass
                    if (o0.type == X86_OP_MEM and o0.mem.base == X86_REG_RBP
                            and o1.type == X86_OP_IMM):
                        v = o1.imm & 0xffffffff
                        # the flattened state variable is the one compared by dispatcher
                        if v in state_target:
                            nexts.append(v)
                # conditional state selection into the dispatcher state var
                if x.mnemonic.startswith('cmov') and len(x.operands) == 2 and x.operands[1].type == X86_OP_IMM:
                    v = x.operands[1].imm & 0xffffffff
                    # the operands are registers; capture both candidate register values
                i += 1
        states.append({
            'state': hex(st), 'block': hex(tgt), 'calls': calls,
            'next': [hex(v) for v in nexts], 'returns': ret,
        })

    return {
        'name': name, 'entry': hex(start), 'span_end': hex(end),
        'instructionCount': len(ins), 'stateCount': len(state_target),
        'startState': hex(start_state) if start_state is not None else None,
        'states': states,
    }


def main():
    global NAMES
    NAMES = load_names()
    out = []
    for nm, (s, e) in SPANS.items():
        g = analyze(nm, s, e)
        out.append(g)
        print(nm, 'states', g['stateCount'], 'insns', g['instructionCount'], 'start', g['startState'])
    (OUT / 'state-graphs.json').write_text(json.dumps(out, indent=2))
    print('wrote', OUT / 'state-graphs.json')


if __name__ == '__main__':
    main()

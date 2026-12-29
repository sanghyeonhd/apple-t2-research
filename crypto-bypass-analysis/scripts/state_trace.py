#!/usr/bin/env python3
"""Trace Hikari control-flow-flattened state machines (x86_64) by their state constants.

Reads the linear disassembly with capstone. Not an emulator; it only follows
the immediate state values that the compiler emitted for the flattened switch.
"""
import json, sys
from capstone import *
from capstone.x86 import *

BIN='/Users/deniallee/Desktop/apple-t2-research/full-decomp/inputs/MAIN'
DATA=open(BIN,'rb').read()
# address in __TEXT maps 1:1 (vmaddr - 0x100000000 == file offset)
def read_code(start, end):
    return DATA[start-0x100000000:end-0x100000000]

md=Cs(CS_ARCH_X86,CS_MODE_64); md.detail=True; md.skipdata=False

def insns_in(start,end):
    code=read_code(start,end)
    return list(md.disasm(code,start))

def analyze(name, start, end):
    ins=insns_in(start,end)
    # map addr->index
    idx={i.address:i for i in range(len(ins)) for i in [ins[i]] if False}
    inslist=ins
    amap={x.address:k for k,x in enumerate(inslist)}
    def ins_at(a): return amap.get(a)
    # locate dispatcher: the initial jmp reg target = dispatch head; we take the block after first 'jmp qword ptr [..]' maybe.
    # Instead: find all compare-chain entries: a `sub eax, imm` at block start (mov eax,[rbp-x] then ...).
    # Build state -> target map by scanning for patterns:
    #   subl $imm,%eax / je target
    state_to_target={}
    n=len(inslist)
    for k in range(n-1):
        a=inslist[k]; b=inslist[k+1]
        if a.mnemonic=='sub' and 'eax' in a.op_str and b.mnemonic=='je' and b.op_str.startswith('0x'):
            # imm
            try: imm=a.operands[1].imm & 0xffffffff
            except Exception: continue
            state_to_target[imm]=int(b.op_str,16)
    print(f'== {name} @ {hex(start)}..{hex(end)} instructions={len(inslist)} states={len(state_to_target)}')
    # Find start state: look in first 30 insns for mov [rbp-4],imm (or another stack slot)
    start_state=None
    for x in inslist[:40]:
        if x.mnemonic=='mov' and x.operands and x.operands[0].type==X86_OP_MEM and x.operands[1].type==X86_OP_IMM:
            start_state=x.operands[1].imm & 0xffffffff
            break
    print('start_state',hex(start_state) if start_state else None)
    # Build basic block map: block starts = all je targets plus dispatcher block
    targets=set(state_to_target.values())
    # for each state target, scan forward linearly to the next jmp/call/ret to get "action text"
    def block_summary(addr):
        k=amap.get(addr)
        if k is None: return ('not-in-inslist', [])
        out=[]; succ=[]; i=k; steps=0
        while i<len(inslist) and steps<800:
            x=inslist[i]; steps+=1
            # detect unconditional jump to dispatcher (jmp reg) / jmp immediate
            if x.mnemonic=='jmp':
                if x.op_str.startswith('0x'):
                    succ.append(int(x.op_str,16)); break
                out.append('JMPREG'); break
            if x.mnemonic=='ret': out.append('RET'); break
            if x.mnemonic=='call': out.append('CALL '+x.op_str)
            elif x.mnemonic=='mov' and x.operands[0].type==X86_OP_MEM and x.operands[1].type==X86_OP_IMM and x.operands[0].mem.base in (X86_REG_RBP, X86_REG_RSP):
                # generic state store
                pass
            # a conditional state assignment via cmov
            if x.mnemonic.startswith('cmov') or (x.mnemonic=='mov' and x.operands and x.operands[0].type==X86_OP_MEM and x.operands[1].type==X86_OP_IMM):
                pass
            out.append(f'{x.mnemonic} {x.op_str}')
            # linear fallthrough
            i+=1
        return out
    # Print simple summary per state: instructions until first jmp (reaching dispatcher), showing state stores.
    for st,tgt in list(state_to_target.items())[:80]:
        k=amap.get(tgt)
        lines=[]
        if k is not None:
            i=k
            while i<len(inslist) and i<k+400:
                x=inslist[i]
                if x.mnemonic=='jmp': break
                if x.mnemonic in ('call','ret'): lines.append(x.mnemonic+' '+x.op_str)
                if x.mnemonic=='mov' and x.operands and x.operands[0].type==X86_OP_MEM and x.operands[1].type==X86_OP_IMM:
                    lines.append(f'{x.mnemonic} {x.op_str}')
                i+=1
        print(hex(st),'->',hex(tgt),' | '.join(lines)[:500])
    return state_to_target

# gaster_checkm8 span
analyze('_gaster_checkm8', 0x100370730, 0x1003709b0)

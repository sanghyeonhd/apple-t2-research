#!/usr/bin/env python3
"""Tiny QMP client: screenshot / click / key / hmp"""
import socket, json, sys, time

SOCK='/tmp/vmqmp.sock'

class Q:
    def __init__(self, path=SOCK):
        self.s=socket.socket(socket.AF_UNIX); self.s.connect(path); self.s.settimeout(10)
        self.buf=b''
        self._line()  # greeting
        self.cmd('qmp_capabilities')
    def _line(self):
        while b'\n' not in self.buf:
            self.buf += self.s.recv(65536)
        l,self.buf = self.buf.split(b'\n',1)
        return json.loads(l)
    def cmd(self, ex, args=None):
        m={'execute':ex}
        if args: m['arguments']=args
        self.s.sendall((json.dumps(m)+'\n').encode())
        while True:
            r=self._line()
            if 'return' in r or 'error' in r: return r

def abs_ev(axis, val):
    return {'type':'abs','data':{'axis':axis,'value':val}}
def btn_ev(down, button='left'):
    return {'type':'btn','data':{'down':down,'button':button}}

def click(q, x, y, w=1280, h=800):
    # x,y in screen pixels
    X=int(x*32767/w); Y=int(y*32767/h)
    evs=[abs_ev('x',X),abs_ev('y',Y),btn_ev(True),btn_ev(False)]
    return q.cmd('input-send-event', {'events':evs})

def key(q, name):   # name like 'ret','tab','spc'
    return q.cmd('human-monitor-command', {'command-line':'sendkey '+name})

if __name__=='__main__':
    q=Q()
    a=sys.argv[1] if len(sys.argv)>1 else 'shot'
    if a=='shot':
        out=sys.argv[2] if len(sys.argv)>2 else '/tmp/qmp_shot.ppm'
        print(q.cmd('screendump', {'filename':out}))
    elif a=='click':
        print(click(q, float(sys.argv[2]), float(sys.argv[3])))
    elif a=='key':
        print(key(q, sys.argv[2]))
    elif a=='hmp':
        print(q.cmd('human-monitor-command', {'command-line':' '.join(sys.argv[2:])}))

# ---- keyboard text typing (QMP key events) ----
import string
_CH = {' ':'spc','-':'minus','=':'equal','[':'bracket_left',']':'bracket_right',';':'semicolon',
       "'":'apostrophe','`':'grave_accent','\\':'backslash',',':'comma','.':'dot','/':'slash'}
_SHIFT = {'_':'minus','+':'equal','{':'bracket_left','}':'bracket_right',':':'semicolon',
          '"':'apostrophe','~':'grave_accent','|':'backslash','<':'comma','>':'dot','?':'slash'}
def _keyev(k, down): return {'type':'key','data':{'down':down,'key':{'type':'qcode','data':k}}}
def type_text(q, text, delay=0.02):
    for ch in text:
        if ch=='\n':
            q.cmd('input-send-event', {'events':[_keyev('ret',True),_keyev('ret',False)]}); continue
        shift=False
        if ch.isalpha() and ch.isupper(): k=ch.lower(); shift=True
        elif ch in _SHIFT: k=_SHIFT[ch]; shift=True
        elif ch in _CH: k=_CH[ch]
        else: k=ch
        evs=[]
        if shift: evs.append(_keyev('shift',True))
        evs += [_keyev(k,True),_keyev(k,False)]
        if shift: evs.append(_keyev('shift',False))
        q.cmd('input-send-event', {'events':evs})
        time.sleep(delay)
def run_cmd(q, cmd, wait=1.0):
    type_text(q, cmd + '\n'); time.sleep(wait)

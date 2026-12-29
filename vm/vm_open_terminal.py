#!/usr/bin/env python3
import socket,json,time

def conn():
    s=socket.socket(socket.AF_UNIX); s.connect('/tmp/vmqmp.sock'); s.settimeout(10)
    buf=b''
    def line():
        nonlocal buf
        while b'\n' not in buf: buf+=s.recv(65536)
        l,buf=buf.split(b'\n',1); return json.loads(l)
    line(); s.sendall(b'{"execute":"qmp_capabilities"}\n'); line()
    def cmd(ex,args=None):
        m={'execute':ex};
        if args: m['arguments']=args
        s.sendall((json.dumps(m)+'\n').encode())
        while True:
            r=line()
            if 'return' in r or 'error' in r: return r
    return cmd

def hmp(cmd, s):
    return cmd('human-monitor-command', {'command-line':s})

def main():
    cmd=conn()
    hmp(cmd,'sendkey ctrl-f2'); time.sleep(0.5)
    for i in range(4): hmp(cmd,'sendkey right'); time.sleep(0.15)
    hmp(cmd,'sendkey down'); time.sleep(0.2)
    hmp(cmd,'sendkey down'); time.sleep(0.2)
    hmp(cmd,'sendkey ret'); time.sleep(2.5)
    cmd('screendump', {'filename':'/tmp/qmp_after_term.ppm'})

if __name__=='__main__': main()

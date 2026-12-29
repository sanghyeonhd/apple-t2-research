#!/usr/bin/env python3
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
import os, urllib.parse

ROOT='/Users/deniallee/Desktop/apple-t2-research/vm/httpout'
IN='/Users/deniallee/Desktop/apple-t2-research/vm/httpin'

class H(SimpleHTTPRequestHandler):
    def __init__(self,*a,**k): super().__init__(*a, directory=ROOT, **k)
    def do_POST(self):
        q=urllib.parse.urlparse(self.path); qs=urllib.parse.parse_qs(q.query)
        name=qs.get('name',[os.path.basename(q.path)])[0]
        name=os.path.basename(name)
        n=int(self.headers.get('Content-Length','0') or 0)
        data=self.rfile.read(n) if n else b''
        open(os.path.join(IN,name),'wb').write(data)
        self.send_response(200); self.send_header('Content-Type','text/plain'); self.end_headers()
        self.wfile.write(b'OK '+str(len(data)).encode())
    def log_message(self,*a): pass

ThreadingHTTPServer(('0.0.0.0', 8123), H).serve_forever()

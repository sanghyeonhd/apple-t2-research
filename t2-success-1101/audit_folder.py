#!/usr/bin/env python3
"""성공 폴더 자체 점검(읽기 전용): 매니페스트·링크·README 수록 여부."""
import re, os, hashlib, sys, glob
os.chdir(os.path.dirname(os.path.abspath(__file__)))
bad=0
# 1) sha256.txt (files/)
ok=True
for l in open('sha256.txt'):
    h,n=l.split()
    if hashlib.sha256(open('files/'+n,'rb').read()).hexdigest()!=h: ok=False; print('SHA-files FAIL',n)
print('sha256.txt files/:', 'OK' if ok else 'FAIL')
# 2) SHA256SUMS_ALL
bad2=0
for l in open('SHA256SUMS_ALL.txt'):
    h,_,n=l.partition('  ')
    n=n.strip()
    if not os.path.exists(n): print('missing',n); bad2+=1; continue
    if hashlib.sha256(open(n,'rb').read()).hexdigest()!=h: print('hash FAIL',n); bad2+=1
print('SHA256SUMS_ALL:', 'OK' if bad2==0 else f'{bad2} FAIL')
# 3) README listing all md
r=open('README.md').read()
miss=[f for f in glob.glob('*.md') if f!='README.md' and f not in r]
print('README missing md:', miss or 'none')
# 4) internal md refs (skip session logs & external ../)
for f in glob.glob('*.md'):
    if f.startswith('SESSION_LOG'): continue
    s=open(f).read()
    for ref in set(re.findall(r'`([A-Za-z0-9_./-]+\.(?:md|sh|py|hex|txt))`', s)):
        if ' ' in ref: continue
        if not os.path.exists(ref) and not any(os.path.exists(d+'/'+os.path.basename(ref)) for d in ('files','dumps','tmp_archive','refs')):
            if 'gaster-build' in ref or ref.startswith('..'): continue
            print('bad ref', f, ref); bad+=1
print('bad refs:', bad)
# 5) counts
print('md',len(glob.glob('*.md')),'files',len(os.listdir('files')),'dumps',len(os.listdir('dumps')),'tmp_archive',len(os.listdir('tmp_archive')))

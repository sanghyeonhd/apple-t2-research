"""현재 Mac에서 23번 보고서의 검사를 다시 실행한다. 네트워크 접근이나 인증서 설치 없음.
프로젝트에서 python3 -B references/verify_ca_sources.py 로 실행한다.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
import hashlib
import json
import subprocess as sp
import base64

project = Path(__file__).resolve().parents[1]
expected = json.loads((project/'data/ca_sources.json').read_text())
sources = {s['id']: s for s in json.loads((project/'references/source_manifest.json').read_text())['sources']}

def require(ok, message):
    if not ok:
        raise RuntimeError(message)

for i in ('A','AI','AR','SRC23-9','SRC23-10'):
    b = (project/sources[i]['path']).read_bytes()
    require(hashlib.sha256(b).hexdigest()==sources[i]['sha256'],i+' 입력 파일 지문 불일치')
for item in expected['proof_reference']:
    b = (project/sources[item['id']]['path']).read_bytes()
    if item['id']=='A':
        b = base64.b64decode(b.split(b'-----BEGIN CERTIFICATE-----')[1].split(b'-----END CERTIFICATE-----')[0])
    require(hashlib.sha256(b).hexdigest()==item['sha256'],'DER 지문 불일치')
    for oid in ('06082b06010505070101','06082b06010505073002'):
        require(bytes.fromhex(oid) not in b,'기준 인증서의 AIA 또는 CA Issuers OID 확인 필요')
with TemporaryDirectory(prefix='ca-check.') as folder:
    exe = folder+'/check'
    sp.run(['/usr/bin/clang','-fobjc-arc','-framework','Foundation','-framework','Security',
            'references/check_ca_sources.m','-o',exe],cwd=project,check=True)
    run = json.loads(sp.check_output([exe],cwd=project))
ref = sorted((a['sha256'],a['bytes']) for a in expected['proof_apple_source'])
got = sorted((a['sha256'],a['bytes']) for a in run['apple_anchors'])
require(ref==got,'Apple 내장 앵커 목록 변경')
for t in run['evaluations']+run['basic_control']:
    require(t['before']==t['after'] and not t['before']['network'],'입력 또는 검색 설정 변경')
require(len(run['evaluations'])==32,'검사 개수 불일치')
for t in run['evaluations']:
    x = t['before']
    trusted = x['custom']==['AR']
    ai = 'AI' in x['input']
    require(bool(t['passed'])==(trusted and ai),'신뢰 결과 변경')
    want = ['A']+(['AI'] if ai else [])+(['AR'] if ai and (trusted or 'AR' in x['input']) else [])
    require(t['chain']==want,'반환 체인 변경')
for t in run['basic_control']:
    require(t['before']['input']==['WWDR-G3'] and not t['before']['custom'],'대조 검사 입력 변경')
    require(t['passed'] and t['chain']==['WWDR-G3','Apple Root CA'],'대조 검사 결과 변경')
require(run==expected['local'],'저장된 결과와 다른 항목이 있다. 현재 날짜와 OS 버전을 확인한다.')
print('오프라인 재검증 완료 · Apple 루트 5장 · UCRT 32건 · 기본 X.509 대조 2건')

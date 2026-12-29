"""macOS에서 읽을 수 있는 T2 관련 공개 정보만 집계한다.
연구 폴더에서 실행한다. --log 옵션은 기존 로그의 건수만 집계한다.
개별 로그, 인증서, 기기 식별값은 출력하지 않는다. bridgeOS에는 요청하지 않는다.
"""
import sys
from pathlib import Path
import json,re,hashlib,subprocess as sp,os
def run(*args,timeout=35):
 return sp.check_output(args,timeout=timeout,stderr=sp.DEVNULL)
d={}
d['hw_model']=run('/usr/sbin/sysctl','-n','hw.model').decode().strip()
d['system_version']=run('/usr/bin/sw_vers','-productVersion').decode().strip()
s=json.loads(run('/usr/sbin/system_profiler','-json','SPiBridgeDataType','SPHardwareDataType'))
d['builds']=[x['ibridge_build'] for x in s['SPiBridgeDataType']]
d['has_Apple_T2']=any('Apple T2' in r['ibridge_model_name'] for r in s['SPiBridgeDataType'])
d['hardware_fields_with_ucrt_markers']=sum(bool(re.search(r'(?i)ucrt|unique.?device.?cert|uik|cert.*(?:sha|fingerprint)',k)) for rows in s.values() for x in rows for k in x)
d['exact_public_ioreg_properties']={}
for k in ('UCRT','ucrt','UCRTCertificate','UniqueDeviceCertificate','UCRTData','UCRTPEM','UCRTDER','UCRTSHA256','UCRT-SHA256','ucrt-sha256','UCRTFingerprint','UCRTCertificateSHA256','UniqueDeviceCertificateSHA256','UCRTDigest','UCRTHash','model'):
 out=run('/usr/sbin/ioreg','-p','IOService','-r','-k',k,'-d','1')
 d['exact_public_ioreg_properties'][k]=bool(out.strip())
d['spotlight']={}
for name in ('ucrt.pem','ucrt.der','ucrt.cer','ucrt.crt'):
 out=run('/usr/bin/mdfind','-0','kMDItemFSName == "'+name+'"cd')
 files=[os.fsdecode(it) for it in out.split(b'\x00') if it]
 d['spotlight'][name]=dict(hits=len(files),outside_project=sum(not it.startswith(str(Path.cwd())+'/') for it in files))
d['public_certificate_check']=json.loads(run('node','references/check_public_ucrt_match.mjs'))
import plistlib
app=Path('/usr/libexec/mobileactivationd')
sp.run(['/usr/bin/codesign','--verify','-R=anchor apple',str(app)],check=True)
ents=plistlib.loads(sp.check_output(['/usr/bin/codesign','-d','--entitlements',':-',str(app)],stderr=sp.DEVNULL))
pl=plistlib.loads(Path('/System/Library/LaunchDaemons/com.apple.mobileactivationd.plist').read_bytes())
d['macOS_executable']=dict(apple_signature=True,sha256=hashlib.sha256(app.read_bytes()).hexdigest(),system_container_entitlement=bool(ents.get('com.apple.security.system-container')),label=pl['Label'],fixed_container_or_home=any(k in pl for k in ('ContainerPath','HomeDirectory','ContainerIdentifier')) or 'HOME' in pl.get('EnvironmentVariables',{}))
d['macOS_mounted_bridgeOS_by_volume_name']=sum(bool(re.match(r'(?i)^(bridgeos|ibridge|apple t2|bridge os)(?:$| )',f.name)) for f in Path('/Volumes').iterdir())
d['public_diagnostics']={}
base=Path('/Library/Logs/DiagnosticReports/ProxiedDevice-Bridge')
if base.is_dir():
 paths=[p for p in base.iterdir() if not p.is_symlink()]
 d['public_diagnostics']['directly_named_activation_reports']=sum('mobileactivationd' in p.name.lower() for p in paths)
 for p in paths:
  if p.is_file() and p.name.endswith('.proxy') and p.stat().st_size<2048:
   meta=plistlib.loads(p.read_bytes())
   d['public_diagnostics']['proxied_build']=meta.get('os_version') if re.fullmatch(r'[0-9]+P[0-9]+',str(meta.get('os_version'))) else None
   d['public_diagnostics']['has_ucrt_or_container_path_field']=bool([k for k in meta if re.search('(?i)ucrt|container|certificate|sha256',k)])
if '--log' in sys.argv:
    import subprocess as sp,json,re
    p='(process == "mobileactivationd") AND (eventMessage CONTAINS[c] "UCRT" OR eventMessage CONTAINS[c] "UniqueDeviceCertificate")'
    r=sp.run(['/usr/bin/log','show','--last','30d','--style','ndjson','--info','--predicate',p],capture_output=True,timeout=55)
    counts=dict(ucrt_events=0,sha256_labels=0,hex_32_bytes=0,pem_markers=0,filename=0,absolute_ucrt_suffix=0,container_ref=0);bad=0
    for line in r.stdout.splitlines():
     try:s=json.loads(line).get('eventMessage','')
     except ValueError:bad+=1;continue
     if not re.search(r'(?i)ucrt|UniqueDeviceCertificate',s):continue
     counts['ucrt_events']+=1
     counts['sha256_labels']+=int(bool(re.search(r'(?i)sha[-_ ]?256|fingerprint|digest',s)))
     counts['hex_32_bytes']+=int(bool(re.search(r'(?i)(?<![a-f0-9])(?:[a-f0-9]{2}[: -]?){31}[a-f0-9]{2}(?![a-f0-9])',s)))
     counts['pem_markers']+=int('BEGIN CERTIFICATE' in s)
     counts['filename']+=int('ucrt.pem' in s.lower())
     counts['absolute_ucrt_suffix']+=int('/library/activation_records/ucrt.pem' in s.lower())
     counts['container_ref']+=int('container' in s.lower())
    
    d['log']=dict(process='mobileactivationd',requested='30d',counts=counts,clock_warn=b'clock' in r.stderr.lower(),exit=r.returncode,errors=bad)
print(json.dumps(d,ensure_ascii=False))

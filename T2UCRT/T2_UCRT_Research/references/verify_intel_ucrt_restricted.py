"""관리자 조사 때 저장한 집계와 기존 일반 권한 조사, 공개 대조 프로그램을 비교한다.
추가 권한을 요청하거나 제한된 파일을 다시 열지 않는다.
"""
from pathlib import Path
import hashlib,json,re
base=Path(__file__).resolve().parent.parent
def read(name):
    return json.loads((base/'data'/name).read_text())
def check():
    prior=read('intel_ucrt_consumer_inventory.json')
    earlier=read('intel_ucrt_indirect_observations.json')
    current=read('intel_ucrt_restricted_review.json')
    scan=current['result']
    folder=scan['folder']
    scope=current['scope']
    files=scan['files']
    assert prior['errors']==scope['prior_file_errors']+scope['prior_directory_errors']==9
    assert earlier['access_review']['no_read_access_files']==scope['prior_file_errors']==8
    assert earlier['access_review']['directory_access_denied']==scope['prior_directory_errors']==1
    assert scan['effective_root']==1 and folder['listed']==1 and folder['errors']==0
    assert folder['entries']==folder['candidates']+folder['subdirs']==2
    assert folder['candidates']==1 and not folder['symlinks'] and not folder['other']
    assert len(files)==len({r['file'] for r in files})==len({r['sha256'] for r in files})==9
    assert sum(f['file'].startswith(folder['root']+'/') for f in files)==1
    for row in prior['files']:
        if row.get('errors'):
            assert sum(f['file'].startswith(row['root']+'/') for f in files)==row['errors']
    for f in files:
        assert f['apple_signature']==1 and f['status']=='OK' and re.fullmatch('[0-9a-f]{64}',f['sha256'])
        assert len(f['intel'])==1
        part=f['intel'][0]
        assert part['structural_control']==1 and part['intel_bytes']>0
        assert part['exact_symbols']=={'defined':0,'undefined':0}
        assert part['markers']==part['symbol_strings']=={}
    ctrl=scan['control']
    code=read('intel_ucrt_filename.json')['observed']
    assert hashlib.sha256(Path(ctrl['file']).read_bytes()).hexdigest()==ctrl['sha256']==code['file_sha256']
    assert ctrl['apple_signature']==1 and ctrl['status']=='OK'
    intel=ctrl['intel'][0]
    assert intel['intel_bytes']==code['byte_count']
    assert intel['exact_symbols']==dict(defined=2,undefined=0)
    assert intel['symbol_strings']=={'UCRT_FILENAME':1,'copy_ucrt_path':5}
    assert prior['matched']==[dict(program=ctrl['file'],markers=intel['markers'])]
    assert intel['markers']=={'UCRT_FILENAME':1,'copy_ucrt_path':5,'ucrt.pem':1,'MobileActivation/ucrt':1}
    totals=current['summary']
    assert totals['prior_count']==prior['count']==3405 and totals['scanned']==len(files)
    assert totals['combined_count']==prior['count']+len(files)==3414
    assert totals['bytes_intel']==sum(f['intel'][0]['intel_bytes'] for f in files)==1728416
    assert totals['errors']==totals['remaining_prior_errors']==totals['new_hits']==0
    assert totals['indirect_caller'] is None
    return totals
if __name__=='__main__':
    print(json.dumps(check(),ensure_ascii=False))


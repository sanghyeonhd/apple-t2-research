"""Local, self-contained report artifacts. All log-derived HTML uses textContent."""
from datetime import datetime, timezone
import html
import json
import os
from pathlib import Path
import platform
import re

from . import __version__
from .privacy import scrub


def _clean_report(data):
    clean = scrub(data)
    # redact() masks long hex strings in logs. Preserve only the computed digest.
    digest = data.get("integrity", {}).get("sha256")
    if isinstance(digest, str) and re.fullmatch("[a-f0-9]{64}", digest):
        clean["integrity"]["sha256"] = digest
    return clean


def envelope(**parts):
    return _clean_report({"schema_version": 1, "tool": "checkm9", "version": __version__,
                  "created_at": datetime.now(timezone.utc).isoformat(),
                  "host": {"system": platform.system(), "macos": platform.mac_ver()[0], "architecture": platform.machine()},
                  "mode": "read_only_diagnostics", **parts})


def save_private(path, text):
    # Never silently overwrite a previous diagnostic artifact or follow an existing symlink.
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, 'w', encoding='utf-8') as out:
        out.write(text)


def cell(value):
    return html.escape(str(value)).replace('|', r'\|').replace('\n', ' ').replace('`', r'\`')


def markdown(data):
    usb, logs = data.get('usb', {}), data.get('logs', {})
    lines = [f"# checkm9 {__version__} 진단 보고서", "", f"생성 시각: {data['created_at']}", "",
             "현재 USB 스냅샷과 선택한 범위의 과거 로그를 각각 표시합니다. 기기 모델과 최종 복구 성공은 자동 확정하지 않습니다.", "",
             f"USB 수집: {usb.get('collection', 'not_collected')} · DFU 후보: {usb.get('dfu_candidates', 0)} · 호스트 내부 장치: {usb.get('host_internal_devices', 0)}", "",
             "|장치|VID:PID|분류|연결 구분|근거|", "|---|---|---|---|---|"]
    for d in usb.get('devices', []):
        lines.append('|'+ '|'.join(cell(v) for v in [d['name'], f"{d['vendor_id']}:{d['product_id']}", d['mode'],d['attachment'],', '.join(d['evidence'])])+'|')
    lines += ["", f"로그 수집: {logs.get('collection', 'not_collected')} · 관련 기록: {logs.get('matched_events',0)} · 저장 기록: {logs.get('retained_events',0)}", ""]
    lines += ["- "+cell(x) for x in logs.get('observations', [])]
    if logs.get("origin"):
        lines.append("로그 출처 · " + cell(logs["origin"]))
    if "integrity" in data:
        result = data["integrity"]
        status = {"match": "일치", "mismatch": "불일치", "not_checked": "미검사"}
        lines += ["", "## 파일 검증", "", f"검사 시각 · {cell(result['checked_at'])}",
                  f"- SHA-256 · `{cell(result['sha256'])}`",
                  f"- 해시 비교 · {status[result['checksum']]}",
                  f"- Ed25519 서명 · {status[result['signature']]}", "", "## 수집 기록"]
    lines += ["", "|수집원|상태|상세|", "|---|---|---|"]
    for s in usb.get('sources', [])+logs.get('sources', []):
        lines.append('|'+ '|'.join(cell(s.get(k,'')) for k in ('source','status','detail'))+'|')
    lines += ["", "최근 기록 최대 100개입니다. 전체 보관 범위는 report.json에서 확인하세요.", "",
              "|시각|분류|프로세스|메시지|", "|---|---|---|---|"]
    for e in logs.get('events', [])[-100:]:
        lines.append('|'+ '|'.join(cell(e[k]) for k in ('timestamp','category','process','message'))+'|')
    lines += ["", "원본 로그·장치 일련번호는 저장하지 않습니다. 자유 형식 메시지의 자동 마스킹에는 한계가 있으므로 외부 공유 전 내용을 확인하세요.", "",
              "[Apple 공식 Mac 펌웨어 복구 안내](https://support.apple.com/ko-kr/108900) · "
              "[USB ID 참고](https://usb-ids.gowdy.us/read/UD/05ac)", ""]
    return '\n'.join(lines)


def html_report(data):
    serialized = json.dumps(data, ensure_ascii=False).replace('<', '\\u003c').replace('>', '\\u003e').replace('&', '\\u0026')
    return HTML.replace('__REPORT_JSON__', serialized)


def write_bundle(data, destination):
    root = Path(destination).expanduser()
    root.mkdir(parents=True, mode=0o700, exist_ok=False)
    clean = _clean_report(data)
    save_private(root/'report.json', json.dumps(clean, ensure_ascii=False, indent=2)+'\n')
    save_private(root/'report.md', markdown(clean))
    save_private(root/'report.html', html_report(clean))
    return root.resolve()


HTML = r'''<!doctype html>
<html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>checkm9 · USB & 복구 진단</title>
<style>
:root{color-scheme:light;--ink:#172536;--muted:#5c6b7e;--line:#dae2ec;--blue:#245ccc}*{box-sizing:border-box}body{margin:0;background:#f3f6fa;color:var(--ink);font:15px/1.6 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}main{max-width:1160px;margin:44px auto;padding:0 24px}header{display:flex;align-items:flex-start;justify-content:space-between;gap:16px}.brand{font-size:34px;font-weight:800;letter-spacing:-1.5px}.brand span{color:var(--blue)}h1{font-size:19px;margin:4px 0}h2{font-size:19px;margin:0 0 14px}.muted{color:var(--muted)}.badge{background:#e6eefc;color:#244c9b;border-radius:30px;padding:7px 12px;font-size:12px;font-weight:600}.cards{display:grid;grid-template-columns:repeat(4,1fr);gap:14px;margin:28px 0}.card,section{background:white;border:1px solid var(--line);border-radius:14px;padding:22px}.number{font-size:32px;font-weight:700;line-height:1.2;margin-bottom:7px}section{margin:18px 0}table{width:100%;border-collapse:collapse;text-align:left;font-size:13px}th{color:var(--muted);font-weight:600;background:#f8fafc}td,th{border-bottom:1px solid #e9eef4;padding:11px 9px;vertical-align:top}td.message{white-space:pre-wrap;overflow-wrap:anywhere;max-width:620px}.table-wrap{overflow-x:auto}.controls{display:flex;gap:12px;flex-wrap:wrap;margin:14px 0}input,select{font:inherit;padding:9px 12px;border:1px solid var(--line);border-radius:8px}input{min-width:230px;flex:1}.error{color:#a52222}.warning{color:#8d5b08}.empty{padding:16px;color:var(--muted);background:#f8fafc;border-radius:8px}.source{font:12px/1.6 ui-monospace,monospace;overflow-wrap:anywhere}summary{cursor:pointer;padding:12px 0;font-weight:600}footer{font-size:12px;color:var(--muted);padding:20px 0}a{color:var(--blue)}@media(max-width:700px){.cards{grid-template-columns:repeat(2,1fr)}main{margin:22px auto;padding:0 14px}header{display:block}.badge{display:inline-block;margin-top:12px}section{padding:16px}.number{font-size:27px}}
</style></head><body><main>
<header><div><div class="brand">checkm<span>9</span></div><h1>USB 장치와 복구 기록</h1><div id="stamp" class="muted"></div></div><div class="badge">읽기 전용 · 로컬 보고서</div></header>
<div class="cards"><div class="card"><div class="number" id="dfu"></div>DFU 후보</div><div class="card"><div class="number" id="internal"></div>호스트 내부 USB</div><div class="card"><div class="number" id="events"></div>관련 로그</div><div class="card"><div class="number" id="errors"></div>오류 기록</div></div>
<section id="integrity" hidden><h2>파일 검증</h2><div id="file-status"></div><p id="digest" class="source"></p><div id="checked-at" class="muted"></div></section>
<section id="usb-section"><h2>현재 연결 상태</h2><p id="usb-state" class="muted"></p><div id="external-devices"></div><details><summary id="internal-title">호스트 내부 USB 장치</summary><div id="internal-devices"></div></details><p class="muted">DFU 표시는 대상 모델, Finder 인식 또는 복구 성공을 확정하지 않습니다.</p></section>
<section><h2>복구 로그에서 확인된 내용</h2><div id="observations"></div><p class="muted">현재 연결 장치와 과거 로그가 같은 기기의 기록인지는 확인하지 않습니다. 아래 기록은 원본 수집 순서로 표시됩니다.</p><div class="controls"><label>표시 <select id="severity"><option value="all">전체</option><option value="error">오류</option><option value="warning">주의</option><option value="info">진행 정보</option></select></label><input id="search" aria-label="로그 검색" placeholder="메시지·프로세스·오류 코드 검색"></div><div id="event-count" class="muted"></div><div class="table-wrap"><table><thead><tr><th>시각 / 출처</th><th>분류</th><th>메시지</th></tr></thead><tbody id="timeline"></tbody></table></div></section>
<section><h2>수집 범위와 상태</h2><div id="sources"></div><p class="muted">일련번호·계정·토큰 등은 저장 전에 자동으로 가립니다. 자유 형식 메시지의 완전한 익명화는 보장되지 않습니다.</p></section>
<footer>checkm9 0.1 · 원본 소프트웨어와 로그를 변경하지 않습니다. <a href="https://support.apple.com/ko-kr/108900" rel="noreferrer">Apple 공식 복구 안내</a> · <a href="https://usb-ids.gowdy.us/read/UD/05ac" rel="noreferrer">USB ID 참고</a></footer>
</main><script type="application/json" id="data">__REPORT_JSON__</script><script>
const data=JSON.parse(document.getElementById('data').textContent), usb=data.usb||{}, logs=data.logs||{};
const el=id=>document.getElementById(id), put=(id,text)=>{el(id).textContent=text};
put('stamp',data.created_at+' · macOS '+(data.host.macos||'미확인')+' · '+data.host.architecture);
const hasUSB=data.usb && usb.collection!=='unavailable';
put('dfu',hasUSB?usb.dfu_candidates:'—');put('internal',hasUSB?usb.host_internal_devices:'—');put('events',data.logs?logs.matched_events:'—');put('errors',data.logs?((logs.severities||{}).error||0):'—');
el('usb-section').hidden=!data.usb;el('observations').parentElement.hidden=!data.logs;
if(logs.origin)put('observations','출처 · '+logs.origin);
if(data.integrity){
  const f=data.integrity, labels={match:'일치',mismatch:'불일치',not_checked:'미검사'};
  el('integrity').hidden=false;
  put('file-status','해시 비교 · '+labels[f.checksum]+'　 Ed25519 서명 · '+labels[f.signature]);
  put('digest','SHA-256 · '+f.sha256);put('checked-at',f.checked_at+' · '+f.size+' bytes');
}
put('usb-state','수집 상태: '+(usb.collection||'미수집')+' · '+(usb.captured_at||''));
const modes={host_internal:'호스트 내부',apple_dfu:'Apple DFU',dfu_reported:'DFU 이름 확인',recovery_reported:'Recovery 이름 확인',usb:'일반 USB'};
function devices(id,rows){const node=el(id);if(!rows.length){const p=document.createElement('p');p.className='empty';p.textContent='이 범주에서 관찰된 장치가 없습니다.';node.append(p);return}const table=document.createElement('table');for(const d of rows){const tr=document.createElement('tr');for(const text of [d.name,(d.vendor_id||'?')+':'+(d.product_id||'?'),modes[d.mode]||d.mode,d.sources.join(' + ')]){const td=document.createElement('td');td.textContent=text;tr.append(td)}table.append(tr)}node.append(table)}
devices('external-devices',(usb.devices||[]).filter(d=>d.attachment!=='host_internal'));devices('internal-devices',(usb.devices||[]).filter(d=>d.attachment==='host_internal'));
for(const text of logs.observations||[]){const p=document.createElement('p');p.textContent=text;el('observations').append(p)}
for(const s of [...usb.sources||[],...logs.sources||[]]){const p=document.createElement('p');p.className='source';p.textContent=s.source+' · '+s.status+(s.last?' · 최근 '+s.last:'')+(s.detail?' · '+s.detail:'');el('sources').append(p)}
function render(){const q=el('search').value.toLowerCase(),severity=el('severity').value;const rows=(logs.events||[]).filter(e=>(severity==='all'||e.severity===severity)&&[e.message,e.process,...e.error_codes].join(' ').toLowerCase().includes(q));el('timeline').replaceChildren();put('event-count','보관 '+(logs.retained_events||0)+'개 중 검색 '+rows.length+'개 · 최근 최대 400개 표시'+(logs.events_truncated?' · 보관 한도로 일부 기록 생략':''));for(const e of rows.slice(-400)){const tr=document.createElement('tr');for(const [index,text] of [(e.timestamp||'시각 미기록')+'\n'+e.process+'\n'+e.source+':'+e.line,e.category+(e.error_codes.length?' · '+e.error_codes.join(', '):''),e.message].entries()){const td=document.createElement('td');td.textContent=text;td.className=index===2?'message':index===1?e.severity:'source';tr.append(td)}el('timeline').append(tr)}}el('search').addEventListener('input',render);el('severity').addEventListener('change',render);render();
</script></body></html>'''

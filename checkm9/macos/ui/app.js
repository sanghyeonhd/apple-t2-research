'use strict';
for (const type of ['dragover','drop']) document.addEventListener(type, event => event.preventDefault());
const $ = id => document.getElementById(id);
const all = q => [...document.querySelectorAll(q)];
const icons = {
  grid: 'M3 3h7v7H3z M14 3h7v7h-7z M3 14h7v7H3z M14 14h7v7h-7z',
  usb:'M12 22V3m-3 3 3-4 3 4M5 10v3l7 5m7-11v4l-7 5M4 8a1 1 0 1 0 2 0 1 1 0 1 0-2 0M18 5h2v2h-2z',
  list:'M8 5h13M8 12h13M8 19h13M3 5h.8M3 12h.8M3 19h.8',
  shield:'M12 2 3 6v5q0 7 9 11 9-4 9-11V6z M8 12l3 3 5-6',
  doc:'M5 2h10l4 4v16H5z M14 2v5h5M9 12h6M9 16h6',
  mac:'M4 4h16v13H4z M1 20h22',lock:'M5 10h14v11H5z M8 10V7a4 4 0 0 1 8 0v3M12 14v3',
  save:'M4 14v6h16v-6M12 3v12m-5-5 5 5 5-5',pulse:'M2 12h5l3-9 4 18 3-9h5',
  right:'M9 5l7 7-7 7',refresh:'M20 10a8 8 0 1 0-1 7M20 4v6h-6',
  folder:'M2 5h8l2 3h10v12H2z',copy:'M8 8h12v13H8z M4 16V3h12'
};
const state = {period:'1h',files:{},busy:false,limit:75};
const types = {usb:'일반 USB',host_internal:'Mac 내부',apple_dfu:'Apple DFU',dfu_reported:'DFU 표시',recovery_reported:'복구 모드 표시'};
const categories = {phase:'진행',error:'오류',disconnection:'연결 끊김',storage:'저장 공간',completion_record:'완료 기록',download:'다운로드',timeout:'시간 초과',authentication:'인증',dfu:'DFU'};
const checks={match:'일치',mismatch:'불일치',not_checked:'미검사'};
const statuses={ok:'정상',complete:'수집 완료',partial:'일부 수집',unavailable:'수집 불가',timeout:'시간 초과',truncated:'용량 제한',parse_partial:'일부 해석 실패',error:'오류',too_large:'크기 초과',parse_error:'해석 실패',unsupported_encoding:'인코딩 오류'};
function send(action,extra={}){
  window.webkit.messageHandlers.diagnostics.postMessage(JSON.stringify({action,period:state.period,...extra}));
}
function node(tag,cls='',text){
  const element=document.createElement(tag);
  if(cls)element.className=cls;
  if(text!=null) element.textContent=text;
  return element;
}
function draw(el,name){
  const svg=document.createElementNS('http://www.w3.org/2000/svg','svg');
  const path=document.createElementNS(svg.namespaceURI,'path');
  for(const [k,v] of Object.entries({viewBox:'0 0 24 24',stroke:'currentColor',fill:'none','stroke-width':1.8,'stroke-linecap':'round','stroke-linejoin':'round','aria-hidden':'true'}))svg.setAttribute(k,v);
  path.setAttribute('d',icons[name]);svg.append(path);el.append(svg);return el;
}
function icon(name,accent=false){return draw(node('i','iconbox'+(accent?' teal':'')),name)}
function tag(text,cls=''){return node('span','tag '+cls,text)}
function btn(label,action,cls='',field){
  const b=node('button',cls,label);b.dataset.do=action;
  if(field)b.dataset.field=field;
  return b;
}
function pair(title,sub){
  const box=node('div','grow');
  const label=node('strong','clip',title);label.title=title;box.append(label);
  if(sub){const small=node('small','clip',sub);small.title=sub;box.append(small)}
  return box;
}
function empty(symbol,title,sub,...actions){
  const el=node('div','empty');
  el.append(icon(symbol),node('strong','',title),node('p','',sub));
  if(actions.length){const bar=node('div','actions');bar.append(...actions);el.append(bar)}
  return el;
}
function openPage(id){
  all('.page').forEach(p=>p.hidden=p.id!==id);
  for(const el of all('nav button')){
    const selected=el.dataset.go===id;el.classList.toggle('active',selected);
    if(selected){$('title').textContent=el.textContent;el.setAttribute('aria-current','page')}
    else el.removeAttribute('aria-current');
  }
  document.querySelector('main').scrollTop=0;
  if(id==='logs'&&state.logs) renderEvents();
}
function stamp(value){return value?new Date(value).toLocaleString('ko-KR',{month:'numeric',day:'numeric',hour:'2-digit',minute:'2-digit',second:'2-digit'}):''}
function sources(id,part){
  const holder=$(id);holder.replaceChildren();
  for(const s of part.sources){
    const row=node('div');
    const detail=s.status==='ok'&&s.detail;
    row.append(tag(detail?'수집 메시지':statuses[s.status]||s.status,s.status==='ok'&&!detail?'ok':'warning'),
      document.createTextNode('　'+s.source+(s.detail?' · '+s.detail:'')+(s.parse_errors?' · 해석 실패 '+s.parse_errors+'건':'')));
    holder.append(row);
  }
}
function renderUSB(){
  const u=state.usb;if(!u)return;
  const rows=u.devices, count=rows.length, failed=u.collection==='unavailable';
  $('headline').textContent=failed?'장치 목록을 읽지 못했습니다':count?'USB 장치 '+count+'개 감지':'감지된 USB 장치 없음';
  $('summary').textContent=failed?'USB 장치 탭에서 수집 상태를 확인하세요.':
    (u.collection==='partial'?'일부 수집 · ':'')+'외부 또는 미확인 '+(count-u.host_internal_devices)+'개　·　Mac 내부 '+u.host_internal_devices+'개';
  $('scanTime').textContent=stamp(u.captured_at)+'  ·  '+statuses[u.collection];
  const sorted=[...rows].sort((a,b)=>a.attachment.localeCompare(b.attachment));
  for(const mini of [true,false]){
    const filter=mini?'all':$('deviceFilter').value;
    const items=sorted.filter(d=>filter==='all'||d.attachment===filter);
    const box=$(mini?'devicesMini':'devices');box.replaceChildren();
    if(!mini)$('deviceCount').textContent='장치 목록 · '+items.length;
    for(const d of items.slice(0,mini?4:items.length)){
      const row=node('div','row'), internal=d.attachment==='host_internal';
      const details=(d.vendor_id||'?')+' : '+(d.product_id||'?')+(mini?'':'　·　'+d.sources.join(' + '));
      row.append(icon(internal?'mac':'usb',!internal),pair(d.name,details),tag(types[d.mode]||d.mode,internal?'':'info'));
      box.append(row);
    }
    if(!items.length)box.append(empty('usb',failed?'수집 불가':'표시할 장치가 없습니다',failed?'아래 수집 상태를 확인하세요.':'연결과 필터를 확인하세요.',btn('다시 스캔','usb')));
  }
  sources('usbSources',u);
}
function logRow(e,mini){
  const row=node('div','event'),meta=node('div','pair');
  meta.append(tag(categories[e.category]||e.category,e.severity),node('span','',e.error_codes.join(', ')),node('small','',e.timestamp||'시각 미기록'));
  const msg=node('p',mini?'clip':'',e.message);if(mini)msg.style.whiteSpace='nowrap';
  row.append(meta,msg);
  if(!mini)row.append(node('small','',e.process+' · '+e.source+' #'+e.line+(e.message_truncated?' · 일부 생략':'')));
  return row;
}
function renderLogs(){
  const l=state.logs,mini=$('recent'),info=$('logInfo');
  mini.replaceChildren();info.replaceChildren();
  if(!l){mini.append(empty('list','복구 기록 살펴보기','최근 macOS 로그에서 복구 단계와 오류를 찾습니다.',btn('로그 수집','logs'),btn('예시 보기','sample','link')))}
  else{
    const banner=node('div','meta');
    banner.append(node('strong','',l.origin),tag('관련 '+l.matched_events+'건'),tag('오류 '+(l.severities.error||0)+'건',l.severities.error?'error':''),tag(statuses[l.collection],l.collection==='complete'?'ok':'warning'),node('small','',stamp(l.captured_at)));
    info.append(banner);
    const meta=node('div','row');
    meta.append(pair(l.origin,'관련 '+l.matched_events+'건 · 오류 '+(l.severities.error||0)+'건'),tag(statuses[l.collection],l.collection==='complete'?'ok':'warning'));mini.append(meta);
    for(const e of l.events.slice(-2).reverse()) mini.append(logRow(e,true));
    if(!l.events.length)mini.append(empty('list',l.collection==='complete'?'관련 기록 없음':'수집 제한','기간이나 로그 출처를 확인하세요.'));
    sources('logSources',l);
    for(const message of l.observations)$('logSources').append(node('div','',message));
  }
  state.limit=75;$('query').value='';$('severity').value='all';renderEvents();
}
function renderEvents(){
  const l=state.logs,box=$('timeline');box.replaceChildren();
  if(!l){box.append(empty('list','아직 수집한 로그가 없습니다','이 Mac에서 수집하거나 내보낸 로그 파일을 불러오세요.',btn('예시 로그 열기','sample')));return}
  const query=$('query').value.toLowerCase(),filter=$('severity').value;
  const matches=l.events.filter(e=>(filter==='all'||e.severity===filter)&&[e.process,e.message,e.timestamp,...e.error_codes].join(' ').toLowerCase().includes(query)).reverse();
  box.append(node('small','row','보관 '+l.retained_events+'건 중 '+matches.length+'건 · 원본 역순'+(l.events_truncated?' · 일부 생략':'')));
  for(const e of matches.slice(0,state.limit))box.append(logRow(e,false));
  if(!matches.length)box.append(empty('list','표시할 기록 없음','검색어나 수집 상태를 확인하세요.'));
  if(matches.length>state.limit){const b=node('button','more','더 보기');b.onclick=()=>{state.limit+=75;renderEvents()};box.append(b)}
}
function renderFiles(){
  $('picker').replaceChildren();
  for(const [field,title,detail,symbol] of [['data','검사할 파일','SHA-256 계산 대상','doc'],['public_key','공개키','Ed25519 · PEM 형식','shield'],['signature','서명 파일','64바이트 원본 서명','doc']]){
    const row=node('div','row'),name=state.files[field];
    row.append(icon(symbol,!!name),pair(title,name||detail));
    if(name)row.append(btn('해제','clear','link',field));
    row.append(btn(name?'변경':'선택','pick','',field));$('picker').append(row);
  }
  const f=state.integrity,section=$('result');
  section.replaceChildren();section.hidden=!f;
  if(!f)return;
  const top=node('div','sectionhead');
  top.append(node('h3','','검사 결과'),node('small','',f.size.toLocaleString()+' bytes · '+stamp(f.checked_at)));
  section.append(top);
  const digest=node('div','row');
  digest.append(node('code','mono grow',f.sha256),btn('해시 복사','copy'));section.append(digest);
  for(const [title,key] of [['SHA-256 비교','checksum'],['Ed25519 서명','signature']]){
    const row=node('div','row');
    row.append(node('b','grow',title),tag(checks[f[key]],f[key]==='match'?'ok':f[key]==='mismatch'?'error':''));
    section.append(row);
  }
}
function reportSummary(){
  $('included').replaceChildren();
  const u=state.usb,l=state.logs,f=state.integrity;
  for(const [symbol,title,sub] of [['usb','USB 장치',u&&statuses[u.collection]+' · '+stamp(u.captured_at)],['list','복구 로그',l&&l.origin+' · '+l.matched_events+'건'],['shield','파일 검증',f&&'해시 비교 '+checks[f.checksum]+' · 서명 '+checks[f.signature]]]){
    const row=node('div','row');
    row.append(icon(symbol,!!sub),pair(title,sub||'결과 없음'),tag(sub?'포함':'제외',sub?'ok':''));
    $('included').append(row);
  }
}
function controls(){
  const working=!!state.busy;
  all('[data-do],.period,#expected').forEach(el=>el.disabled=working);
  $('save').disabled=working||!(state.usb||state.logs||state.integrity);
  $('runCheck').disabled=working||!state.files.data;
  $('progress').hidden=!working;
  $('stop').hidden=!['usb','full','logs','archive'].includes(state.busy);
  $('busy').textContent=({usb:'USB 확인 중',full:'전체 진단 중',logs:'로그 수집 중',check:'파일 검사 중',export:'저장 중'})[state.busy]||'로그 분석 중';
}
function notify(text,bad=false){
  $('notice').textContent=text;$('message').classList.toggle('bad',bad);$('message').hidden=false;
  document.querySelector('main').scrollTop=0;
}
window.receive=p=>{
  Object.assign(state,p);
  if(p.version){$('version').textContent='v'+p.version;$('host').textContent=p.host}
  if(p.busy)$('message').hidden=true;
  if(p.clearResult)delete state.integrity;
  if(p.usb)renderUSB();
  if(p.logs)renderLogs();
  if(p.integrity||p.clearResult||p.files)renderFiles();
  if(p.saved){
    $('lastExport').hidden=false;$('savedName').textContent=p.saved;
    openPage('reports');notify('보고서 3개를 새 폴더에 저장했습니다.');
  }
  if(p.notice||p.error)notify(p.error||p.notice,!!p.error);
  reportSummary();controls();
};
all('[data-icon]').forEach(el=>draw(el,el.dataset.icon));
all('.period').forEach(el=>{
  for(const [v,t] of Object.entries({'15m':'15분','1h':'1시간','24h':'24시간','7d':'7일','30d':'30일'}))el.add(new Option('최근 '+t,v));
  el.value=state.period;
  el.onchange=()=>{state.period=el.value;all('.period').forEach(p=>p.value=state.period)};
});
document.addEventListener('click',e=>{
  const b=e.target.closest('button');if(!b||b.disabled)return;
  if(b.dataset.go){$('message').hidden=true;openPage(b.dataset.go);return}
  const action=b.dataset.do;
  if(action){
    if((action==='sample'||action==='logs')&&!$('home').hidden)openPage('logs');
    send(action,{field:b.dataset.field,expected:action==='check'?$('expected').value:''});
  }
});
$('dismiss').onclick=()=>$('message').hidden=true;
$('stop').onclick=()=>send('stop');
$('query').oninput=$('severity').onchange=()=>{state.limit=75;renderEvents()};
$('deviceFilter').onchange=renderUSB;
$('expected').oninput=()=>{if(state.integrity){delete state.integrity;renderFiles();send('invalidate')}};
renderLogs();renderFiles();reportSummary();controls();send('ready');


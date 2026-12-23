/// 어디서든 브라우저로 여는 관리 콘솔 (설치 없음). 관리자 비밀번호 + 2단계 코드로 로그인.
const webConsoleHtml = r'''<!doctype html><html lang="ko"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>ROYALBOSS 관리</title>
<style>
:root{--bg:#111113;--sf:#1a1a1e;--tx:#ededef;--mu:#9a9aa3;--ac:#7c8cff;--bd:#2a2a30;--ok:#3ddc84;--no:#ff5c5c}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--tx);font:15px/1.5 Pretendard,Inter,system-ui,sans-serif}
.w{max-width:960px;margin:0 auto;padding:24px}h1{font-size:18px;margin:0 0 16px}h2{font-size:15px;margin:24px 0 8px;color:var(--mu)}
.c{background:var(--sf);border:1px solid var(--bd);border-radius:8px;padding:16px;margin-bottom:12px}
input{background:var(--bg);color:var(--tx);border:1px solid var(--bd);border-radius:8px;padding:8px 10px;margin:4px 4px 4px 0}
button{background:var(--ac);color:#fff;border:0;border-radius:8px;padding:8px 14px;cursor:pointer;margin:2px}
button.g{background:transparent;border:1px solid var(--bd);color:var(--tx)}button.n{background:var(--no)}
table{width:100%;border-collapse:collapse}td,th{text-align:left;padding:8px;border-bottom:1px solid var(--bd);font-size:14px}
.m{color:var(--mu);font-size:13px}.dot{display:inline-block;width:8px;height:8px;border-radius:4px;margin-right:6px}
code{font-family:"JetBrains Mono",monospace;font-size:13px}
</style></head><body><div class="w">
<h1>ROYALBOSS 원격 관리</h1>
<div id="login" class="c"><div class="m">관리자 비밀번호와 2단계 인증 앱의 6자리 코드</div>
<input id="pw" type="password" placeholder="비밀번호"><input id="code" inputmode="numeric" placeholder="2단계 코드">
<button onclick="login()">로그인</button> <a href="#" onclick="lost();return false" class="m">비밀번호나 인증 앱을 잃어버렸어요</a><div id="err" class="m"></div>
<div id="rec" hidden><div class="m" id="recmsg"></div><input id="rcode" inputmode="numeric" maxlength="8" placeholder="메일로 받은 8자리 숫자"><button onclick="recLogin()">복구 코드로 로그인</button></div></div>
<div id="reset" class="c" hidden><div class="m">복구 코드로 들어왔습니다. 새 관리자 비밀번호(12자 이상)를 정하세요. 인증 앱도 새로 등록해야 합니다.</div>
<input id="npw" type="password" placeholder="새 비밀번호"><input id="npw2" type="password" placeholder="새 비밀번호 확인"><button onclick="resetAdmin()">다시 정하기</button><div id="rerr" class="m"></div>
<div id="newkey" hidden><div class="m">인증 앱(Google Authenticator 등)에 아래 키를 직접 입력해 새로 등록하세요. 이 화면을 닫으면 다시 볼 수 없습니다.</div><code id="keytxt"></code></div></div>
<div id="app" hidden>
<h2>기기</h2><div id="devs" class="c"></div>
<h2>승인 대기</h2><div id="reqs" class="c"></div>
<h2>기능 개선 요청 <span id="fbn"></span></h2><div id="fb" class="c"></div>
<h2>새 API 업체 (정기 리서치)</h2><div class="c"><div class="m" id="scoutAt"></div><button class="g" onclick="scout()">지금 리서치</button><div id="news"></div></div>
<h2>접속 주소</h2><div class="c m" id="addr"></div>
<h2>관리자 신원·보안 (가짜 관리자 PC 차단)</h2><div class="c" id="idbox"></div>
<h2>계정</h2><div class="c"><input id="nn" placeholder="새 계정 이름"><input id="np" type="password" placeholder="비밀번호">
<button onclick="mk()">계정 만들기</button><table id="accs"></table></div>
<h2>감사 로그</h2><div id="audit" class="c m"></div></div></div>
<script>
let T='';const $=i=>document.getElementById(i);
async function api(p,b){const r=await fetch('/admin/api/'+p,{method:b?'POST':'GET',headers:{'content-type':'application/json',authorization:'Bearer '+T},body:b?JSON.stringify(b):undefined});const j=await r.json();if(!r.ok)throw j.error;return j}
async function post(u,b){const r=await fetch(u,{method:'POST',headers:Object.assign({'content-type':'application/json'},T?{authorization:'Bearer '+T}:{}),body:JSON.stringify(b||{})});const j=await r.json();if(!r.ok)throw j.error;return j}
async function lost(){try{$('err').textContent='복구 메일을 보내는 중…';const j=await post('/admin/api/recover_send');$('err').textContent='';$('rec').hidden=false;$('recmsg').textContent=j.sentTo+' 로 8자리 숫자를 보냈습니다. 10분 안에 넣으세요.'}catch(e){$('err').textContent=e}}
async function recLogin(){try{const j=await post('/admin/api/recover_login',{code:$('rcode').value});T=j.token;$('login').hidden=true;$('reset').hidden=false;$('app').hidden=false;load();setInterval(load,5000)}catch(e){$('err').textContent=e}}
async function resetAdmin(){try{if($('npw').value!==$('npw2').value)throw '두 비밀번호가 다릅니다';const j=await post('/admin/api/reset_admin',{password:$('npw').value});$('rerr').textContent='새 비밀번호를 저장했습니다.';$('newkey').hidden=false;$('keytxt').textContent=j.totp}catch(e){$('rerr').textContent=e}}
async function login(){try{const r=await fetch('/admin/api/login',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({password:$('pw').value,code:$('code').value})});const j=await r.json();if(!r.ok)throw j.error;T=j.token;$('login').hidden=true;$('app').hidden=false;load();setInterval(load,5000)}catch(e){$('err').textContent=e}}
const TN={pii:'개인정보 허용',project_run:'프로젝트 실행',app_update:'앱 업데이트 시작'};
function esc(s){return String(s).replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]))}
async function load(){const s=await api('state');
devs(s);const p=s.requests.filter(r=>r.status=='pending');
$('reqs').innerHTML=p.length?p.map(r=>`<div><b>${esc(TN[r.type]||r.type)}</b> · ${esc(r.account)} · <code>${esc(r.detail)}</code> <span class="m">${esc(r.created.slice(0,16))}</span><br><button onclick="dec('${r.id}',true)">${r.type=='app_update'?'업데이트 시작':'승인'}</button><button class="n" onclick="dec('${r.id}',false)">거절</button></div>`).join('<hr style="border-color:var(--bd)">'):'<span class="m">대기 중인 요청이 없습니다</span>';
$('accs').innerHTML='<tr><th>계정</th><th>프로젝트 실행</th><th>앱 업데이트</th><th>개인정보 허용 업체</th><th></th></tr>'+s.accounts.map(a=>`<tr><td><span class="dot" style="background:${a.perms.disabled?'var(--no)':'var(--ok)'}"></span>${esc(a.name)}</td><td><button class="g" onclick="perm('${a.id}','runProjects',${!a.perms.runProjects})">${a.perms.runProjects?'자동 허용':'매번 승인'}</button></td><td><button class="g" onclick="perm('${a.id}','appUpdate',${!a.perms.appUpdate})">${a.perms.appUpdate?'자동':'관리자 시작'}</button></td><td>${(a.perms.piiProviders||[]).map(x=>`<code>${esc(x)}</code> <a href="#" onclick="pii('${a.id}','${esc(x)}',false)">해제</a>`).join(', ')||'<span class="m">없음 (CLI만)</span>'}</td><td><button class="g" onclick="perm('${a.id}','disabled',${!a.perms.disabled})">${a.perms.disabled?'켜기':'정지'}</button></td></tr>`).join('');
const FS={new:'새 요청',seen:'확인함',planned:'반영 예정',done:'반영 완료',declined:'보류'};
$('fbn').innerHTML=s.newFeedback?`<span class="dot" style="background:var(--no)"></span>${s.newFeedback}건 새로`:'';
$('fb').innerHTML=(s.feedback||[]).length?(s.feedback||[]).slice(0,50).map(f=>`<div><b>${esc(FS[f.status])}</b> · ${esc(f.account)} · <span class="m">${esc(f.created.slice(0,16).replace('T',' '))}</span><br>${esc(f.text)}${f.reply?`<div class="m">답변: ${esc(f.reply)}</div>`:''}<br>${Object.keys(FS).filter(k=>k!='new').map(k=>`<button class="g" onclick="fbs('${f.id}','${k}')">${FS[k]}</button>`).join('')}<button class="g" onclick="fbr('${f.id}')">답변</button></div>`).join('<hr style="border-color:var(--bd)">'):'<span class="m">아직 요청이 없습니다</span>';
const pn=(s.providerNews||[]).filter(n=>n.status=='pending');
$('scoutAt').textContent='마지막 리서치: '+(s.scoutAt?s.scoutAt.slice(0,16).replace('T',' '):'아직 없음')+' · 승인한 업체만 앱의 "키 미등록" 탭에 알림이 뜹니다';
$('news').innerHTML=pn.length?pn.map(n=>`<div><b>${esc(n.name)}</b> <code>${esc(n.baseUrl)}</code> <a href="${esc(n.keyUrl)}" target="_blank" rel="noopener">키 발급</a> <span class="m">${esc((n.found||'').slice(0,10))}</span> <button onclick="prov('${esc(n.id)}',true)">승인 (앱에 알림)</button><button class="n" onclick="prov('${esc(n.id)}',false)">거절</button></div>`).join(''):'<span class="m">승인을 기다리는 새 업체가 없습니다</span>';
$('addr').innerHTML='지금 공개 주소: <code>'+esc(s.publicUrl||'(터널 꺼짐)')+'</code><br>IP가 바뀌어도 앱은 같은 망 자동 탐색·최근 주소·랑데부 위치로 다시 찾습니다.';
idbox(s.identity||{});
$('audit').innerHTML=s.audit.slice(0,50).map(a=>`${esc(a.at.slice(0,19).replace('T',' '))} · ${esc(a.who)} · ${esc(a.what)}`).join('<br>')}
function idbox(id){const rev=(id.revoked||[]);$('idbox').innerHTML=`
<div class="m">클라이언트(앱)는 이 루트 공개키를 믿도록 핀닝됩니다. 다른 관리자 PC는 아래에서 등록(인증서 발급)해야 앱이 신뢰합니다. 탈취된 PC는 폐기하세요.</div>
<div>루트 신원 지문: <code>${esc(id.fingerprint||'-')}</code> ${id.isRoot?'<span class="m">(이 PC가 루트 CA)</span>':'<span class="m">(이 PC는 루트가 아님)</span>'}</div>
<div class="m" style="word-break:break-all">루트 공개키: <code>${esc(id.rootPub||'-')}</code></div>
<hr style="border-color:var(--bd)">
<b>다른 관리자 PC 등록</b><div class="m">새 관리자 PC의 신원 지문/공개키를 받아 인증서를 발급합니다.</div>
<input id="eid" placeholder="관리자 PC ID (예: office-pc)"><input id="elabel" placeholder="이름 (예: 사무실 PC)"><br>
<input id="epub" placeholder="그 PC의 공개키(base64)" style="width:100%"><br>
<button onclick="issue()">인증서 발급</button><div id="ecert" class="m" style="word-break:break-all"></div>
<hr style="border-color:var(--bd)">
<b>관리자 PC 폐기 (탈취 대비)</b><br><input id="rid" placeholder="폐기할 관리자 PC ID"><button class="n" onclick="revoke(true)">폐기</button><button class="g" onclick="revoke(false)">복구</button>
<div class="m">폐기 목록: ${rev.length?rev.map(x=>`<code>${esc(x)}</code>`).join(', '):'없음'}</div>
<hr style="border-color:var(--bd)">
<b>업데이트 서명</b><div class="m">배포 전 version.json에 이 PC 서명을 붙입니다. 서명 없는 업데이트는 앱이 거부합니다.</div>
<input id="spath" value="D:\\\\TEMP\\\\APP\\\\version.json" style="width:100%"><button onclick="signup()">version.json 서명</button><div id="smsg" class="m"></div>`}
async function issue(){try{const r=await api('issue_cert',{adminId:$('eid').value,label:$('elabel').value,pub:$('epub').value});$('ecert').textContent='발급됨 — 이 인증서를 그 PC에 넣으세요: '+JSON.stringify(r.cert);load()}catch(e){alert(e)}}
async function revoke(v){const id=$('rid').value;if(!id)return;if(v&&!confirm(id+' PC를 폐기할까요? 그 PC의 업데이트·명령을 앱이 더 이상 신뢰하지 않습니다.'))return;await api('revoke',{adminId:id,revoke:v});load()}
async function signup(){try{const r=await api('sign_update',{path:$('spath').value});$('smsg').textContent=r.message}catch(e){$('smsg').textContent=e}}
const CN={stop_jobs:'작업 중지',restart_app:'재시작',lock:'잠금',unlock:'잠금 해제',sync:'권한 동기화',start_update:'업데이트 시작'};
function devs(s){const now=Date.now();$('devs').innerHTML=s.devices.length?'<table><tr><th>기기</th><th>계정</th><th>상태</th><th>지금 AI</th><th>작업</th><th>CPU·메모리</th><th>원격 명령</th></tr>'+s.devices.map(d=>{const on=now-Date.parse(d.seen)<90000;return `<tr><td><span class="dot" style="background:${on?'var(--ok)':'var(--mu)'}"></span>${esc(d.device)}<div class="m">${esc(d.platform||'')} v${esc(d.version||'')}</div></td><td>${esc(d.account)}</td><td>${on?'온라인':'오프라인 · '+esc(d.seen.slice(5,16).replace('T',' '))}</td><td>${esc(d.current||'-')}</td><td>${esc(d.running??0)}</td><td>${esc(d.cpu??'-')}% · ${esc(d.mem??'-')}%</td><td>${Object.keys(CN).map(k=>`<button class="g" onclick="cmd('${esc(d.device)}','${k}')">${CN[k]}</button>`).join('')}<button class="g" onclick="msg('${esc(d.device)}')">알림</button></td></tr>`}).join('')+'</table>':'<span class="m">연결된 기기가 없습니다</span>'}
async function cmd(device,c,args){if(['stop_jobs','restart_app','lock'].includes(c)&&!confirm(CN[c]+' 명령을 보낼까요?'))return;await api('command',{device,cmd:c,args:args||{}});load()}
function msg(device){const t=prompt('보낼 알림');if(t)cmd(device,'message',{text:t})}
async function fbs(id,status){await api('feedback',{id,status});load()}
async function fbr(id){const t=prompt('답변');if(t!=null){await api('feedback',{id,reply:t});load()}}
async function prov(id,ok){await api('provider',{id,approve:ok});load()}
async function scout(){const r=await api('scout',{});alert('새 업체 '+r.added+'곳');load()}
async function dec(id,ok){await api('decide',{id,approve:ok});load()}
async function perm(account,key,value){await api('perm',{account,key,value});load()}
async function pii(account,provider,allow){await api('pii',{account,provider,allow});load()}
async function mk(){try{await api('accounts',{name:$('nn').value,password:$('np').value});$('nn').value=$('np').value='';load()}catch(e){alert(e)}}
</script></body></html>''';

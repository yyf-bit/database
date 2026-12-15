from pathlib import Path
d=Path('crime_demo')
out=d/'build/category_preview/web'
s=(d/'web/index.html').read_text(encoding='utf8')
head=s[:s.index('  <section id="login-page"')]
form=s[s.index('      <form'):s.index('      </form>')+13]
form='\n'.join(l for l in form.splitlines() if 'public_demo' not in l and 'login-note' not in l).replace('登录演示工作台','工作人员登录').replace('使用 MySQL 演示账号连接现有数据库。','请选择身份并输入登录密码。').replace('连接密码','登录密码').replace('输入该账号的 MySQL 登录密码','输入登录密码')
home="""<header class="app-header portal-head">
  <button class="brand" id="go-home" aria-label="返回首页"><span class="brand-mark">城</span><strong>城市犯罪事件管理</strong></button>
  <div class="identity"><button id="home-link" class="quiet" hidden>首页</button><span id="identity-role"></span><code id="identity-user"></code><button id="logout" class="quiet" hidden>退出登录</button><button id="sign-in" class="primary">工作人员登录</button></div>
</header>
<dialog id="login-page" aria-label="工作人员登录">
<button id="dismiss" class="quiet" aria-label="关闭登录">×</button>
"""+form+"""
</dialog>
<main id="home">
  <p class="eyebrow">洛杉矶地区 · 城市犯罪事件管理</p>
  <h1>选择访问分区</h1>
  <section class="portal-grid" aria-label="分区导航">
    <button data-page="statistics"><small>公众开放</small><strong>公共统计</strong><span>年度趋势、辖区分布与来源状态</span><b>查看统计 →</b></button>
    <button data-page="categories"><small>公众开放</small><strong>犯罪分类</strong><span>犯罪性质、大类与原始描述</span><b>浏览分类 →</b></button>
    <button data-page="cases"><small>办案与管理人员</small><strong>案件工作台</strong><span>区域案件办理、负责人调整与分析报告</span><b>进入工作台 →</b></button>
    <button data-page="accounts"><small>技术维护人员</small><strong>系统维护</strong><span>账号、角色与操作审计</span><b>进入维护区 →</b></button>
  </section>
</main>
<div id="app" hidden>
"""
(out/'index.html').write_text(head+home+s[s.index('    <div class="workspace">'):],encoding='utf8')
s=(d/'web/app.js').read_text(encoding='utf8')
s=s.replace("查看 LAPD 区域案件，仅可修改本人主办案件。","办理当前负责区域内的案件。").replace("查看 LASD 区域案件，仅可修改本人主办案件。","办理当前负责区域内的案件。").replace("按区域分派主办人员","调整区域负责人")
a=s.index('function showLogin()');b=s.index('const pages=',a)
s=s[:a]+"""function home(){
  $('#home').hidden=false;$('#app').hidden=true;$('#home-link').hidden=true;
  $('#content').replaceChildren();state.page='';
  if($('#modal').open)$('#modal').close();
}
function loginDialog(){
  $('#login-error').textContent='';$('#password').value='';
  $('#login-page').showModal();$('#password').focus();
}
function showLogin(){
  setProfile({profile:[],csrf:''});state.permissions=new Set(['public.read']);
  state.cases=[];state.duty=[];$('#identity-role').textContent='';
  $('#sign-in').hidden=false;$('#logout').hidden=true;home();
}
function enter(page){
  const entry=pages.find(x=>x[0]===page);
  if(!entry||!can(entry[2])){if(!state.user)loginDialog();else message('当前身份无权进入该分区');return;}
  $('#home').hidden=true;$('#home-link').hidden=false;$('#app').hidden=false;
  state.page=page;buildNav();loadPage();
}
"""+s[b:]
s=s.replace("$('#login-page').hidden=true;$('#app').hidden=false;buildNav();","$('#login-page').close();$('#sign-in').hidden=true;$('#logout').hidden=false;$('#home').hidden=true;$('#home-link').hidden=false;$('#app').hidden=false;buildNav();")
s=s.replace("try{const data=await api('/api/profile');setProfile(data);buildNav();","try{if(state.user){const data=await api('/api/profile');setProfile(data);buildNav();}").replace("if(state.user)content.replaceChildren","if(!$('#app').hidden)content.replaceChildren")
s=s.replace("api('/api/profile').then(async data=>{showApp(data);await loadPage();}).catch(()=>showLogin());","""showLogin();
$('#go-home').onclick=home;$('#home-link').onclick=home;
$('#sign-in').onclick=loginDialog;$('#dismiss').onclick=()=>$('#login-page').close();
document.querySelectorAll('[data-page]').forEach(b=>b.onclick=()=>enter(b.dataset.page));
if(sessionStorage.getItem('staff'))api('/api/profile').then(data=>{
  if(!state.page){showApp(data);home();}
}).catch(()=>sessionStorage.removeItem('staff'));""")
s=s.replace("state.page='';showApp(data);","sessionStorage.setItem('staff','yes');state.page='';showApp(data);").replace("await api('/api/logout',{});showLogin();","await api('/api/logout',{});sessionStorage.removeItem('staff');location.replace('/');")
s=s.replace("function can(p){return state.permissions.has(p);}","function can(p){return (!state.roles.includes('technician')||['public.read','audit.read','account.manage'].includes(p))&&state.permissions.has(p);}")
s=s.replace('可查看两个区域的案件，分派时仅显示对应区域的警员。','管理 LAPD 与 LASD 两个区域，可调整区域负责人。').replace('可查看授权区域的全部案件。只有本人主办且未结案的案件可修改。','可办理负责区域内的全部案件，已结案记录只读。')
s=s.replace("  const mine=el('input',{type:'checkbox'});","  state.duty=await api('/api/duty');")
s=s.replace("el('label',{},mine,' 仅本人主办'),",'').replace("mine:mine.checked?'1':'',",'').replace('&&!mine.checked','').replace('r.owner_id===state.userId&&','').replace("mine.checked?'当前条件下没有本人主办案件。':",'').replace('[region,status,mine]','[region,status]')
s=s.replace("  if(can('case.write'))actions.push", "  if(manager)actions.push(button('调整区域负责人',adjustDuty));\n  if(can('case.write'))actions.push")
s=s.replace('或主办人','').replace('主办人员','区域负责人').replace("r.police_name||'待分派'","dutyName(r)").replace('本页分派情况','本页区域分布')
s=s.replace("          manager&&r.case_status!=='closed'?button('分派',()=>assignCase(r),'quiet small'):null,",'')
s=s.replace('普通办案员统计本人案件，管理人员统计本辖区案件。','按当前负责区域统计，管理员可汇总两个区域。')
s=s.replace('function createCase(){',"""async function createCase(){
  const districts=await api('/api/district-options');
  const items=districts.map(x=>[x.district_id,x.district_name]);""")
s=s.replace("field('辖区编号','district_id','number','',{...req,min:1}),","field('报告辖区','district_id','select','',{...req,items:[['','请选择辖区'],...items]}),").replace("    field('主办警员编号','lead_police_id','number','',{min:1}),",'')
a=s.index('async function assignCase');b=s.index('function deleteCase',a)
s=s[:a]+"""function dutyName(r){return state.duty.find(d=>d.region_code===r.region_code)?.police_name||r.police_name||'未配置';}
async function adjustDuty(){
  const rows=await api('/api/duty');
  const x=rows.find(d=>d.region_code==='LAPD'),y=rows.find(d=>d.region_code==='LASD');
  if(!x||!y)throw Error('区域负责人配置不完整');
  openModal('调整区域负责人',formShell([
    field('区域分工','lapd_user_id','select',x.user_id,{items:[[x.user_id,x.police_name+' · LAPD / '+y.police_name+' · LASD'],[y.user_id,y.police_name+' · LAPD / '+x.police_name+' · LASD']]}),
    el('p',{class:'note'},'调整后两人的区域查看和办理权限同时切换。案件原始记录保持不变。')
  ],'保存分工',data=>api('/api/duty',data)));
}
"""+s[b:]
(out/'app.js').write_text(s,encoding='utf8')

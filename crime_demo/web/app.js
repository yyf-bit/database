'use strict';
const $=s=>document.querySelector(s);
const state={profile:[],csrf:'',page:'',cases:[],permissions:new Set(),roles:[],user:'',userId:''};
const roleNames={officer:'普通办案人员',manager:'辖区管理人员',regional_manager:'区域负责人',technician:'技术维护人员',public:'公众用户'};
const statusNames={filed:'已立案',investigating:'调查中',closed:'已结案',active:'正常',disable:'已停用',pending:'待处理',processing:'生成中',completed:'已完成',failed:'失败'};
const roleHints={officer_demo:'办理当前负责区域内的案件。',officer_second_demo:'办理当前负责区域内的案件。',manager_demo:'查看 LAPD 与 LASD 案件，调整区域负责人。',technician_demo:'管理业务账号和角色，查看操作日志，不查看案件详情。',public_demo:'查看按月份、行政区和类型汇总的公共统计。'};
function el(tag,attrs={},...children){const n=document.createElement(tag);for(const[k,v]of Object.entries(attrs)){if(k.startsWith('on'))n.addEventListener(k.slice(2).toLowerCase(),v);else if(k==='class')n.className=v;else if(k==='text')n.textContent=v;else if(k in n)n[k]=v;else n.setAttribute(k,v);}for(const c of children.flat(Infinity)){if(c!==null&&c!==undefined)n.append(c instanceof Node?c:document.createTextNode(String(c)));}return n;}
function message(text){const t=$('#toast');t.textContent=text;t.hidden=false;clearTimeout(message.timer);message.timer=setTimeout(()=>t.hidden=true,5000);}
function can(p){return (!state.roles.includes('technician')||['public.read','audit.read','account.manage'].includes(p))&&state.permissions.has(p);}
function badge(status){return el('span',{class:'badge '+(['closed','active','completed'].includes(status)?'green':['disable','failed'].includes(status)?'red':'blue')},statusNames[status]||status||'—');}
function metric(label,value,note=''){return el('div',{class:'metric'},el('span',{},label),el('strong',{},value),el('small',{},note));}
function summary(items){return el('div',{class:'summary'},items.map(x=>metric(...x)));}
function panel(title,sub,body,actions=[]){return el('section',{class:'panel'},el('div',{class:'panel-head'},el('div',{},el('h3',{},title),sub?el('p',{},sub):null),actions.length?el('div',{class:'toolbar'},actions):null),body);}
function table(columns,rows,empty='暂无数据'){if(!rows.length)return el('div',{class:'empty'},empty);return el('div',{class:'table-wrap'},el('table',{},el('thead',{},el('tr',{},columns.map(c=>el('th',{},c[0])))),el('tbody',{},rows.map(r=>el('tr',{},columns.map(c=>el('td',{class:c[2]||''},typeof c[1]==='function'?c[1](r):(r[c[1]]??'—'))))))));}
function button(text,action,cls='secondary small'){return el('button',{type:'button',class:cls,onclick:()=>Promise.resolve(action()).catch(e=>message(e.message))},text);}
async function api(url,data,navigation=false){const aggregate=data===undefined && /^\/api\/(statistics|categories)(?:[/?]|$)/.test(url);
  const guest=aggregate&&!state.user;
  const headers=navigation?{'X-Page-Load':'sidebar'}:{};const options={credentials:guest?'omit':'same-origin',headers};if(data!==undefined){options.method='POST';headers['Content-Type']='application/x-www-form-urlencoded;charset=UTF-8';if(state.csrf)headers['X-CSRF-Token']=state.csrf;options.body=new URLSearchParams(data).toString();}let response;try{response=await fetch(url,options);}catch{throw new Error('无法连接 C++ 后端，请确认服务正在运行。');}const result=await response.json();if(!response.ok){if(response.status===401&&!guest&&state.user){sessionStorage.removeItem('staff');showLogin();loginDialog();}throw new Error(displayAccount(result.error||'请求失败'));}return result;}
function setProfile(data){
  const destination=data.profile.length?'工作台':'首页';
  $('#home-link').textContent=destination;
  $('#go-home').setAttribute('aria-label','返回'+destination);state.profile=data.profile;state.csrf=data.csrf;state.permissions=new Set(data.profile.map(r=>r.permission_code).filter(Boolean));state.roles=[...new Set(data.profile.map(r=>r.role_code).filter(Boolean))];state.user=data.profile[0]?.user_name||'';state.userId=data.profile[0]?.user_id||'';$('#identity-role').textContent=state.roles.map(x=>roleNames[x]||x).join(' / ');const name=displayAccount(state.user);
  const roles=$('#identity-role');
  if(name&&roles.textContent&&name.startsWith(roles.textContent)){
    roles.textContent=name;
    $('#identity-user').textContent='';
  }else $('#identity-user').textContent=name;}
function home(){
  if(state.user){
    state.page='';
    buildNav();
    loadPage();
    return;
  }
  $('#home').hidden=false;$('#app').hidden=true;$('#home-link').hidden=true;
  $('#content').replaceChildren();state.page='';
  if($('#modal').open)$('#modal').close();
}
const loginOptions=Array.from($('#username').options);
const accountNames=new Map(loginOptions.map(option=>[option.value,option.textContent.trim()]));
accountNames.set('public_demo','公众用户');
function displayAccount(text){
  return String(text??'').replace(/\b[a-z0-9_]+_demo\b/gi,id=>accountNames.get(id)||id.slice(0,-5));
}
let loginRevision=0, fillTimer, passwordOwner='';
function invalidateFill(){
  clearTimeout(fillTimer);
  loginRevision++;
}
function loginAccount(){
  const selected=$('#username').value;
  return selected==='custom'?$('#staff-id').value.trim():selected;
}
async function fillPassword(manual=false){
  invalidateFill();
  const revision=loginRevision, account=loginAccount();
  if(!window.PasswordCredential||!navigator.credentials||!$('#login-page').open)return;
  const previous=$('#password').value;
  if(!manual&&(!account||(previous&&passwordOwner===account)))return;
  try{
    const saved=await navigator.credentials.get({password:true,mediation:manual?'required':'silent'});
    if(!saved||revision!==loginRevision||!$('#login-page').open||account!==loginAccount())return;
    if(manual&&!account&&$('#username').value==='custom'&&/^staff_[a-z][a-z0-9_]{2,23}$/.test(saved.id)){
      $('#staff-id').value=saved.id;
    }
    if(saved.id!==loginAccount()){
      if(manual)$('#login-error').textContent='请选择与当前账号匹配的密码。';
      return;
    }
    if($('#password').value!==previous)return;
    passwordOwner=saved.id;
    $('#password').value=saved.password;
    $('#login-error').textContent='';
  }catch{
    if(manual&&revision===loginRevision)$('#login-error').textContent='无法读取已保存的密码，请手动输入。';
  }
}
$('#password').addEventListener('input',()=>{invalidateFill();passwordOwner=loginAccount();});
$('#staff-id').addEventListener('input',()=>{
  invalidateFill();
  $('#login-error').textContent='';
  fillTimer=setTimeout(()=>fillPassword(),300);
});
$('#login-page').addEventListener('close',()=>{
  invalidateFill();
  $('#password').value='';
});
const savedLogin=button('使用已保存的密码',()=>fillPassword(true),'quiet small');
if(window.PasswordCredential)$('.password-tools').append(savedLogin);
else {
  $('#remember').hidden=true;
  $('#remember').parentElement.lastChild.textContent='可使用浏览器自带的密码管理器保存密码';
}
function syncLogin(){
  const custom=$('#username').value==='custom', input=$('#staff-id');
  input.hidden=input.disabled=!custom;
  input.required=custom;
}
function loginDialog(page){
  const select=$('#username');
  const previous=select.value;
  const options=loginOptions.filter(option=>{
    const maintenance=option.value==='technician_demo';
    if(page==='accounts')return maintenance;
    if(page==='cases')return !maintenance;
    return true;
  });
  select.replaceChildren(...options);
  select.value=options.some(option=>option.value===previous)?previous:options[0].value;
  $('#role-hint').textContent=roleHints[select.value]||'';
  const title=page==='accounts'?'系统维护登录':page==='cases'?'案件工作台登录':'工作人员登录';
  $('#login-page h2').textContent=title;
  $('#login-page').setAttribute('aria-label',title);
  $('#login-error').textContent='';$('#password').value='';
  syncLogin();
  $('#login-page').showModal();
  fillPassword();
  ($('#staff-id').disabled?$('#password'):$('#staff-id')).focus();
}
function showLogin(){
  setProfile({profile:[],csrf:''});state.permissions=new Set(['public.read']);
  state.cases=[];state.duty=[];$('#identity-role').textContent='';
  $('#sign-in').hidden=false;$('#logout').hidden=true;home();
}
function enter(page){
  const entry=pages.find(x=>x[0]===page);
  if(!entry||!can(entry[2])){if(!state.user)loginDialog(page);else message('当前身份无权进入该分区');return;}
  $('#home').hidden=true;$('#home-link').hidden=false;$('#app').hidden=false;
  state.page=page;buildNav();loadPage();
}
const pages=[['cases','案件工作台','case.read'],['source_cases','多源案件查询','source.read'],['statistics','公共统计','public.read'],['annual','年度回顾','public.read'],['victims','受害人分析','public.read'],['categories','犯罪分类','public.read'],['reports','分析报告','analysis.run'],['accounts','账号与角色','account.manage'],['audit','操作审计','audit.read']];
function showApp(data){setProfile(data);$('#login-page').close();$('#sign-in').hidden=true;$('#logout').hidden=false;$('#home').hidden=true;$('#home-link').hidden=false;$('#app').hidden=false;buildNav();}
function buildNav(){const allowed=pages.filter(p=>can(p[2]));if(!allowed.some(p=>p[0]===state.page))state.page=can('case.read')?'cases':can('account.manage')?'accounts':allowed[0]?.[0]||'statistics';$('#navigation').replaceChildren(...allowed.map((p,i)=>el('button',{type:'button',class:state.page===p[0]?'active':'',onclick:()=>{state.page=p[0];buildNav();loadPage(true);}},el('span',{class:'nav-index'},String(i+1).padStart(2,'0')),p[1])));}
function pageHead(title,description,kicker){$('#page-title').textContent=title;$('#page-description').textContent=description;$('#page-kicker').textContent=kicker;}
async function loadPage(sidebar=false){const content=$('#content');content.replaceChildren(el('div',{class:'loading'},'正在读取数据库…'));$('#refresh').disabled=true;try{if(state.user){const data=await api('/api/profile');setProfile(data);buildNav();}await ({cases:renderCases,source_cases:renderSourceCases,statistics:renderStatistics,annual:renderAnnual,victims:renderVictims,categories:renderCategories,reports:renderReports,accounts:renderAccounts,audit:renderAudit}[state.page])(sidebar===true?url=>api(url,undefined,true):api);}catch(e){if(!$('#app').hidden)content.replaceChildren(el('div',{class:'empty'},e.message));else $('#login-error').textContent=e.message;}finally{$('#refresh').disabled=false;}}
function openModal(title,body){$('#modal-title').textContent=title;$('#modal-body').replaceChildren(body);if(!$('#modal').open)$('#modal').showModal();}
function field(label,name,type='text',value='',options={}){let control;if(type==='select'){control=el('select',{name},(options.items||[]).map(([val,text])=>el('option',{value:val},text)));control.value=value;}else if(type==='textarea')control=el('textarea',{name,value,maxLength:options.maxLength||4000});else control=el('input',{name,type,value,...options});if(options.required)control.required=true;return el('div',{class:'field '+(options.full?'full':'')},el('label',{},label,control));}
function formShell(fields,submitLabel,onSubmit){const form=el('form',{},el('div',{class:'form-grid'},fields));const error=el('p',{class:'form-error',role:'alert'});const submit=el('button',{type:'submit',class:'primary'},submitLabel);form.append(error,el('div',{class:'form-actions'},button('取消',()=>$('#modal').close(),'secondary'),submit));form.addEventListener('submit',async e=>{e.preventDefault();error.textContent='';submit.disabled=true;try{await onSubmit(Object.fromEntries(new FormData(form)));$('#modal').close();message('操作成功，数据库已更新');await loadPage();}catch(err){error.textContent=err.message;}finally{submit.disabled=false;}});return form;}
function localNow(){const d=new Date();return new Date(d.getTime()-d.getTimezoneOffset()*60000).toISOString().slice(0,16);}
function localDate(s){return s?s.replace(' ','T').slice(0,16):'';}
function uniqueOptions(rows,key,label){return [...new Map(rows.filter(r=>r[key]).map(r=>[r[key],[r[key],r[label]]])).values()];}

async function renderCases(initialRead=api){
  const manager=can('case.manage_district');
  pageHead('案件工作台',manager?'管理 LAPD 与 LASD 两个区域，可调整区域负责人。':'可办理负责区域内的全部案件，已结案记录只读。',manager?'区域管理':'案件办理');
  const [counts]=await api('/api/case-counts');
  if(state.page!=='cases')return;
  const regions=(counts.regions||'').split(',').filter(Boolean);
  if(!manager&&!regions.length){
    state.cases=[];state.duty=[];
    $('#content').replaceChildren(el('div',{class:'empty'},'尚未分配辖区，请联系辖区管理人员。分配完成后点击刷新数据。'));
    return;
  }
  const body=el('div'),list=el('div'),staff=el('div');
  const pick=(name,items)=>el('select',{'aria-label':name},items.map(([value,label])=>el('option',{value},label)));
  const region=pick('管理区域',[['','全部授权区域'],...regions.map(v=>[v,v])]);
  const status=pick('系统状态',[['','全部状态'],['filed','已立案'],['investigating','调查中'],['closed','已结案']]);
  const mode=pick('查询方式',[['','关键词'],['number','精确案号']]);
  const search=el('input',{type:'search',maxLength:80,placeholder:'案号、类型、地址、辖区','aria-label':'搜索案件'});
  state.duty=await api('/api/duty');
  const actions=[manager?region:null,status,mode,search,button('查询',()=>load(1))];
  if(manager)actions.push(button('调整区域负责人',adjustDuty));
  if(can('case.write'))actions.push(button('新增案件',createCase,'primary small'));
  const peakCard=metric('单月最高案件数','—',regions.length?'正在读取月度汇总':'暂无授权区域');
  const average=Number(counts.areas)>0?(Number(counts.total)/Number(counts.areas)).toLocaleString('zh-CN',{maximumFractionDigits:1}):'—';
  const cards=el('div',{class:'summary'},
    metric('可见案件',fmt(counts.total),regions.join(' + ')||'本人授权范围'),
    peakCard,
    metric('辖区平均案件数',average,'每个有案件的报告辖区'),
    metric('覆盖报告辖区',fmt(counts.areas),'有案件的辖区'));
  if(regions.length)initialRead('/api/statistics').then(rows=>{
    const monthly=new Map();
    const allowed=new Set(regions.map(code=>code.trim()));
    for(const row of rows){
      if(!allowed.has(row.source_code)||!/^202[0-4]-/.test(row.case_month))continue;
      monthly.set(row.case_month,(monthly.get(row.case_month)||0)+Number(row.total_cases));
    }
    const peak=Math.max(0,...monthly.values());
    const dates=[...monthly].filter(([,n])=>n===peak).map(([date])=>date).sort();
    peakCard.replaceWith(metric('单月最高案件数',dates.length?fmt(peak):'—',dates.join('、')||'暂无月度数据'));
  }).catch(()=>peakCard.replaceWith(metric('单月最高案件数','—','月度汇总暂不可用')));
  body.append(cards,panel('案件列表','按案发时间倒序排列，每页 50 条。点击案号查看详情。',list),staff);
  const filters=el('div',{class:'toolbar category-filters'},actions);
  list.before(filters);
  $('#content').replaceChildren(body);
  let seq=0;
  async function load(page,read=api){
    const n=++seq;
    list.replaceChildren(el('div',{class:'loading'},'正在查询授权区域…'));staff.replaceChildren();
    try{
      const q=search.value.trim();
      const params=new URLSearchParams({q,mode:mode.value,status:status.value,region:region.value,page});
      const rows=await read('/api/cases?'+params);
      if(n!==seq)return;
      const visible=rows.slice(0,50);
      state.cases=visible;
      const prev=button('上一页',()=>load(page-1)),next=button('下一页',()=>load(page+1));
      prev.disabled=page===1;next.disabled=rows.length<=50;
      const number=el('input',{type:'number',min:1,max:Math.max(1,Math.ceil(Number(counts.total)/50)),value:page,'aria-label':'跳转页码',style:'width:88px'});
      const jump=button('跳转',()=>{if(number.reportValidity()&&number.value)load(Number(number.value));});
      const unfiltered=!q&&!status.value&&!region.value;
      const pager=el('div',{class:'toolbar'},prev,el('span',{},'第 '+fmt(page)+' 页'+(unfiltered?' / 共 '+fmt(Math.max(1,Math.ceil(Number(counts.total)/50)))+' 页':'')),next,number,jump);
      const grid=table([
        ['案件编号',r=>button(r.case_no,()=>caseDetails(r),'record-link')],['类型','case_type','wrap'],['报告辖区','district_name','wrap'],['区域负责人',r=>dutyName(r)],['案发时间','case_time'],['来源状态',sourceStatus],['系统状态',r=>badge(r.case_status)],['操作',r=>[
          button('详情',()=>caseDetails(r),'quiet small'),
          can('case.write')&&r.case_status!=='closed'?button('修改',()=>editCase(r),'quiet small'):null,

          manager&&!r.source_case_no&&r.case_status==='filed'?button('删除',()=>deleteCase(r),'quiet small'):null
        ]]],visible,'当前条件或页码没有匹配案件。');
      list.replaceChildren(pager,grid);
      if(manager&&visible.length){
        const group=new Map();
        for(const r of visible){const name=dutyName(r);group.set(name,(group.get(name)||0)+1);}
        staff.replaceChildren(panel('本页区域分布','仅统计本页记录。',table([['区域负责人','name'],['案件数','total']],[...group].map(([name,total])=>({name,total})))));
      }
    }catch(e){if(n===seq)list.replaceChildren(el('div',{class:'empty'},e.message));}
  }
  for(const control of [region,status])control.onchange=()=>load(1);
  search.onkeydown=e=>{if(e.key==='Enter')load(1);};
  search.onsearch=()=>{if(!search.value)load(1);};
  mode.onchange=()=>{search.placeholder=mode.value?'完整案号，可省略来源前缀':'案号、类型、地址、辖区';};
  await load(1,initialRead);
}
function recordLink(row){
  return button(row.source_case_no,()=>showSourceRecord(row),'record-link');
}
function recordTable(columns,rows,empty){
  const view=table(columns,rows,empty);
  view.querySelectorAll('tbody tr').forEach((tr,i)=>{
    tr.classList.add('source-record');
    tr.addEventListener('click',event=>{
      if(!event.target.closest('button')&&!window.getSelection().toString())showSourceRecord(rows[i]);
    });
  });
  return view;
}
function sourceRecordBody(r){
  const fields=[
    ['数据来源',r.source_code],['来源案件号',r.source_case_no],
    ['发生时间',r.case_time||r.event_at],['报案日期',r.reported_time?.slice(0,10)],
    ['报告辖区',r.source_area],['案发地址',r.address],
    ['犯罪性质',r.nature],['统一大类',[r.category_code,r.category_name].filter(Boolean).join(' ')],
    ['来源犯罪代码',r.source_crime_code],['来源分类',({'1':'Part I','2':'Part II'})[r.part_category]],
    ['来源状态',r.source_status_cn],['原始状态代码',r.source_status_code],
    ['原始状态描述',r.source_status_desc]
  ];
  if(r.source_category)fields.push(['来源犯罪大类',r.source_category]);
  return el('section',{class:'record-detail'},
    el('div',{class:'record-description'},el('small',{},'原始犯罪描述'),el('p',{},r.source_crime_desc||r.case_type||'未提供')),
    el('dl',{},fields.map(([title,value])=>el('div',{},el('dt',{},title),el('dd',{},value||'未提供')))),
    el('p',{class:'note'},'犯罪性质和统一大类采用项目分类。来源状态来自公开数据，不能据此判断是否结案。'));
}
function showSourceRecord(r){
  openModal('原始犯罪记录 · '+r.source_case_no,sourceRecordBody(r));
  $('#modal').addEventListener('close',()=>{if(!$('#modal').open)$('#modal-body').replaceChildren();},{once:true});
  $('#modal').scrollTop=0;
  $('#modal-body').scrollTop=0;
}
async function renderSourceCases(initialRead=api){
  pageHead('多源案件查询','查询 LAPD、LASD 来源层映射到统一案件表的记录。','数据融合');
  const source=el('select',{},[['','全部来源'],['LAPD','LAPD'],['LASD','LASD']].map(([v,t])=>el('option',{value:v},t)));
  const year=el('select',{},[['','全部年份'],['2020','2020'],['2021','2021'],['2022','2022'],['2023','2023'],['2024','2024']].map(([v,t])=>el('option',{value:v},t)));
  const search=el('input',{type:'search',maxLength:80,placeholder:'案件号、状态、类型、区域或地址','aria-label':'来源案件关键词'});
  const list=el('div'),cards=el('div');
  const stats=await initialRead('/api/statistics');
  let serial=0,timer;
  async function load(page=1,read=api){
    clearTimeout(timer);
    const request=++serial;
    const scoped=stats.filter(r=>!year.value||r.case_month.startsWith(year.value+'-'));
    cards.replaceChildren(summary([
      ['案件总数',fmt(sumCases(scoped)),(year.value||'全部年份')+' · 全部来源'],
      ['LAPD',fmt(sumCases(scoped,'LAPD')),'洛杉矶市警察局'],
      ['LASD',fmt(sumCases(scoped,'LASD')),'洛杉矶县警长局']]));
    list.replaceChildren(el('div',{class:'loading'},'正在查询来源案件…'));
    try{
      const params=new URLSearchParams({year:year.value,source:source.value,q:search.value.trim(),page});
      const rows=await read('/api/source-cases?'+params);
      if(request!==serial)return;
      const prev=button('上一页',()=>load(page-1)),next=button('下一页',()=>load(page+1));
      prev.disabled=page<=1;next.disabled=rows.length<=50;
      list.replaceChildren(el('div',{class:'toolbar'},prev,'第 '+page+' 页',next),
        recordTable([['来源','source_code'],['来源案件号',recordLink],['来源状态',sourceStatus],['性质','nature'],['大类','category_name'],['代码','source_crime_code'],['完整描述','case_type','wrap'],['发生时间','case_time'],['来源区域','source_area'],['地址','address'],['报案时间','reported_time']],rows.slice(0,50),'暂无匹配的来源案件。'));
    }catch(e){
      if(request===serial)list.replaceChildren(el('p',{class:'note'},e.message),button('重试',()=>load(page)));
    }
  }
  year.onchange=source.onchange=()=>load();
  search.oninput=()=>{clearTimeout(timer);serial++;timer=setTimeout(()=>load(),500);};
  search.onkeydown=e=>{if(e.key==='Enter')load();};
  const reset=button('重置',()=>{year.value=source.value=search.value='';load();});
  $('#content').replaceChildren(cards,panel('来源案件列表','上方统计随年份变化。来源与关键词筛选下方列表，按案发时间倒序，每页 50 条。',list,[source,year,search,reset]));
  await load(1,initialRead);
}
const fmt=n=>Number(n).toLocaleString('zh-CN');
function sumCases(rows,code){
  return rows.reduce((n,r)=>n+(!code||r.source_code===code?Number(r.total_cases):0),0);
}
function sourceCards(rows,areas){
  const cards=[['案件总数',fmt(sumCases(rows)),'全部月份与来源'],['LAPD',fmt(sumCases(rows,'LAPD')),'洛杉矶市警察局'],['LASD',fmt(sumCases(rows,'LASD')),'洛杉矶县警长局']];
  if(areas!==undefined)cards.push(['覆盖辖区',fmt(areas),'按来源和辖区名称汇总']);
  return summary(cards);
}
function sourceStatus(r){
  if(!r.source_status_cn)return '无来源记录';
  return r.source_status_cn+(r.source_status_code?' ('+r.source_status_code+')':'');
}
const chartPalette=['#2456ba','#078575','#dc862b','#7954ae','#c44a68','#3894bc','#78869d'];
function shareChart(title,items){
  const total=items.reduce((n,item)=>n+item.n,0);
  if(!total)return el('p',{class:'note'},'暂无可展示的分布数据');
  const center=el('div',{class:'share-center'});
  const ring=el('div',{class:'share-ring','aria-hidden':'true'},center);
  const legend=el('div',{class:'share-key'});
  let end=0;
  const stops=[];
  const reset=()=>center.replaceChildren(el('small',{},'合计'),el('strong',{},fmt(total)));
  reset();
  items.forEach(({label,n},i)=>{
    const color=chartPalette[i],start=end;
    end+=100*n/total;
    stops.push(color+' '+start+'% '+end+'%');
    const percent=n&&n/total<0.0005?'<0.1%':(100*n/total).toFixed(1)+'%';
    const dot=el('i',{'aria-hidden':'true'});
    dot.style.backgroundColor=color;
    const row=el('button',{type:'button'},dot,el('span',{},label),el('span',{},fmt(n)),el('strong',{},percent));
    const show=()=>center.replaceChildren(el('small',{},label),el('strong',{},percent));
    row.onfocus=row.onmouseenter=row.onclick=show;
    row.onblur=row.onmouseleave=reset;
    legend.append(row);
  });
  ring.style.backgroundImage='conic-gradient('+stops.join(',')+')';
  return el('section',{class:'share-chart','aria-label':title},el('h4',{},title),el('div',{class:'share-layout'},ring,legend));
}
function categoryShare(rows){
  const items=rows.slice(0,6).map(r=>({label:r.category_name||r.label,n:r.n}));
  if(rows.length>6)items.push({label:'其余大类',n:rows.slice(6).reduce((sum,r)=>sum+r.n,0)});
  return shareChart('犯罪大类占比',items);
}
function annualComparison(rows,years){
  const entries=[...years].sort().map(year=>{
    const part=rows.filter(r=>r.case_month.startsWith(year+'-'));
    return {year,counts:['LAPD','LASD'].map(code=>sumCases(part,code))};
  });
  const max=Math.max(1,...entries.map(e=>e.counts[0]+e.counts[1]));
  return el('div',{class:'year-comparison'},el('h4',{},'年度案件量 · 按来源堆叠'),
    el('div',{class:'source-key'},el('span',{},'LAPD'),el('span',{},'LASD')),
    entries.map(({year,counts})=>{
      const track=el('div',{class:'source-track'});
      counts.forEach((n,i)=>{
        const bar=el('span',{title:['LAPD','LASD'][i]+' · '+fmt(n)+' 起'});
        bar.style.width=100*n/max+'%';
        track.append(bar);
      });
      return el('div',{class:'source-line'},el('span',{},year),track,el('strong',{},fmt(counts[0]+counts[1])));
    }));
}
function statusPanel(data){
  const year=el('select',{'aria-label':'状态统计年份'},el('option',{value:''},'全部年份'),
    [...new Set(data.map(r=>r.case_year))].sort().reverse().map(y=>el('option',{value:y},y+' 年')));
  const body=el('div');
  function draw(){
    const groups=new Map();
    for(const r of data){
      if(year.value&&r.case_year!==year.value)continue;
      const k=r.source_code+'-'+r.source_status_cn;
      if(!groups.has(k))groups.set(k,{...r,n:0});
      groups.get(k).n+=Number(r.total_cases);
    }
    const rows=[...groups.values()].sort((a,b)=>a.source_code.localeCompare(b.source_code)||b.n-a.n);
    body.replaceChildren(table([['来源','source_code'],['来源状态','source_status_cn'],['原始描述',r=>r.source_status_desc||'—'],['案件数',r=>fmt(r.n)]],rows));
  }
  year.onchange=draw;draw();
  return panel('来源案件状态','按案件发生年份汇总。逮捕或其他处理不等于结案。LASD 未提供状态，系统结案数只统计在本站完成结案的案件。',body,[year]);
}
function heatPanel(){
  const data=JSON.parse($('#la-grid').textContent);
  const filter=(label,values)=>el('select',{'aria-label':label},values.map(v=>el('option',{value:v},v)));
  const year=filter('地图年份',['全部年份','2024','2023','2022','2021','2020']);
  const source=filter('地图来源',['全部来源','LAPD','LASD']);
  const tiles=el('div'),canvas=el('canvas',{'aria-label':'洛杉矶案件热力图，拖动平移，点击网格查看案件数'});
  const info=el('div',{class:'grid-info'}),legend=el('div',{class:'grid-info'});
  const map=el('div',{class:'la-map'},tiles,canvas,el('a',{href:'https://www.openstreetmap.org/copyright',target:'_blank',rel:'noopener'},'© OpenStreetMap contributors'),el('a',{href:'https://carto.com/attributions',target:'_blank',rel:'noopener',class:'carto-credit'},'© CARTO'));
  const colors=['#359ad4','#10b9aa','#f4d643','#fb8a32','#d82b45'];
  let z=10,cx,cy,drag,boxes=[],heat=true;
  const heatLabel=canvas.getAttribute('aria-label');
  const heatButton=button('热力图',()=>switchMap(true));
  const streetButton=button('普通地图',()=>switchMap(false));
  const modes=el('div',{class:'map-modes',role:'group','aria-label':'地图模式'},heatButton,streetButton);
  function switchMap(enabled){
    heat=enabled;
    heatButton.setAttribute('aria-pressed',String(heat));
    streetButton.setAttribute('aria-pressed',String(!heat));
    map.classList.toggle('streets',!heat);
    canvas.setAttribute('aria-label',heat?heatLabel:'洛杉矶街道地图，拖动平移');
    year.hidden=source.hidden=legend.hidden=!heat;
    view.querySelector('h3').textContent=heat?'洛杉矶案件热力图':'洛杉矶街道地图';
    view.querySelector('.panel-head p').hidden=!heat;
    if(!heat)info.textContent='拖动查看街道，切回热力图可对照当前位置的案件分布。';
    draw();
  }
  const x=lon=>(lon+180)/360*256*2**z;
  const y=lat=>(1-Math.asinh(Math.tan(lat*Math.PI/180))/Math.PI)/2*256*2**z;
  function reset(){tiles.replaceChildren();z=map.clientWidth<550?9:10;cx=x(-118.27);cy=y(34.06);draw();}
  function draw(){
    const w=map.clientWidth,h=map.clientHeight;
    if(!w)return;
 
    cx=Math.max(x(-119),Math.min(x(-117.6),cx));cy=Math.max(y(34.9),Math.min(y(32.7),cy));
    const left=cx-w/2,top=cy-h/2;
    const keep=new Set();
    for(let i=Math.floor(left/256);i*256<left+w;i++){
      for(let j=Math.floor(top/256);j*256<top+h;j++){
        const key=[z,i,j].join('/');
        let img=tiles.querySelector('[data-tile="'+key+'"]');
        if(!img){
          img=el('img',{alt:'',src:'https://tile.openstreetmap.org/'+key+'.png'});
          img.dataset.tile=key;
          img.onerror=()=>{
            if(!img.isConnected)return;
            if(!img.dataset.backup){
              img.dataset.backup='yes';
              img.src='https://basemaps.cartocdn.com/rastertiles/voyager/'+key+'.png';
              return;
            }
            img.hidden=true;
            draw();
          };
          img.onload=()=>{if(img.isConnected&&!heat)draw();};
          tiles.append(img);
        }
        keep.add(img);
        img.style.transform='translate('+Math.round(i*256-left)+'px,'+Math.round(j*256-top)+'px)';
      }
    }
    for(const img of [...tiles.children])if(!keep.has(img))img.remove();
    const ratio=window.devicePixelRatio||1;
    canvas.width=w*ratio;canvas.height=h*ratio;
    if(!heat){
      boxes=[];
      const failed=tiles.querySelector('img[hidden]');
      info.textContent=failed?'部分街道底图加载失败，仅显示可用图块和地名。请检查网络后重试。':'拖动查看街道，切回热力图可对照当前位置的案件分布。';
      if(!failed)return;
    }
    const ctx=canvas.getContext('2d');
    ctx.scale(ratio,ratio);
    const cells=new Map();
    let total=0,mapped=0;
    if(heat)for(const [agency,years] of Object.entries(data)){
      if(source.selectedIndex&&source.value!==agency)continue;
      for(const [date,[count,grid]] of Object.entries(years)){
        if(year.selectedIndex&&year.value!==date)continue;
        total+=count;
        for(const [key,n] of Object.entries(grid)){
          mapped+=n;cells.set(+key,(cells.get(+key)||0)+n);
        }
      }
    }
    const peak=Math.max(0,...cells.values());
    const limits=[.01,.05,.2,.5,1].map(f=>Math.ceil(peak*f));
    boxes=[];
    ctx.globalAlpha=.66;
    for(const [key,n] of cells){
      const lon=key%100/50-119,lat=Math.floor(key/100)/50+32;
      const l=x(lon)-left,r=x(lon+.02)-left,t=y(lat+.02)-top,b=y(lat)-top;
      ctx.fillStyle=colors[limits.findIndex(limit=>n<=limit)];
      ctx.fillRect(l,t,r-l,b-t);
      boxes.push({l,r,t,b,n});
    }
    ctx.globalAlpha=1;ctx.font='bold 13px sans-serif';ctx.textAlign='center';
    ctx.lineWidth=3;ctx.strokeStyle='white';ctx.fillStyle='#193551';
    for(const [name,lon,lat] of [['洛杉矶',-118.24,34.05],['圣莫尼卡',-118.49,34.01],['帕萨迪纳',-118.14,34.15],['长滩',-118.19,33.77],['兰开斯特',-118.14,34.7],['圣克拉里塔',-118.54,34.39]]){
      ctx.strokeText(name,x(lon)-left,y(lat)-top);ctx.fillText(name,x(lon)-left,y(lat)-top);
    }
    if(!heat)return;
    info.textContent='已上图 '+fmt(mapped)+' 起 · 坐标缺失或范围外 '+fmt(total-mapped)+' 起 · 点击网格查看数量';
    legend.replaceChildren('每格案件数上限',...limits.map((n,i)=>el('span',{},el('b',{style:'color:'+colors[i]},'■ '),fmt(n))));
  }
  function zoom(d){
    const next=Math.max(8,Math.min(13,z+d));
    cx*=2**(next-z);cy*=2**(next-z);z=next;draw();
  }
  canvas.onpointerdown=e=>{canvas.setPointerCapture(e.pointerId);drag=[e.clientX,e.clientY];};
  canvas.onpointercancel=()=>{tiles.style.transform='';drag=null;canvas.style.transform='';};
  canvas.onpointermove=e=>{if(drag)tiles.style.transform=canvas.style.transform='translate('+(e.clientX-drag[0])+'px,'+(e.clientY-drag[1])+'px)';};
  canvas.onpointerup=e=>{
    if(!drag)return;
    const dx=e.clientX-drag[0],dy=e.clientY-drag[1];
    canvas.onpointercancel();
    if(Math.hypot(dx,dy)>4){cx-=dx;cy-=dy;draw();return;}
    if(!heat)return;
    const rect=canvas.getBoundingClientRect(),u=e.clientX-rect.left,v=e.clientY-rect.top;
    const hit=boxes.find(a=>u>=a.l&&u<a.r&&v>=a.t&&v<a.b);
    draw();
    if(hit)canvas.getContext('2d').strokeRect(hit.l,hit.t,hit.r-hit.l,hit.b-hit.t);
    info.textContent=hit?'所选网格共 '+fmt(hit.n)+' 起案件':'所选位置没有可显示的案件';
  };
  year.onchange=source.onchange=draw;
  const observer=new ResizeObserver(()=>{if(!map.isConnected)observer.disconnect();else if(cx===undefined)reset();else draw();});
  observer.observe(map);
  const view=panel('洛杉矶案件热力图','2020–2024 年原始数据快照 · 按案号去重，每格约 1.8 × 2.2 公里。颜色按筛选结果分级，空白区域可能缺少数据。',el('div',{},map,legend,info),[modes,year,source,button('放大',()=>zoom(1)),button('缩小',()=>zoom(-1)),button('复位',reset)]);
  switchMap(true);
  return view;
}

async function renderStatistics(initialRead=api){
  const detailed=can('case.read');
  pageHead('公共安全统计','按案件发生时间汇总全库记录。结案数仅反映系统内办理状态，不能用于推算真实破案率。','公开信息');
  const rows=await initialRead('/api/statistics');
  const reports=await initialRead('/api/statistics/districts');
  const grouped=new Map();
  for(const r of reports){
    const [agency,...parts]=r.district_name.split(' / ');
    const lapd=agency==='Los Angeles Police Department';
    const lasd=agency==='Los Angeles County Sheriff Department';
    const name=lapd?parts.slice(0,-1).join(' / '):lasd?parts.slice(1).join(' / '):r.district_name;
    const label=(lapd?'LAPD / ':lasd?'LASD / ':'')+(name.trim()||'未注明');
    grouped.set(label,(grouped.get(label)||0)+Number(r.total_cases));
  }
  const districts=Array.from(grouped,([district_name,total_cases])=>({district_name,total_cases}))
    .sort((a,b)=>b.total_cases-a.total_cases||a.district_name.localeCompare(b.district_name));
  const statusRows=await initialRead('/api/statistics/status');
  const months=[...new Set(rows.map(r=>r.case_month))];
  const years=[...new Set(months.map(m=>m.slice(0,4)))];
  const annual=years.map(y=>{
    const part=rows.filter(r=>r.case_month.startsWith(y));
    const byMonth=new Map();
    for(const r of part)byMonth.set(r.case_month,(byMonth.get(r.case_month)||0)+Number(r.total_cases));
    const peak=Math.max(...byMonth.values());
    const peakMonths=[...byMonth].filter(([,n])=>n===peak).map(([m])=>Number(m.slice(5))+'月').sort((a,b)=>parseInt(a)-parseInt(b));
    return {year:y,lapd:fmt(sumCases(part,'LAPD')),lasd:fmt(sumCases(part,'LASD')),total:fmt(sumCases(part)),peakMonth:peakMonths.join('、'),peakCount:fmt(peak)};
  });
  const distribution=el('div'),search=el('input',{type:'search',placeholder:'搜索全部辖区'});
  let limit=10;
  function showAreas(){
    const matches=districts.filter(r=>r.district_name.toLowerCase().includes(search.value.trim().toLowerCase()));
    distribution.replaceChildren(...matches.slice(0,limit).map(r=>el('div',{class:'grouped-stat'},el('span',{},r.district_name),el('meter',{min:0,max:Number(matches[0].total_cases),value:Number(r.total_cases),'aria-label':r.district_name}),el('strong',{},fmt(r.total_cases)))));
    if(!matches.length)distribution.append('无匹配辖区');
    if(matches.length>limit)distribution.append(button('再显示20个辖区',()=>{limit+=20;showAreas();}));
  }
  search.oninput=()=>{limit=10;showAreas();};showAreas();
  const picker=(label,opts)=>el('select',{'aria-label':label,title:label},opts.map(([value,name])=>el('option',{value},name)));
  const year=picker('明细年份',years.map(y=>[y,y+' 年']));
  const month=picker('选择月份',[]);
  const source=picker('明细来源',[['','全部来源'],['LAPD','LAPD'],['LASD','LASD']]);
  const category=picker('明细犯罪大类',[]),area=picker('明细辖区',[]);
  const order=picker('明细排序',[['desc','案件数从高到低'],['asc','案件数从低到高']]);
  const details=el('div',{id:'monthly-details'});
  let serial=0,groups=[];
  function refill(ctrl,items){
    const prev=ctrl.value;
    ctrl.replaceChildren(...items.map(([value,name])=>el('option',{value},name)));
    if(items.some(([value])=>value===prev))ctrl.value=prev;
  }
  function setMonths(){
    refill(month,months.filter(m=>m.startsWith(year.value+'-')).map(m=>[m,m.slice(5)+' 月']));
  }
  function setAreas(){
    const names=[...new Set(groups.filter(r=>!source.value||r.source_code===source.value).map(r=>r.source_code+' / '+r.area_name))].sort();
    refill(area,[['','全部辖区'],...names.map(v=>[v,v])]);
  }
  function drawPage(page=1){
    const shown=groups.filter(r=>(!source.value||source.value===r.source_code)&&(!category.value||category.value===r.category_code)&&(!area.value||area.value===r.source_code+' / '+r.area_name));
    shown.sort((a,b)=>(order.value==='asc'?1:-1)*(a.total_cases-b.total_cases)||a.source_code.localeCompare(b.source_code)||a.area_name.localeCompare(b.area_name)||(a.case_type||a.category_name).localeCompare(b.case_type||b.category_name));
    const pages=Math.max(1,Math.ceil(shown.length/50));
    const prev=button('上一页',()=>drawPage(page-1)),next=button('下一页',()=>drawPage(page+1));
    prev.disabled=page<=1;next.disabled=page>=pages;
    const jump=el('input',{type:'number',min:1,max:pages,required:true,value:page,'aria-label':'明细页码'});
    const go=()=>{if(jump.reportValidity())drawPage(Number(jump.value));};
    jump.onkeydown=e=>{if(e.key==='Enter')go();};
    const summary=el('p',{class:'note'},month.value+' · 匹配 '+fmt(sumCases(shown))+' 件 · '+fmt(shown.length)+' 组 · LAPD '+fmt(sumCases(shown,'LAPD'))+' 件 · LASD '+fmt(sumCases(shown,'LASD'))+' 件');
    details.replaceChildren(summary,el('div',{class:'toolbar'},prev,'第 '+page+' / '+pages+' 页',next,jump,button('跳转',go)),
      table([['来源','source_code'],['辖区','area_name','wrap'],['犯罪大类','category_name'],...(detailed?[['完整类型描述','case_type','wrap']]:[]),['案件数量',r=>fmt(r.total_cases)],['系统已结案','closed_cases']],shown.slice((page-1)*50,page*50),'当前筛选条件下暂无案件，请更换条件。'));
  }
  async function loadDetails(read=api){
    const id=++serial;
    details.replaceChildren(el('p',{class:'note'},'读取中…'));
    for(const ctrl of [area,category,source,order])ctrl.disabled=true;
    try{
      const result=await read((detailed?'/api/staff/month-groups':'/api/statistics/month-groups')+'?month='+encodeURIComponent(month.value));
      if(id!==serial)return;
      groups=result;
      const cats=new Map(groups.map(r=>[r.category_code,r.category_code+' · '+r.category_name]));
      refill(category,[['','全部犯罪大类'],...[...cats].sort()]);
      setAreas();drawPage();
    }catch(e){if(id===serial)details.replaceChildren(el('p',{class:'note'},e.message),button('重试',loadDetails));}
    finally{if(id===serial)for(const ctrl of [area,category,source,order])ctrl.disabled=false;}
  }
  setMonths();
  year.onchange=()=>{setMonths();loadDetails();};
  month.onchange=()=>loadDetails();
  source.onchange=()=>{setAreas();drawPage();};
  for(const ctrl of [area,category,order])ctrl.onchange=()=>drawPage();
  const reset=button('重置',()=>{year.value=years[0];setMonths();month.value=months[0];source.value=category.value=area.value='';order.value='desc';return loadDetails();});
  $('#content').replaceChildren(sourceCards(rows,districts.length),
    panel('案件来源与年度变化','统计全部月份。2024 年 LAPD 数据覆盖不完整，年度总量不宜直接比较。',
      el('div',{class:'source-charts'},shareChart('案件来源占比',['LAPD','LASD'].map(label=>({label,n:sumCases(rows,label)}))),annualComparison(rows,years))),
    button('查看公共安全年度回顾',()=>enter('annual'),'primary'),heatPanel(),statusPanel(statusRows),panel('年度案件统计','峰值月份按两来源当月合计确定。2024 年 LAPD 数据覆盖不完整，跨年比较时请留意。',table([['年份','year'],['LAPD','lapd'],['LASD','lasd'],['合计','total'],['峰值月份','peakMonth'],['峰值月案件数','peakCount']],annual)),panel('辖区案件分布','同一来源下的同名辖区合并统计，按案件数降序排列。',distribution,[search]),panel('月度与类型明细',detailed?'按来源、辖区和原始类型汇总。':'按来源、辖区和犯罪大类汇总。',details,[year,month,source,category,area,order,reset]));
  await loadDetails(initialRead);
}
function annualCloud(words,total){
  const first=words[0];
  const cloud=el('div',{class:'case-cloud'});
  const ranked=el('div',{class:'note','aria-live':'polite'});
  function describe(w){
    ranked.textContent=w.label+' · '+fmt(w.n)+' 起，占 '+(100*w.n/total).toFixed(1)+'%';
  }
  describe(first);
  for(const [i,w] of words.entries()){
    const tag=button(w.label,()=>describe(w),'cloud-word');
    tag.style.fontSize=(.84+1.05*Math.sqrt(w.n/first.n))+'rem';
    tag.style.order=String(i%2?i:-i);
    tag.title=fmt(w.n)+' 起';
    tag.onfocus=tag.onmouseenter=()=>describe(w);
    cloud.append(tag);
  }
  return el('div',{class:'annual-section'},cloud,ranked);
}
async function renderAnnual(initialRead=api){
  pageHead('公共安全年度回顾','按案发年份阅读公开统计。记录数反映数据集覆盖范围，不能直接衡量地区安全程度。','年度回顾');
  const [months,types]=await Promise.all([initialRead('/api/statistics'),initialRead('/api/categories')]);
  const year=el('select',{'aria-label':'回顾年份'},['2024','2023','2022','2021','2020'].map(y=>el('option',{value:y},y+' 年')));
  const agency=el('select',{'aria-label':'回顾来源'},el('option',{value:''},'全部来源'),['LAPD','LASD'].map(a=>el('option',{value:a},a)));
  const body=el('div');
  function draw(){
    const y=year.value,a=agency.value;
    const match=r=>!a||r.source_code===a;
    const series=Array(12).fill(0),groups=new Map();
    for(const r of months.filter(match)){
      if(r.case_month.startsWith(y+'-'))series[Number(r.case_month.slice(5,7))-1]+=Number(r.total_cases);
    }
    for(const r of types.filter(match)){
      if(String(r.case_year)!==y)continue;
      groups.set(r.category_name,(groups.get(r.category_name)||0)+Number(r.total_cases));
    }
    const words=[...groups].map(([label,n])=>({label,n})).filter(w=>w.n>0).sort((x,b)=>b.n-x.n);
    const classified=words.reduce((t,w)=>t+w.n,0);
    const total=series.reduce((t,n)=>t+n,0),peak=Math.max(...series);
    const prior=sumCases(months.filter(r=>match(r)&&r.case_month.startsWith((Number(y)-1)+'-')));
    const partial=y==='2024'&&a!=='LASD';
    const change=partial?'2024 年 LAPD 数据覆盖不完整，暂不作同比。':prior?'较上年同期'+(total===prior?'持平':(total>prior?'增加 ':'减少 ')+(Math.abs(total-prior)*100/prior).toFixed(1)+'%')+'。':'';
    if(!total){body.replaceChildren(el('div',{class:'empty'},'该年度暂无记录'));return;}
    const peakMonths=series.flatMap((n,i)=>n===peak?[i+1+' 月']:[]).join('、');
    const intro=el('section',{class:'year-cover'},el('span',{},y+'  /  '+(a||'LAPD + LASD')),el('h2',{},fmt(total)+' 起案件'),el('p',{},change+'记录最多的月份为 '+peakMonths+'，共 '+fmt(peak)+' 起。'));
    const bars=el('div',{class:'year-bars'},series.map((n,i)=>{
      const bar=el('div',{class:n===peak?'peak':''});
      bar.style.height=(100*n/peak)+'%';
      const label=(i+1)+' 月 · '+fmt(n)+' 起';
      return el('div',{title:label,'aria-label':label,tabIndex:0},bar,el('small',{},String(i+1)));
    }));
    body.replaceChildren(intro,panel('一年中的案件变化','横轴为 1–12 月，深色标出峰值。',bars));
    if(!classified){body.append(el('p',{},'暂无分类统计'));return;}
    body.append(categoryShare(words),panel('年度案件词云','按 '+fmt(classified)+' 条分类记录统计，点击大类查看数量和占比。',annualCloud(words,classified)),
      panel('年度前三大类','按分类记录数降序排列。',table([['排名','rank'],['犯罪大类','label'],['记录数',w=>fmt(w.n)],['占比',w=>(w.n*100/classified).toFixed(1)+'%']],words.slice(0,3).map((w,i)=>({...w,rank:i+1})))));
  }
  year.onchange=agency.onchange=draw;
  $('#content').replaceChildren(panel('选择年度和来源','',body,[year,agency]));
  draw();
}
function reportDigest(r){
  let data;
  try{data=JSON.parse(r.content||'null');}catch{}
  const body=el('div',{class:'digest'});
  if(!data){
    body.append(el('p',{},'暂无报告内容。'));
    if(['pending','failed'].includes(r.request_status))body.append(button('重试生成',async()=>{
      await api('/api/reports/generate',{request_id:r.request_id});
      await loadPage();
    }));
    return body;
  }
  const total=Number(data.total_cases);
  const words=Array.isArray(data.words)?data.words.sort((a,b)=>b.n-a.n):[];
  body.append(el('h3',{},'案件概览 · '+fmt(total)+' 起'));
  if(!words.length){
    body.append(el('p',{},!total?'该范围内没有案件，可调整日期或清空类型后再生成。':'旧版报告仅保存了案件总量和办理状态。可按原条件生成新版总结。'));
    return body;
  }
  const top=words.slice(0,3);
  const share=top.reduce((sum,w)=>sum+Number(w.n),0)*100/total;
  const month=String(data.peak.label);
  const days=(Date.parse(r.end_time.slice(0,10))-Date.parse(r.start_time.slice(0,10)))/86400000;
  body.append(
    el('p',{},'本次统计覆盖生成报告时获授权的案件，按案发时间从 '+r.start_time.slice(0,10)+' 起至 '+r.end_time.slice(0,10)+' 前，共 '+days+' 天。'+(r.case_type?'仅统计“'+r.case_type+'”。':'涵盖全部案件类型。')+'日均记录 '+(total/days).toFixed(1)+' 起。'),
    el('p',{},'案件最多的报告辖区为 '+data.hot.label+'，共 '+fmt(data.hot.n)+' 起，占本期 '+(100*data.hot.n/total).toFixed(1)+'%。'));
  if(!r.case_type)body.append(el('p',{},'主要案件类型为 '+top.map(w=>w.label+'（'+fmt(w.n)+' 起）').join('、')+'，合计占本期案件的 '+share.toFixed(1)+'%。'));
  if(Number(data.peak.n)<total)body.append(el('p',{},'在所选时间段内，'+month.slice(0,4)+' 年 '+Number(month.slice(4))+' 月的记录数最高，共 '+fmt(data.peak.n)+' 起，占本期 '+(100*data.peak.n/total).toFixed(1)+'%。'));
  return body;
}
async function renderReports(initialRead=api){
  pageHead('案件分析报告','按当前授权范围生成报告。历史报告保留生成时的统计结果。','统计分析');
  const rows=await initialRead('/api/reports');
  const create=el('form',{class:'panel-form'},el('div',{class:'form-grid'},
    field('起始日期（包含）','start_time','date','2023-01-01',{required:true}),
    field('结束日期（不包含）','end_time','date','2024-01-01',{required:true}),
    field('案件类型（精确匹配，可留空）','case_type','text','',{maxLength:30})));
  const err=el('p',{class:'form-error',role:'alert'});
  const submit=el('button',{class:'primary',type:'submit'},'生成分析报告');
  create.append(err,el('div',{class:'form-actions'},submit));
  create.onsubmit=async e=>{
    e.preventDefault();
    const params=Object.fromEntries(new FormData(create));
    if(params.start_time>=params.end_time){err.textContent='结束日期须晚于起始日期';return;}
    submit.disabled=true;submit.textContent='正在汇总…';err.textContent='';
    try{await api('/api/reports/create',params);if(state.page==='reports')await loadPage();}
    catch(error){err.textContent=error.message;}
    finally{submit.disabled=false;submit.textContent='生成分析报告';}
  };
  const selected=new Set();
  const remove=button('删除所选',async()=>{
    const ids=[...selected];
    if(!ids.length||!confirm('从本人历史列表删除所选的 '+ids.length+' 份报告？原始记录保留供审计，不影响案件。'))return;
    remove.disabled=true;
    let count=0;
    try{
      for(const request_id of ids){await api('/api/reports/remove',{request_id});count++;}
      message('已删除 '+count+' 份报告');
    }catch(e){message('已删除 '+count+' 份，操作中断。'+e.message);}
    finally{if(state.page==='reports')await loadPage();}
  },'secondary small');
  remove.disabled=true;
  const reports=rows.map((r,i)=>{
    const title=r.report_title||'分析请求 #'+r.request_id;
    const check=el('input',{type:'checkbox','aria-label':'选择'+title,disabled:r.request_status==='processing'});
    check.onchange=()=>{
      if(check.checked)selected.add(r.request_id);else selected.delete(r.request_id);
      remove.disabled=!selected.size;
      remove.textContent=selected.size?'删除所选（'+selected.size+'）':'删除所选';
    };
    const reuse=button('按原条件新建',()=>{
      for(const key of ['start_time','end_time'])create.elements[key].value=r[key].slice(0,10);
      create.elements.case_type.value=r.case_type||'';
      submit.focus();
    });
    const detail=el('details',{open:i===0},el('summary',{},title+' · '+r.start_time.slice(0,10)+' 至 '+r.end_time.slice(0,10)+'（不含） · '+(r.case_type||'全部类型')),reportDigest(r),reuse);
    return el('article',{class:'digest-row'},check,detail,badge(r.request_status));
  });
  $('#content').replaceChildren(panel('新建分析报告','导入数据覆盖 2020–2024 年，默认统计 2023 全年。',create),
    panel('历史报告','显示最近 100 份。勾选后可从个人历史中删除。',reports.length?el('div',{},reports):el('div',{class:'empty'},'暂无历史报告'),[remove]));
}
function createStaff(){
  const role=field('业务角色','role_code','select','officer',{items:['officer','manager'].map(k=>[k,roleNames[k]])});
  openModal('开通工作人员账号',formShell([
    role,
    field('登录账号（自动添加 staff_ 前缀）','suffix','text','',{required:true,pattern:'[a-z][a-z0-9_]{2,23}',autocomplete:'off'}),
    el('p',{class:'note full'},'输入 3–24 位小写字母、数字或下划线，以字母开头。办案人员开通后由管理人员分配辖区。管理人员负责两个区域。'),
    field('初始密码','password','password','',{required:true,minLength:12,maxLength:64,autocomplete:'new-password'}),
    field('确认密码','confirm','password','',{required:true,autocomplete:'new-password'}),
    el('p',{class:'note full'},'使用 12–64 位英文、数字或符号，不含空格、单引号和反斜线。')
  ],'开通账号',({suffix,password,confirm,role_code})=>{
    if(password!==confirm)throw new Error('两次输入的密码不一致');
    if(!/^[!-~]{12,64}$/.test(password)||/[\\']/.test(password))throw new Error('请检查密码格式');
    return api('/api/accounts/create',{username:'staff_'+suffix,password,role_code});
  }));
}
async function renderAccounts(initialRead=api){
  pageHead('账号与角色','管理业务账号的启停状态和角色配置。权限变化由数据库实时校验。','技术维护');
  const rows=await initialRead('/api/accounts');const body=table([['账号',r=>displayAccount(r.user_name)],['状态',r=>badge(r.account_status)],['业务角色',r=>(r.roles||'').split(',').map(x=>roleNames[x]||x).join('、')||'未分配'],['操作',r=>{if(r.user_name==='root'||r.user_id===state.userId)return el('span',{class:'muted'},'受保护账号');return [button(r.account_status==='active'?'停用':'启用',()=>toggleAccount(r),r.account_status==='active'?'danger small':'secondary small'),button('设置角色',()=>changeRole(r),'quiet small')];}]],rows);
  $('#content').replaceChildren(summary([['业务账号',rows.length,'包含维护身份'],['正常账号',rows.filter(r=>r.account_status==='active').length,'可以访问获授权功能'],['已停用',rows.filter(r=>r.account_status==='disable').length,'无法使用业务功能']]),button('开通账号',createStaff,'primary'),panel('账号列表','停用和角色调整会实际保存，并自动写入操作审计。',body));
}
function toggleAccount(r){const next=r.account_status==='active'?'disable':'active';openModal((next==='disable'?'停用':'启用')+'账号',formShell([el('p',{class:'note'},'账号：'+displayAccount(r.user_name)+'。'+(r.user_name==='public_demo'?(next==='disable'?'停用后，未登录访客将无法查询公开统计，工作人员仍可按权限查看。':'启用后，未登录访客可再次查询公开统计。'):next==='disable'?'停用后，该账号现有网页会话的后续业务请求也将被拒绝。':'启用后，该账号可重新登录。'))],'确认'+(next==='disable'?'停用':'启用'),()=>api('/api/accounts/status',{user_id:r.user_id,account_status:next})));}
function changeRole(r){openModal('设置角色 · '+displayAccount(r.user_name),formShell([field('操作','action','select','assign',{items:[['assign','增加角色'],['revoke','撤销角色']]}),field('业务角色','role_code','select','public',{items:Object.entries(roleNames)})],'保存角色',d=>api('/api/accounts/role',{...d,user_id:r.user_id})));}
async function renderAudit(initialRead=api){
  pageHead('操作审计','查看工作人员的业务操作、登录会话和数据库变更。时间按服务器本地时间显示。','技术维护');
  const target=el('div'),cards=el('div'),list=el('div');
  const kind=el('select',{'aria-label':'日志类别'},el('option',{value:'activity'},'业务操作'),el('option',{value:'auth'},'登录与会话'),el('option',{value:'data'},'数据库操作'));
  const filter=el('input',{type:'search',placeholder:'搜索账号、操作或对象','aria-label':'搜索日志'});
  const event=el('select',{'aria-label':'事件类型'});
  const from=el('input',{type:'date','aria-label':'开始日期'}),to=el('input',{type:'date','aria-label':'结束日期'});
  const outcome=el('select',{'aria-label':'操作结果'},el('option',{value:''},'全部结果'),
    ['成功','失败','拒绝'].map(name=>el('option',{value:name},name)));
  let rows=[],serial=0;
  const summaryText=r=>{
    if(kind.value!=='data')return r.operation_desc;
    try{
      const d=JSON.parse(r.operation_desc);
      return d.old_status?d.old_status+' → '+d.new_status:displayAccount(d.session_user||r.operation_desc);
    }catch{return displayAccount(r.operation_desc);}
  };
  function draw(page=1){
    const auth=kind.value==='auth',activity=kind.value==='activity',q=filter.value.trim().toLowerCase();
    const matches=rows.filter(r=>{
      const day=r.operated_at.slice(0,10);
      return (!activity||!outcome.value||r.operation_desc.startsWith(outcome.value))&&(!from.value||day>=from.value)&&(!to.value||day<=to.value)&&
        (!event.value||event.value===r.operation_type)&&
        (!q||[displayAccount(r.user_name),r.target_table,r.target_id,r.operation_type,summaryText(r)].some(x=>String(x||'').toLowerCase().includes(q)));
    });
    const count=(...types)=>matches.filter(r=>types.includes(r.operation_type)).length;
    const resultCount=name=>matches.filter(r=>r.operation_desc.startsWith(name)).length;
    cards.replaceChildren(summary([['匹配记录',matches.length,'本次读取 '+rows.length+' 条'],
      ...(activity?[['操作成功',resultCount('成功'),'次'],['操作失败',resultCount('失败'),'次'],['访问被拒绝',resultCount('拒绝'),'次']]:
      auth?[['登录成功',count('登录成功'),'次'],['失败或受限',count('登录失败','登录受限'),'次'],['会话结束',count('主动退出','会话过期','会话失效'),'次']]:
      [['新增',count('INSERT'),'次'],['修改',count('UPDATE'),'次'],['删除',count('DELETE'),'次']])]));
    const prev=button('上一页',()=>draw(page-1)),next=button('下一页',()=>draw(page+1));
    const pages=Math.max(1,Math.ceil(matches.length/25));
    prev.disabled=page===1;next.disabled=page>=pages;
    list.replaceChildren(el('p',{class:'note'},activity?'最近 1,000 条工作人员请求 · 按接口记录，同一页面可能发起多次查询。耗时为服务端处理时间。':auth?'最近 1,000 条认证事件 · 从本次升级后开始记录':'最近 100 条已提交的数据库变更'),
      table([['时间','operated_at'],['账号',r=>displayAccount(r.user_name)],['事件',r=>badge(r.operation_type)],
        ...(kind.value!=='data'?[]:[['数据表','target_table'],['对象编号','target_id']]),[activity?'结果与耗时':'摘要',summaryText,'wrap']],
        matches.slice((page-1)*25,page*25),from.value>to.value&&to.value?'开始日期不能晚于结束日期':'暂无匹配记录'),
      el('div',{class:'toolbar'},prev,page+' / '+pages,next));
  }
  async function load(read=api){
    const id=++serial;
    outcome.hidden=kind.value!=='activity';
    rows=[];cards.replaceChildren();list.replaceChildren('正在读取日志…');
    event.replaceChildren(el('option',{value:''},'全部事件'));
    try{
      const result=await read(kind.value==='data'?'/api/audit':'/api/audit?kind='+kind.value);
      if(id!==serial)return;
      rows=result;
      for(const v of new Set(rows.map(r=>r.operation_type)))event.append(el('option',{value:v},v));
      draw();
    }catch(e){if(id===serial)list.replaceChildren(e.message,button('重试',load));}
  }
  kind.onchange=()=>{outcome.value='';load();};
  filter.oninput=outcome.onchange=event.onchange=from.onchange=to.onchange=()=>draw();
  const reset=button('重置',()=>{filter.value=outcome.value=event.value=from.value=to.value='';draw();});
  target.append(cards,panel('审计记录','按日期范围、事件和账号筛选。',list,[kind,event,outcome,from,'至',to,filter,reset]));
  $('#content').replaceChildren(target);
  await load(initialRead);
}

$('#username').addEventListener('change',()=>{syncLogin();fillPassword();$('#role-hint').textContent=roleHints[$('#username').value]||'';$('#login-error').textContent='';});$('#role-hint').textContent=roleHints[$('#username').value];
$('#login-form').addEventListener('submit',async e=>{e.preventDefault();invalidateFill();$('#login-error').textContent='';$('#login-button').disabled=true;try{const selected=$('#username').value;
const username=selected==='custom'?$('#staff-id').value.trim():selected;
if(selected==='custom'&&!/^staff_[a-z][a-z0-9_]{2,23}$/.test(username))throw new Error('请输入 staff_ 开头的工作人员账号');
const password=$('#password').value;
if(passwordOwner!==username&&!window.confirm('密码框保留了之前的密码。确定用这个密码登录当前账号吗？'))return;
const data=await api('/api/login',{username,password});
if($('#remember').checked&&window.PasswordCredential){
  try{await navigator.credentials.store(new PasswordCredential({id:username,name:displayAccount(username),password}));}
  catch{message('浏览器未保存密码，请检查密码管理器设置');}
}
$('#remember').checked=false;$('#staff-id').value='';syncLogin();$('#password').value='';sessionStorage.setItem('staff','yes');state.page='';showApp(data);await loadPage();}catch(error){$('#login-error').textContent=error.message;}finally{$('#login-button').disabled=false;}});
$('#logout').addEventListener('click',async()=>{try{await api('/api/logout',{});sessionStorage.removeItem('staff');location.replace('/');}catch(e){message(e.message);}});
$('#refresh').addEventListener('click',()=>{
  if(state.page==='victims')victimCache=null;
  loadPage();
});$('#close-modal').addEventListener('click',()=>$('#modal').close());
showLogin();
$('#go-home').onclick=home;$('#home-link').onclick=home;
$('#sign-in').onclick=loginDialog;$('#dismiss').onclick=()=>$('#login-page').close();
document.querySelectorAll('[data-page]').forEach(b=>b.onclick=()=>enter(b.dataset.page));
if(sessionStorage.getItem('staff'))api('/api/profile').then(data=>{
  if(!state.user){showApp(data);loadPage();}
}).catch(()=>sessionStorage.removeItem('staff'));
async function createCase(){
  const districts=await api('/api/district-options');
  const items=districts.map(x=>[x.district_id,x.district_name]);
  const req={required:true};
  openModal('新增案件',formShell([
    field('案件编号','case_no','text','',{...req,maxLength:30}),
    field('案件类型','case_type','text','',{...req,maxLength:30}),
    field('案发时间','case_time','datetime-local',localNow(),req),
    field('立案时间','file_time','datetime-local',localNow(),req),
    field('报告辖区','district_id','select','',{...req,items:[['','请选择辖区'],...items]}),

    field('案发地址','address','text','',{...req,maxLength:200,full:true}),
    field('案件说明','case_desc','textarea','',{full:true})
  ],'保存案件',data=>api('/api/cases/create',data)));
}
function victimDetails(r){
  if(!r.victim_record)return el('p',{class:'note'},r.source_code==='LASD'?'LASD 数据集未提供受害人信息。':'暂无匿名受害人记录。');
  const sex=({M:'男',F:'女'})[r.victim_sex?.toUpperCase()]||'未知或其他';
  const descent=r.victim_descent?.trim();
  const fields=[['年龄',Number(r.victim_age)>0?r.victim_age+' 岁':'未知'],['性别',sex],['族裔（来源代码）',descent&&descent!=='X'?descent:'未知']];
  return el('dl',{},fields.map(([label,value])=>el('div',{},el('dt',{},label),el('dd',{},value))));
}

// Cache only public aggregates in this tab. Concurrent visits share one fetch.
let victimCache=null;
function victimRows(initialRead){
  if(victimCache&&victimCache.user===state.user&&Date.now()<victimCache.until)return victimCache.request;
  const entry={user:state.user,until:Infinity};
  entry.request=initialRead('/api/statistics/victims').then(rows=>{
    const groups=new Map();
    for(const r of rows){
      const key=JSON.stringify([r.area,r.category_name]);
      if(!groups.has(key))groups.set(key,{area:r.area,category_name:r.category_name,total:0,age:Array(7).fill(0),sex:[0,0,0]});
      const item=groups.get(key),n=Number(r.n);
      item.total+=n;
      item.age[Number(r.age_band)]+=n;
      item.sex[r.sex_group==='M'?0:r.sex_group==='F'?1:2]+=n;
    }
    entry.until=entry.user?Date.now()+300000:0;
    return [...groups.values()];
  }).catch(error=>{
    if(victimCache===entry)victimCache=null;
    throw error;
  });
  victimCache=entry;
  return entry.request;
}
async function renderVictims(initialRead=api){
  pageHead('受害人分析','2020–2024 年 LAPD 匿名记录，每案计一条，不能据此统计独立人数。LASD 未提供受害人字段。','公共统计');
  const target=el('div',{},el('p',{class:'loading'},'正在读取受害人汇总…'));
  $('#content').replaceChildren(target);
  const rows=await victimRows(initialRead);
  if(!target.isConnected)return;
  const ages=['未知','1–17 岁','18–24 岁','25–34 岁','35–44 岁','45–59 岁','60 岁及以上'];
  const sexes=['男','女','未知或其他'];
  const columns=(labels,key)=>labels.map((label,i)=>[key==='sex'?'性别 · '+label:label,r=>fmt(r[key][i])]);
  function selector(label,key){
    return el('select',{'aria-label':label},el('option',{value:''},label),
      [...new Set(rows.map(r=>r[key]))].sort((a,b)=>a.localeCompare(b,'zh')).map(v=>el('option',{value:v},v)));
  }
  const area=selector('全部辖区','area'),category=selector('全部犯罪大类','category_name');
  const body=el('div');
  function draw(){
    const groups={area:new Map(),category_name:new Map()};
    const make=name=>({name,total:0,age:ages.map(()=>0),sex:sexes.map(()=>0)});
    const all=make('合计');
    function add(item,row){
      item.total+=row.total;
      row.age.forEach((n,i)=>item.age[i]+=n);
      row.sex.forEach((n,i)=>item.sex[i]+=n);
    }
    for(const row of rows){
      if(area.value&&area.value!==row.area||category.value&&category.value!==row.category_name)continue;
      add(all,row);
      for(const key of ['area','category_name']){
        const map=groups[key],name=row[key];
        if(!map.has(name))map.set(name,make(name));
        add(map.get(name),row);
      }
    }
    const group=key=>[...groups[key].values()].sort((a,b)=>b.total-a.total);
    if(!all.total){body.replaceChildren(el('p',{class:'empty'},'当前条件下没有记录'));return;}
    function distribution(labels,values){
      const entries=labels.map((label,i)=>({label,n:values[i]}));
      return el('div',{},shareChart(labels===ages?'年龄段占比':'性别占比',entries),table([['分组','label'],['记录数',r=>fmt(r.n)],['占比',r=>(100*r.n/all.total).toFixed(2)+'%'],['分布',r=>el('progress',{max:all.total,value:r.n,'aria-label':r.label})]],
        entries));
    }
    const matrix=(key,title,includeSex)=>table([[title,'name'],['合计',r=>fmt(r.total)],...columns(ages,'age'),...(includeSex?columns(sexes,'sex'):[])],
      group(key));
    body.replaceChildren(
      panel('年龄段分布','按 1–99 岁统计，缺失、零值及异常值计入未知。',distribution(ages,all.age)),
      panel('性别分布','占比包含未知和其他记录。',distribution(sexes,all.sex)),
      panel('犯罪大类 × 受害人年龄','按案件的主要犯罪代码归类。',matrix('category_name','犯罪大类',false)),
      panel('辖区受害人特征','按 LAPD 警务辖区统计，年龄和性别分别汇总。',matrix('area','辖区',true)));
  }
  area.onchange=category.onchange=draw;
  target.replaceChildren(panel('筛选范围','筛选条件同时应用于下方四张表。',el('div'),[area,category,button('重置',()=>{area.value=category.value='';draw();})]),body);
  draw();
}
async function caseDetails(row){
  const id=encodeURIComponent(row.case_id);
  const [r]=await api('/api/case-detail?case_id='+id);

  if(!state.user||state.page!=='cases')return;
  const fields=[['系统状态',statusNames[r.case_status]],['区域负责人',dutyName(r)],['辖区',r.district_name],['案件类型',r.case_type],['案发时间',r.case_time],['立案时间',r.file_time],['结案时间',r.close_time],['案发地址',r.address],['案件说明',r.case_desc]];
  openModal('案件详情 · '+r.case_no,el('section',{class:'record-detail'},
    el('h3',{},'办理信息'),
    el('dl',{},fields.map(([k,v])=>el('div',{},el('dt',{},k),el('dd',{},v||'—')))),
    el('h3',{},'原始犯罪记录'),
    r.source_case_no?sourceRecordBody({...r,case_time:r.event_time,address:r.source_address}):el('p',{class:'note'},'该案件未关联原始犯罪记录。'),
    el('h3',{},'匿名受害人信息'),
    victimDetails(r)));
  $('#modal').scrollTop=0;
  $('#modal-body').scrollTop=0;
  $('#modal').addEventListener('close',()=>{if(!$('#modal').open)$('#modal-body').replaceChildren();},{once:true});
}
function editCase(r){
  openModal('修改案件 · '+r.case_no,formShell([
    field('案件状态','case_status','select',r.case_status,{items:['filed','investigating','closed'].map(k=>[k,statusNames[k]])}),
    field('结案时间','close_time','datetime-local',localDate(r.close_time)),
    field('案件说明','case_desc','textarea',r.case_desc||'',{full:true}),
    el('p',{class:'note'},'结案后不可修改。')
  ],'保存修改',data=>{
    if(data.case_status==='closed'&&!data.close_time)throw Error('请填写结案时间');
    if(data.case_status!=='closed')data.close_time='';
    return api('/api/cases/update',{...data,case_id:r.case_id});
  }));
}
function dutyName(r){return displayAccount(state.duty.find(d=>d.region_code===r.region_code)?.police_name||r.police_name||'未配置');}
async function adjustDuty(){
  const rows=await api('/api/duty/options');
  const items=[['','请选择负责人'],...rows.map(r=>[r.user_id,displayAccount(r.police_name)+' · '+(r.region_code||'待分配')])];
  const choice=code=>field(code+' 负责人',code.toLowerCase()+'_user_id','select',rows.find(r=>r.region_code===code)?.user_id||'',{items,required:true});
  openModal('调整区域负责人',formShell([
    choice('LAPD'),choice('LASD'),
    el('p',{class:'note full'},'每个辖区指定一名不同的办案人员。未选中的办案人员将失去辖区案件权限。')
  ],'保存分工',data=>{
    if(data.lapd_user_id===data.lasd_user_id)throw new Error('请为两个辖区选择不同的负责人');
    return api('/api/duty',data);
  }));
}
function deleteCase(r){
  openModal('删除案件',formShell([el('p',{},'确认删除案件 '+r.case_no+' 及其人员关联？此操作无法撤销。')],'确认删除',()=>api('/api/cases/delete',{case_id:r.case_id})));
}

async function renderCategories(initialRead=api){
  const detailed=can('case.read');
  pageHead('犯罪分类','按来源主描述统计，每条来源案件计一次。分类为项目分析口径，C18 表示原文不足以判定。',detailed?'犯罪性质 / 犯罪大类 / 具体描述':'犯罪性质 / 犯罪大类');
  const all=await initialRead(detailed?'/api/staff/categories':'/api/categories');
  const make=(label)=>el('select',{'aria-label':label});
  const source=make('来源'),year=make('发生年份'),nature=make('犯罪性质'),category=make('犯罪大类');
  function options(ctrl,label,items){
    const last=ctrl.value;
    ctrl.replaceChildren(el('option',{value:''},label),...items.map(([v,t])=>el('option',{value:v},t)));
    if(items.some(([v])=>v===last))ctrl.value=last;
  }
  const values=k=>[...new Set(all.map(r=>r[k]))].sort().map(v=>[v,v]);
  options(source,'全部来源',values('source_code'));
  options(year,'全部年份',values('case_year').reverse());
  options(nature,'全部性质',values('nature'));
  function populate(){
    const m=new Map(all.filter(r=>!nature.value||r.nature===nature.value).map(r=>[r.category_code,r.category_code+' · '+r.category_name]));
    options(category,'全部大类',[...m]);
  }
  populate();
  const filter=el('input',{type:'search',placeholder:'搜索原始代码或英文描述','aria-label':'搜索描述'});
  const cards=el('div'),bars=el('div',{class:'category-bars'}),details=el('div'),events=el('div');
  let token=0;
  async function inspect(row,page){
    const request=++token;
    const rows=await api('/api/category-events?'+new URLSearchParams({mapping:row.mapping_id,year:year.value,page}));
    if(request!==token)return;
    const prev=button('上一页',()=>inspect(row,page-1)),next=button('下一页',()=>inspect(row,page+1));
    prev.disabled=page===1;next.disabled=rows.length<=50;
    events.replaceChildren(panel(row.source_code+' · '+row.source_crime_code+' · '+row.source_crime_desc,row.nature+' / '+row.category_name+' · 共 '+fmt(row.n)+' 条',recordTable([['案件号',recordLink],['来源状态',sourceStatus],['发生时间','event_at'],['报告辖区','source_area'],['地址','address','wrap'],['Part','part_category']],rows.slice(0,50)),[prev,el('span',{},'第 '+page+' 页'),next,button('关闭',()=>{token++;events.replaceChildren();})]));
    events.scrollIntoView({block:'start'});
  }
  function draw(){
    token++;events.replaceChildren();
    const q=filter.value.trim().toLowerCase(),groups=new Map(),labels=new Map();
    const rows=all.filter(r=>(!source.value||r.source_code===source.value)&&(!year.value||r.case_year===year.value)&&(!nature.value||r.nature===nature.value)&&(!category.value||r.category_code===category.value)&&(!q||[r.source_crime_code,r.source_crime_desc,r.source_category].some(v=>v&&v.toLowerCase().includes(q))));
    for(const r of rows){
      for(const [map,key] of [[groups,r.category_code],[labels,r.mapping_id]]){
        if(!map.has(key))map.set(key,{...r,n:0});
        map.get(key).n+=Number(r.total_cases);
      }
    }
    const total=sumCases(rows),sorted=[...groups.values()].sort((a,b)=>b.n-a.n);
    const natures=[...new Set(rows.map(r=>r.nature))];
    const natureCard=['犯罪性质',natures.length===1?natures[0]:natures.length,natures.length===1?'当前匹配性质':'匹配的性质种类'];
    if(sorted.length===1&&total){
      const item=sorted[0];
      const base=sumCases(all.filter(r=>(!source.value||r.source_code===source.value)&&(!year.value||r.case_year===year.value)));
      const scope=(year.value||'全部年份')+' · '+(source.value||'全部来源');
      const share=100*total/base;
      cards.replaceChildren(summary([
        ['匹配案件',fmt(total),scope],
        ['犯罪大类',item.category_name,item.category_code],
        natureCard,
        ['匹配案件占比',share<0.01?'<0.01%':share.toFixed(2)+'%','同期所选来源共 '+fmt(base)+' 起']
      ]));
      const back=button(category.value?'返回全部大类':'重置分类筛选',()=>{
        if(!category.value){nature.value='';filter.value='';populate();}
        category.value='';draw();
      });
      bars.replaceChildren(back);
      if(base>total)bars.append(shareChart(scope+' · 全部案件构成',[
        {label:q?'匹配案件':item.category_name,n:total},{label:'其余案件',n:base-total}
      ]));
    }else{
    cards.replaceChildren(summary([['匹配案件',fmt(total),'按发生年份'],['犯罪大类',groups.size,'含匹配的待分类项'],detailed?['具体描述',labels.size,'按来源和代码区分']:natureCard,['待复核',fmt(groups.get('C18')?.n||0),'已计入匹配案件']]));
    bars.replaceChildren(categoryShare(sorted),...sorted.map(r=>el('button',{type:'button',class:'category-row',onclick:()=>{category.value=category.value?'':r.category_code;draw();}},
      el('span',{},r.category_code+' '+r.category_name),el('meter',{min:0,max:sorted[0].n,value:r.n,'aria-label':r.category_name}),el('strong',{},fmt(r.n)),el('span',{},(100*r.n/total).toFixed(2)+'%'))));
    if(!total)bars.append('没有匹配的记录，请调整筛选条件。');
    }
    if(!detailed)return;
    const list=[...labels.values()].sort((a,b)=>b.n-a.n);
    function show(page){
      const cols=[['性质','nature'],['大类','category_name'],['来源','source_code'],['代码','source_crime_code'],['完整描述',r=>can('source.read')?button(r.source_crime_desc,()=>inspect(r,1),'record-link'):r.source_crime_desc,'wrap'],['案件数',r=>fmt(r.n)]];
      if(can('source.read'))cols.push(['明细',r=>button('查看案件',()=>inspect(r,1))]);
      const prev=button('上一页',()=>show(page-1)),next=button('下一页',()=>show(page+1));
      prev.disabled=page===1;next.disabled=page*20>=list.length;
      details.replaceChildren(panel('具体犯罪描述','保留原始英文描述及代码。',table(cols,list.slice((page-1)*20,page*20)),[prev,el('span',{},page+' / '+Math.max(1,Math.ceil(list.length/20))),next]));
    }
    show(1);
  }
  const reset=button('重置',()=>{for(const e of [source,year,nature,category,filter])e.value='';populate();draw();});
  for(const e of [year,source,category])e.onchange=draw;
  nature.onchange=()=>{category.value='';populate();draw();};
  filter.oninput=draw;
  $('#content').replaceChildren(el('div',{class:'toolbar category-filters'},source,year,nature,category,detailed?filter:null,reset),cards,panel('大类分布','选择大类后，可查看匹配案件占同期所选来源全部案件的比例。',bars),...(detailed?[events,details]:[]));
  draw();
}



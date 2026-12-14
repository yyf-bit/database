import fs from 'node:fs/promises';
import {createRequire} from 'node:module';
import {fileURLToPath} from 'node:url';
const runtime='C:/Program Files/WindowsApps/OpenAI.CodexPrimaryRuntime.v26-1112-737-0_26.1112.737.0_x64__3k8sg7r9htsxt/dependencies/node/node_modules';
const req=createRequire(runtime+'/__runtime__.cjs');
const {chromium}=req('playwright');
const base=new URL('../',import.meta.url);
const accountText=(await fs.readFile(new URL('../database_accounts.json',base),'utf8')).trimStart();
let depth=0,quoted=false,escaped=false,end=0;
for(let i=0;i<accountText.length;i++){
  const c=accountText[i];
  if(quoted){if(escaped)escaped=false;else if(c==='\\')escaped=true;else if(c==='"')quoted=false;}
  else if(c==='"')quoted=true;
  else if(c==='{')depth++;
  else if(c==='}'&&--depth===0){end=i+1;break;}
}
const accounts=JSON.parse(accountText.slice(0,end));
await fs.mkdir(new URL('screenshots/',base),{recursive:true});
const browser=await chromium.launch({channel:'msedge',headless:true});
const errors=[];
try{
  let context=await browser.newContext({viewport:{width:1440,height:1000},deviceScaleFactor:1});
  let page=await context.newPage();
  page.on('pageerror',e=>errors.push(e.message));
  await page.goto('http://127.0.0.1:8088');
  await page.locator('#login-form').waitFor();
  await page.screenshot({path:fileURLToPath(new URL('screenshots/01-login.png',base)),fullPage:true});
  await context.close();
  for(const [user,expectedPage] of [['officer_demo','案件工作台'],['manager_demo','案件工作台'],['technician_demo','账号与角色'],['public_demo','公共安全统计']]){
    context=await browser.newContext({viewport:{width:1440,height:1000},deviceScaleFactor:1});
    page=await context.newPage();page.on('pageerror',e=>errors.push(e.message));
    await page.goto('http://127.0.0.1:8088');
    await page.locator('#username').selectOption(user);
    await page.locator('#password').fill(accounts[user]);
    await page.getByRole('button',{name:'登录工作台'}).click();
    await page.getByRole('heading',{name:expectedPage,exact:true}).waitFor();
    await page.locator('#content table tbody tr').first().waitFor();
    if(await page.locator('#password').inputValue()!=='')throw Error('Password input not cleared');
    if(user==='officer_demo'){
      await page.getByRole('button',{name:'详情',exact:true}).first().click();
      await page.getByRole('heading',{name:'案件详情',exact:true}).waitFor();
      await page.getByRole('button',{name:'关闭',exact:true}).click();
      await page.getByRole('searchbox',{name:'搜索案件'}).fill('DEMO-2026');
    }
    if(user==='manager_demo'){
      const closed=page.locator('#content table tbody tr').filter({has:page.locator('.badge.green', {hasText:'已结案'})}).first();
      if(await closed.getByRole('button',{name:'修改',exact:true}).count()||await closed.getByRole('button',{name:'分派',exact:true}).count())throw Error('Closed case exposes edit or assignment');
      await page.getByRole('button',{name:'分派',exact:true}).first().click();
      await page.getByRole('heading',{name:'分派主办人员',exact:true}).waitFor();
      await page.getByRole('button',{name:'取消',exact:true}).click();
    }
    if(user==='public_demo' && await page.locator('#navigation').innerText()!=='01公共统计'){
      const text=await page.locator('#navigation').innerText();
      if(text.includes('案件工作台')||text.includes('账号与角色'))throw Error('Public navigation exposes private functions');
    }
    await page.screenshot({path:fileURLToPath(new URL('screenshots/'+user+'.png',base)),fullPage:true});
    if(user==='public_demo'){
      await page.setViewportSize({width:390,height:844});
      await page.screenshot({path:fileURLToPath(new URL('screenshots/mobile.png',base)),fullPage:true});
    }
    await page.getByRole('button',{name:'退出登录'}).click();
    await page.locator('#login-page').waitFor({state:'visible'});
    await context.close();
    console.log('PASS browser:',user);
  }
  if(errors.length)throw new Error(errors.join('\n'));
  console.log('PASS: no browser JavaScript exceptions');
}finally{await browser.close();}

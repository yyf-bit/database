import fs from 'node:fs/promises';
import {createRequire} from 'node:module';
import {fileURLToPath} from 'node:url';
const runtime=process.env.USERPROFILE+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules';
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

  for(const user of ['officer_demo','manager_demo','officer_second_demo']){
    const tab=await browser.newPage();
    tab.on('pageerror',e=>errors.push(e.message));
    await tab.goto('http://127.0.0.1:8088');
    await tab.locator('#username').selectOption(user);
    await tab.locator('#password').fill(accounts[user]);
    const start=Date.now();
    await tab.locator('#login-button').click();
    await tab.locator('#content .metric').first().waitFor({timeout:3000}).catch(async e=>{console.log(errors,await tab.locator('#content').innerText(),await tab.locator('#login-error').textContent());throw e});
    console.log(user,Date.now()-start,await tab.locator('#content .empty').first().innerText());
    if(await tab.getByRole('button',{name:'新增案件'}).count()){await tab.getByRole('button',{name:'新增案件'}).click();await tab.locator('#modal input[name=case_no]').waitFor({timeout:3000});} await tab.close();
  }
  if(errors.length)throw Error(errors.join(','));
}finally{await browser.close();}



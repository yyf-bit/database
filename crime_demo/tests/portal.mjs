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
 const url='http://127.0.0.1:'+process.argv[2];
 for(const user of ['guest','technician_demo','officer_demo','officer_second_demo','manager_demo']){
  const page=await browser.newPage();
  page.setDefaultTimeout(7500);
  page.on('pageerror',e=>console.log('ERROR',e.message));
  page.on('response',r=>{if(r.status()>=400)console.log(r.url(),r.status())});
  await page.goto(url);
  if(!await page.locator('#home').isVisible()||await page.locator('#app').isVisible())throw Error('home');
  if(user==='guest'){
    await page.screenshot({path:fileURLToPath(new URL('screenshots/home.png',base))});
    await page.locator('[data-page=statistics]').click();
    await page.getByText('1,741,677',{exact:true}).first().waitFor();
    await page.locator('#home-link').click();
    await page.locator('[data-page=categories]').click();
    await page.locator('.category-row').first().waitFor();
  }else{
   await page.locator('#sign-in').click();
   await page.locator('#username').selectOption(user);
   await page.locator('#password').fill(accounts[user]);
   await page.locator('#login-button').click();
   await page.locator('#content .metric').first().waitFor();
  }
  console.log(user,await page.locator('#navigation').innerText());
  if(['guest','technician_demo'].includes(user)){
   for(const path of ['cases','case-detail?case_id=3735395','source-cases','category-events?mapping=1&page=1','people?case_id=3735395']){
    const r=await page.request.get(url+'/api/'+path);if(![401,403].includes(r.status()))throw Error(path);
   }
  }else{
   await page.locator('.record-link').first().waitFor();
   console.log(await page.locator('tbody tr').first().innerText());
   await page.getByText('修改',{exact:true}).first().click();
   await page.locator('#modal select').first().waitFor();
   await page.keyboard.press('Escape');
   if(user==='manager_demo'){
    await page.getByText('调整区域负责人',{exact:true}).click();
    await page.locator('#modal select').waitFor();
    console.log(await page.locator('#modal select').innerText());
    await page.keyboard.press('Escape');
   }
  }
  if(user!=='guest'){await page.locator('#logout').click();await page.locator('#home').waitFor();}
  await page.close();
 }
}finally{await browser.close();}

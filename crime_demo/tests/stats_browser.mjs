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
  await page.goto('http://127.0.0.1:8096');
  await page.locator('#username').selectOption('public_demo');
  await page.locator('#password').fill(accounts.public_demo);
  await page.locator('#login-button').click();
  await page.getByText('1,741,677',{exact:true}).waitFor({timeout:60000});
  await page.getByText('下一页',{exact:true}).click();
  await page.getByText('第 2 页',{exact:false}).first().waitFor();
  console.log(await page.locator('.metric strong').allTextContents(),errors);
  await page.screenshot({path:fileURLToPath(new URL('screenshots/full-statistics.png',base)),fullPage:true});
  if(errors.length)throw Error(errors.join(','));
}finally{await browser.close();}

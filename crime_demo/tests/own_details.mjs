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

 for(const user of ['officer_demo','officer_second_demo']){
   const page=await browser.newPage();
   page.setDefaultTimeout(6000);
   page.on('pageerror',e=>errors.push(e.message));
   const baseUrl='http://127.0.0.1:'+process.argv[2];
   await page.goto(baseUrl);
   await page.locator('#username').selectOption(user);
   await page.locator('#password').fill(accounts[user]);
   await page.locator('#login-button').click();
   await page.locator('#content .metric').first().waitFor();
   const denied=await page.request.get(baseUrl+'/api/case-detail?case_id=2817538');
   if(denied.status()!==404)throw Error('expected unavailable case, got '+denied.status());
   const sample={case_id:'123',case_no:'TEST-123',case_type:'test',case_status:'filed',source_case_no:'EXAMPLE',source_code:'LAPD',source_crime_desc:'Test description',source_status_cn:'继续调查'};
   await page.route('**/api/cases',r=>r.fulfill({json:[sample]}));
   await page.route('**/api/case-detail?case_id=123',r=>r.fulfill({json:[sample]}));
   await page.route('**/api/people?case_id=123',r=>r.fulfill({json:[]}));
   await page.locator('#refresh').click();
   for(const name of ['TEST-123','详情']){
    await page.getByRole('button',{name,exact:true}).click();
    await page.locator('#modal').getByText('Test description',{exact:true}).waitFor();
    await page.keyboard.press('Escape');
   }
   console.log(user,'PASS');
   await page.close();
 }
 if(errors.length)throw Error(errors.join(','));
}finally{await browser.close();}

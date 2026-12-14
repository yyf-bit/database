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
 for(const user of ['officer_demo','officer_second_demo','manager_demo']){
  const page=await browser.newPage({viewport:{width:1440,height:1000}});
  page.on('pageerror',e=>errors.push(e.message));
  await page.goto('http://127.0.0.1:'+(process.argv[2]||8096));
  await page.locator('#username').selectOption(user);
  await page.locator('#password').fill(accounts[user]);
  await page.locator('#login-button').click();
  await page.locator('#content .metric').first().waitFor({timeout:10000});

  page.setDefaultTimeout(10000);
  const expected={officer_demo:'1,004,894',officer_second_demo:'736,783',manager_demo:'1,741,677'};
  const num=await page.locator('.metric strong').first().innerText();
  if(num!==expected[user])throw Error(num);
  const link=page.locator('#content .record-link').first();
  const first=await link.innerText();
  console.log(user,num,first);
  await link.click();
  await page.locator('#modal').getByText('原始犯罪记录',{exact:true}).waitFor();
  await page.keyboard.press('Escape');
  await page.getByText('下一页',{exact:true}).click();
  await page.getByText(/第 2 页/).waitFor();
  if(await link.innerText()===first)throw Error('pagination');
  if(user==='manager_demo'){
   await page.locator('[aria-label="管理区域"]').selectOption('LAPD');
   await page.locator('.record-link').filter({hasText:'LAPD:'}).first().waitFor();
   await page.getByRole('button',{name:'分派',exact:true}).first().click();
   console.log(await page.locator('#modal select').innerText());
   await page.keyboard.press('Escape');
  }else if(await page.getByRole('button',{name:'分派',exact:true}).count())throw Error('assignment');
  await page.getByText('仅本人主办',{exact:true}).click();
  await page.locator('#content .empty').first().waitFor();
  await page.close();
 }
 if(errors.length)throw Error(errors.join(','));
}finally{await browser.close();}

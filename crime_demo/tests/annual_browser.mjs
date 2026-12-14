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
 for(const user of ['public_demo']){
  const page=await browser.newPage({viewport:{width:1440,height:1000}});
  page.on('pageerror',e=>errors.push(e.message));
  await page.goto('http://127.0.0.1:'+(process.argv[2]||8096));
  await page.locator('#username').selectOption(user);
  await page.locator('#password').fill(accounts[user]);
  await page.locator('#login-button').click();
  await page.locator('#content .metric').first().waitFor({timeout:10000});

  const annual=page.locator('.panel').filter({hasText:'年度案件统计'});
  const text=await annual.innerText();
  console.log(text);
  if(text.includes('系统已结案'))throw Error('old column');
  for(const [year,m,n] of [[2020,1,'32,454'],[2021,10,'31,528'],[2022,6,'34,816'],[2023,8,'32,974'],[2024,1,'30,935']]){
    const cells=await annual.locator('tbody tr').filter({hasText:String(year)}).locator('td').allTextContents();
    if(cells[4]!==m+'月'||cells[5]!==n)throw Error('wrong peak '+year);
  }
  if(errors.length)throw Error(errors.join(','));
 }
}finally{await browser.close();}

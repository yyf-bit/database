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
 for(const user of ['public_demo','manager_demo','officer_demo']){
  const page=await browser.newPage({viewport:{width:1440,height:1000}});
  page.on('pageerror',e=>errors.push(e.message));
  await page.goto('http://127.0.0.1:'+(process.argv[2]||8096));
  await page.locator('#username').selectOption(user);
  await page.locator('#password').fill(accounts[user]);
  await page.locator('#login-button').click();
  await page.locator('#content .metric').first().waitFor({timeout:10000});
  if(user==='public_demo'){
    const panel=page.locator('.panel').filter({hasText:'来源案件状态'});
    await panel.getByText('802,772',{exact:true}).waitFor({timeout:6000});
    await panel.getByText('736,783',{exact:true}).waitFor();
    console.log(await panel.innerText());
    await panel.locator('select').selectOption('2024');
    await panel.getByText('139,487',{exact:true}).waitFor({timeout:6000});
  }
  if(user==='manager_demo'){
   await page.locator('#navigation button').filter({hasText:'多源案件查询'}).click();
   await page.getByText('完整描述',{exact:true}).waitFor({timeout:10000});
  }
  await page.locator('#navigation button').filter({hasText:'犯罪分类'}).click();
  await page.locator('.category-row').first().waitFor({timeout:6000});
  const metrics=await page.locator('.metric strong').allTextContents();
  console.log(user,metrics);
  if(metrics.join()!=='1,741,677,18,396,40,365')throw Error('totals');
  await page.locator('[aria-label="来源"]').selectOption('LAPD');
  await page.locator('[aria-label="发生年份"]').selectOption('2024');
  await page.locator('[aria-label="犯罪性质"]').selectOption('财产犯罪');
  await page.locator('[aria-label="犯罪大类"]').selectOption('C08');
  await page.locator('[aria-label="搜索描述"]').fill('510');
  const btn=page.getByRole('button',{name:'查看案件'});
  if(user==='manager_demo'){
    await btn.first().click({timeout:4000});
    await page.getByText('报告辖区',{exact:true}).waitFor({timeout:8000});
    await page.getByText('下一页',{exact:true}).first().click();
    await page.getByText('第 2 页',{exact:true}).waitFor({timeout:5000});
  }else if(await btn.count())throw Error('unexpected source access');
  await page.close();
 }
 if(errors.length)throw Error(errors.join(','));
}finally{await browser.close();}

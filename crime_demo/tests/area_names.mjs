import fs from 'node:fs/promises';
import {createRequire} from 'node:module';
import {fileURLToPath} from 'node:url';
const runtime=process.env.USERPROFILE+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules';
const req=createRequire(runtime+'/__runtime__.cjs');
const {chromium}=req('playwright');
const base=new URL('../',import.meta.url);
const browser=await chromium.launch({channel:'msedge',headless:true});
try{
const page=await browser.newPage();
await page.goto('http://127.0.0.1:8088');
await page.locator('[data-page=statistics]').click();
const items=page.locator('.grouped-stat');
await items.first().waitFor({timeout:10000});
const more=page.getByText('再显示20个辖区',{exact:true});
while(await more.count())await more.click();
const rows=await items.evaluateAll(nodes=>nodes.map(n=>[n.querySelector('span').innerText,Number(n.querySelector('strong').innerText.replaceAll(',',''))]));
console.log(rows.slice(0,6),rows.length);
for(const [key,total] of [['LAPD',1004894],['LASD',736783]]){
 const subset=rows.filter(([label])=>label.startsWith(key+' / '));
 console.log(key,subset.length);
 if(subset.reduce((a,r)=>a+r[1],0)!==total)throw Error('sum');
}
if(rows.some(([name])=>/\/ \d{4}( |$)/.test(name))||new Set(rows.map(r=>r[0])).size!==rows.length)throw Error('label');
}finally{await browser.close()}

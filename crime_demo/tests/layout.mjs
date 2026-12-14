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
page.setDefaultTimeout(8000);
const size=width=>page.setViewportSize({width,height:800});
await page.goto('http://127.0.0.1:8088');
await page.locator('#sign-in').click();
for(const width of [1440,625,375,320]){
 await size(width);
 const r=await page.locator('#login-page').boundingBox();
 if(Math.abs(r.x+r.width/2-width/2)>2||Math.abs(r.y+r.height/2-400)>2)throw Error(JSON.stringify(r));
 if(width===1440)await page.screenshot({path:'crime_demo/screenshots/login-center.png'});
}
await page.keyboard.press('Escape');
await page.locator('[data-page=statistics]').click();
await page.locator('.metric strong').first().waitFor();
for(const width of [1440,1024,900,768,625,390,320]){
 await size(width);
 const result=await page.evaluate(()=>{
 const cells=[...document.querySelectorAll('.metric strong')];
 return [new Set(cells.map(e=>e.getBoundingClientRect().top)).size,document.documentElement.scrollWidth,cells.every(e=>e.scrollWidth<=e.clientWidth+1&&getComputedStyle(e).textAlign==='center'&&e.offsetHeight<parseFloat(getComputedStyle(e).lineHeight)*1.5),document.querySelector('#refresh').offsetHeight];
 });
 console.log(width,result);
 if(width===625)await page.screenshot({path:'crime_demo/screenshots/stats-centered.png'});
}
}finally{await browser.close()}

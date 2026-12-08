import assert from 'node:assert/strict';
import fs from 'node:fs';
import {bindPointerIntent} from "./fixtures/pointer-fixture.mjs";
import {nativeDpr,wheelPixels,magnifiedOptics} from './fixtures/viewport-before.mjs';
const bytes=fs.readFileSync(process.env.ORBITAL_POINTER_WASM??new URL('../components/pointer/.wosy/artifacts/pointer/dev/main/main',import.meta.url));
let view=null;
const p=await bindPointerIntent(bytes,()=>0,()=>{},()=>{},()=>0,(...v)=>{view=v;});
let dpi=0,scroll=0,views=0;
for(const w of [0,1,390,650,1920,3840,8000])for(const h of [0,1,844,1300,2160,8192])for(const dpr of [0,1,1.1,1.33,2,2.333,3.14,8,NaN,+Infinity,-Infinity]){
 for(const [x,y,tex,fb] of [[1,1,1,1],[3840,2160,4096,8192],[8192,8192,4083,4096],[640,720,768,512]]){
  assert.equal(p.viewport_density(w,h,dpr,x,y,tex,fb),nativeDpr(w,h,dpr,Math.min(x,tex,fb),Math.min(y,tex,fb)));dpi++;
 }
}
for(const delta of [-118,-1.45,-1,-0,+0,.88,1,6.44323,118,NaN,+Infinity,-Infinity])
 for(const mode of [0,1,2,3])for(const h of [-1,0,1,45.2,400,844,1440]){
  assert.equal(p.scroll_pixels(delta,mode,h),wheelPixels(delta,mode,h));scroll++;
 }
for(const eva of [0,1,2])for(const entry of [0,1,2])for(const detached of [0,1,2])for(const body of [0,1])for(const stock of [0,1])
 for(const zoom of [1,1.000001,1.435606,2.2083,4])for(const pair of [[.33,.07],[1,1],[1.954,2.3],[-0,-0]]){
  const station=eva===1&&entry!==1,stockSeat=station&&stock===1&&detached!==1;
  const expected=(eva===1?1:0)|(entry===1?2:0)|(detached===1?4:0)|(station?8:0)|(eva===1&&body===1?16:0)|(stockSeat?32:0);
  assert.equal(p.render_view(eva,entry,detached,...pair,zoom,body,stock),expected);
  assert.deepEqual(view,[...magnifiedOptics(pair,zoom),...(station?(stockSeat?[1,.02]:[1,2*.1/2.002]):[1.002,.10])]);views++;
 }
console.log('PASS exact native density, wheel modes, zoom/depth/layer inputs', {dpi,scroll,views});

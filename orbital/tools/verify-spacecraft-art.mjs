import fs from 'node:fs';
import assert from 'node:assert/strict';
import {pathToFileURL} from 'node:url';
const {buildSpacecraftArt,visibleSpacecraft}=await import(pathToFileURL(process.argv[2]));
import {bindSpacecraftArt,nativeWasmInterlinks} from '../web/browser-boundary.mjs';
const ab=b=>b.buffer.slice(b.byteOffset,b.byteOffset+b.byteLength);
const wasm=ab(fs.readFileSync(process.argv[3])),data=ab(fs.readFileSync(process.argv[4]));
const game=new WebAssembly.Module(fs.readFileSync(process.argv[5]));
const ep={};let e,v,ix,profile;
for(const {module,name} of WebAssembly.Module.imports(game))(ep[module]??={})[name]=name==='material_art'?(p,n)=>profile=new Float64Array(e.memory.buffer,p,n).slice():name==='indexed'?(p,n,q,m,k)=>{if(k===7){v=new Float32Array(e.memory.buffer,p,n).slice();ix=new Uint16Array(e.memory.buffer,q,m).slice();}}:()=>0;
e=new WebAssembly.Instance(game,ep).exports;e._start();e.material_profile();e.select_deck(1);e.tick(0,0,0,0);
const variants={
 221:[221,-35.40999984741211,-20.55000114440918,-40.30000305175781,.1300000101327896,.1300000101327896,.23000000417232513],
 220:[220,-35.59000015258789,-20.55000114440918,-40.55000305175781,.8800000548362732,.7800000309944153,.20000000298023224],
};
let tests=0,rays=0;
for(const state of ['normal','shifted','relay-damaged','power-gripped']){
 const missing=state==='relay-damaged'?220:state==='power-gripped'?318:0;
 const q=(s,i,k)=>{
  const id=e.network_shape(s,i,0);
  if(i>=0&&id===missing)return 0;
  return i>=0&&state==='shifted'&&variants[id]?variants[id][k]:e.network_shape(s,i,k);
 };
 let base=0;const sliced=[];
 for(let s=1;s<=3;s++)for(let i=0;i<e.network_shape(s,-1,0);i++){
  const id=e.network_shape(s,i,0);if(id===0)continue;
  if(id!==missing)sliced.push(...ix.subarray(base,base+36));base+=36;
 }
 const actual=Uint16Array.from(sliced);
 const module=new WebAssembly.Module(wasm);
 const links=nativeWasmInterlinks(module,[["ship_scene",17]],new Map([[17,{network_shape:q}]]));
 const renderer=await bindSpacecraftArt(module,links,data);
 const res=renderer.assemble(v,actual),old=buildSpacecraftArt(q,v,actual,profile);
 const buf=z=>Buffer.from(z.buffer,z.byteOffset,z.byteLength);
 assert.equal(Buffer.compare(buf(res.vertices),buf(old.vertices)),0);
 assert.equal(Buffer.compare(buf(res.elements),buf(old.elements)),0);
 const read=(site,...lanes)=>lanes.map(lane=>renderer.inspectRangeValue(site,lane));
 assert.deepEqual(old.ranges.map((_,i)=>{
  const [start,count]=read(i,0,1);return {start,count,bounds:[read(i,2,3,4),read(i,5,6,7)]};
 }),old.ranges);tests++;
 for(const a of old.ranges)for(const side of [-1,1])for(const w of [320,390,430,1280])for(let k=0;k<128;k++){
  const x=(a.bounds[0][0]+a.bounds[1][0])/2,y=(a.bounds[0][1]+a.bounds[1][1])/2,z=(a.bounds[0][2]+a.bounds[1][2])/2;
  const theta=k*Math.PI/64,p=.5*Math.sin(theta),r=.3*Math.cos(theta);const eye=[x+7*Math.sin(theta),y+2*Math.cos(theta),z+side*7];
  const cam={eye,basis:[Math.cos(theta),Math.sin(theta),Math.cos(p),Math.sin(p)],optics:[844/w,1],roll:[Math.cos(r),Math.sin(r)]};
  const draws=[];
  renderer.drawRanges(cam,(count,start)=>draws.push([count,start]));
  assert.deepEqual(draws,visibleSpacecraft(old.ranges,cam).filter(r=>r.count>0).map(r=>[r.count,r.start]));rays++;
 }
}
console.log('PASS canonical engine base plus three rebuilt descriptor states:',tests,'mesh/bounds byte matches and',rays,'cull results');

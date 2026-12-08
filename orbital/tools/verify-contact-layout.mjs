import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createContactInk as oldInk,contactPlacements} from './fixtures/contact-layout-before.mjs';
import {createContactInk as newInk,bindContactLayout,nativeWasmInterlinks} from '../web/browser-boundary.mjs';
const bytes=readFileSync(process.env.ORBITAL_CONTACT_WASM??new URL('../.wosy/artifacts/contact_layout/dev/main/main',import.meta.url));
const module=new WebAssembly.Module(bytes);
const links=(engine,visible=()=>0)=>nativeWasmInterlinks(module,[["contact_engine",17],["contact_cargo",18]],
 new Map([[17,engine],[18,{cargo_render_value:lane=>{assert.equal(lane,11);return visible();}}]]));
function fixture(){
 const ids={DEPTH_TEST:2929,CULL_FACE:2884,BLEND:3042,DEPTH_WRITEMASK:2930,BLEND_SRC_RGB:32969,BLEND_DST_RGB:32968,BLEND_SRC_ALPHA:32971,BLEND_DST_ALPHA:32970,TRIANGLES:4,ARRAY_BUFFER:34962,DYNAMIC_DRAW:35048,FLOAT:5126,TEXTURE0:33984,TEXTURE10:33994,TEXTURE_2D:3553,TEXTURE_MIN_FILTER:10241,TEXTURE_MAG_FILTER:10240,TEXTURE_WRAP_S:10242,TEXTURE_WRAP_T:10243,LINEAR:9729,CLAMP_TO_EDGE:33071,RGBA:6408,UNSIGNED_BYTE:5121,SRC_ALPHA:770,ONE_MINUS_SRC_ALPHA:771};
 const enabled=new Set([ids.DEPTH_TEST,ids.CULL_FACE]);
 let depthMask=true,blend=[1,0,1,0],program,vertexArray,textureUnit;
 const textures=new Map(),uniforms=new Map();
 const info={verts:[],lastCount:0,uploadCount:0,labels:[],currentLabels:[],commands:[]};
 const ctx=new Proxy({clearRect(){info.commands=[];info.currentLabels=[];},fillText(...args){info.currentLabels.push(args);}}, {get(o,k){return o[k]??((...args)=>info.commands.push([k,...args]));},set(o,k,v){info.commands.push([k,v]);o[k]=v;return true;}});
 const gl=new Proxy({...ids,NO_ERROR:0,createVertexArray:()=>1,createBuffer:()=>2,createTexture:()=>3,
  isEnabled:i=>enabled.has(i), enable:i=>enabled.add(i),disable:i=>enabled.delete(i),
  getParameter:i=>i===ids.DEPTH_WRITEMASK?depthMask:blend[[ids.BLEND_SRC_RGB,ids.BLEND_DST_RGB,ids.BLEND_SRC_ALPHA,ids.BLEND_DST_ALPHA].indexOf(i)],
  depthMask:v=>{depthMask=v;},blendFunc:(a,b)=>{blend=[a,b,a,b];},blendFuncSeparate:(...values)=>{blend=values;},
  useProgram:p=>{program=p;},bindVertexArray:v=>{vertexArray=v;},activeTexture:t=>{textureUnit=t;},
  bindTexture:(t,v)=>textures.set(t,v),getUniformLocation:(_p,name)=>name,
  uniform1i:(loc,v)=>uniforms.set(loc,[v]),uniform2f:(loc,...vs)=>uniforms.set(loc,vs),
  getError:()=>0,isContextLost:()=>false,bufferSubData(target,offset,ary){info.verts=Array.from(ary);},
  texImage2D(){info.uploadCount++;info.labels=info.currentLabels;},
  drawArrays(mode,offset,count){info.lastCount=count;
   info.submission={mode,offset,count,enabled:[...enabled].sort(),depthMask,blend:[...blend],program,vertexArray,textureUnit,texture:textures.get(ids.TEXTURE_2D),uniforms:[...uniforms].sort()};
  }},
 {get(o,k){return o[k]??(()=>{});}});
 function state(){return {enabled:[...enabled].sort(),depthMask,blend:[...blend],vertexArray};}
 return {gl,program:()=>({p:5}),canvasFactory:()=>({getContext:()=>ctx}),info,state};
}
const noEngine={scan_value(){throw Error("unexpected scan input");},field_debris_count(){throw Error("unexpected debris count");}};
export function collect(engine,relay,scan,cargo){
 const rows=relay.slice();
 if(scan&&cargo)for(let slot=1;slot<=7+engine.field_debris_count();slot++){
  const kind=engine.scan_value(slot,4);
  if(kind===2)rows.push([engine.scan_value(slot,0),engine.scan_value(slot,1),engine.scan_value(slot,2),engine.scan_value(slot,3),kind,slot,engine.scan_value(slot,12),engine.scan_value(slot,13),true]);
 }
 return rows;
}
export async function makeComparator(engine=noEngine){
 let display=0;
 const a=fixture(),b=fixture(), old=oldInk(a.gl,a.program,{canvasFactory:a.canvasFactory}), cand=await newInk(b.gl,b.program,module,links(engine,()=>display),"","",{canvasFactory:b.canvasFactory});
 return (rows,w,h,scan=false,cargo=false)=>{
  display=+cargo;
  const oldDirty=old.prepare(collect(engine,rows,scan,cargo),w,h),newDirty=cand.prepare(rows,w,h,scan);
  assert.equal(newDirty,oldDirty,'position dirty');
  a.info.lastCount=0;b.info.lastCount=0;old.render();cand.render();
  assert.equal(b.info.lastCount,a.info.lastCount);
  if(a.info.lastCount){
   assert.deepEqual(b.info.verts,a.info.verts,'native input vertex bytes');
   assert.deepEqual(b.info.submission,a.info.submission,'GPU program, uniforms and render state at submission');
  }
  assert.deepEqual(b.state(),a.state(),'WebGL blend/depth/cull state restored');
  assert.equal(b.info.uploadCount,a.info.uploadCount,'texture dirty');
  assert.deepEqual(b.info.labels,a.info.labels,'Canvas text and placement');
  assert.deepEqual(b.info.commands,a.info.commands,'Canvas drawing order, geometry and style');
  return {dirty:newDirty,labels:b.info.labels,vertices:b.info.lastCount};
 };
}
if(process.argv[1]===new URL(import.meta.url).pathname){
 const compare=await makeComparator();
 const nativeScan=await makeComparator({
  field_debris_count:()=>0,
  scan_value(i,lane){if(i>1)return 0;return [25,.25,-.1,80.5,2,0,0,0,0,0,0,0,0,0][lane];}
 });
 for(const scan of [false,true])for(const cargo of [false,true]){
  const proof=nativeScan([],390,844,scan,cargo);
  assert.equal(proof.vertices>0,scan&&cargo,"the native cargo provider gates supplemental scan rows");
 }
 for(const [w,h] of [[320,700],[390,844],[430,932],[450,700],[1920,1080]]){
  const rows=[[1,-1,1,420.5,2,1,70,1],[2,1,-1,550.49999,2,2,0,0],[3,-.01,0,2399,2,3,71,9],[4,.01,0,18000,2,4,0,0],[12,.7,0,1130,2,6,0,0],[11,-.4,0,1150,2,7],[107,0,-.4,1300,2,8],[101,0,.5,1400,2,9],[111,1,1,1550,1,70],[111,1,1,1550,1,71]];
  compare(rows,w,h);assert.equal(compare(rows,w,h).dirty,false);
  rows[0][1]+=.0005;assert.equal(compare(rows,w,h).dirty,true);
  rows[0][3]+=.05;assert.equal(compare(rows,w,h).dirty,false);
  rows[0][3]+=1;assert.equal(compare(rows,w,h).dirty,true);
  compare(rows.slice(0,2),w,h);compare([],w,h);assert.equal(compare([],w,h).vertices,0);compare(rows.slice(0,2),w,h);
 }
 for(const d of [0,Math.nextDown?.(.5)??.49999999999999994,.5,999.49,999.5,1000,9999.99999,10000,10500,1e30,1e307]){
  compare([[10,0,0,d,2,1,0,0,true]],390,844);
 }
 for(let i=1000;i<10000;i+=50){
  for(const d of [i-1e-10,i,i+1e-10])compare([[10,0,0,d,2,1,0,0,true]],390,844);
 }
 let random=1234567;
 const rnd=()=>((random=(Math.imul(1664525,random)+1013904223)>>>0)/2**32);
 for(let i=0;i<1200;i++){
  const rows=Array.from({length:Math.floor(rnd()*45)},(_,j)=>[Math.floor(rnd()*120),2.4*rnd()-1.2,2.4*rnd()-1.2,rnd()*12000,Math.floor(rnd()*4),j,Math.floor(rnd()*45),Math.floor(rnd()*7),rnd()<.3]);
  compare(rows,i%2?390:1920,i%2?844:1080);
 }
 // A near-tie with equal correctly rounded hypot must stay in supplied order.
 for(const y of [.25,.5,.75]){
  const tie=[[1,.5,y,301,3,1],[2,y,.5,302,3,2],[4,.5,y,303,3,3]];
  compare(tie,450,1080);compare(tie.reverse(),450,1080);
 }
 // Invalid camera contacts are ignored; enormous scans are traversed without a depth or input cap.
 compare([[1,Infinity,0,50,2,1],[2,1,0,NaN,2,2],[3,NaN,1,10,2,3],[4,.4,0,-1,2,4],[5,-2,0,1,2,5],[6,1,1,10,2,6]],390,844);
 const deep=Array.from({length:100000},(_,i)=>[1,.9,.9,100,1,i]);
 deep.at(-1)[4]=3;deep.at(-1)[6]=99970;deep.at(-1)[7]=4;
 const last=compare(deep,390,844);assert(last.labels.some(a=>a[0]==='POWER DRIFT · 100 m'));
 const writes=[];
 const packet=await bindContactLayout(module,links(noEngine),{vertices({effect,span,count,w,h}){writes.push({effect,words:span.length,count,w,h});},text(){},ink:new Proxy({},{get(){return ()=>{}}})});
 assert.equal(packet(deep,390,844),3);
 assert.equal(writes.length,1,'WOSY emits one contiguous receipt, even when composing multiple quads');
 assert.equal(writes[0].effect,1);assert.equal(writes[0].words,writes[0].count*4);
 assert(writes[0].words<=packet.atlas(3));assert.equal(packet.atlas(4),packet.atlas(3)*4);
 assert.deepEqual([writes[0].w,writes[0].h],[390,844]);
 assert.equal(packet(deep,0,0),1);
 assert.deepEqual(writes[1],{effect:0,words:0,count:0,w:0,h:0});
 assert.equal(packet(deep,NaN,0),0);
 assert.equal(writes.length,2,'stable invalid dimensions do not publish a duplicate clear');
 assert.equal(packet([],390,844),1);
 assert.deepEqual(writes[2],{effect:0,words:0,count:0,w:390,h:844});
 console.log('PASS exact R16 Canvas inputs, Float32 WebGL vertices, typed atlas/geometry dirty receipts, stable ties, margins/collision/stale removal, 1200 seeded scans, 540 decimal boundaries, and 100000 contacts without input cap');
}

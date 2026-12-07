import {shaderResource} from './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {pathToFileURL} from 'node:url';
const before=await import(pathToFileURL(process.argv[2]));
import * as after from '../web/browser-boundary.mjs';
const original=fs.readFileSync(process.argv[3]),candidate=fs.readFileSync(process.argv[4]);
const kinds=['link','start','controls'];
function fixture(width,height){
 const sheets=[],buffers=[],captured=[],draws=[];
 const node=(tag)=>({tag,textContent:'',style:{},children:[],dataset:{},setAttribute(){},
  append(n){this.children.push(n);},cloneNode(){return node(tag);},decode(){},remove(){}});
 globalThis.document={createElement:node,fonts:{add(){}}};globalThis.FontFace=class{async load(){}};
 const canvas={clientWidth:width,clientHeight:height,setAttribute(){},append(n){sheets.push(n);},
  requestPaint(){this.listener();},getElementImageDefaultSize(n){
   const [,w,h]=/width:(\d+)px;height:(\d+)px/.exec(n.style.cssText);return {width:Number(w),height:Number(h)};
  },addEventListener(_,fn){this.listener=fn},removeEventListener(){},getBoundingClientRect(){return {left:0,top:0,width,height}}};
 let tex=0,lastTexture,queryCount=0;const state={votes:7,available:true};
 const gl=new Proxy({
  TRIANGLES:4,POINTS:0,QUERY_RESULT:1,QUERY_RESULT_AVAILABLE:2,
  createTexture(){return ++tex},createVertexArray(){return {}},createQuery(){return {id:queryCount++}},
  bindTexture(_,id){lastTexture=id;},texElementSubImage2D(...args){captured.push([lastTexture,args.at(-1)]);},
  bufferData(_,data){buffers.push(Buffer.from(data.buffer.slice(data.byteOffset,data.byteOffset+data.byteLength)));},
  drawArrays(type,start,count){draws.push([type,start,count,lastTexture]);},
  getQueryParameter(q,field){return field===2?state.available:!!(state.votes&(1<<(q.id%3)));},
 },{get(t,k){return t[k]??(()=>{});}});
 return {canvas,gl,sheets,buffers,captured,draws,node,state};
}
const capture=(x)=>[x.tag,x.textContent,x.style.cssText??'',
 x.children.map(capture)];

let tests=0,admitted=0,occluded=0,projections=0;
for(const [width,height] of [[320,568],[359,780],[360,780],[390,844],[430,932],[844,390],[1120,1000],[1119,1000],[1280,720],[1920,1080]])for(const mask of [0,1,2,3,4,5,6,7]){
 const a=fixture(width,height),b=fixture(width,height);
 a.state.votes=b.state.votes=mask;a.state.available=b.state.available=false;
 const coarse=width<600,pa=await before.bindPlaquePolicy(original,coarse),pb=await after.bindPlaquePolicy(candidate,coarse,after.nativeDocument({documentElement:{}}));
 const sa=await before.initWosyWall(a.canvas,a.gl,()=>({}),"",()=>{},{policy:pa});
 const sb=await after.initWosyWall(b.canvas,b.gl,()=>({}),"",()=>{},{policy:pb,resource:shaderResource});
 assert.deepEqual(a.buffers,b.buffers,'all three complete Float32 GPU streams, including rear, mounts and points');
 assert.equal(b.buffers[0].length,93*6*4);
 assert.deepEqual(a.captured.map(([tex,n])=>[tex,capture(n)]),b.captured.map(([tex,n])=>[tex,capture(n)]));
 const aa=Object.fromEntries(kinds.map(k=>[k,a.node('button')]));
 const bb=Object.fromEntries(kinds.map(k=>[k,b.node('button')]));
 const bind=()=>{},clip=[1,1],sun=[0,0,1];
 const f=pb.forms[pb.wasm.plaque_layout(width,height)];
 const makeCamera=(x,y,z,yaw,pitch,roll)=>({eye:[x,y,z],basis:[Math.cos(yaw),Math.sin(yaw),Math.cos(pitch),Math.sin(pitch)],roll:[Math.cos(roll),Math.sin(roll)],optics:[1.4*height/width,1.4]});
 for(const kind of kinds){
  const [x,y,w,h]=f[kind];assert.deepEqual(f.uv[kind],[x/f.w,y/f.h,(x+w)/f.w,(y+h)/f.h]);
  if(mask===0)for(const [x,y,z] of [[0,0,0],[.04,.06,-.04],[-.1,-.23,.1],[-.58,-.20,-.4],[-1.2,0,-1.3],[f.cx,f.cy,f.cz]])for(const yaw of [-1.44,-1.14,-.98,-.81,-.62,-.24,.3,1.6])for(const pitch of [-.2,.12,.36,.52])for(const roll of [-.26,0,.26]){
   const box={left:17.15,top:38.23,width,height},camera=makeCamera(x,y,z,yaw,pitch,roll);
   assert.deepEqual(pa.project(pa.forms[f.id],camera,box,kind),pb.project(f,camera,box,kind));projections++;
  }
 }
 for(const page of [0,1]){
  const camera=makeCamera(0,0,0,-.83,.36,0);camera.optics=[height/width,1];
  sa(bind,clip,sun,camera,aa,true,0);sb(bind,clip,sun,camera,bb,true,0);
  sa.observe(bind,clip);sb.observe(bind,clip);
  sa.poll();sb.poll();
  for(const kind of kinds){ assert.equal(sa.hasAdmittedFace(kind),false);assert.equal(sb.hasAdmittedFace(kind),false); }
  a.state.available=b.state.available=true;sa.poll();sb.poll();
  for(const kind of kinds){
   assert.deepEqual([aa[kind].hidden,aa[kind].style,aa[kind].dataset],[bb[kind].hidden,bb[kind].style,bb[kind].dataset]);
   const left=sa.hasAdmittedFace(kind),right=sb.hasAdmittedFace(kind);
   assert.equal(left,right);assert.equal(Boolean(sa.captureGesture(kind)),Boolean(sb.captureGesture(kind)));
   assert.equal(sa.stillAligned(kind,sa.captureGesture(kind)),sb.stillAligned(kind,sb.captureGesture(kind)));
   if(left)admitted++;else occluded++;tests++;
  }
  for(const q of [pa,pb])assert.equal(q.wasm.plaque_state(4,1,0,1,0),3);
  a.state.available=b.state.available=false;
  sa.suppress(aa);sb.suppress(bb);
 }
 assert.deepEqual(a.draws,b.draws,'triangle/point offsets and texture draws');
}
assert(admitted>0&&occluded>0);
console.log({tests,admitted,occluded,projections,Float32:'bit-identical',clipAndArtwork:'exact'});

import {mkdirSync,readFileSync,writeFileSync} from "node:fs";
import {createHash} from "node:crypto";
import {join} from "node:path";
import assert from "node:assert/strict";
import {ApolloPose,openApolloGLB} from "./fixtures/apollo-hand-before.mjs";
import {bindAvatarRig} from "./fixtures/apollo-rig-before.mjs";

const module=new WebAssembly.Module(readFileSync(process.argv[2]));
const art=readFileSync(process.argv[3]);
const out=process.argv[4];mkdirSync(out);
const sha=createHash("sha256").update(art).digest("hex");
assert.equal(sha,"eb11bcc9a7c4817035dddc5cb6f85e979e4ea2cce9f283761e03f6a6012c79c1");
const asset=openApolloGLB(art.buffer.slice(art.byteOffset,art.byteOffset+art.byteLength));
let engine,state,view,rigRow;
const imports={};
for(const {module:space,name,kind} of WebAssembly.Module.imports(module)){
 assert.equal(kind,"function");
 (imports[space]??={})[name]=()=>{};
}
imports.orbital.frame=(address,count)=>state=Array.from(new Float32Array(engine.memory.buffer,address,count));
imports.orbital.visual=(address,count)=>view=Array.from(new Float64Array(engine.memory.buffer,address,count));
imports.orbital.avatar_rig=(address,count)=>rigRow=Array.from(new Float64Array(engine.memory.buffer,address,count));
if(imports.wasi_snapshot_preview1)imports.wasi_snapshot_preview1.proc_exit=(code)=>{throw Error("Game exited "+code);};
engine=new WebAssembly.Instance(module,imports).exports;
engine._start();engine.select_deck(1);
let time=0;
function tick(){
 time+=1000/60;
 engine.frame_input_alpha(1000/60,1,time);
}
const until=(predicate,n)=>{for(let j=0;j<n&&!predicate();j++)tick();assert(predicate(),String(state?.slice(0,17)));};
tick();tick();
engine.input_key(5,1);engine.input_key(10,1);
until(()=>state[10]===1,400);
engine.input_key(5,0);engine.input_key(10,0);
engine.context_action();until(()=>state[9]===2,72);
for(let i=0;i<25;i++)tick();
const rig=bindAvatarRig(engine,fn=>{rigRow=null;fn();return rigRow;});
const suit=new ApolloPose(asset,rig);
const primitiveRows=asset.json.meshes.flatMap(mesh=>mesh.primitives.map(p=>({mesh:mesh.name,primitive:p})));
const loc=(m,slot,x,y,z,w)=>m[slot]*x+m[slot+4]*y+m[slot+8]*z+m[slot+12]*w;
const dot=(a,b)=>a.reduce((sum,x,i)=>sum+x*b[i],0);
const digest=[];
const materials=asset.json.materials.map(m=>({
 color:m.pbrMetallicRoughness?.baseColorFactor??[1,1,1,1],
 image:asset.json.textures[m.pbrMetallicRoughness?.baseColorTexture?.index]?.source??null
}));
const frames=[];
const paletteDir=process.argv[5];
const paletteFrames=[];
if(paletteDir)mkdirSync(paletteDir);
for(const [name,action] of [
 ["anchored",()=>{}],
 ["push and thrust",()=>{engine.input_action(3);until(()=>state[9]===0,160);engine.input_key(2,1);engine.input_key(5,1);for(let i=0;i<23;i++){engine.input_pointer(3.,-2.,0);tick();}}],
 ["countersteer",()=>{engine.input_key(2,0);engine.input_key(5,0);engine.input_key(0,1);engine.input_key(7,1);for(let i=0;i<27;i++){engine.input_pointer(-3.,2.,0);tick();}}]]){
 action();engine.project_visual(1,16/9,2);
 const pose=suit.solve(view.slice(0,38));
 assert.equal(pose.palette.length,89*16);assert(pose.palette.every(Number.isFinite));
 const {body}=rig.axes(view);
 const origin=view.slice(0,3),axes=[body.right,body.up,body.forward];
 if(paletteDir){
  const key="pose-"+frames.length;
  paletteFrames.push({name:key,origin,angles:[view[21],view[22]]});
  writeFileSync(join(paletteDir,key+".f32"),Buffer.from(Float32Array.from(pose.palette).buffer));
 }
 const rows=[];
 for(const {mesh,primitive:p} of primitiveRows){
  const verts=asset.accessor(p.attributes.POSITION),normal=asset.accessor(p.attributes.NORMAL);
  const uv=asset.accessor(p.attributes.TEXCOORD_0),joints=asset.accessor(p.attributes.JOINTS_0);
  const weights=asset.accessor(p.attributes.WEIGHTS_0),indices=asset.accessor(p.indices);
  const array=new Float32Array(8*indices.length);
  for(let i=0;i<indices.length;i++){
   const v=indices[i],w=4*v,k=3*v,file=8*i;
   assert(k+2<verts.length&&w+3<weights.length);
   const position=[0,0,0],n=[0,0,0];
   for(let bone=0;bone<4;bone++){
    const value=weights[w+bone];
    if(value===0)continue;
    const j=joints[w+bone];assert(j>=0&&j<84);
    const transform=pose.palette.subarray(16*j,16*(j+1));
    for(let d=0;d<3;d++){
     position[d]+=value*loc(transform,d,verts[k],verts[k+1],verts[k+2],1);
     n[d]+=value*loc(transform,d,normal[k],normal[k+1],normal[k+2],0);
    }
   }
   assert(position.every(Number.isFinite)&&n.every(Number.isFinite));
   const p0=position.map((v,axis)=>v-origin[axis]);
   array.set([...axes.map(axis=>dot(axis,p0)),...axes.map(axis=>dot(axis,n)),uv[v*2],uv[v*2+1]],file);
  }
  const id=frames.length+"-"+rows.length+".f32";
  writeFileSync(join(out,id),Buffer.from(array.buffer));
  rows.push({mesh,id,vertices:indices.length,material:p.material});
  if(mesh==="suit_legs"||mesh==="suit_torso_arms")digest.push(createHash("sha256").update(Buffer.from(array.buffer)).digest("hex"));
 }
 frames.push({name,joints:pose.joints,rows});
}
assert.equal(new Set(digest).size,6,"both original arm and leg surfaces deform across all three real simulation phases");
for(let i=0;i<asset.json.images.length;i++)writeFileSync(join(out,i+".jpg"),Buffer.from(await asset.image(i).arrayBuffer()));
writeFileSync(join(out,"motion.json"),JSON.stringify({sha,frames,materials}));
console.log("PASS original Apollo body's weighted arm and leg surfaces visibly change across three Orbital engine poses");

if(paletteDir)writeFileSync(join(paletteDir,"native-motion.json"),JSON.stringify(paletteFrames));

import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';
const bytes=readFileSync(new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url));
let armWasm,hand;
const instantiate=WebAssembly.instantiate;
try{
 WebAssembly.instantiate=async (...args)=>{
  const value=await instantiate(...args);armWasm=(value.instance??value).exports;return value;
 };
 hand=await bindApolloHandPolicy(new Proxy({}, {get:()=>()=>{throw Error('Unexpected scene callback');}}),bytes);
}finally{WebAssembly.instantiate=instantiate;}

const legacy=numericGroups=>{
 const groups=numericGroups.map(g=>({...g,first:["close",true,false][g.first],detail:["all","rest","grip"][g.detail]}));
 const vertices=[],indices=[],joints=[],sourceRanges=[[],[],[],[]];
 let nearCount=0,closeCount=0;
 for(const {joint,color,buf,first,detail} of [...groups.filter(g=>g.first==='close'),...groups.filter(g=>g.first===true),...groups.filter(g=>!g.first)]){
  const seen=new Map(),start=indices.length;
  for(let i=0;i<buf.length;i+=6){
   const v=buf.slice(i,i+6).map(x=>Math.round(x*100000)/100000||0),key=v.join(',');
   let n=seen.get(key);
   if(n===undefined){n=joints.length;seen.set(key,n);vertices.push(...v,...color);joints.push(joint);}
   indices.push(n);
  }
  if(first)nearCount=indices.length;
  if(first==='close')closeCount=indices.length;
  for(let i=0;i<4;i++)if((detail==='all'||detail===(i>=2?'grip':'rest'))&&(i%2?first!=='close':first))sourceRanges[i].push([start,indices.length-start]);
 }
 const ranges=[],copies=[];
 let packed=-1;
 if(groups.some(g=>g.detail!=='all')){
  packed=0;
  for(const row of sourceRanges){
   const begin=packed;
   for(const [start,count] of row){copies.push([start,count,packed]);packed+=count;}
   ranges.push([begin,packed-begin,0]);
  }
 }
 const original=Uint16Array.from(indices);
 const elements=packed>=0?new Uint16Array(packed):original;
 for(const [start,count,dest] of copies)elements.set(original.subarray(start,start+count),dest);
 return {vertices:new Float32Array(vertices),indices,joints:new Uint8Array(joints),elements,ranges,nearCount,closeCount,len:indices.length,packed};
};
function referenceGroups(emit,controls){
 const groups=[];
 emit({
  group(i,joint,first,detail,color){groups[i]={joint,color,first,detail,buf:[]};},
  box(j,c,h,k,first,r,group){hand.boxInto(groups[group].buf,c,h,r);},
  tube(j,points,radii,k,first,sides,caps,group){hand.tubeInto(groups[group].buf,points,radii,sides,caps);},
  shell(j,center,rx,ry,rz,k,first,detail,group){hand.shellInto(groups[group].buf,j,center,rx,ry,rz);}
 },controls);
 return groups;
}
const realControls=[-1,1].map(side=>({stem:[side*.285*.90,-.255+.040,-.425-.095],handle:[side*.285*.90,-.307+.040,-.50-.095]}));
const equipment=referenceGroups(hand.equipmentCatalog,realControls);
const groups=[...referenceGroups(hand.bodyCatalog),...equipment];
assert.ok(groups.length>40);
let result=hand.packSuit(groups);
assert.deepEqual(result,legacy(groups));
console.log('Full procedural suit parity: '+groups.length+' groups, '+result.joints.length+' unique vertices, '+result.indices.length+' indices and all 4 draw ranges');
const color=[1,0,1,1];
const row=(n)=>[n,.000005,-.000005,.000015,-.000015,1];
const first=[2,1,0];
for(let i=0;i<16;i++){
 const input=Array.from({length:19},(_,j)=>({joint:j,color,first:first[(i+j)%3],detail:j%3,
  buf:[...row(i*.00001),...row(i*.00001+.000001),...row((j%9)*.00001)]}));
 assert.deepEqual(hand.packSuit(input),legacy(input));
}
assert.deepEqual(hand.packSuit([]),legacy([]));
assert.deepEqual(hand.packSuit(groups.map(g=>({...g, detail:0}))),legacy(groups.map(g=>({...g,detail:0}))));
assert.deepEqual([0,1].map(hand.suitPass.equip),[1,0]);
assert.deepEqual([-1,0,1].map(hand.suitPass.plumes),[2,87,88]);
for(const mode of [0,1,2]){
 assert.equal(hand.suitPass.cull(mode),Number(mode===2));
 for(const weight of [0,.375,1])assert.equal(hand.suitPass.grip(mode,weight),mode===2?weight:0);
}
const packed=result.elements;
assert.equal(result.ranges.length,4);
let n=0;
for(const [third,mode] of [[0,0],[0,1],[1,2]])for(const held of [0,1]){
 const v=hand.suitPass.range(mode,held),range=result.ranges[v];
 for(const selected of [undefined,range]){
  const args=[third,result.len,result.nearCount,result.closeCount,selected?.[0]??-1,selected?.[1]??0];
  const count=hand.suitPass.baked(0,...args),start=hand.suitPass.baked(1,...args);
  assert.deepEqual([start,count],selected?.slice(0,2)??(third?[result.closeCount,result.len-result.closeCount]:[0,result.nearCount]));
  if(selected)assert(start+count<=packed.length);
  n++;
 }
}
console.log('PASS 18 repeated/empty/canonical cases, four packed offsets and',n,'exact draw ranges');

const identity=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1];
const before=hand.arm.transform(identity,[1.25,-2.5,3.75]);
assert.deepEqual(before,[1.25,-2.5,3.75]);
const oldBuffer=armWasm.memory.buffer;
armWasm.memory.grow(1);
assert.notEqual(armWasm.memory.buffer,oldBuffer);
assert.deepEqual(hand.arm.transform(identity,[1.25,-2.5,3.75]),before);
assert.deepEqual(hand.suitVertexBindings(),[[0,3,5126,40,0,0],[1,3,5126,40,12,0],[5,4,5126,40,24,0],[3,1,5121,1,0,1]]);

const bytesOf=arr=>new Uint8Array(arr.buffer,arr.byteOffset,arr.byteLength);
const sent=[];let receivingMemory=hand.diagnosticMemory();
const uploadGl={
 createVertexArray:()=>1,createBuffer:()=>2,
 bindVertexArray(){},bindBuffer(){},enableVertexAttribArray(){},vertexAttribPointer(){},vertexAttribIPointer(){},
 bufferData(target,data,usage){
  assert.equal(usage,35044);
  assert(data instanceof Uint8Array&&data.buffer===receivingMemory.buffer,"upload must borrow the actual WOSY memory, never a copied JS buffer");
  sent.push([target,data.slice()]);
 }
};
for(const source of [groups,groups.map(row=>({...row,detail:0})),groups.slice(0,1),[]]){
 const expected=legacy(source);
 const {len,nearCount,closeCount,ranges}=hand.uploadPacked(uploadGl,source);
 assert.deepEqual({len,nearCount,closeCount,ranges},
  {len:expected.len,nearCount:expected.nearCount,closeCount:expected.closeCount,ranges:expected.ranges});
 assert.deepEqual(sent.splice(0),[[34963,bytesOf(expected.elements)],[34962,bytesOf(expected.vertices)],[34962,expected.joints]]);
}
console.log("PASS exact authored suit indices, vertex colors, joints and detail ranges upload directly from WOSY’s live buffers");

receivingMemory=armWasm.memory;
for(const kind of [0,1,0,1]){
 const expected=legacy(kind?groups:equipment);
 const {len,nearCount,closeCount,ranges}=hand.uploadCatalog(uploadGl,kind);
 assert.deepEqual({len,nearCount,closeCount,ranges},
  {len:expected.len,nearCount:expected.nearCount,closeCount:expected.closeCount,ranges:expected.ranges});
 assert.deepEqual(sent.splice(0),[[34963,bytesOf(expected.elements)],[34962,bytesOf(expected.vertices)],[34962,expected.joints]]);
}
console.log("PASS stock equipment and full procedural body are built repeatedly from exact native recipes without crossing the browser for geometry data");

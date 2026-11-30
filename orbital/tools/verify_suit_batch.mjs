import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindApolloHandPolicy} from '../web/rig-wosy-apple-cradle.mjs';
import {loadProceduralSuit} from '../web/apollo-woven-suit.mjs';
const bytes=readFileSync(new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url));
const hand=await bindApolloHandPolicy(new Proxy({}, {get:()=>()=>{throw Error('Unexpected scene callback');}}),bytes);
const legacy=groups=>{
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
 return {vertices,indices,joints,sourceRanges,nearCount,closeCount,len:indices.length};
};
let groups;
const stop=Symbol();
const gl={createVertexArray:()=>({}),bindVertexArray(){}};
try{
 loadProceduralSuit(gl,{handPolicy:{...hand,packSuit(rows){groups=rows;throw stop;}},neutralControls:()=>[
  {stem:[-.33,-.48,.27],handle:[-.381,-.48,.29]},{stem:[.33,-.48,.27],handle:[.381,-.48,.29]}
 ]});
}catch(e){if(e!==stop)throw e;}
assert.ok(groups.length>40);
let result=hand.packSuit(groups);
assert.deepEqual(result,legacy(groups));
console.log('Full procedural suit parity: '+groups.length+' groups, '+result.joints.length+' unique vertices, '+result.indices.length+' indices and all 4 draw ranges');
const color=[1,0,1,1];
const row=(n)=>[n,.000005,-.000005,.000015,-.000015,1];
const first=[false,true,'close'];
for(let i=0;i<16;i++){
 const input=Array.from({length:19},(_,j)=>({joint:j,color,first:first[(i+j)%3],detail:['all','rest','grip'][j%3],
  buf:[...row(i*.00001),...row(i*.00001+.000001),...row((j%9)*.00001)]}));
 assert.deepEqual(hand.packSuit(input),legacy(input));
}
assert.deepEqual(hand.packSuit([]),legacy([]));
console.log('17 repeated/empty and quantization-edge cases matched JS exactly');

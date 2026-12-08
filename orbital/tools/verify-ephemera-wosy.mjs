import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const artifact=process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url);
const model=(query,id)=>{
 const [ax,ay,az,bx,by,bz]=[4,5,6,7,8,9].map(query);
 const axes=[ax,ay,az,bx,by,bz,ay*bz-az*by,az*bx-ax*bz,ax*by-ay*bx].map(Math.fround);
 return {id,center:[query(1),query(2),query(3)],axes,radius:query(10)};
};
const receipt=(id,x,y,z,reachable,radius,...axes)=>({id,center:[x,y,z],axes:axes.map(Math.fround),radius,reachable});
export async function observeEphemera(engine){
 const policy=await bindRelayParts(engine,readFileSync(artifact));
 let had=false,rock=0,sparks=0,ambient=0,removals=0,frames=0;
 const test=(active,playing,deck,kit)=>{
  const live=active&&playing&&deck===1&&kit>0;
  const id=live?engine.debris_pose(0):0,r=live&&engine.relay_effects(11)===1;
  const real=Boolean(policy.exports.relay_live_frame(active,playing,deck,kit)&4);
  assert.equal(real,Boolean(id||r||had));
  let body=null;
  policy.drawDebris((...args)=>{const {reachable,...row}=receipt(...args);assert.equal(reachable,0);body=row;},0,0,0);
  assert.deepEqual(body,id?model(engine.debris_pose,id):null);
  if(id)rock++;
  if(r){
   const state=policy.exports.relay_spark_state;
   assert.equal(state(-2),1);assert.equal(state(-1),engine.relay_effects(13));
   assert.deepEqual(Array.from({length:60},(_,i)=>state(i)),Array.from({length:60},(_,i)=>Math.fround(engine.relay_effects(14+i))));sparks++;
  }else assert.equal(policy.exports.relay_spark_state(-2),0);
  if(had&&!id&&!r)removals++;
  had=Boolean(id||r);
  for(const render of [false,true]){
   const rows=[];policy.withMeshRows(policy.exports.field_render_frame,(...args)=>rows.push(receipt(...args)),render,active&&playing);
   const reference=[];
   if(render)for(let i=0;i<engine.field_debris_count();i++){
    if(active&&playing&&engine.scan_value(i+8,4)<=0)continue;
    const q=slot=>engine.field_debris(i,slot),id=q(0);
    if(id)reference.push({...model(q,id),reachable:engine.field_ready(8001+i)});
   }
   assert.deepEqual(rows,reference);
   ambient+=rows.length;
  }
  frames++;
 };
 test.finish=()=>{
  assert(rock>0&&sparks>0&&ambient>0&&removals>0,JSON.stringify({frames,rock,sparks,ambient,removals}));
  console.log('PASS live reusable rock/ambient/spark packets', {frames,rock,sparks,ambient,removals});
 };
 return test;
}
if(process.argv[1]===new URL(import.meta.url).pathname){
 let stage=0,pulse=0;
 const engine={
  relay_part_descriptor:()=>0,
  cargo_cycle:()=>0,cargo_compartment:()=>0,cargo_scene:()=>0,cargo_guidance:()=>0,spare_descriptor:()=>0,camera_clip:()=>1,
  opening_prop:()=>0,field_prop:()=>0,debris_pose:slot=>slot===0?stage:stage*.4+slot*.3,
  relay_effects:slot=>slot===11?pulse:stage*.44+slot*.33,
  field_debris_count:()=>7,field_debris:(row,slot)=>slot===0?(row===2?0:row+1):row*.41+slot*.046,
  scan_value:(row,slot)=>row%2?0:1,field_ready:key=>key%2,
 };
 const test=await observeEphemera(engine);
 for(let i=0;i<720;i++){stage=i%4;pulse=i%5===1?1:0;test(i%2,i%7,Math.floor(i/4)%3,i%5);}
 test.finish();
}

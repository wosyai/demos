import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
import {readRelayPart,relayPartInk} from './fixtures/relay-parts-before.mjs';
const cargoFixture={cargo_cycle:()=>0,cargo_scene:()=>0,cargo_compartment:()=>0,spare_descriptor:()=>0,cargo_guidance:()=>0,opening_prop:()=>0,field_prop:()=>0,debris_pose:()=>0,relay_effects:()=>0,scan_value:()=>0,field_debris_count:()=>0,field_debris:()=>0,field_ready:()=>0};
export async function makeVerifier(engine){
 const packet=await bindRelayParts({...cargoFixture,...engine},readFileSync(process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url)));
 return function compare(visible,cam,scan){
  const expected=visible?[readRelayPart(engine,1),readRelayPart(engine,2)].filter(Boolean):[], ink=[], reference=[];
  if(scan)for(const item of expected){const row=relayPartInk(item,cam,engine);if(row&&row[4]===2)reference.push([...row,!item.reach]);}
  const changed=packet.packet(visible,cam,scan,ink), actual=packet.poses;
  function eq(a,b){
   if(typeof b==='number'&&!Number.isInteger(b))assert.ok(Math.abs(a-b)<1e-11,`${a} != ${b}`);
   else if(typeof b==='number')assert.ok(Math.abs(a-b)<1e-11,`${a} != ${b}`);
   else if(Array.isArray(b)){assert.equal(a.length,b.length);for(let i=0;i<b.length;i++)eq(a[i],b[i]);}
   else if(b&&typeof b==='object'){assert.deepEqual(Object.keys(a),Object.keys(b));for(const k of Object.keys(b))eq(a[k],b[k]);}
   else assert.equal(a,b);
  }
  const authored=expected.map(({x,y,reach,...p})=>({...p,reachable:reach,axes:[...x,...y,x[1]*y[2]-x[2]*y[1],x[2]*y[0]-x[0]*y[2],x[0]*y[1]-x[1]*y[0]].map(Math.fround)}));
  const gpuRows=actual.map(({axes,...p})=>({...p,axes:[...axes]}));
  eq(gpuRows,authored);eq(ink,reference);return {actual,ink,changed};
 };
}
const simple=(eye=[0,0,0],optics=[1,1])=>({eye,optics,basis:[1,0,1,0],roll:[1,0]});
export function targetCamera(eye,center,aspect=390/844,roll=[1,0]){
 const [x,y,z]=center.map((n,i)=>n-eye[i]);
 const yaw=Math.atan2(x,-z),pitch=Math.atan2(y,Math.hypot(x,z));
 return {eye,basis:[Math.cos(yaw),Math.sin(yaw),Math.cos(pitch),Math.sin(pitch)],optics:[1/aspect,1],roll};
}
if(process.argv[1]===new URL(import.meta.url).pathname){
 let p=[1,5,0,0,-1,.34,Math.PI,0],clip=1,calls=0;
 const engine={relay_part_descriptor:(slot,lane)=>slot===1?p[lane]:0,camera_clip:()=>{calls++;return Math.fround(clip);}};
 const check=await makeVerifier(engine);
 for(const aspect of [320/700,390/844,430/932,1920/1080]){
  const ca=simple([0,0,0],[1/aspect,1]);
  p[2]=0;clip=1;assert.equal(check(true,ca,true).ink.length,1);
  p[2]=2;const prev=calls;assert.equal(check(true,ca,true).ink.length,0);assert.equal(calls,prev);
  p[2]=.38*aspect;assert.equal(check(true,ca,true).ink.length,0);
  p[7]=1;assert.equal(check(true,ca,true).ink[0].at(-1),false);
  p[7]=0;p[2]=.29999*aspect;assert.equal(check(true,ca,true).ink[0].at(-1),true);
  p[2]=.30001*aspect;assert.equal(check(true,ca,true).ink.length,0);
  p[2]=0;clip=Math.fround(.97);assert.equal(check(true,ca,true).ink.length,1);
  clip=.9699999;assert.equal(check(true,ca,true).ink.length,0);clip=1;
  p[4]=-.02499;assert.equal(check(true,ca,true).ink.length,0);
  p[4]=-.025;assert.equal(check(true,ca,true).ink.length,1);
  p[4]=-.02501;assert.equal(check(true,ca,true).ink.length,1);
  p[4]=1;assert.equal(check(true,ca,true).ink.length,0);p[4]=-1;
  assert.equal(check(true,ca,false).ink.length,0);
  assert.equal(check(false,ca,true).actual.length,0);
  p[0]=2;assert.equal(check(true,ca,true).ink.length,0);assert.equal(check(true,ca,true).actual.length,1);
  p[0]=3;assert.equal(check(true,ca,true).actual.length,0);p[0]=1;
 }
 for(let i=-512;i<=512;i++){p[6]=Math.PI*i/512;check(true,simple(),true);}
 {
  const rows=[[1,5,0,0,-1,.34,0,0],[1,3,0,0,-2,.25,0,0]];
  const adapter=await bindRelayParts({...cargoFixture,relay_part_descriptor:(slot,f)=>rows[slot-1][f],camera_clip:()=>1},readFileSync(process.env.RELAY_PARTS_WASM??new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url)));
  const cam=simple(), receipt=(visible=true,camera=cam,scan=true)=>adapter.packet(visible,camera,scan,[]);
  const poseStorage=adapter.poses;
  assert.equal(receipt(),1);
  const initial=adapter.poses[0];
  assert.equal(receipt(),0);assert.strictEqual(adapter.poses[0],initial);
  assert.equal(receipt(true,simple([-.5,0,0])),0);
  assert.equal(receipt(true,cam,false),0,'scan-only pause must not dirty unchanged part geometry');
  for(const row of rows)for(let f=0;f<8;f++){
   if(f===0)row[f]=2;else if(f===7)row[f]=1;else row[f]+=.000001;
   assert.equal(receipt(),1,`descriptor field ${f}`);
   assert.equal(receipt(),0);
   assert.strictEqual(adapter.poses,poseStorage);
  }
  rows[0][0]=3;assert.equal(receipt(),1);assert.equal(adapter.poses.length,1);
  rows[0][1]+=1;assert.equal(receipt(),0,'invisible mounted fields are not drawable');
  assert.equal(receipt(false),1,'route/pause that hides art invalidates existing pose');
  assert.equal(adapter.poses.length,0);assert.equal(receipt(false),0);
  assert.equal(receipt(),1);assert.equal(adapter.poses.length,1);
  rows[1][0]=0;assert.equal(receipt(),1);assert.equal(adapter.poses.length,0);
  assert.equal(receipt(),0);
 }
 console.log('PASS exact selection/glyph/clip: 4 aspect ratios, focused vs reachable, clip threshold f32, mounted/held/hidden, 1025 yaw samples');
}

import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindPointerIntent} from "./fixtures/pointer-fixture.mjs";
import {screenRay} from './fixtures/presented-ray-before.mjs';
const bytes=readFileSync(process.env.ORBITAL_POINTER_WASM??new URL('../components/pointer/.wosy/artifacts/pointer/dev/main/main',import.meta.url));
export async function bindPresentedRay(engine){
 const policy=await bindPointerIntent(bytes,()=>0,()=>{},()=>{},engine.world_use_ray,()=>{});
 return (x,y,cam)=>policy.presented_ray(x,y,...cam.eye,...cam.basis,...cam.optics,...cam.roll);
}
if(process.argv[1]===new URL(import.meta.url).pathname){
 let captured,calls=0;
 const apply=await bindPresentedRay({world_use_ray(...args){captured=args;calls++;return 303;}});
 let seed=23456;const next=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)/4294967296);
 const angles=t=>[Math.cos(t),Math.sin(t)];
 for(let i=0;i<16384;i++){
  const cam={eye:[(next()-.5)*170,(next()-.5)*170,(next()-.5)*170],
   basis:[...angles((next()-.5)*6.2),...angles((next()-.5)*3.05)],optics:[.22+next()*3.6,.2+next()*2.7],roll:angles((next()-.5)*6.2)};
  const x=2*next()-1,y=2*next()-1;
  assert.equal(apply(x,y,cam),303);
  assert.deepEqual(captured,[...cam.eye,...screenRay(x,y,cam)].map(Math.fround));
 }
 assert.equal(calls,16384);
 console.log('PASS exact f32 world-ray args for 16,384 projected viewport/camera points');
}

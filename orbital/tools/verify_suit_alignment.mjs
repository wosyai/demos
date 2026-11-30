import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {align,matrix} from './fixtures/apollo-hand-before.mjs';
import {bindApolloHandPolicy} from '../web/rig-wosy-apple-cradle.mjs';

const wasm = readFileSync(process.argv[2] ?? new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url));
const unusedScene = new Proxy({}, {get: () => () => {throw Error('Unexpected scene read in joint alignment');}});
const {arm} = await bindApolloHandPolicy(unusedScene, wasm);
const joint = [.9,.1,.2,0,-.1,1,.3,0,.1,.2,1.2,0,120,-121,.33,1];
let worst = 0;
for(let i=0;i<1000;i++){
  const from = [Math.sin(i), Math.cos(i*.3), .8];
  const to = i<20 ? from : i<40 ? from.map(x=>-x) : [Math.cos(3*i),.4,Math.sin(i*.11)];
  const actual = arm.align(joint, from, to);
  const expected = align(joint, from, to);
  assert.deepEqual(actual.slice(12),joint.slice(12));
  worst = Math.max(worst,...actual.map((x,j)=>Math.abs(x-expected[j])));
}
assert.ok(worst<1e-6,'Joint matrix diverged: '+worst);
console.log('1000 joint alignments passed; max absolute difference: '+worst);
const anchor=[.215,1.675,0];
for(let i=0;i<500;i++){
 const m=Float32Array.from(joint, (n,k)=>n+Math.sin(i*.017+k)*.2);
 const expected=[0,1,2].map(j=>m[j]*anchor[0]+m[j+4]*anchor[1]+m[j+8]*anchor[2]+m[j+12]);
 assert.deepEqual(Float32Array.from(arm.transform(m,anchor)),Float32Array.from(expected));
}
console.log('500 stock visor anchor transforms matched exactly at GPU float precision');
assert.deepEqual(arm.localTRS(),matrix());
for(let i=0;i<1000;i++){
 const t=[Math.sin(i*.51),Math.cos(i*.31),10-i%17];
 const q=[Math.sin(i*.04),0,0,Math.cos(i*.04)];
 const scale=[1+i%3,1,-.3+i%7];
 assert.deepEqual(arm.localTRS(t,q,scale),matrix(t,q,scale));
}
console.log('1000 stock asset and MMU transform matrices matched exactly');
for(let i=0;i<1000;i++){
 const a=i*.071,eye=[i*.21,.77,-i*.15],up=[0,1,0],right=[Math.cos(a),0,Math.sin(a)],forward=[-Math.sin(a),0,Math.cos(a)];
 const flatten=(x,y,z,t)=>[...x,0,...y,0,...z,0,...t,1].map(v=>v||0);
 const origin=eye.map((x,j)=>x-(up[j]*1.623+forward[j]*-.095));
 assert.deepEqual(arm.worldBasis(true,eye,{right,up,forward}).map(v=>v||0),flatten(forward,up,right,origin));
 assert.deepEqual(arm.worldBasis(false,eye,{right,up,forward}).map(v=>v||0),flatten(right,up,forward.map(v=>-v),eye));
}
console.log('2000 authored suit, MMU and helmet basis transforms matched exactly');

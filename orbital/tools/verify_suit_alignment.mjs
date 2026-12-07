import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {align,matrix} from './fixtures/apollo-hand-before.mjs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';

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
let worstLeg=0;
for(let i=0;i<2500;i++){
 const a=i*.13,up=[.05,1,.2],right=[Math.cos(a),.1,Math.sin(a)],forward=[-Math.sin(a),-.2,Math.cos(a)];
 const first=[Math.cos(a),-.73,-.03],second=[Math.sin(a),-.99,.13],child=[120+Math.cos(a),-121-Math.sin(a),.09];
 const loc=v=>right.map((x,k)=>x*v[0]+up[k]*v[1]+forward[k]*v[2]);
 const lo=loc(first),hi=loc(second),before=arm.align(joint,child.map((p,k)=>p-joint[k+12]),hi.map((p,k)=>p-lo[k]));
 const after=arm.legAim(joint,child,{right,up,forward},first,second);
 worstLeg=Math.max(worstLeg,...after.map((x,j)=>Math.abs(x-before[j])));
}
assert.ok(worstLeg<1e-10);
for(const p of [-Infinity,-1,-0,0,.25,.999,1,4,Infinity,NaN])assert.equal(arm.gripStrength(p)||0,Math.min(1,Math.max(0,p))||0);
console.log('2500 authored leg transforms and grip strength boundaries passed; worst leg difference '+worstLeg);
let routes=0;
for(let i=0;i<128;i++)for(const held of [false,true])for(const secondary of [false,true]){
 const a=i*.31,origin=[Math.cos(a),.53,-.43],wrist=[.55,Math.sin(a),.12],target=[-.94,.12,.47],palm=[.82,.5,Math.cos(a)],rail=[.01,.1,.98],weight=i/127;
 const object=held?{wrist,palm,weight}:null,debris=secondary?{target,weight:1-weight}:null;
 assert.deepEqual(arm.carryTarget(origin,object,debris),held?arm.mix(origin,wrist,weight):secondary?arm.mix(origin,target,1-weight):origin);
 assert.deepEqual(arm.carryDirection(origin,object,rail,secondary,weight),held?arm.aimMix(origin,palm,weight):secondary?arm.aimMix(origin,rail,weight):origin);
 routes++;
}
console.log(routes+' portable carry targets and '+routes+' grip directions matched all priority paths exactly');

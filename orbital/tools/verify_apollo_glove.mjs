import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const bytes=readFileSync(new URL('../.wosy/artifacts/relay_parts/dev/main/main',import.meta.url));
const mod=new WebAssembly.Module(bytes);
const engine=Object.fromEntries(WebAssembly.Module.imports(mod).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const p=await bindRelayParts(engine,bytes);
const others=['Index','Middle','Ring','Little'].flatMap(d=>['Proximal','Intermediate','Distal'].map(k=>d+k));
const bend=['ThumbProximal','ThumbDistal',...others],held=others.slice(0,9);
function legacy(name){
 const side=name.startsWith('LeftHand')?1:name.startsWith('RightHand')?2:0;
 if(!side)return 0;
 const thumb=name.includes('Thumb');
 const finger=thumb?(name.endsWith('Proximal')?1:name.endsWith('Distal')?2:0):
  name.endsWith('Proximal')?3:name.endsWith('Intermediate')?4:name.endsWith('Distal')?5:0;
 const suffix=name.slice(side===1?8:9);
 return side+4*finger+32*(bend.indexOf(suffix)+1)+512*(held.indexOf(suffix)+1);
}
let n=0;
for(const side of ['LeftHand','RightHand','Left','RightGlove','leftHand','','Gear'])for(const suffix of ['',...bend,'Wrist','Palm','ThumbMetacarpal','fakeThumbDistal','Proximal','ThumbIntermediate','🧤Distal']){
 for(const s of [side+suffix,side+suffix+'x',side+suffix+'🧤']){
  assert.equal(p.apolloGloveJoint(s),legacy(s));n++;
 }
}
assert.equal(p.apolloGloveJoint(undefined),0);
console.log(n+' stock hand classification comparisons matched legacy JS including malformed and unicode names');

const {bindApolloHandPolicy}=await import('./fixtures/component-interlink.mjs');
const handBytes=readFileSync(new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url));
const handMod=new WebAssembly.Module(handBytes);
const handEngine=Object.fromEntries(WebAssembly.Module.imports(handMod).filter(x=>x.module==='apollo_hand_scene').map(x=>[x.name,()=>0]));
const hand=await bindApolloHandPolicy(handEngine,handBytes);
const flags=names=>names.map(n=>p.apolloGloveJoint(n,true));
const left=['LeftHandPalm',...bend.map(n=>'LeftHand'+n),'LeftHandThumbMetacarpal'];
const right=[...bend.map(n=>'RightHand'+n),'RightHandThumbMetacarpal'];
const joints=left.concat(right);
assert.equal(hand.mmu(flags(joints),0,14),15);
assert.equal(hand.mmu(flags(joints),1,14),30);
assert.equal(hand.mmu(flags(joints),0,13),-1);
for (let i=1;i<=15;i++){
 assert.equal(hand.mmu(flags(joints.filter((_,j)=>j!==i)),0,14),-1);
 assert.equal(hand.mmu(flags(joints.concat(joints[i])),0,14),-1);
 assert.equal(hand.mmu(flags(joints.concat(joints[i])),1,14),30);
}
assert.equal(hand.mmu(flags(left.slice(0,-1).concat('LeftHandThumbMetacarpalEXTRA')),0,14),-1);
assert.equal(hand.mmu(flags(joints.slice().reverse()),0,14),joints.length-16);
for(const v of [[1,0,0],[-3,5,9],[1e-38,2e-38,-3e-38],[1e38,-2e38,3e38]]){
 const axis=hand.arm.axis(v),len=Math.hypot(...v);
 assert(axis.every((n,i)=>Math.abs(n-v[i]/len)<1e-13));
}
for(const v of [[0,0,0],[NaN,0,1],[Infinity,1,2]])assert.deepEqual(hand.arm.axis(v),[0,0,0]);
console.log('PASS complete/reordered glove chains, missing/duplicate/near-match rejection, side isolation and physical axis normalization');

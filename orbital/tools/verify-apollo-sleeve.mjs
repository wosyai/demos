import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {performance} from 'node:perf_hooks';
import {openApolloGLB} from '../web/browser-boundary.mjs';
import {bindRelayParts} from './fixtures/component-interlink.mjs';
const wasm=readFileSync(process.argv[2]);
const module=new WebAssembly.Module(wasm);
const engine=Object.fromEntries(WebAssembly.Module.imports(module).filter(x=>x.module==='relay_parts_scene').map(x=>[x.name,()=>0]));
const policy=await bindRelayParts(engine,wasm);
const file=readFileSync(process.argv[3]);
const raw=file.buffer.slice(file.byteOffset,file.byteOffset+file.byteLength);
const asset=openApolloGLB(raw,policy);
const original=(await import('./fixtures/apollo-hand-before.mjs')).openApolloGLB(raw);
assert.deepEqual(asset.json,original.json);
assert.deepEqual(asset.bind,original.bind);
for(const [i,a] of asset.json.accessors.entries()){
 if(['MAT4','SCALAR','VEC2','VEC3','VEC4'].includes(a.type))
  assert.deepEqual(asset.accessor(i),original.accessor(i));
}
for(const i of asset.json.images.keys()){
 const old=original.image(i),fresh=asset.image(i);
 assert.equal(fresh.type,old.type);
 assert.deepEqual(await fresh.arrayBuffer(),await old.arrayBuffer());
}
for(const at of [0,4,8,12,16,policy.apolloContainer(raw).json+20,policy.apolloContainer(raw).json+24]){
 const bad=raw.slice(0);
 new DataView(bad).setUint32(at,0xffffffff,true);
 assert.throws(()=>policy.apolloContainer(bad),/Apollo GLB/);
}
for(const n of [0,2,12,20,27])assert.throws(()=>policy.apolloContainer(raw.slice(0,n)),/Apollo GLB/);
assert.equal(policy.apolloRange(512,500,12),1);
assert.equal(policy.apolloRange(512,500,13),0);
assert.equal(policy.apolloAccess(512,490,16,4,3,4,4),1);
for(const v of [[512,490,16,4,4,4,4],[512,490,16,4,3,4,8],[512,490,25,4,3,4,4],[512,490,16,4,3,0,0],[512,490,16,4,3.1,4,4]])
 assert.equal(policy.apolloAccess(...v),0);
console.log('Apollo GLB: all in-use typed accessors/images match, malformed container/ranges rejected');
function former(names,j,w,indices){
 const arms=names.map(n=>/^(Left|Right)(ArmLower|ArmUpper|Hand)/.test(n));
 const weights=new Float32Array(j.length/4);
 for(let i=0;i<weights.length;i++)for(let k=0;k<4;k++)if(arms[j[i*4+k]])weights[i]+=w[i*4+k];
 const keep=[];
 for(let i=0;i<indices.length;i+=3){
  if(weights[indices[i]]>.6&&weights[indices[i+1]]>.6&&weights[indices[i+2]]>.6)keep.push(indices[i],indices[i+1],indices[i+2]);
 }
 return new indices.constructor(keep);
}
const names=asset.json.skins[0].joints.map(i=>asset.json.nodes[i].name);
const node=asset.json.nodes.find(n=>n.name==='suit_torso_arms');
const input=asset.json.meshes[node.mesh].primitives.map(part=>[names,asset.accessor(part.attributes.JOINTS_0),asset.accessor(part.attributes.WEIGHTS_0),asset.accessor(part.indices)]);
for(const args of input){
 const expected=former(...args),actual=policy.apolloSleeve(...args);
 assert.equal(actual.constructor,expected.constructor);
 assert.deepEqual(actual,expected);
 assert(actual.length>0&&actual.length<args[3].length);
 console.log('actual Apollo sleeve',args[1].length/4,'vertices',args[3].length/3,'triangles in',actual.length/3,'triangles out');
}
const alternate=['LeftHandTip','LeftArmUpper','RightArmLower','RightHand','LeftArm','RightHip','LeftoverHand','Right','xLeftHand','RightarmUpper','LeftHandé','𝄞LeftHand',''];
function rng(){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296;}
let seed=21877;
for(let c=0;c<1400;c++){
 const J=c%2?Uint8Array:Uint16Array,I=c%3?Uint16Array:Uint32Array;
 const vertices=1+Math.floor(rng()*120),tris=Math.floor(rng()*140);
 const joints=J.from({length:vertices*4},()=>Math.floor(rng()*(alternate.length+2)));
 const values=[.60,.6-Float32Array.of(.6)[0]+.6,.5999999,.6000001,.2,.15,.25,.35,.5,0,NaN];
 const weights=Float32Array.from({length:joints.length},()=>values[Math.floor(rng()*values.length)]);
 const indices=I.from({length:tris*3},()=>Math.floor(rng()*(vertices+2)));
 assert.deepEqual(policy.apolloSleeve(alternate,joints,weights,indices),former(alternate,joints,weights,indices));
}
assert.throws(()=>policy.apolloSleeve(alternate,new Uint8Array(3),new Float32Array(3),new Uint16Array(3)),/weights/);
assert.throws(()=>policy.apolloSleeve(alternate,new Uint8Array(4),new Float32Array(4),new Uint16Array(2)),/weights/);
function sample(fn){
 const values=[];
 for(let r=0;r<67;r++){
  const start=performance.now();
  for(const args of input)fn(...args);
  if(r>=7)values.push(performance.now()-start);
 }
 return values.sort((a,b)=>a-b)[Math.floor(values.length/2)].toFixed(3);
}
console.log('PASS actual asset, 1400 mixed typed/threshold/invalid-index comparisons and two malformed packets');
console.log('local Node setup only, not frame performance: former ms '+sample(former)+', Wosy ms '+sample(policy.apolloSleeve));

import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindRelayParts} from '../web/relay-parts-bridge.mjs';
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

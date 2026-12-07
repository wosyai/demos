import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';
const bytes=readFileSync(new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url));
const hand=await bindApolloHandPolicy(new Proxy({}, {get:()=>()=>{throw Error('Unexpected scene callback');}}),bytes);
const p=hand.suitPass;
const flags=Array.from({length:84},(_,i)=>i%3|(i%7)<<2);
const unsigned=[new Uint32Array(3),new Uint32Array(3)];
for(let i=0;i<flags.length;i++){
 const side=(flags[i]&3)-1;
 if(side>=0)unsigned[side][i>>>5]|=1<<(i&31);
}
assert.deepEqual(hand.gloveMasks(1,flags),unsigned);
assert.deepEqual(hand.gloveMasks(0,flags),[new Uint32Array(3),new Uint32Array(3)]);
const boundaries=Array(84).fill(0);
for(const at of [0,31,32,63,64,83])boundaries[at]=at%2?2:1;
assert.deepEqual(hand.gloveMasks(1,boundaries).map(v=>[...v]),[[1,1,1],[2147483648,2147483648,524288]]);
assert.equal(hand.paletteFloats(),89*16);
assert.deepEqual([0,1].map(hand.helmetPaletteBound),[80,96]);
for(let flags=0;flags<8;flags++){
 assert.deepEqual(hand.pressureGrip(0,flags),[0,0]);
 assert.deepEqual(hand.pressureGrip(1,flags),[flags>>1&1,flags>>2&1]);
}
assert.deepEqual([...p.unlitEarth()],[0,0,0,0]);
let cases=0;
for(const third of [0,1])for(const transfer of [0,1])for(const stock of [0,1])for(const seat of [0,1]){
 const mode=p.mode(third,transfer,stock,seat);
 const inside=!third&&!transfer&&stock&&!seat;
 assert.equal(mode===1,Boolean(inside));
 for(const first of [0,1])for(const near of [0,1])for(let flags=0;flags<64;flags++){
  const command=p.mesh(mode,first,flags,near);
  if(inside&&(flags&8))assert.equal(command,1);
  else if(!inside&&!third&&!first)assert.equal(command,0);
  else{
   assert.equal(command&2,2);
   assert.equal(Boolean(command&4),Boolean(flags&4));
   assert.equal(command>>>4,inside?flags>>>4:0);
   assert.equal(Boolean(command&8),Boolean(!third&&!inside&&near));
  }
  cases++;
 }
 for(const hand of [0,1])assert.equal(p.range(mode,hand),third+2*hand);
}
for(const x of [-Infinity,0,.02999,.03,.030001,1,Infinity,NaN])assert.equal(p.plume(x),Number(x>.03));
console.log(cases+' mesh-pass comparisons plus detail ranges and plume boundaries passed');

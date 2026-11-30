import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindApolloHandPolicy} from '../web/rig-wosy-apple-cradle.mjs';
const bytes=readFileSync(new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url));
const {suitPass:p}=await bindApolloHandPolicy(new Proxy({}, {get:()=>()=>{throw Error('Unexpected scene callback');}}),bytes);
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

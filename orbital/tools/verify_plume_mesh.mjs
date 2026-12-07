import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindApolloHandPolicy} from './fixtures/component-interlink.mjs';
const wasm=readFileSync(new URL('../.wosy/artifacts/apollo_hand/dev/main/main',import.meta.url));
const rig=await bindApolloHandPolicy(new Proxy({}, {get:()=>()=>{throw Error('Unexpected scene read');}}),wasm);
const bands=[[0,.026],[.26,.043],[.70,.034],[1,.003]], prior=[];
const v=([z,r],i)=>[Math.cos(i*Math.PI/4)*r,Math.sin(i*Math.PI/4)*r,z,z,0];
for(let i=0;i<8;i++)for(let j=0;j<3;j++){
 const a=v(bands[j],i),b=v(bands[j],i+1),c=v(bands[j+1],i),d=v(bands[j+1],i+1);
 prior.push(...a,...b,...c,...b,...d,...c);
}
assert.deepEqual(rig.plumeMesh(),new Float32Array(prior));
const plume=rig.plumeMeshReceipt();
assert.deepEqual(plume.span,new Float32Array(prior));
assert.equal(plume.count,144);
console.log('144 plume vertices; all 720 float lanes match the legacy JS output exactly');

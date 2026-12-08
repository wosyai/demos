import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindSceneRenderPolicy} from '../web/browser-boundary.mjs';

import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const wasm=readFileSync(process.argv[2]??new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url));
const two=await Promise.all([bindFixture(wasm),bindFixture(wasm)]);
let previous=0;
const masks=new Set();
for(let i=0;i<512;i++){
 const second=i*.25;
 const expected=+(i%8<5)+2*((i+3)%11<4)+4*((i+1)%7<4)+8*((i+6)%13<5);
 masks.add(expected);
 for(const policy of two){
  assert.equal(policy.rackLights(0,second),+(expected!==previous));
  assert.equal(policy.rackLights(1,0),expected);
  assert.equal(policy.rackLights(0,second+.125),0,'same quarter-second cannot invalidate');
 }
 previous=expected;
}
assert.equal(masks.size,16,'all four banks can change independently');
for(const invalid of [NaN,-1,Infinity,-Infinity,2**61])
 assert.equal(two[0].rackLights(0,invalid),0,'invalid clock cannot dirty the render');
assert.equal(two[0].rackLights(1,0),previous);
console.log('PASS deterministic WOSY rack phase masks, quarter-second invalidation, independent banks');

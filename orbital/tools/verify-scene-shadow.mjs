import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindSceneRenderPolicy} from '../web/scene-render-policy.mjs';

const wasm=readFileSync(process.env.ORBITAL_RENDER_SCENE_WASM??new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url));
const offsets=[];
const policy=await bindSceneRenderPolicy(wasm,(...args)=>offsets.push(args));
for(const detail of [false,true,false,true])policy.bias(detail);
assert.deepEqual(offsets,[[1.25,1.8],[1.1,1.3],[1.25,1.8],[1.1,1.3]]);
const pose=Float64Array.from({length:38},(_,i)=>i+1),eye=Float64Array.of(4,6,8);
const unchanged=policy.suit(16,0,pose,eye);
assert.equal(unchanged.pose,pose);assert.equal(unchanged.eye,eye);
const rebased=policy.suit(18,0,pose,eye);
assert.deepEqual([...rebased.eye],[3,4,5]);assert.deepEqual([...rebased.pose.slice(0,4)],[0,0,0,4]);
assert.deepEqual([...pose.slice(0,4)],[1,2,3,4]);assert.deepEqual([...eye],[4,6,8]);
console.log('PASS actual WOSY shadow parameters and render bridge pose rebasing');

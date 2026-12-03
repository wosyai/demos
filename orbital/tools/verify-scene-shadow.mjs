import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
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

for(const low of [0,1,111456])for(const sky of [0,1])
 assert.equal(policy.photo(low,sky),Number(low!==0)+2*sky);
const css=readFileSync(new URL('../web/style.css',import.meta.url),'utf8');
const fallback=css.match(/--earth-fallback:url\("data:image\/jpeg;base64,([A-Za-z0-9+/=]+)"\)/);
assert(fallback);
const jpeg=Buffer.from(fallback[1],'base64');
assert.equal(jpeg.length,83592);
assert.equal(createHash('sha256').update(jpeg).digest('hex'),'10e3e4dd601d150dc847d20d3d28e81ede99d02366a0c16524cd1a7adc393a98');
console.log('PASS six initial photo request states and exact legacy embedded JPEG bytes');

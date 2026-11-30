import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {align} from './fixtures/apollo-hand-before.mjs';
import {bindApolloHandPolicy} from '../web/rig-wosy-apple-cradle.mjs';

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

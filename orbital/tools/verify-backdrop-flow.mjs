import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindSceneRenderPolicy} from '../web/browser-boundary.mjs';
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const bytes=readFileSync(process.argv[2]??new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url));
const policy=await bindFixture(bytes), observed=[];
let framebuffer=36053;
const port={execute(...args){observed.push(args);},query(lane){assert.equal(lane,4);return framebuffer;}};
const bound=()=>observed.push('bind');
const baked=plan=>policy.bindBackdrop(port,policy.backdropBake,bound,plan,736,395);
assert.equal(baked(0),0);
assert.equal(baked(1),1);
assert.deepEqual(observed,[]);
assert.equal(baked(3),1);
assert.deepEqual(observed,[[5,0,3,0,0,0],[23,0,736,395,32856,6408],[16,1,0,0,0,0],
 [11,0,2929,0,0,0],'bind',[9,2,0,0,0,0],[13,0,4,0,3,0],[16,2,0,0,0,0]]);
observed.length=0;
framebuffer=36054;
assert.equal(baked(2),-1);
assert.deepEqual(observed,[[5,0,3,0,0,0],[16,1,0,0,0,0],[16,2,0,0,0,0]]);
observed.length=0;
policy.bindBackdrop(port,policy.backdropDraw,bound,1,0);
assert(!observed.includes('bind'));
assert.deepEqual(observed.slice(0,3),[[10,0,0,0,0,0],[0,0,0,0,0,0],[5,0,3,0,0,0]]);
observed.length=0;
policy.bindBackdrop(port,policy.backdropDraw,bound,0,1);
assert.equal(observed[1],'bind');
assert.deepEqual(observed.slice(2,5),[[20,0,1,1,0,0],[21,0,515,0,0,0],[9,1,0,0,0,0]]);
console.log('PASS backdrop redraw, target resize/rejection, cache reuse and depth-state ordering');
const nativeFrame=new Float64Array(64);
nativeFrame.set([1.125,2.25,3.5,.25,4.75],48);
for(let photos=0;photos<8;photos++)for(const upgraded of [0,1]){
 observed.length=0;
 policy.withNativePort(port,policy.orbitCommands,photos&1,(photos>>2)&1,upgraded,...nativeFrame.subarray(48,53));
 const expected=observed.splice(0);
 policy.withNumericRecord(nativeFrame,policy.withNativePort,port,policy.orbitRecord,photos,upgraded);
 assert.deepEqual(observed,expected);
}
console.log('PASS WOSY reads exact orbit uniforms from the retained frame across all photo combinations');

const supplied=[],scopeRead=[];
let plan=-1;
const live=await bindFixture(bytes,"",globalThis,{render_scene_engine:{
 sky_plan(...inputs){supplied.push(inputs);return plan;}
}});
const expected=await bindFixture(bytes);
const actualPort={execute(...args){scopeRead.push(args);},query(){return 36053;}};
const sample=(p,custom,...args)=>p.bindBackdrop(actualPort,custom,()=>scopeRead.push('bound'),...args);
for(const [w,h] of [[390,844],[1366,780]])for(const photos of [0,1,4,5])for(const upgraded of [0,1]){
 for(plan of [-1,1,0]){
  const old=sample(expected,expected.backdropBake,expected.sky(plan,w,h),w,h);
  const witness=scopeRead.splice(0);
  const current=sample(live,live.backdropObserved,w,h,upgraded,photos);
  assert.equal(current,old);
  assert.deepEqual(scopeRead.splice(0),witness);
  assert.deepEqual(supplied.pop(),[w,h,upgraded,photos&1,(photos>>2)&1,live.epoch(2)]);
 }
 live.epoch(3);
}
assert.deepEqual(supplied,[]);
console.log('PASS 48 linked engine backdrop decisions preserve cache rendering, coverage bits and current sky epoch');

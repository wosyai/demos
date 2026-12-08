import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
import vm from 'node:vm';
import {bindPointerIntent} from "./fixtures/pointer-fixture.mjs";
import {bindSceneRenderPolicy} from "../web/browser-boundary.mjs";
import {screenRay} from './fixtures/presented-ray-before.mjs';

import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const source=readFileSync(process.argv[2]??new URL('../web/host.mjs',import.meta.url),'utf8');
const take=(a,b)=>{
 const i=source.indexOf(a),j=source.indexOf(b,i+1);
 assert(i>=0&&j>i,`missing actual host section: ${a}`);
 return source.slice(i,j);
};
const actions=[],notices=[],equipment=[],reported=[];
const bounds={left:0,top:0,width:390,height:840};
const surface={width:390,height:840,getBoundingClientRect:()=>({...bounds})};
const optics=[1,1],eye=[0,0,0],basis=[1,0,1,0],roll=[1,0];
let worldResult=4202,blocked=0,selected=39;
const engine={
 world_use_ray(...args){actions.push(args);return worldResult;},
 world_pick_blocked:()=>blocked,
 equipment_activate:id=>equipment.push(id),
};
const pickNdc=new Float64Array(2);
const pointerPolicy=await bindPointerIntent(readFileSync(process.env.ORBITAL_POINTER_WASM??
 new URL('../components/pointer/.wosy/artifacts/pointer/dev/main/main',import.meta.url)),
 ()=>0,()=>{},()=>{},engine.world_use_ray,()=>{},(x,y)=>{pickNdc[0]=x;pickNdc[1]=y;});
const sceneRender=await bindFixture(readFileSync(process.env.ORBITAL_RENDER_SCENE_WASM??
 new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url)),"",globalThis,{
 render_scene_engine:{hud_record_value:lane=>lane===8?1:0,
  visual_record_value:lane=>({38:eye[0],39:eye[1],40:eye[2],46:roll[0],47:roll[1],
   54:basis[0],55:basis[1],56:basis[2],57:basis[3]})[lane]??0},
 render_scene_pointer:{view_field:pointerPolicy.view_field,presented_ray:pointerPolicy.presented_ray,
  equipment_pixel:pointerPolicy.equipment_pixel}
 });
const scope={surface,bounds,eye,basis,optics,roll,pickNdc,engine,pointerPolicy,sceneRender,
 active:true,canPlay:()=>true,gl:{isContextLost:()=>false},performance,
 invalidate:()=>reported.push('invalidate'),
 missionPolicy:{mission_fixture_receipt(result){notices.push(result);return 0;}},
 pickGpu(x,y){reported.push(['gpu',x,y]);return selected;},
};
vm.createContext(scope);
vm.runInContext(`
const canvas=surface;
let lastPickCamera=null,pickEquipment=pickGpu;
${take('function invalidatePresentedPick','function pickSlot')}
${take('function receiveFixtureAction','function useNearbyEquipment')}
${take('function tryEquipment','function nativeTouchRosterDown')}
function show(value){
 lastPickCamera={rect:{...bounds},w:surface.width,h:surface.height};
 pointerPolicy.render_view(1,0,0,value,1,1,0,0);
 sceneRender.capture(surface.width,surface.height);sceneRender.frame(1,surface.width,surface.height,0);
}
`,scope);
const run=js=>vm.runInContext(js,scope);
const point=[2*300/390-1,1-2*400/840];
const expected=zoom=>[...eye,...screenRay(...point,{eye,basis,optics:[zoom,1],roll})].map(Math.fround);
run('show(1);tryEquipment(300,400)');
assert.deepEqual(actions,[expected(1)]);
assert.deepEqual(notices,[4202]);
assert.deepEqual(equipment,[],'physical fixture takes precedence over GPU hit');

run('invalidatePresentedPick();tryEquipment(300,400)');
assert.equal(actions.length,1,'an invalidated frame cannot select a fixture');
run('show(2);tryEquipment(300,400)');
assert.deepEqual(actions,[expected(1),expected(2)]);

bounds.width=400;
run('tryEquipment(300,400)');
bounds.width=390;
run('tryEquipment(300,400)');
assert.equal(actions.length,2,'restoring CSS width does not revive an invalidated image');

worldResult=0;blocked=1;
run('show(1);tryEquipment(300,400)');
assert.deepEqual(equipment,[],'a blocked world miss does not invoke the GPU selection');
blocked=0;
run('tryEquipment(300,400)');
assert.deepEqual(equipment,[39]);
assert.equal(reported.filter(x=>Array.isArray(x)&&x[0]==='gpu').length,1);
assert.deepEqual(notices,[4202,4202],'misses do not send a fixture notice or clear the current one');
selected=0;
const beforeMiss=equipment.length;
run('tryEquipment(300,400)');
assert.equal(equipment.length,beforeMiss,'a legal GPU pick that reads an empty ID does not activate equipment');
scope.active=false;
const beforeInactive=actions.length;
run('show(1);tryEquipment(300,400)');
assert.equal(actions.length,beforeInactive,'inactive selection must not sample a native ray');
console.log('PASS exact host with real WOSY pick policies: presented zoom, invalidation, resize, and physical/GPU precedence');

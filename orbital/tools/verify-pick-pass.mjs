import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindPointerIntent} from "./fixtures/pointer-fixture.mjs";
import {bindSceneRenderPolicy,equipmentPicker} from "../web/browser-boundary.mjs";

import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const wasm=readFileSync(process.env.ORBITAL_RENDER_SCENE_WASM??new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url));
const stagedRows=new Float64Array(15);
let pointer;
const policy=await bindFixture(wasm,"",globalThis,{render_scene_engine:{
  hud_record_value:lane=>stagedRows[lane],
  visual_record_value:lane=>({38:1,39:2,40:3,46:1,47:0,54:0,55:0,56:0,57:1})[lane]??0
 },render_scene_pointer:{view_field:i=>[1.5,2,1.0003,.08][i],
 equipment_pixel:(...args)=>pointer.equipment_pixel(...args)}});
const seen=[];
const port={execute(...args){seen.push(args);},pixelByte(...args){seen.push(args);return 255;}};
const viewport=[3,5,960,540];
const pose=[1,2,3,0,0,0,1,1.5,2,1,0,1.0003,.08];
const restore=[2,0,0,960,540];
const visit=(command,red,id)=>{seen.push(command);return command===1?17:command===2&&red===255?id:0;};
assert.equal(policy.executePick(port,visit,restore,[...viewport,...pose]),17);
assert.deepEqual(seen[0],[16,0,0,0,0,0]);
assert.deepEqual(seen[1],[17,0,-3,-5,960,540]);
assert.deepEqual(seen[seen.indexOf(0)-1],[2,5,1.0003,.08,0,0]);
assert.deepEqual(seen.slice(seen.indexOf(0),seen.indexOf(1)+1),[0,[33,0,1,1,1,1],[0,0,0,0,0,0],1]);
assert.deepEqual(seen.slice(seen.indexOf(1)+1,seen.indexOf(2)+1),[[0,0,6408,5121,0],2]);
const reset=[[33,0,1,1,1,1],[16,1,0,0,0,0],[17,0,0,0,960,540]];
assert.deepEqual(seen.slice(-3),reset);
seen.length=0;
assert.throws(()=>policy.executePick(port,()=>{throw Error('draw failed');},restore,[...viewport,...pose]),/draw failed/);
assert.deepEqual(seen.slice(-3),reset);
console.log('PASS pick viewport, camera, pass order, hit delivery and failure restoration');
pointer=await bindPointerIntent(readFileSync(process.env.ORBITAL_POINTER_WASM??
 new URL('../components/pointer/.wosy/artifacts/pointer/dev/main/main',import.meta.url)),()=>{},()=>{},()=>{},()=>{},()=>{});
const glLog=[],uniform=new Map();
let red=255;
const gl=new Proxy({
 FRAMEBUFFER:36160,RENDERBUFFER:36161,RGBA:6408,UNSIGNED_BYTE:5121,COLOR:6144,DEPTH:6145,
 checkFramebufferStatus:()=>36053,createFramebuffer:()=>"pick target",createRenderbuffer:()=>({}),
 getUniformLocation:(_program,name)=>name,uniform1i:(name,value)=>uniform.set(name,value),
 readPixels(x,y,w,h,format,type,array){glLog.push(['read',x,y,w,h,format,type]);array[0]=red;}
},{get(base,method){return base[method]??((...args)=>glLog.push([method,...args]));}});
const draws=[];
stagedRows.set([37,1,2,3,4,5,6],8);
const device=equipmentPicker(gl,{p:'pick program'},(_program,mode)=>draws.push([mode,uniform.get('equipmentId')]),pointer,policy);
const cam={w:960,h:540,eva:true,eye:[1,2,3],basis:[0,0,0,1],optics:[1.5,2],roll:[1,0],depthClip:[1.0003,.08],
 drawOccluder:()=>draws.push(['occluder',uniform.get('equipmentId')])};
policy.capture(cam.w,cam.h);assert.notEqual(policy.frame(1,cam.w,cam.h,0),0);
stagedRows[8]=43;
assert.equal(device(-.25,.1,cam),37);
assert.deepEqual(draws.splice(0),[['occluder',0],[true,37]]);
assert.deepEqual(glLog.findLast(row=>row[0]==='read'),['read',0,0,1,1,6408,5121]);
assert.deepEqual(glLog.slice(-2),[['bindFramebuffer',36160,null],['viewport',0,0,960,540]]);
red=0;
assert.equal(device(0,0,cam),0);
console.log('PASS actual scene and pointer WASM select only an unoccluded readback');

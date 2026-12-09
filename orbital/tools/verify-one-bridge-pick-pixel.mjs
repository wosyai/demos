import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const draw={name:"draw"},read={name:"read"},rb={name:"renderbuffer"};
const state=new Map([[36006,draw],[36010,read],[36007,rb],[2978,[3,4,320,640]],
 [3107,[false,true,false,true]],[2930,false],[2932,514],[3106,[.2,.3,.4,.9]],[2931,.75]]);
const enabled=new Set([3042,3024,3089]);
const deleted=[];let serial=0,error=0,sample=255;
const record=()=>[...state,...[...enabled].sort((a,b)=>a-b)];
const gl={
 isContextLost:()=>false,getError:()=>{const code=error;error=0;return code},
 getParameter:key=>state.get(key),isEnabled:key=>enabled.has(key),
 createFramebuffer:()=>({id:++serial}),createRenderbuffer:()=>({id:++serial}),
 deleteRenderbuffer:object=>deleted.push(object),deleteFramebuffer:object=>deleted.push(object),
 bindFramebuffer(target,value){
  if(target!==36008)state.set(36006,value);
  if(target!==36009)state.set(36010,value);
 },
 bindRenderbuffer:(target,value)=>state.set(36007,value),
 renderbufferStorage(target,format,width,height){assert.deepEqual([target,width,height],[36161,1,1]);assert([32856,33190].includes(format))},
 framebufferRenderbuffer(target,slot,type,val){assert.equal(target,36009);assert([36064,36096].includes(slot));assert.equal(type,36161);assert(val.id)},
 checkFramebufferStatus:()=>36053,
 viewport:(...value)=>state.set(2978,value),colorMask:(...value)=>state.set(3107,value),
 depthMask:value=>state.set(2930,value),depthFunc:value=>state.set(2932,value),
 enable:key=>enabled.add(key),disable:key=>enabled.delete(key),clearColor:(...value)=>state.set(3106,value),
 clearDepth:value=>state.set(2931,value),clear:mask=>assert.equal(mask,16640),
 readPixels(x,y,w,h,format,type,output){assert.deepEqual([x,y,w,h,format,type],[0,0,1,1,6408,5121]);
  assert(output instanceof Uint8Array); output[0]=sample;}
};
const api={document:gl,location:{href:"https://example.test/"},Uint8Array};
const port=browserPort(api);
const {instance}=await WebAssembly.instantiate(readFileSync(process.argv[2]??".wosy/artifacts/browser_pick_pixel_test/dev/main/main"),{
 ...port.imports,wasi_snapshot_preview1:{proc_exit(code){throw Error("Orbital exited: "+code);}}
});
const world=instance.exports;port.attach(world);world.main();
const handle=port.imports.browser.root(0),original=record();
assert.equal(world.setup(handle),1);
assert.equal(world.setup(handle),0);assert.deepEqual(record(),original);
assert.equal(world.begin(321,0,320,640),0);assert.deepEqual(record(),original);
function run(red){
 sample=red;assert.equal(world.begin(17,36,320,640),1);
 assert.equal(world.begin(17,36,320,640),0,"cannot nest sampling");
 assert.deepEqual(state.get(2978),[-17,-36,320,640]);
 assert.deepEqual(state.get(3107),[false,false,false,false]);
 assert.equal(world.color_pass(),1);assert.equal(state.get(2932),515);assert.equal(state.get(2930),false);
 assert.equal(world.finish(),red);assert.deepEqual(record(),original);
}
run(255);run(0);
assert.equal(world.begin(17,36,320,640),1);
assert.equal(world.finish(),-1,"an unfinished color pass cannot give a hit");assert.deepEqual(record(),original);
assert.equal(world.begin(17,36,320,640),1);
error=1282;assert.equal(world.color_pass(),0);assert.deepEqual(record(),original);
assert.equal(world.finish(),-1);
world.retire();assert.equal(deleted.length,3);assert.deepEqual(record(),original);
port.imports.browser.release(handle);
console.log("PASS exact WOSY offscreen transaction restores visible WebGL state on hit, miss and failure");


const provider=render_view_observed=>port.imports.browser.number({render_view_observed});
const good=provider((zoom,avatar,stockEye)=>{
 assert.deepEqual([zoom,avatar,stockEye],[1.25,1,1]);world.view_supply(2.,1.,1.02,.1);return 15;
});
const mismatch=provider(()=>{world.view_supply(2.,1.1,1.02,.1);return 15;});
const absent=provider(()=>15);
const duplicate=provider(()=>{world.view_supply(2.,1.,1.02,.1);world.view_supply(4.,2.,1.03,.2);return 15;});
world.view_supply(4.,2.,1.03,.2);assert.equal(world.view_field(),1);
assert.equal(world.view_collect(good,320,640,1.25),1);
assert.deepEqual([world.view_field(),world.view_clip()],[.5,.1]);
for(const item of [mismatch,absent,duplicate]){
 assert.equal(world.view_collect(item,320,640,1.25),0);
 assert.deepEqual([world.view_field(),world.view_clip()],[.5,.1]);
}
for(const item of [good,mismatch,absent,duplicate])port.imports.browser.release(item);
console.log("PASS WOSY projection receipt is atomic and scoped to exactly one synchronous producer observation");


assert.equal(world.mission_queue(1,0),0);
assert.equal(world.mission_queue(9,2),-1,"overlay requests are not accepted by this transaction");
for(const effect of [0,1,3,4,5])assert.equal(world.mission_queue(9,effect),1);
assert.equal(world.mission_queue(10,0),0);
assert.equal(world.mission_read(10),0);
assert.equal(world.mission_read(9),15);
assert.equal(world.mission_read(9),0);
console.log("PASS Mission effects are scoped, deduplicated and cannot consume another owner's receipt");

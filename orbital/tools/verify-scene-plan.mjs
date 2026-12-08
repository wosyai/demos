import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindSceneRenderPolicy,nativeWebGLPort,nativeWasi} from '../web/browser-boundary.mjs';
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const [relayPartsPath,renderScenePath]=process.argv.slice(2);
assert.ok(relayPartsPath&&renderScenePath,'usage: verify-scene-plan.mjs RELAY_PARTS_WASM RENDER_SCENE_WASM');
const relayModule=new WebAssembly.Module(readFileSync(relayPartsPath));
const imports={wasi_snapshot_preview1:nativeWasi('Relay Parts')};
for(const {module,name} of WebAssembly.Module.imports(relayModule)){
 (imports[module]??={})[name]??=()=>{throw Error('Unexpected host dependency in pure Relay Parts policy: '+module+'.'+name);};
}
const relay=new WebAssembly.Instance(relayModule,imports).exports;relay._start();
const observations=[];
const environment={
 location:{href:"https://test.invalid/space?quality=auto&quality=old&other=17#brief"},
 history:{replaceState:(state,title,url)=>observations.push([state,title,url.href])},
};
let cargoReady=0;const visual=new Float64Array(64),grip=new Float64Array(16),suitReceipts=[];
const render=await bindFixture(readFileSync(renderScenePath),"",environment,{
 render_scene_engine:{visual_record_value:i=>visual[i],avatar_station_value:i=>grip[i],
  avatar_station_grip:suit=>suitReceipts.push(suit)},
 render_scene_cargo:{cargo_render_value(lane){assert.equal(lane,10);return cargoReady;},relay_rock_visible(){return 0;},relay_spark_state(){return 0;},relay_spark_render(){throw Error("unexpected spark");}}
});
assert.equal(render.updateQuality(1),1);
assert.equal(render.updateQuality(0),0);
assert.deepEqual(observations,[
 [null,"","https://test.invalid/space?quality=full&other=17#brief"],
 [null,"","https://test.invalid/space?other=17#brief"],
]);
{
 const observed=[],fbo={},color={},depth={};
 const gl={FRAMEBUFFER:36160,RENDERBUFFER:36161};
 for(const op of ['bindFramebuffer','bindRenderbuffer','renderbufferStorage','framebufferRenderbuffer'])
  gl[op]=(...args)=>observed.push([op,...args]);
 let complete=true;
 gl.checkFramebufferStatus=target=>{assert.equal(target,36160);return complete?36053:36055;};
 const port=nativeWebGLPort(gl,null,[],[fbo,null,color,depth]);
 for(const status of [1,0]){
  assert.equal(render.withNativePort(port,render.pickTarget),status);
  assert.deepEqual(observed.splice(0),[
   ['bindFramebuffer',36160,fbo],['bindRenderbuffer',36161,color],
   ['renderbufferStorage',36161,32856,1,1],['framebufferRenderbuffer',36160,36064,36161,color],
   ['bindRenderbuffer',36161,depth],['renderbufferStorage',36161,33190,1,1],
   ['framebufferRenderbuffer',36160,36096,36161,depth],['bindFramebuffer',36160,null],
  ]);
  complete=false;
 }
}
{
 const observed=[],program={},fbo={};
 const gl={FRAMEBUFFER:36160,COLOR:6144,DEPTH:6145};
 for(const op of ['bindFramebuffer','viewport','depthMask','enable','clearBufferfv','useProgram','colorMask','uniform3f','uniform4f','uniform2fv'])
  gl[op]=(...args)=>observed.push([op,...args]);
 gl.getUniformLocation=(owner,name)=>{assert.equal(owner,program);return name;};
 const port=nativeWebGLPort(gl,program,[],[fbo,null]);
 const command=(runner,...args)=>render.withNativePort(port,runner,...args);
 command(render.pickLocations);
 command(render.pickPass,0,-232,-178,800,500);
 command(render.pickCamera,-1,2,-3,.9,-.1,.7,.3,1.9,2.3,0,1,.0002,34);
 command(render.pickPass,1,0,0,800,500);
 command(render.pickPass,2,0,0,800,500);
 assert.deepEqual(observed,[
  ['bindFramebuffer',36160,fbo],['viewport',-232,-178,800,500],
  ['depthMask',true],['enable',2929],['clearBufferfv',6144,0,[0,0,0,0]],['clearBufferfv',6145,0,[1]],
  ['useProgram',program],['colorMask',false,false,false,false],
  ['uniform3f','eye',-1,2,-3],['uniform4f','basis',.9,-.1,.7,.3],
  ['uniform2fv','optics',[1.9,2.3]],['uniform2fv','roll',[0,1]],['uniform2fv','depthClip',[.0002,34]],
  ['colorMask',true,true,true,true],['useProgram',program],
  ['colorMask',true,true,true,true],['bindFramebuffer',36160,null],['viewport',0,0,800,500],
 ]);
}
{
 const observed=[],texture={},framebuffer={};
 const gl={TEXTURE_2D:3553,FRAMEBUFFER:36160,UNSIGNED_BYTE:5121};
 for(const op of ['bindTexture','texImage2D','texParameteri','bindFramebuffer','framebufferTexture2D'])
  gl[op]=(...args)=>observed.push([op,...args]);
 let complete=true;
 gl.checkFramebufferStatus=(...args)=>{observed.push(['checkFramebufferStatus',...args]);return complete?36053:36055;};
 const port=nativeWebGLPort(gl,null,[],[texture,framebuffer,null]);
 for(const status of [1,0]){
  assert.equal(render.withNativePort(port,render.skyTarget),status);
  assert.deepEqual(observed.splice(0),[
   ['bindTexture',3553,texture],['texParameteri',3553,10241,9729],['texParameteri',3553,10240,9729],
   ['texParameteri',3553,10242,33071],['texParameteri',3553,10243,33071],['texImage2D',3553,0,32856,1,1,0,6408,5121,null],
   ['bindFramebuffer',36160,framebuffer],['framebufferTexture2D',36160,36064,3553,texture,0],
   ['checkFramebufferStatus',36160],['bindFramebuffer',36160,null],
  ]);
  complete=false;
 }
}
{
 const observed=[],texture={},framebuffer={};
 const gl={TEXTURE_2D:3553,FRAMEBUFFER:36160};
 for(const op of ['bindTexture','texStorage2D','texParameteri','bindFramebuffer','framebufferTexture2D','drawBuffers','readBuffer'])
  gl[op]=(...args)=>observed.push([op,...args]);
 let complete=true;
 gl.checkFramebufferStatus=(...args)=>{observed.push(['checkFramebufferStatus',...args]);return complete?36053:36055;};
 const port=nativeWebGLPort(gl,null,[],[texture,framebuffer,null]);
 assert.equal(render.withNativePort(port,render.shadowTarget,0),0);
 assert.deepEqual(observed,[]);
 for(const size of [256,1024]){
  assert.equal(render.withNativePort(port,render.shadowTarget,size),Number(complete));
  assert.deepEqual(observed.splice(0),[
   ['bindTexture',3553,texture],['texStorage2D',3553,1,33190,size,size],
   ['texParameteri',3553,10241,9729],['texParameteri',3553,10240,9729],
   ['texParameteri',3553,10242,33071],['texParameteri',3553,10243,33071],
   ['texParameteri',3553,34892,34894],['texParameteri',3553,34893,515],
   ['bindFramebuffer',36160,framebuffer],['framebufferTexture2D',36160,36096,3553,texture,0],
   ['drawBuffers',[0]],['readBuffer',0],['checkFramebufferStatus',36160],
   ['bindFramebuffer',36160,null],
  ]);
  complete=false;
 }
}
{
 const observed=[],program={},fbo={};
 const gl={FRAMEBUFFER:36160};
 for(const op of ['bindFramebuffer','viewport','enable','clear','useProgram','polygonOffset','disable'])
  gl[op]=(...args)=>observed.push([op,...args]);
 const port=nativeWebGLPort(gl,program,[],[fbo,null]);
 for(const [detailed,factor,units] of [[0,1.25,1.8],[1,1.1,1.3]]){
  render.withNativePort(port,render.shadowPass,1,detailed,512,900,600);
  render.withNativePort(port,render.shadowPass,0,detailed,512,900,600);
  assert.deepEqual(observed.splice(0),[
   ['bindFramebuffer',36160,fbo],['viewport',0,0,512,512],['enable',2929],['clear',256],
   ['useProgram',program],['enable',32823],['polygonOffset',factor,units],
   ['disable',32823],['bindFramebuffer',36160,null],['viewport',0,0,900,600],
  ]);
 }
}
{
 const observed=[],program={},texture={};
 const gl={TEXTURE0:500,TEXTURE_2D:800};
 for(const op of ['depthMask','activeTexture','bindTexture','useProgram','uniform1i','depthRange','depthFunc','bindVertexArray','drawArrays'])
  gl[op]=(...args)=>observed.push([op,...args]);
 gl.getUniformLocation=(owner,name)=>{assert.equal(owner,program);assert.equal(name,'backdrop');return 71;};
 const port=nativeWebGLPort(gl,program,[],[texture,null]);
 render.withNativePort(port,render.backdropLocations);
 for(const cached of [0,1])for(const interior of [0,1]){
  render.withNativePort(port,render.backdropCommands,0,cached,interior);
  assert.deepEqual(observed.splice(0),[
   ['depthMask',false],...(cached?[['useProgram',program],['activeTexture',503],['bindTexture',800,texture],['uniform1i',71,3]]:[])
  ]);
  render.withNativePort(port,render.backdropCommands,1,cached,interior);
  assert.deepEqual(observed.splice(0),[
   ...(interior?[['depthRange',1,1],['depthFunc',515]]:[]),
   ['bindVertexArray',null],['drawArrays',4,0,3],['depthMask',true],
   ...(interior?[['depthRange',0,1],['depthFunc',513]]:[]),
  ]);
 }
}
{
 const observed=[],program={},resources=[{},{},{},{}];
 const gl=Object.fromEntries(['vertexAttrib4f','uniform4f','bindVertexArray','drawArrays','drawElements'].map(
  op=>[op,(...args)=>observed.push([op,...args])]));
 gl.getUniformLocation=(owner,name)=>{assert.equal(owner,program);assert.equal(name,'armPose');return 61;};
 const port=nativeWebGLPort(gl,program,[],resources);
 render.withNativePort(port,render.meshLocations);
 const reset=[['vertexAttrib4f',3,0,0,0,1],['uniform4f',61,0,0,0,-1]];
 const bind=slot=>['bindVertexArray',resources[slot]];
 const indices=(n,offset=0)=>['drawElements',4,n,5123,offset];
 for(const roomMode of [0,1,2])for(const mask of [0,1,2,3,4,7,8,11]){
  render.withNativePort(port,render.meshCommands,roomMode,mask,9,12,15,18);
  assert.deepEqual(observed.splice(0),[
   ...reset,bind(0),...(roomMode===2?[indices(9)]:roomMode===1?[['drawArrays',4,0,9]]:[]),
   ...(mask&1?[bind(1),indices(12)]:[]),...(mask&2?[bind(2),indices(15)]:[]),
   ...(mask&4?[bind(3)]:mask&8?[bind(3),indices(18)]:[]),
  ]);
 }
 render.withNativePort(port,render.meshRange,18,17);
 assert.deepEqual(observed,[indices(18,34)]);
}
{
 const fbo={},texture={},observed=[],gl={TEXTURE0:500,TEXTURE_2D:800,FRAMEBUFFER:36160,UNSIGNED_BYTE:5121};
 let complete=true;
 gl.checkFramebufferStatus=target=>{assert.equal(target,36160);return complete?36053:36055;};
 for(const op of ['activeTexture','bindTexture','texImage2D','bindFramebuffer','disable','bindVertexArray','drawArrays'])
  gl[op]=(...args)=>observed.push([op,...args]);
 const port=nativeWebGLPort(gl,null,[],[texture,fbo,null]);
 const begin=plan=>render.withNativePort(port,render.skyCommands,0,plan,640,360);
 const bind=['bindFramebuffer',36160,fbo],release=['bindFramebuffer',36160,null];
 const textureOn=[['activeTexture',503],['bindTexture',800,texture]];
 assert.equal(begin(3),1);
 assert.deepEqual(observed.splice(0),[...textureOn,['texImage2D',800,0,32856,640,360,0,6408,5121,null],bind,['disable',2929]]);
 assert.equal(render.withNativePort(port,render.skyCommands,1,3,640,360),1);
 assert.deepEqual(observed.splice(0),[['bindVertexArray',null],['drawArrays',4,0,3],release]);
 assert.equal(render.sky(0,640,360),1);
 complete=false;
 assert.equal(begin(2),0);
 assert.deepEqual(observed,[...textureOn,bind,release]);
}
{
 const vao={},buffer={},observed=[];
 const gl=Object.fromEntries(['bindVertexArray','bindBuffer','enableVertexAttribArray','vertexAttribPointer'].map(
  op=>[op,(...args)=>observed.push([op,...args])]));
 render.withNativePort(nativeWebGLPort(gl,null,[],[vao,buffer]),render.batchCommands);
 assert.deepEqual(observed,[
  ['bindVertexArray',vao],['bindBuffer',34962,buffer],
  ['enableVertexAttribArray',0],['vertexAttribPointer',0,3,5126,false,32,0],
  ['enableVertexAttribArray',1],['vertexAttribPointer',1,3,5126,false,32,12],
  ['enableVertexAttribArray',2],['vertexAttribPointer',2,2,5126,false,32,24],
 ]);
}
// Exercise the actual WASM producer and the generic WebGL port, not a mock
// WOSY command stream. A second target must not retain the first program.
for(const identity of ['scene program','sky program']){
 const observed=[];
 const gl=Object.fromEntries(['useProgram','uniform1i','uniform2fv','uniform3f','uniform4f'].map(
   op=>[op,(...args)=>observed.push([op,...args])]));
 const names=['eye','basis','optics','eva','roll'],declared=[];
 gl.getUniformLocation=(program,name)=>{assert.equal(program,identity);declared.push(name);return 11+names.indexOf(name);};
 const port=nativeWebGLPort(gl,identity);
 render.withNativePort(port,render.cameraLocations);
 assert.deepEqual(declared,names);
 render.withNativePort(port,render.cameraCommands,-1,2,-3,.9,-.1,.7,.3,1.9,2.3,1,0,1);
 assert.deepEqual(observed,[
  ['useProgram',identity],['uniform3f',11,-1,2,-3],['uniform4f',12,.9,-.1,.7,.3],
  ['uniform2fv',13,[1.9,2.3]],['uniform1i',14,1],['uniform2fv',15,[0,1]],
 ]);
}
{
 const observed=[];
 const gl={TEXTURE0:500,TEXTURE_2D:800};
 for(const op of ['activeTexture','bindTexture','uniform1i','uniform1f','uniform4fv']){
  gl[op]=(...args)=>observed.push([op,...args]);
 }
 const textures=[{},{}],port=nativeWebGLPort(gl,null,[11,12,13,14,15,16,17],textures);
 render.withNativePort(port,render.orbitCommands,1,0,1,1.25,-1,2,3,.8);
 assert.deepEqual(observed,[
  ['activeTexture',501],['bindTexture',800,textures[0]],['uniform1i',11,1],['uniform1i',12,1],
  ['activeTexture',509],['bindTexture',800,textures[1]],['uniform1i',13,9],['uniform1i',14,0],
  ['uniform1i',15,1],['uniform1f',16,1.25],['uniform4fv',17,[-1,2,3,.8]],
 ]);
}
{
 const observed=[],gl=Object.fromEntries(['uniform1i','uniform1f','uniform3f','uniform3fv'].map(
   op=>[op,(...args)=>observed.push([op,...args])]));
 const port=nativeWebGLPort(gl,null,[30,31,32,33,34,35]);
 const bounds=[-1,-2,-3,1,2,3];
 assert.equal(render.withNativePort(port,render.equipmentCommands,0,2,...bounds),0);
 assert.deepEqual(observed.splice(0),[['uniform1i',30,0],['uniform1i',31,0]]);
 assert.equal(render.withNativePort(port,render.equipmentCommands,1,2,...bounds),2);
 assert.deepEqual(observed,[
  ['uniform1i',30,2],['uniform1i',31,1],['uniform1f',32,.0002],
  ['uniform3f',33,.6205,.6205,.6205],['uniform3fv',34,[-1,-2,-3]],['uniform3fv',35,[1,2,3]],
 ]);
}
{
 const observed=[],vao={};
 const gl={DEPTH_WRITEMASK:2930,CULL_FACE:2884,drawingBufferWidth:800,canvas:{clientWidth:400}};
 for(const op of ['bindVertexArray','depthMask','enable','disable','blendFunc','drawArrays','drawElements','uniform1i','uniform1f']){
  gl[op]=(...args)=>observed.push([op,...args]);
 }
 gl.getParameter=n=>{assert.equal(n,2930);return false;};
 gl.isEnabled=n=>{assert.equal(n,2884);return true;};
 const port=nativeWebGLPort(gl,null,[71,72],[vao]);
 const start=['bindVertexArray',vao],tri=['drawArrays',4,0,24];
 const off=['depthMask',false],on=['depthMask',true],draw=()=>render.withNativePort(port,render.effectCommands,role,24);
 let role=0;
 const expected=[
  [off,['enable',3042],['blendFunc',770,1],tri,['disable',3042],on],
  [['disable',2884],tri,['enable',2884]],
  [tri],
  [['drawElements',4,24,5123,0]],
  [off,['disable',2884],['uniform1i',71,1],['uniform1f',72,3.1],tri,
   ['uniform1i',71,0],['uniform1f',72,1.3],tri,off,['enable',2884]],
 ];
 for(;role<5;role++){
  draw();
  assert.deepEqual(observed.splice(0),[start,...expected[role]]);
 }
}
{
 const observed=[],names=[],textureA={},textureB={};
 const gl={TEXTURE0:500,TEXTURE_2D:800,TEXTURE_2D_ARRAY:801};
 for(const op of ['activeTexture','bindTexture','uniform1i','uniform1f','uniform2fv','uniform4f','uniform4fv'])
  gl[op]=(...args)=>observed.push([op,...args]);
 gl.getUniformLocation=(_program,name)=>{names.push(name);return name;};
 const port=nativeWebGLPort(gl,null,[],[textureA,textureB]);
 render.withNativePort(port,render.stationLocations);
 assert.deepEqual(names,['depthClip','rackLightMask','practicalLighting','lightingUpgrade','earthLighting','gripContact','gripRadius','routeLens','cargoReady','routeReach','sunMap','detailedShadow','surfaceTile','armSurfaceReady','panelStampReady','pressureStampReady','fasciaStampReady','hullCoatReady','stationFinish']);
 const issues=(passes,playing)=>render.withNativePort(port,render.stationCommands,
  .06,100,1,0,2,3,5,.35,passes,1,-1,1,2,.6,.2,playing,3,1,2,1,21,1);
 issues(4,1);
 assert.deepEqual(observed.splice(0),[
  ['uniform2fv','depthClip',[.06,100]],['uniform1i','rackLightMask',render.rackLights(1,0)],
  ['uniform1i','practicalLighting',1],['uniform1i','lightingUpgrade',0],['uniform4fv','earthLighting',[2,3,5,.35]],
  ['uniform4f','gripContact',-1,1,2,.6],['uniform1f','gripRadius',.2],['uniform1i','routeLens',3],
  ['uniform1i','cargoReady',1],['uniform1i','routeReach',2],
  ['activeTexture',502],['bindTexture',800,textureA],['uniform1i','sunMap',2],['uniform1i','detailedShadow',1],
  ['activeTexture',504],['bindTexture',801,textureB],['uniform1i','surfaceTile',4],
  ['uniform1i','armSurfaceReady',1],['uniform1i','panelStampReady',0],['uniform1i','pressureStampReady',1],
  ['uniform1i','fasciaStampReady',0],['uniform1i','hullCoatReady',1],['uniform1i','stationFinish',1],
 ]);
 issues(0,0);
 assert.deepEqual(observed.slice(5,8),[['uniform4f','gripContact',0,0,0,0],['uniform1f','gripRadius',0],['uniform1i','routeLens',0]]);
 const frame=new Float64Array(38);
 frame[10]=2;frame[20]=3;visual.set(frame);visual.set([2,3,5,.35],49);grip.set([1,-1,1,2,.2]);grip[12]=.6;
 for(const [passes,playing,ready] of [[4,1,1],[0,1,0],[4,0,1]]){
  observed.length=0;
  render.withNativePort(port,render.stationCommands,.06,100,1,0,2,3,5,.35,passes,1,-1,1,2,.6,.2,playing,3,ready,2,1,render.material(4),1);
  const expected=observed.splice(0);
  render.withNumericRecord(frame,render.withContact,port,grip,render.stationRecord,.06,100,1,0,2,3,5,.35,passes,playing,ready,1,1);
  assert.deepEqual(observed.splice(0),expected);
  cargoReady=ready;
  for(const ownsSuit of [0,1]){
   render.withNativePort(port,render.stationObserved,.06,100,1,0,passes,playing,1,1,ownsSuit);
   assert.deepEqual(observed.splice(0),expected);
   assert.equal(suitReceipts.pop(),ownsSuit);
  }
 }
}
let checks=0;
for(let n=0;n<256;n++){
 const [active,playing,station,visible,intro,eva,sky,earth]=Array.from({length:8},(_,i)=>n>>i&1);
 for(let camera=0;camera<4;camera++){
  const scan=active&&playing&&station&&visible;
  const visor=active&&station&&visible&&playing&&!intro;
  const detail=eva&&sky&&earth&&active;
  const expected=+scan|(+visor<<1)|(+detail<<2)|(+((camera===1))<<3);
  assert.equal(relay.scene_visibility(active,playing,station,visible,intro,eva,sky,earth,camera),expected);
  checks++;
 }
}
for(let i=0;i<8;i++){
 const [a,d,r]=[0,1,2].map(j=>i>>j&1);
 assert.equal(relay.scene_contact_mask(a,d,r),a|(d&&r?2:0)|(d?8:0));
 checks++;
}
const values=[-.48,-.150001,-.15,-.149999,-.080001,-.08,-.079999,-.04,0,.04,.079999,.08,.080001,.149999,.15,.150001,.48];
let seed=18037;
const rnd=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)>>>16)/65536;
for(let i=0;i<20000;i++){
 const [x,y,z,a,b]=Array.from({length:5},()=>values[Math.floor(rnd()*values.length)]);
 const third=i%2;
 assert.equal(relay.scene_plaque_dismissal(third,x,y,z,a,b,0,0,0,0,0),+(third||Math.hypot(x,y,z)>.08||Math.hypot(a,b)>.15));
 const base=[1.125,-3.25,0.063,-0.34,0.22], now=[x,y,z,a,b].map((v,j)=>v+base[j]);
 const [dx,dy,dz,da,db]=now.map((v,j)=>v-base[j]);
 assert.equal(relay.scene_plaque_dismissal(third,...now,...base),+(third||Math.hypot(dx,dy,dz)>.08||Math.hypot(da,db)>.15));
 checks++;
}
console.log('PASS complete scene visibility/scan masks and plaque exit boundary',checks);

// The real WOSY GPU receipt owns header, destination, bounds, and byte offsets.
assert.equal(render.uploadHeader(800,120,1,0,0),1);
assert.equal(render.uploadHeader(800,120,1,1,0),-1);
for(const args of [[799,120,1,0,0],[800,0,1,0,0],[800,121,1,0,0],[800,20040,1,0,0],[800,120,9,0,0],[800,120,1,0,-1]]){
 assert.equal(render.uploadHeader(...args),0);
}
const receipt=(args,lane,ready=1,...facts)=>render.uploadReceipt(...args,ready,lane,+Boolean(facts.length),...(facts.length?facts:[0,0,0]));
const slice=[24,6,4,4,3], facts=[4,24,48];
assert.equal(receipt(slice,0,1,...facts),0,'room capacity must come from the successful full commit');
render.uploadCommit(1,800,120);
assert.equal(receipt(slice,0,1,...facts),2);
assert.equal(receipt(slice,0,0,...facts),0);
assert.equal(receipt(slice,0),0);
assert.equal(receipt(slice,0,1,5,24,48),0);
assert.equal(receipt(slice,0,1,4,32,48),0);
assert.equal(receipt(slice,0,1,4,24,56),0);
assert.equal(receipt([32,6,4,97,3],0,1,97,24,48),0);
assert.equal(receipt([24,6,4,4,116],0,1,4,928,48),0);
assert.equal(receipt([56,6,4,4,3],0,1,...facts),0);
assert.deepEqual([0,1,2].map(lane=>render.uploadMotion(4,lane)),[13,4,5]);
const slots=[],observed=[];
const indexedMotion=lane=>{observed.push(lane);return ({13:4,4:24,5:48})[lane];};
assert.deepEqual(render.indexedTransfer(slice,indexedMotion,slot=>{slots.push(slot);return 1;}),[0,2,2,3,0]);
assert.deepEqual(slots,[0]);
assert.deepEqual(observed,[13,4,5]);
assert.deepEqual(render.indexedTransfer([800,120,7,0,0],()=>{throw Error('no motion in full buffer');},()=>0),[3,1,-1,0,1]);
assert.throws(()=>render.indexedTransfer(slice,indexedMotion,()=>0),/Unmatched Wosy actuator slice/);
assert.throws(()=>render.indexedTransfer([800,120,1,1,0],indexedMotion,()=>1),/Invalid full indexed batch/);
assert.throws(()=>render.indexedTransfer([800,121,1,1,0],indexedMotion,()=>1),/Invalid Wosy indexed mesh/);
assert.equal(render.uploadOffset(0,4),128);
assert.equal(render.uploadOffset(1,3),6);
assert.equal(render.uploadOffset(0,134217728),4294967296);
assert.deepEqual([0,1,2,3,4,5].map(lane=>receipt([800,120,7,0,0],lane,0)),[1,3,-1,120,0,1]);
assert.deepEqual([0,1,2,3,4,5].map(lane=>receipt(slice,lane,1,...facts)),[2,0,2,6,3,0]);
assert.equal(render.stationDraw(0,0,0,1,0),1);
assert.equal(render.stationDraw(0,1,0,0,0),2);
assert.equal(render.stationDraw(0,1,0,1,0),0);
assert.equal(render.stationDraw(0,1,0,1,1),2);
assert.equal(render.stationDraw(1,0,0,0,1),0);
assert.equal(render.stationDraw(1,0,1,0,0),1);
assert.equal(render.stationDraw(1,0,1,1,0),0);

// Compare the render-observable command stream, including the callback receipt
// which is not available until the power module or overlay has been prepared.
for(let passes=0;passes<512;passes++)for(const apple of [0,1])for(const body of [0,1])for(const power of [0,1])for(const pick of [0,1]){
 const actual=[];
 render.executeColor(passes,apple,body,pick,32,cmd=>{
  actual.push(cmd);
  return cmd===8?power:0;
 });
 const expected=[1];
 if(passes&8)expected.push(2);
 if(apple)expected.push(3);
 assert.equal(render.appleDirty(apple,32),0);
 if(apple)assert.equal(render.appleDirty(apple,33),1);
 if(passes&16)expected.push(5);
 expected.push(6);
 if(passes&64)expected.push(7);
 expected.push(8);
 if(power&&(passes&128))expected.push(9);
 if(passes&256)expected.push(10);
 expected.push(11);
 if(body)expected.push(12);
 expected.push(passes&8?13:14);
 if(pick)expected.push(15);
 expected.push(16);
 if(body)expected.push(17);
 if(passes&2)expected.push(18);
 assert.deepEqual(actual,expected);
}
for(let ink=0;ink<4;ink++){
 const actual=[];
 render.executeOverlays(cmd=>{actual.push(cmd);return cmd===2?ink:0;});
 assert.deepEqual(actual,[1,2,...(ink&1?[3]:[]),...(ink&2?[4]:[]),5,6]);
}

// Same stateful render model with independently instantiated controllers: compare
// production prelude with the former explicit browser orchestration.
const frameOrder=[[],[]],flags=[{},{}];
const frameModule=new WebAssembly.Module(readFileSync(renderScenePath));
const frameControl=await Promise.all([0,1].map(i=>bindFixture(frameModule,"",environment,{
 render_scene_engine:{
  scan_contacts:(age,kind,zoom)=>{frameOrder[i].push(["scan",age,kind,zoom]);return flags[i].tracked;},
  camera_mode:()=>flags[i].camera,
  visual_record_value:lane=>lane===58?flags[i].heat:0,
  quality_raster_value:lane=>lane===1?844:0,
 },
 render_scene_cargo:{
  apple_render_observed:(asset,age,radius,zoom)=>{frameOrder[i].push(["apple",asset,age,radius,zoom]);return flags[i].apple;},
  cargo_render_observed:(station,asset,playing)=>{frameOrder[i].push(["cargo",station,asset,playing]);return flags[i].cargo;},
  scene_visibility:(a,p,s,v,o,e,k,h,c)=>relay.scene_visibility(a,p,s,v,o,e,k,h,c),
  scene_contact_observed:(a,d)=>a+2*d,
  relay_rock_visible:()=>flags[i].rock,
  relay_spark_state:()=>flags[i].spark,
  cargo_render_value:lane=>lane===9?flags[i].cargo:0,
 }
})));
let prepared=0;
for(const viewport of [0,1,8,9,16,24,25,27])
for(const display of [0,1,3,7])
for(const assets of [0,1,3,7,15,31,63]){
 const active=display&1,playing=(display>>1)&1,visible=(display>>2)&1,intro=(assets>>2)&1;
 const practical=(assets>>1)&1,sky=(assets>>3)&1,wall=assets&1,d=(assets>>2)&1,s=(assets>>4)&1,p=(assets>>5)&1,c=assets&1;
 const asset=(assets>>3)&1,live=(assets>>5)&1,model=(assets>>2)&1,age=prepared*.125,radius=.08;
 const station=(viewport>>3)&1,eva=viewport&1;
 const facts={apple:asset,cargo:c,tracked:prepared%25,camera:display&1,heat:practical*.2,rock:d,spark:s};
 flags[0]=flags[1]=facts;
 const earlier=frameControl[0],newer=frameControl[1];
 const effect=i=>[(height)=>frameOrder[i].push(["earth",height]),(surface,detached)=>frameOrder[i].push(["visor",surface,detached]),()=>frameOrder[i].push(["hologram"])];
 frameOrder[0].push(["apple",asset,age,radius,earlier.lensValue()]);
 if(earlier.appleDirty(facts.apple,age))earlier.epoch(1);
 const photos=earlier.photoStatus(0);
 const show=earlier.visibilityObserved(active,playing,station,visible,intro,eva,sky,photos&1);
 if(show&4)effect(0)[0](844);
 effect(0)[1]((show>>1)&1,(show>>3)&1);
 effect(0)[2]();
 frameOrder[0].push(["cargo",station,c,live]);
 if(facts.cargo)earlier.epoch(1);
 const passes=earlier.planObserved(viewport,earlier.epoch(6),model,practical,sky,wall,d,s,p,c);
 const tracked=earlier.scannerObserved(show&1,age,facts.apple,d);
 assert.deepEqual(newer.prepareFrame(effect(1),viewport,active,playing,visible,intro,practical,sky,wall,d,s,p,c,asset,live,model,age,radius),
  [passes,facts.apple,show,tracked,photos]);
 assert.deepEqual(frameOrder[1].splice(0),frameOrder[0].splice(0));
 assert.equal(newer.epoch(0),earlier.epoch(0));
 prepared++;
}
console.log(`PASS ${prepared} exact native pre-frame decisions with Earth, visor, hologram, cargo and scanner receipts in the same order`);

const colorCalls=[];let admit=0;
const colorPolicy=await bindFixture(frameModule,"",environment,{
 render_scene_engine:{draw_plan:(epoch,w,h,body,sky)=>{colorCalls.push(["decide",w,h,body,sky]);return admit;}}
});
const mainPort={execute:(...args)=>colorCalls.push(["GPU",...args])};
let colorCases=0;
for(const allow of [0,1,31])for(const shadow of [0,1])for(const image of [-1,0,1])for(const resources of [0,1,3]){
 admit=allow;
 const result=colorPolicy.beginColor(mainPort,[
  ()=>colorCalls.push(["shadow"]),()=>{colorCalls.push(["backdrop"]);return image;},
  ()=>colorCalls.push(["bind"])
 ],390,844,resources&1,(resources>>1)&1,shadow);
 const expected=[["decide",390,844,resources&1,(resources>>1)&1]];
 if(allow){
  if(shadow)expected.push(["shadow"]);
  expected.push(["backdrop"]);
  if(image>=0)expected.push(["GPU",18,0,256,0,0,0],["GPU",11,0,2929,1,0,0],["bind"]);
 }
 assert.deepEqual(colorCalls.splice(0),expected);
 assert.equal(result,allow?image:-2);
 colorCases++;
}
console.log(`PASS ${colorCases} exact native color admissions including no-draw, resizing failure, shadow, depth and live/cached backdrop`);

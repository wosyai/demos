import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {bindSceneRenderPolicy,createVisorBoot,createHologramControls,nativeWebGLPort} from '../web/browser-boundary.mjs';

import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const wasm=readFileSync(process.env.ORBITAL_RENDER_SCENE_WASM??new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url));
let visual=[];
const policy=await bindFixture(wasm,"",globalThis,{render_scene_engine:{visual_record_value:i=>visual[i]??0}});
const bootCalls=[];
const bootGl=new Proxy({}, {get(_target,key){
 if(key==='createVertexArray')return ()=>'boot vao';
 if(key==='createBuffer')return ()=>'boot buffer';
 return (...args)=>{bootCalls.push([key,...args]);if(key==='getUniformLocation')return args[1];};
}});
let bootSeen=false;
const bootData=new Float32Array(21);
const boot=createVisorBoot(bootGl,()=>({p:'boot program'}),[],
 {bootObserve:()=>bootSeen,boot:()=>{bootGl.bindBuffer(34962,"boot buffer");bootGl.bufferData(34962,bootData,35044);return bootData.length/7;},bootObserved:()=>{bootSeen=true;},progress:n=>n/2},policy);
assert.deepEqual(bootCalls.splice(0),[
 ['getUniformLocation','boot program','viewport'],['getUniformLocation','boot program','progress'],
 ['bindVertexArray','boot vao'],['bindBuffer',34962,'boot buffer'],
 ['enableVertexAttribArray',0],['vertexAttribPointer',0,2,5126,false,28,0],
 ['enableVertexAttribArray',1],['vertexAttribPointer',1,2,5126,false,28,8],
 ['enableVertexAttribArray',2],['vertexAttribPointer',2,3,5126,false,28,16],
 ['bindVertexArray',null],
]);
assert.equal(boot(1,{width:900,height:500,safe:{}},[]),true);
const bootDraw=[['useProgram','boot program'],['uniform2f','viewport',900,500],['uniform1f','progress',.5],
 ['disable',2929],['depthMask',false],['enable',3042],['blendFuncSeparate',770,771,1,771],
 ['bindVertexArray','boot vao'],['drawArrays',4,0,3],['disable',3042],['depthMask',true],['enable',2929]];
assert.deepEqual(bootCalls.splice(0),[['bindBuffer',34962,'boot buffer'],['bufferData',34962,bootData,35044],...bootDraw]);
assert.equal(boot(1,{width:900,height:500,safe:{}},[]),true);
assert.deepEqual(bootCalls.splice(0),bootDraw);
console.log('PASS WOSY boot vertex layout, upload reuse and exact ordered native draw commands');
const inkCalls=[];
const inkEnums={TEXTURE0:33984,TEXTURE_2D:3553,DEPTH_TEST:2929,CULL_FACE:2884,BLEND:3042,
 DEPTH_WRITEMASK:2930,BLEND_SRC_RGB:32969,BLEND_DST_RGB:32968,BLEND_SRC_ALPHA:32971,BLEND_DST_ALPHA:32970};
const kept=new Set([inkEnums.DEPTH_TEST,inkEnums.CULL_FACE]);
const params=new Map([[2930,true],[32969,1],[32968,769],[32971,772],[32970,773]]);
const inkGl=new Proxy(inkEnums,{get(gl,key){
 if(key in gl)return gl[key];
 if(key==='createVertexArray')return ()=>'controls vao';
 if(key==='createTexture')return ()=>'controls ink';
 return (...args)=>{inkCalls.push([key,...args]);if(key==='getUniformLocation')return args[1];
  if(key==='isEnabled')return kept.has(args[0]);if(key==='getParameter')return params.get(args[0]);};
}});
let wantsInk=0;
const controlsInk=createHologramControls(inkGl,()=>({p:'controls program'}),[],
 {menu_ink_receipt:n=>n===4?wantsInk:0},{},policy,{canvasFactory:()=>({getContext:()=>({})})});
assert.deepEqual(inkCalls.splice(0),[
 ['getUniformLocation','controls program','ink'],['getUniformLocation','controls program','dusk'],
 ['getUniformLocation','controls program','layoutSize'],['getUniformLocation','controls program','knobs[0]'],
 ['activeTexture',33992],['bindTexture',3553,'controls ink'],
 ['texParameteri',3553,10241,9729],['texParameteri',3553,10240,9729],
 ['texParameteri',3553,10242,33071],['texParameteri',3553,10243,33071],
]);
controlsInk.render();assert.deepEqual(inkCalls,[]);
wantsInk=1;controlsInk.render();
assert.deepEqual(inkCalls.splice(0),[['isEnabled',2929],['isEnabled',2884],['isEnabled',3042],
 ['getParameter',2930],['getParameter',32969],['getParameter',32968],['getParameter',32971],['getParameter',32970],
 ['disable',2884],['disable',2929],['depthMask',false],['enable',3042],['blendFunc',770,771],
 ['useProgram','controls program'],['activeTexture',33992],['bindTexture',3553,'controls ink'],
 ['uniform1i','ink',8],['uniform1f','dusk',0],['uniform2f','layoutSize',0,0],['uniform3fv','knobs[0]',new Float32Array(6)],
 ['bindVertexArray','controls vao'],['drawArrays',4,0,3],['bindVertexArray',null],
 ['blendFuncSeparate',1,769,772,773],['depthMask',true],['disable',3042],['enable',2929],['enable',2884],
]);
kept.clear();kept.add(3042);params.set(2930,false);
controlsInk.render();
assert.deepEqual(inkCalls.slice(-2),[['blendFuncSeparate',1,769,772,773],['depthMask',false]]);
inkCalls.length=0;
console.log('PASS WOSY hologram native draw leaves the previous blend, depth, and cull state intact');
const geom=new Float32Array(24),lookup=new Uint16Array([0,1,2]),meshEvents=[];
const meshGL=new Proxy({}, {get(_target,key){return (...args)=>meshEvents.push([key,...args]);}});
for(const [role,stride,sizes] of [[0,16,[4]],[1,24,[3,3]],[2,40,[3,3,3,1]],[3,36,[3,3,3]]]){
 const port=nativeWebGLPort(meshGL,null,[],['VAO','VBO',geom,'IBO',lookup,null]);
 for(const indexed of [0,1]){
  policy.withNativePort(port,policy.fxMesh,role,1,indexed);
  assert.deepEqual(meshEvents.splice(0),[['bindVertexArray','VAO'],['bindBuffer',34962,'VBO'],['bufferData',34962,geom,35044],
   ...sizes.flatMap((size,i)=>[['enableVertexAttribArray',i],['vertexAttribPointer',i,size,5126,false,stride,i*12]]),
   ...(indexed?[['bindBuffer',34963,'IBO'],['bufferData',34963,lookup,35044]]:[]),['bindVertexArray',null]]);
 }
 policy.withNativePort(port,policy.fxMesh,role,0,0);
 assert.deepEqual(meshEvents.splice(0),[['bindVertexArray','VAO'],['bindVertexArray',null]]);
}
console.log('PASS all four WOSY effect mesh layouts, indexed upload and empty native buffers');
for(const available of [false,true])for(const stock of [false,true])
 assert.equal(policy.avatarView(available,stock),stock?2:Number(available));
for(const [id,tags] of [[1,[0,.34,.34]],[2,[.6205,.6205,.6205]],[3,[.6205,.6205,.6205]],[4,[.62,.62,.62]],[5,[.62,.61,.61]],[6,[.62,.34,.71]]]) {
 assert.equal(policy.equipmentSurface(id,0),.0002);
 assert.deepEqual([1,2,3].map(lane=>policy.equipmentSurface(id,lane)),tags);
 assert.equal(policy.equipmentSurface(id,4),id===2||id===3?id-1:0);
}
const pose=Float64Array.from({length:38},(_,i)=>i+1),eye=Float64Array.of(4,6,8);
visual=[...pose,...eye];
const unchanged=policy.suit(16,pose,eye);
assert.equal(unchanged.pose,pose);assert.equal(unchanged.eye,eye);
const rebased=policy.suit(18,pose,eye);
assert.deepEqual([...rebased.eye],[3,4,5]);assert.deepEqual([...rebased.pose.slice(0,4)],[0,0,0,4]);
assert.deepEqual([...pose.slice(0,4)],[1,2,3,4]);assert.deepEqual([...eye],[4,6,8]);
console.log('PASS actual WOSY render bridge pose rebasing');

for(const low of [0,1,111456])for(const sky of [0,1])
 assert.equal(policy.photo(low,sky),Number(low!==0)+2*sky);
const css=readFileSync(new URL('../web/style.css',import.meta.url),'utf8');
const fallback=css.match(/--earth-fallback:url\("data:image\/jpeg;base64,([A-Za-z0-9+/=]+)"\)/);
assert(fallback);
const earthAsset=(raw,sky)=>{
 let count=0;
 const result=policy.earthAsset({getPropertyValue(name){assert.equal(name,"--earth-fallback");count++;return raw;}},sky);
 assert.equal(count,1,"a single computed style observation per WOSY receipt");
 return result;
};
assert.deepEqual(earthAsset('   url("data:image/jpeg;base64,'+fallback[1]+'")\n',1),
 {effects:3,url:'data:image/jpeg;base64,'+fallback[1]});
assert.deepEqual(earthAsset("url('earth.jpg')",0),{effects:1,url:'earth.jpg'});
for(const raw of ['', '  ', 'none', 'url("")', 'earth.jpg', 'url("unfinished)']){
 assert.deepEqual(earthAsset(raw,1),{effects:2,url:''});
}
const jpeg=Buffer.from(fallback[1],'base64');
assert.equal(jpeg.length,83592);
assert.equal(createHash('sha256').update(jpeg).digest('hex'),'10e3e4dd601d150dc847d20d3d28e81ede99d02366a0c16524cd1a7adc393a98');
console.log('PASS six initial photo request states and exact legacy embedded JPEG bytes');
for(const label of ['', 'Chromium SwiftShader', 'Mesa llvmpipe', 'Mesa swrast', 'Swift Shaders','Software GPU', 'WARP', 'Microsoft Basic Render Driver','Apple M4','ANGLE NVIDIA','ſoftware']){
 const bridge=await bindFixture(wasm,label);
 const expected=label?/swiftshader|llvmpipe|swrast|software|warp|basic render driver/i.test(label)?1:2:0;
 assert.equal(bridge.renderer(label.length),expected,label);
}
assert.equal(policy.shadow(0,0),0);
assert.equal(policy.shadow(0,2049),1);
policy.shadow(1,2049);
assert.equal(policy.shadow(0,2049),0);
assert.equal(policy.epoch(6),1);
policy.epoch(5);
assert.equal(policy.epoch(6),0);
assert.equal(policy.epoch(2),0);
policy.epoch(3);
assert.equal(policy.epoch(2),1);
for(const id of [0,1,2,3,4])assert.equal(policy.material(6,id),[6,8,9,10,11][id]);
const swapAttempts=[];
const replace=(size,variant)=>{swapAttempts.push([size,variant]);return Number(swapAttempts.length!==1);};
assert.equal(policy.replaceShadow(2049,replace),0);
assert.equal(policy.replaceShadow(4096,replace),0);
assert.equal(policy.shadow(0,4096),1);
assert.equal(policy.replaceShadow(4096,replace),1);
assert.equal(policy.shadow(0,4096),0);
assert.equal(policy.replaceShadow(4096,replace),0);
assert.equal(policy.replaceShadow(4097,replace),1);
assert.deepEqual(swapAttempts,[[2048,0],[2048,0],[2048,1]]);
assert.throws(()=>policy.replaceShadow(4098,()=>{throw Error('native allocation failed');}),/native allocation failed/);
assert.equal(policy.shadow(0,4097),0);
console.log('PASS integrated renderer labels, layer layout and shadow lifecycle');

// Compare the WOSY traversal with the actual former order across every optional draw.
for(let flags=0;flags<2048;flags++)for(let facts=0;facts<16;facts++){
 const [apple,body,power,pick]=[1,2,4,8].map(bit=>Number(Boolean(facts&bit)));
 const count=policy.colorStep(-1,flags,apple,body,power,pick);
 const actual=Array.from({length:count},(_,slot)=>policy.colorStep(slot,flags,apple,body,power,pick)).filter(Boolean);
 const baseline=[1,flags&8?2:0,apple?3:0,4,flags&16?5:0,6,flags&64?7:0,8,
  (flags&128)&&power?9:0,flags&256?10:0,11,body?12:0,flags&8?13:14,pick?15:0,16,body?17:0,flags&2?18:0].filter(Boolean);
 assert.deepEqual(actual,baseline,{flags,facts});
}

for(let ink=0;ink<4;ink++){
 const count=policy.overlayStep(-1,ink);
 assert.deepEqual(Array.from({length:count},(_,slot)=>policy.overlayStep(slot,ink)).filter(Boolean),
  [1,2,ink&1?3:0,ink&2?4:0,5,6].filter(Boolean));
}

assert.equal(policy.lensValue(),1);
assert.equal(policy.lensApply(1),0);
assert.equal(policy.lensApply(1.6),1);
assert.equal(policy.lensApply(1.6),0);
assert.equal(policy.lensValue(),1.6);
assert.equal(policy.photoStatus(0),0);
assert.equal(policy.photoStatus(3),4);
assert.equal(policy.photoStatus(1),5);
assert.equal(policy.photoStatus(0),5);
// Slot 2 was the baked sky; a procedural sky has no image readiness.
assert.equal(policy.photoStatus(2),5);
assert.deepEqual([0,1,2,3].map(lane=>policy.photoSeed(3,lane)),[150,128,128,255]);

assert.deepEqual(policy.materialTiles(0),[
 [0,0,512,512,512,0,0],[512,0,512,512,512,1,0],[1024,0,512,512,512,2,0],
 [0,512,512,512,512,3,0],[512,512,512,512,512,4,0],[1024,512,512,512,512,5,0],
]);
assert.deepEqual(policy.materialTiles(1),[[0,0,512,512,512,6,0],[512,0,512,512,512,7,0]]);
assert.deepEqual(policy.materialTiles(2),[[0,0,512,512,512,8,0]]);
assert.deepEqual(policy.materialTiles(3),[[0,0,512,512,512,9,0]]);
for(const asset of [3,4])assert.deepEqual(policy.materialTiles(asset+1),
 Array.from({length:10},(_,mip)=>[0,0,512,512,512>>mip,7+asset,mip]));
for(const id of [-1,6,2147483647])assert.deepEqual(policy.materialTiles(id),[]);
assert.equal(policy.materialSeedSize(),44);
assert.equal(policy.materialShape(7,0),5);
for(const [kind,step] of [[0,4],[1,7],[2,10]]){
 assert.equal(policy.drawRecords(kind,step*120),120);
 assert.equal(policy.drawRecords(kind,step*120+1),0);
}
const cssInset=raw=>policy.cssInsets({getPropertyValue:()=>raw})[2];
for(const [str,expected] of [['',0],['bad',0],['Infinity',0],['-0',0],['  12px',12],['-.125px',-.125],
 ['+.5px',.5],['  13.25px ',13.25],['1.25e+2px',125],['1.25e-2px',.0125],['4e+px',4],['.px',0],
 ['\ufeff3.25px',3.25],['1e500px',0],['-1e500px',0]]){
 assert.equal(cssInset(str),expected,str);
}

const largeInset=cssInset('1e308px');
assert(Number.isFinite(largeInset)&&largeInset>1e307);
assert.equal(cssInset('-1e308px'),-largeInset);
const requested=[];
const insets=policy.cssInsets({getPropertyValue(name){
 requested.push(name);return {"--ink-top":" 12.5px","--ink-right":"1.125px","--ink-bottom":"18px","--ink-left":"-2px"}[name];
}});
assert.deepEqual(requested,["--ink-left","--ink-right","--ink-top","--ink-bottom"]);
assert.deepEqual(insets,[-2,1.125,12.5,18]);
console.log('PASS viewport safe-inset property selection and numeric interpretation belong to WOSY');

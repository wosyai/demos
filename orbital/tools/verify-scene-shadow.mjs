import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {bindSceneRenderPolicy} from '../web/scene-render-policy.mjs';

const wasm=readFileSync(process.env.ORBITAL_RENDER_SCENE_WASM??new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url));
const offsets=[];
const policy=await bindSceneRenderPolicy(wasm,(...args)=>offsets.push(args));
for(const detail of [false,true,false,true])policy.bias(detail);
assert.deepEqual(offsets,[[1.25,1.8],[1.1,1.3],[1.25,1.8],[1.1,1.3]]);
for(const available of [false,true])for(const stock of [false,true])
 assert.equal(policy.avatarView(available,stock),stock?2:Number(available));
assert.deepEqual([0,1,2].map(key=>[policy.zoomKey(0,key),policy.zoomKey(1,key)]),[[1,0],[1,.60],[0,1]]);
for(const [id,tags] of [[1,[0,.34,.34]],[2,[.6205,.6205,.6205]],[3,[.6205,.6205,.6205]],[4,[.62,.62,.62]],[5,[.62,.61,.61]],[6,[.62,.34,.71]]]) {
 assert.equal(policy.equipmentSurface(id,0),.0002);
 assert.deepEqual([1,2,3].map(lane=>policy.equipmentSurface(id,lane)),tags);
 assert.equal(policy.equipmentSurface(id,4),id===2||id===3?id-1:0);
}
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
assert.deepEqual(policy.earthAsset('   url("data:image/jpeg;base64,'+fallback[1]+'")\n',1),
 {effects:3,url:'data:image/jpeg;base64,'+fallback[1]});
assert.deepEqual(policy.earthAsset("url('earth.jpg')",0),{effects:1,url:'earth.jpg'});
for(const raw of ['', '  ', 'none', 'url("")', 'earth.jpg', 'url("unfinished)']){
 assert.deepEqual(policy.earthAsset(raw,1),{effects:2,url:''});
}
const jpeg=Buffer.from(fallback[1],'base64');
assert.equal(jpeg.length,83592);
assert.equal(createHash('sha256').update(jpeg).digest('hex'),'10e3e4dd601d150dc847d20d3d28e81ede99d02366a0c16524cd1a7adc393a98');
console.log('PASS six initial photo request states and exact legacy embedded JPEG bytes');
for(const label of ['', 'Chromium SwiftShader', 'Mesa llvmpipe', 'Mesa swrast', 'Swift Shaders','Software GPU', 'WARP', 'Microsoft Basic Render Driver','Apple M4','ANGLE NVIDIA','ſoftware']){
 const bridge=await bindSceneRenderPolicy(wasm,()=>{},label);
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
assert.equal(policy.material(1,4,1,512,512),0);
assert.equal(policy.material(0,0,0,1535,1024),0);
assert.equal(policy.material(1,4,1,511,512),-1);
assert.equal(policy.material(1,4,1,512,511),-1);
assert.equal(policy.material(1,4,0,0,0),0);
assert.equal(policy.material(0,0,0,1536,1024),512);
assert.equal(policy.material(1,4,1,512,512),0);
assert.equal(policy.material(0,0,1,1536,1024),512);
for(const id of [0,1,2,3,4]){
 assert.equal(policy.material(6,id),[6,8,9,10,11][id]);
 assert.equal(policy.material(1,id,0,id===0?1024:512,512),0);
 assert.equal(policy.material(1,id,1,id===0?1024:512,512),[1,2,2,3,3][id]);
 if(id===0){
  assert.equal(policy.material(1,id,1,1024,512),-2);
  policy.material(3);
  assert.equal(policy.material(1,id,1,1024,512),1);
 }
 policy.material(2,id);
 assert.equal(policy.material(1,id,1,id===0?1024:512,512),-2);
}
assert.equal(policy.material(4),31);
for(let i=0;i<6;i++){
 assert.equal(policy.material(7,i,512,3,0),i%3*512);
 assert.equal(policy.material(7,i,512,3,1),Math.floor(i/3)*512);
}
console.log('PASS integrated renderer labels, atlas defer/reject/duplicate/upload outcomes, material readiness and shadow lifecycle');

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
assert.equal(policy.photoStatus(2),7);
assert.deepEqual([0,1,2,3].map(lane=>policy.photoSeed(3,lane)),[150,128,128,255]);

assert.deepEqual(policy.materialTiles(-1),[
 [0,0,512,512,512,0,0],[512,0,512,512,512,1,0],[1024,0,512,512,512,2,0],
 [0,512,512,512,512,3,0],[512,512,512,512,512,4,0],[1024,512,512,512,512,5,0],
]);
assert.deepEqual(policy.materialTiles(0),[[0,0,512,512,512,6,0],[512,0,512,512,512,7,0]]);
assert.deepEqual(policy.materialTiles(1),[[0,0,512,512,512,8,0]]);
assert.deepEqual(policy.materialTiles(2),[[0,0,512,512,512,9,0]]);
for(const asset of [3,4])assert.deepEqual(policy.materialTiles(asset),
 Array.from({length:10},(_,mip)=>[0,0,512,512,512>>mip,7+asset,mip]));
assert.equal(policy.materialSeedSize(),44);
assert.equal(policy.materialShape(7,0),5);
for(const [kind,step] of [[0,4],[1,7],[2,10]]){
 assert.equal(policy.drawRecords(kind,step*120),120);
 assert.equal(policy.drawRecords(kind,step*120+1),0);
}
for(const [str,expected] of [['',0],['bad',0],['Infinity',0],['-0',0],['  12px',12],['-.125px',-.125],
 ['+.5px',.5],['  13.25px ',13.25],['1.25e+2px',125],['1.25e-2px',.0125],['4e+px',4],['.px',0],
 ['\ufeff3.25px',3.25],['1e500px',0],['-1e500px',0]]){
 assert.equal(policy.cssInset(str),expected,str);
}

const largeInset=policy.cssInset('1e308px');
assert(Number.isFinite(largeInset)&&largeInset>1e307);
assert.equal(policy.cssInset('-1e308px'),-largeInset);

import {isolatedMenuDocument,isolatedMenuSurface} from "./fixtures/menu-native-document.mjs";
import {preparedOpeningShaders} from './fixtures/opening-shader-fixture.mjs';
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const showSources=await preparedOpeningShaders();
const displaySources=showSources('opening_display_sources',new Map());
import assert from 'node:assert/strict';
import {createHash} from "node:crypto";
import {readFileSync} from 'node:fs';
import {createControlInkTransport} from '../web/browser-boundary.mjs';
import {createHologramLayout} from '../web/browser-boundary.mjs';
import {createVisorArtTransport} from './fixtures/visor-art-host.mjs';
import {bindVisorText,bindSceneRenderPolicy,createVisorInstrument,createVisorBoot,nativeGraphicsScope} from '../web/browser-boundary.mjs';

const bytes=readFileSync(process.env.ORBITAL_MENU_WASM??new URL('../components/menu_presentation/.wosy/artifacts/menu/dev/main/main',import.meta.url));
async function fresh(scope=nativeGraphicsScope()){
 let w;
 const controller=createControlInkTransport();
 const art=createVisorArtTransport(()=>w,controller,scope),layout=createHologramLayout(()=>w);
 w=(await WebAssembly.instantiate(bytes,{...art.imports,...controller.imports,menu_surface_view:isolatedMenuSurface(),menu_layout_view:layout.view,
  native_document:isolatedMenuDocument(),menu_view:{text(){},integer(){}},telemetry_view:{text(){},integer(){},fuel_ratio(){}}
 })).instance.exports;
 w._start();art.attach(w.memory);return {art,layout,wasm:w,scope};
}
const {art}=await fresh();
const paintLayout={route:[3,4,321.25,71.5],status:[5,7,331,94.125],alertW:152.75,alertH:46.5};
for(const [tile,logicalW,logicalH,atlasH,offsetY] of [[0,321.25,71.5,224,0],[1,331,94.125,124,224],[2,152.75,46.5,90,352]]){
 assert.deepEqual(art.tile(tile,paintLayout),{width:logicalW,height:logicalH,clearWidth:512,clearHeight:atlasH,sx:512/logicalW,sy:atlasH/logicalH});
 assert.deepEqual(art.raster(tile,3),[0,3*offsetY,1536,3*atlasH,3]);
}
assert.deepEqual(art.raster(3,2),[1024,896,0,0,2]);
for(const ratio of [0,.125,.3,1]){
 const ops=[];art.segments(9,12,94,ratio,10,0,5,1,3,0,(...v)=>ops.push(v));
 const expected=[];
 for(let i=0;i<8;i++){
  expected.push([10,0,0,0,0,1],[9+i*12,12,10,1.9,0,0]);
  const active=10*Math.min(Math.max(ratio*8-i,0),1);
  if(active>0)expected.push([3,0,0,0,0,2],[5,1,0,0,0,1],[9+i*12,12,active,1.9,0,0],[0,0,0,0,0,2]);
 }
 assert.deepEqual(ops,expected);
}
let keys={visible:false,raster:0,allocated:0,pending:new Set(),alert:false};
let seed=19;
function next(n){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return (seed>>>13)%n;}
let plans=0,uploads=0,retirements=0,reallocs=0,dropped=0;
for(let i=0;i<8192;i++){
 const op=next(4);
 const eligible=[0,1,2].filter(n=>keys.pending.has(n)&&(n!==2||keys.alert));
 if(op<=1){
  const show=Boolean(next(7)),dpr=[.8,1,1.33,2,3,4,5][next(7)],hw=[512,1024,2048,4096][next(4)];
  const changed=next(8),moved=Boolean(next(2)),alert=Boolean(next(2));
  let expect=keys.visible?8:0;
  if(!show){keys.visible=false;retirements+=Boolean(expect);}
  else{
   const r=Math.trunc(Math.min(Math.max(Math.ceil(dpr),1),4,hw/512)),resize=r!==keys.raster;
   let paint=0,changedAtLeastOne=false;
   for(let j=0;j<3;j++){
    if(resize||changed&(1<<j)){
     keys.pending.add(j);changedAtLeastOne=true;
     if(j!==2||alert)paint|=1<<j;
    }
   }
   expect=paint|((!keys.visible||moved||changedAtLeastOne)?8:0)|(resize?16:0)|(r<<8);
   Object.assign(keys,{visible:true,alert,raster:r});
  }
  assert.equal(art.cache(0,show,dpr,hw,changed,moved,alert),expect);plans++;
 }else{
  const allocate=keys.raster!==keys.allocated;
  const expected=keys.visible?8|(keys.raster<<8)|(allocate?16:0)|eligible.reduce((m,j)=>m|(1<<j),0):0;
  assert.equal(art.cache(1),expected);
  if(keys.visible){
   if(allocate&&next(3)){art.cache(2,0,0,0,16);keys.allocated=keys.raster;reallocs++;}
   for(const j of eligible){if(next(3)){art.cache(2,0,0,0,1<<j);keys.pending.delete(j);uploads++;}else dropped++;}
  }
 }
}
const live=await fresh();
for(const value of ['', '   ', '  Cooling ', String.fromCharCode(160)+'Visor'+String.fromCharCode(8232),String.fromCharCode(65279)+'x'+String.fromCharCode(12288),String.fromCharCode(133)+'X',String.fromCharCode(55296)]){
 assert.equal(live.art.text(value),value.trim());
}
for(let i=-1;i<=3;i++)assert.equal(live.art.choice(5,i),i===1||i===2?i:0);
for(const burn of [0,1])assert.equal(live.art.choice(6,burn),burn);
for(let mask=0;mask<16;mask++)for(const id of [0,1,2,3,4]){
 const [section,other,alert,ratio]=Array.from({length:4},(_,i)=>mask>>i&1);
 assert.equal(live.art.blocks(section,other,alert,id,ratio),section+2*other+4*alert+8*(id===2&&ratio));
}
const glCalls=[],sheetCalls=[],gpuRows=[],vertices=[];
const ctx=new Proxy({setTransform(...v){sheetCalls.push(v);},measureText(text){return {width:[...text].length*8};}}, {get:(o,k)=>o[k]??(()=>{})});
const gl=new Proxy({NO_ERROR:0,getError:()=>0,isContextLost:()=>false,getParameter(){return 2048;},texImage2D(...a){glCalls.push(['allocate',a[3],a[4]]);},
 texSubImage2D(...a){glCalls.push(['upload',a[2],a[3]]);},
 getUniformLocation(_program,name){return name;},drawArrays(...args){vertices.push(args);},
 uniform4fv(name,span){gpuRows.push([name,span.buffer,[...span]]);},
 uniform1fv(name,span){gpuRows.push([name,span.buffer,[...span]]);}},{get:(o,k)=>o[k]??(()=>0)});
const d=live.layout.visor(390,844,true,[0,0,0,0],false,0);
const textBytes=readFileSync(process.env.ORBITAL_VISOR_TEXT_WASM??new URL('../.wosy/artifacts/visor_text/dev/main/main',import.meta.url));
const fitText=await bindVisorText(textBytes);
const renderScene=await bindFixture(readFileSync(process.env.ORBITAL_RENDER_SCENE_WASM??new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url)),"",globalThis,{render_scene_menu:live.wasm},live.scope);
for(const [a,b] of [
 ['coolING','Cooling'],['Σ','σ'],['ΟΣ','ος'],['ΣΣ','σσ'],['ΣΣ','σς'],
 ['AΣ\u0301 ','aς\u0301'],['AΣ\u0301B','aσ\u0301b'],
 ['İ','i̇'],['𐐀','𐐨'],['Cool','Coolant'],['á','a'],['',''],[' Prompt ','prompt'],
]){
 assert.equal(fitText.samePrompt(a,b),a.toLowerCase().trim()===b.toLowerCase().trim());
}
assert.equal(fitText.samePrompt(undefined,''),false);

const instrument=createVisorInstrument(gl,()=>({p:0}),[displaySources.get(14),displaySources.get(15)],{
 fitText,art:live.art,scene:renderScene,canvasFactory:()=>({width:0,height:0,getContext:()=>ctx})
});
const report={objective:'Cooling',telemetry:{speed:null,altitude:null,fuel:null,capacity:null,oxygen:null}};
assert.equal(instrument.prepare({layout:d,report,density:1}),true);
assert.equal(instrument.render(),true);
assert.deepEqual(glCalls,[['allocate',512,448],['upload',0,0],['upload',0,224]]);
assert.deepEqual(gpuRows.map(([name,buffer,fields])=>[name,buffer===live.wasm.memory.buffer,fields.length]),
 [['zones[0]',true,24],['texCoords[0]',true,24],['motion[0]',true,6]]);
assert.equal(vertices[0][2],216);
const initial=gpuRows.map(([name,,fields])=>[name,fields]);
live.wasm.memory.grow(1);
assert.throws(()=>live.wasm.visor_gpu_spans(),/outside a submission/);
assert.equal(instrument.prepare({layout:d,report,density:1}),false);
instrument.render();assert.equal(glCalls.length,3);
assert.deepEqual(gpuRows.slice(-3).map(([name,buffer,fields])=>{assert.equal(buffer,live.wasm.memory.buffer);return [name,fields];}),initial);
assert.equal(instrument.prepare({layout:d,report:{...report,alert:'Warning',warning:{x:0,y:0,angle:0}},density:1}),true);
instrument.render();assert.deepEqual(glCalls.at(-1),['upload',0,352]);
assert.equal(instrument.prepare({layout:null}),true);assert.equal(instrument.render(),false);
assert.equal(instrument.prepare({layout:d,report,density:2}),true);
instrument.render();assert.deepEqual(glCalls.slice(-3),[['allocate',1024,896],['upload',0,0],['upload',0,448]]);
assert.equal(sheetCalls.length,6);
const emitted=[],scrims=[];
const panelCtx=new Proxy({
 fill(){scrims.push(this.fillStyle);},
 measureText(text){return {width:[...text].length};},
 fillText(text,x,y){emitted.push({text,x,y,font:this.font,ink:this.fillStyle});}
},{get:(o,k)=>o[k]??(()=>{})});
const draw=(slot,report,layout=d)=>{
 emitted.length=0;
 fitText.panel(panelCtx,live.art,slot,layout,report,330,115);
 return emitted.map(row=>({...row}));
};
const raw={state:'FREE FLOAT',speed:'0.1',fuel:'47.4',capacity:'50',oxygen:'600 s',altitude:null,fuelRatio:.948,other:''};
const compact=draw(1,{telemetry:raw});
assert.equal(scrims[0],'rgba(3,18,27,0.86)');
assert.deepEqual(compact.map(row=>row.text),['FREE FLOAT · 0.1 m/s','Propellant 47.4 / 50 m/s','O₂ 600 s']);
assert.deepEqual(compact.map(row=>row.y),d.low?[11,26,40]:[15,32,48]);
assert.deepEqual(draw(1,{zoom:'ZOOM',burn:true,telemetry:{...raw,speed:null}}).map(row=>row.text),
 ['ZOOM','Propellant 47.4 / 50 m/s','O₂ 600 s']);
assert.deepEqual(draw(1,{burn:true,telemetry:{...raw,capacity:null,altitude:'390',other:'Coast ready'}}).map(row=>row.text),
 ['THRUST','m/s','0.1','Δv','47.4','O₂','600 s','km','390','Coast ready']);
const route={section:'EVA',objective:'Reach the station',help:'  Σ  ',prompt:'σ',compact:''};
assert.deepEqual(draw(0,route).map(row=>row.text),['EVA','Reach the station','Σ']);
assert.deepEqual(draw(0,{...route,help:'A',compact:'B',prompt:'  C  '},{...d,portrait:true}).map(row=>row.text),['EVA','Reach the station','B','C']);
const recovery={section:'EVA',objective:'Recover the module',help:'Aim at the loose module, then click or tap it when in reach.',compact:'Aim and select the module.'};
assert.deepEqual(draw(0,recovery,{...d,portrait:true}).map(row=>row.text),['EVA','Recover the module','Aim and select the module.']);
assert.deepEqual(draw(0,{...route,contact:'held',prompt:'Do not show'}).map(row=>row.text),['EVA','Reach the station','Thrust sideways']);
assert.deepEqual(draw(0,{...route,contact:'recoil',prompt:'Do not show'}).map(row=>row.text),['EVA','Reach the station','Match drift']);
assert.deepEqual(draw(2,{...route,alert:'Relay impact',contact:'recoil'}),[
 {text:'Relay impact',x:10,y:23,font:'800 16.25px system-ui, sans-serif',ink:'#ffd0a1'}
]);
assert.equal(scrims.at(-1),'rgba(3,18,27,0.94)');
assert.deepEqual(draw(2,route),[]);
const profileCalls=[];
const nativePath=live.art.path;
live.art.path=(profile,w,h)=>{
 const points=nativePath(profile,w,h);
 profileCalls.push({profile,points});
 return points;
};
const silhouette=[[10,0,0],[330,0,1],[330,106,1],[321,115,1],[0,115,1],[0,10,1]];
for(const [tile,report,styles] of [[0,route,[0,1,2]],[1,{telemetry:raw},[0,3]],[2,{alert:'Relay impact'},[0,4]]]){
 profileCalls.length=0;draw(tile,report);
 assert.deepEqual(profileCalls.map(v=>v.profile),styles);
 assert.deepEqual(profileCalls[0].points,silhouette);
 for(const {points} of profileCalls)assert.deepEqual(points.map(v=>v[2]),[0,...points.slice(1).map(()=>1)]);
}
console.log('PASS 8192 cache operations and exact Canvas/WebGL command simulation',{plans,uploads,retirements,reallocs,dropped});

// Byte hashes from the earlier qualified WOSY boot wire. The production
// renderer must consume exactly those bytes straight from the menu memory.
const bootCases=[
 [196,208,0,0,"e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"],
 [320,568,0,300,"bf9225fbe81471de0f11f6b3802455b194439adfe61e2f3d25551a879532ec80"],
 [320,568,1,366,"b44e687c5a88a846da8ab19f666b2eeaceb254ffbcefd00732e9e202c63645e5"],
 [320,568,2,432,"eaa00f875df3a8928e567da8dba52f29bdca02ae33d0002dc38f34b16d9eacd1"],
 [390,844,0,300,"900bf159256c2480a600b319709805288aa9f65e301d4818e21a8f0679047bd5"],
 [390,844,1,366,"ebccc220c1f50219c6c8f1171012ef678ba765adaf9c12f7b5029e7c1840cdda"],
 [390,844,2,432,"3b7d367c2a2558beba2c51131ec91d4d6d7378fbfc2a6b3163b7c34a4438725c"],
 [1366,768,0,300,"d8051cd01eebdc616602a6c86e07a89c715927ecb2803682e0fb67a2f282c36f"],
 [1366,768,1,366,"38150b5ce137667196763ff3d1dfa056395aa21e0cba036d80f9cbde427d5a1d"],
 [1366,768,2,432,"c294d38589267b736e35add7365bfdae41ffaf493a61c0944c1db6258009481c"]
];
const bootUploads=[],bootDraws=[];
const bootGL=new Proxy({getUniformLocation(_p,name){return name;},
 bufferData(target,span,usage){
  assert(span instanceof Float32Array);
  assert.equal(span.buffer,live.wasm.memory.buffer,"the original WOSY allocation must reach WebGL");
  bootUploads.push([target,span.length,usage,createHash("sha256").update(new Uint8Array(span.buffer,span.byteOffset,span.byteLength)).digest("hex")]);
 },
 drawArrays(...args){bootDraws.push(args);}
},{get:(o,k)=>o[k]??(()=>0)});
const boot=createVisorBoot(bootGL,()=>({p:0}),[],live.art,renderScene);
for(const [width,height,n,count,sha] of bootCases){
 const safe=width===390?[6,1,32,27]:width===1366?[14,0,20,28]:[0,0,0,0];
 const boxes=live.layout.visor(width,height,width<650,safe,false,1);
 const panels=boxes?[boxes.route,boxes.status].slice(0,n):[];
 const dimensions={width,height,safe};
 if(width===390&&n===1)live.wasm.memory.grow(1);
 const uploads=bootUploads.length,draws=bootDraws.length;
 assert.equal(boot(.35,dimensions,panels),count>0);
 assert.equal(bootUploads.length,uploads+1);
 assert.deepEqual(bootUploads.at(-1),[34962,count*7,35044,sha]);
 assert.equal(boot(.85,dimensions,panels),count>0);
 assert.equal(bootUploads.length,uploads+1,"only a changed geometric shape uploads");
 assert.equal(bootDraws.length,draws+(count>0?2:0));
 if(count>0)assert.deepEqual(bootDraws.slice(-2),[[4,0,count],[4,0,count]]);
}
console.log("PASS exact boot VBO bytes, borrowed Wasm memory, reuse, memory growth, and undersized viewport retirement",bootCases.length);

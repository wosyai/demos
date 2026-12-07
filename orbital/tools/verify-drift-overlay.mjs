import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createDriftProjection as baseRenderer} from './fixtures/drift-overlay-before.mjs';
import {bindDriftPolicy,nativeWasmInterlinks,nativeResourcePort,nativeShaderSourcePort,loadNativeResources} from '../web/browser-boundary.mjs';
const root=new URL(process.env.ORBITAL_SOURCE_ROOT??'../',import.meta.url);
async function projectionShaders(view){
 const bytes=readFileSync(process.env.ORBITAL_OPENING_WASM??new URL('../components/flight_session/.wosy/artifacts/shell/dev/main/main',import.meta.url));
 const compiled=new WebAssembly.Module(bytes),imports=Object.create(null);
 for(const {module,name,kind} of WebAssembly.Module.imports(compiled)){
  if(kind!=="function")throw new Error("Unexpected imported resource");
  (imports[module]??=Object.create(null))[name]=()=>{throw new Error("Unrelated projection shader proof import");};
 }
 const port=nativeResourcePort(),shaders=nativeShaderSourcePort();
 Object.assign(imports,port.imports,shaders.imports);
 const wasm=new WebAssembly.Instance(compiled,imports).exports,memory=wasm.memory;
 port.attach(memory);shaders.attach(memory);assert.equal(wasm.main(),0);
 const resources=new Map();
 await loadNativeResources(slot=>port.name(wasm.opening_asset_name,slot),wasm.opening_shader_load,
  name=>readFileSync(new URL(name,root),"utf8"),(slot,source)=>resources.set(slot,source));
 resources.set(18,view);
 const produced=shaders.produce(resources,new Map(),wasm.opening_projection_sources);
 return [produced.get(2),produced.get(3)];
}
const bytes=readFileSync(process.env.ORBITAL_DRIFT_WASM??new URL('../.wosy/artifacts/drift/dev/main/main',import.meta.url));
function trace(){
 const state={calls:[],shader:[]};
 const bind=()=>{state.calls.push(['bind']);};
 const gl=new Proxy({createVertexArray:()=>true,getUniformLocation:(p,k)=>k,POINTS:0,BLEND:3042,SRC_ALPHA:770,ONE_MINUS_SRC_ALPHA:771},{
  get(t,k){return t[k]??((...a)=>state.calls.push([k,...a]));}
 });
 const program=(...shader)=>{state.shader=shader;return {p:1};};
 state.gl=gl;state.program=program;state.view="// shared camera GLSL";
 state.bind=bind;
 return state;
}
export async function compareDrift(engine){
 let saved,deadline=0,horizon=0,oldSamples=0,newSamples=0;
 const a=trace(),b=trace();
 a.draw=baseRenderer(a.gl,a.program,a.view);
 const wrapper={scan_value:engine.scan_value,drift_horizon(){newSamples++;return engine.drift_horizon();}};
 const module=new WebAssembly.Module(bytes);
 const links=nativeWasmInterlinks(module,[["drift_scene",17]],new Map([[17,wrapper]]));
 const policy=await bindDriftPolicy(module,links,b.gl,b.program,...await projectionShaders(b.view));
 assert.deepEqual(a.shader,b.shader,"shader source parity");
 function clear(){saved=null;deadline=0;horizon=0;policy.clear();}
 function step({active=true,playing=true,station=true,hidden=false,mode=0,tracked=0,now=0,raster=1,frame,clip=[1.02,.1]}){
  a.calls.length=0;b.calls.length=0;
  if(active&&playing&&station&&!hidden){
   if(mode===0&&Math.hypot(frame[5],frame[6],frame[7])>=.08){
    if(!saved||now>=deadline||Math.hypot(frame[5]-saved[5],frame[6]-saved[6],frame[7]-saved[7])>.20){
     oldSamples++;horizon=engine.drift_horizon();saved=Float32Array.from(frame);deadline=now+72;
    }
    a.draw(a.bind,clip,saved,horizon,raster);
   }else{saved=null;deadline=0;horizon=0;}
   if(tracked>0){
    const target=new Float32Array(8);
    for(let i=0;i<3;i++){
     target[i]=engine.scan_value(tracked,5+i);
     target[5+i]=engine.scan_value(tracked,8+i);
    }
    a.draw(a.bind,clip,target,engine.scan_value(tracked,11),raster,true);
   }
  }else{saved=null;deadline=0;horizon=0;}
  policy.step(b.bind,clip,raster,active,playing,station,hidden,mode,tracked,now,frame);
  assert.deepEqual(b.calls,a.calls,'GL uniforms and point emissions');
  assert.equal(newSamples,oldSamples,'sample count');
  const get=(u)=>b.calls.filter(row=>row[1]===u);
  return {samples:newSamples,origin:get('origin').map(p=>p.slice(2)),colors:get('tint').map(p=>p.slice(2)),type:get('contact').map(p=>p[2]),dots:get('dotCount').map(p=>p[2])};
 }
 return {clear,step};
}
export function motion(x=0,y=0,z=0,vx=1,vy=0,vz=0){
 return Float32Array.from([x,y,z,0,0,vx,vy,vz]);
}
if(process.argv[1]===new URL(import.meta.url).pathname){
 let h=Math.fround(-1.0),target=[0,0,0,0,0,1.242445,4.22222,5.12121,.5,0,0,-.246];
 const engine={drift_horizon:()=>h,scan_value:(i,j)=>target[j]};
 const {clear,step}=await compareDrift(engine);
 let a=step({frame:motion(1,2,3),tracked:4});assert.deepEqual(a.origin[0],[1,2,3]);
 assert.deepEqual(a.colors,[[.48,.90,1],[1,.74,.38]]);
 assert.deepEqual(a.type,[1,1]);assert.deepEqual(a.dots,[3,0]);
 for(const [time,x,raster] of [[1,5,2],[24,11,3],[71.999,30,1]]){
  a=step({frame:motion(x,2,3),now:time,raster});assert.deepEqual(a.origin,[[1,2,3]]);assert.equal(a.samples,1);
 }
 h=Math.fround(1.3);a=step({frame:motion(30,2,3),now:72});assert.deepEqual(a.origin,[[30,2,3]]);assert.equal(a.samples,2);
 a=step({frame:motion(31,2,3,1.19),now:73});assert.deepEqual(a.origin,[[30,2,3]]);
 a=step({frame:motion(32,2,3,1.201),now:74});assert.equal(a.samples,3);
 for(const disable of [{active:false},{playing:false},{hidden:true},{station:false},{mode:2},{mode:1}]){
  const held=step({frame:motion(33,2,3),now:75,...disable});assert.deepEqual(held.origin,[]);
  const resumed=step({frame:motion(33,2,3),now:76});assert.equal(resumed.samples,held.samples+1);
 }
 const held=step({frame:motion(33,2,3,0.07),tracked:2,mode:2,now:77});
 assert.equal(held.origin.length,1);assert.deepEqual(held.colors,[[1,.74,.38]]);
 for(const v of [0,.025,.07999,.08,.08001,.31,.999999,3,5]){
  for(const i of [-Infinity,Infinity,NaN,0,-.001,.20,.324999,.325,.3250001,-.325,-3.2,3.075,3.2,999]){
   clear();h=Math.fround(i);target[11]=i;
   step({frame:motion(12.2,4.1,3.6,v,v/5,v/7),tracked:2});
  }
 }
 let lcg=9855;
 const rng=()=>((lcg=(Math.imul(lcg,1664525)+1013904223)>>>0)/2**32);
 for(let i=0;i<4000;i++){
  h=Math.fround((rng()-.5)*6.4);target[11]=(rng()-.5)*6.4;
  const velocity=[rng()-.5,rng()-.5,rng()-.5];
  if(i%13===0)clear();
  step({frame:motion(rng(),rng(),rng(),...velocity),now:i*13,tracked:i%4});
 }
 console.log('PASS exact GL calls for signed horizons, cache/TTL/delta, held/zoom/hidden/reentry/empty, split colors, 4,000 seeded frames');
}

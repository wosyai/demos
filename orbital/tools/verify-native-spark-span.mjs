import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindRelayParts,bindSceneRenderPolicy,nativeGraphicsScope,nativeWebGLPort,nativeWasmInterlinks} from "../web/browser-boundary.mjs";
const [relayFile,renderFile]=process.argv.slice(2);
const moduleFor=file=>new WebAssembly.Module(readFileSync(file));
const Relay=moduleFor(relayFile),Render=moduleFor(renderFile),scope=nativeGraphicsScope();
assert(!WebAssembly.Module.imports(Relay).some(entry=>entry.name==="spark_packet"));
const fakeProducer=module=>Object.fromEntries(WebAssembly.Module.imports(module).map(entry=>[entry.name,()=>0]));
let visible=false,frame=0;
const expectLane=n=>Math.sin(frame*971+n*0.37)*0.731+Math.cos(frame*5.4+n);
const engine={...fakeProducer(Relay),...fakeProducer(Render),relay_effects(i){
 if(i===11)return +visible;
 if(i===13)return (frame%29)/28;
 return expectLane(i-14);
}};
const receiver=await bindRelayParts(Relay,nativeWasmInterlinks(Relay,[["relay_parts_scene",0],["earth_residency_scene",0]],
 new Map([[0,engine]])),scope);
const render=await bindSceneRenderPolicy(Render,"",globalThis,nativeWasmInterlinks(Render,
 [["render_scene_engine",0],["render_scene_cargo",11],["render_scene_parts",15]],
 new Map([[0,engine],[11,receiver.exports],[15,engine]])),scope);
const events=[];
let nativeView;
const gl=new Proxy({
 CULL_FACE:2884,DEPTH_WRITEMASK:2930,drawingBufferWidth:1200,drawingBufferHeight:600,canvas:{clientWidth:800},
 getUniformLocation(_program,name){return name;},
 isEnabled(){return true;},getParameter(){return true;},
 uniform3fv(loc,v){nativeView=v;events.push(["uniform3fv",loc,Array.from(v)]);}
},{get(o,key){return key in o?o[key]:(...args)=>events.push([key,...args]);}});
const oldPoints=new Float32Array(60), depth=[1.002,.1];
const oldPort=nativeWebGLPort(gl,42,[],[61,oldPoints]),nativePort=nativeWebGLPort(gl,42,[],[61]);
render.withNativePort(oldPort,render.effectLocations,4);
render.withNativePort(nativePort,render.effectLocations,4);
events.length=0;
let drawn=0,hidden=0;
for(frame=0;frame<360;frame++){
 visible=frame%4!==0;
 if(frame%70===69)receiver.exports.memory.grow(1);
 receiver.updateEphemera(true,true,1,2);
 if(!visible){
  render.withNativePort(nativePort,render.sparksObserved,render.sparkCount(),...depth);
  assert.deepEqual(events,[]);hidden++;
  continue;
 }
 oldPoints.set(Float32Array.from({length:60},(_,i)=>expectLane(i)));
 render.withNumericRecord([(frame%29)/28,...depth],render.withNativePort,oldPort,render.effectFrame,4,17,3);
 const old=events.splice(0);
 assert.equal(nativeView,oldPoints);
 render.withNativePort(nativePort,render.sparksObserved,render.sparkCount(),...depth);
 assert.deepEqual(events.splice(0),old);
 assert.equal(nativeView.buffer,receiver.exports.memory.buffer,"no browser copy of native spark knots");
 assert.equal(nativeView.length,60);
 assert(old.some(row=>row[0]==="drawArrays"));
 drawn++;
}
assert.throws(()=>receiver.exports.relay_spark_render(2),/outside a submission/);
console.log("PASS zero-copy cross-module spark uniforms, "+drawn+" exact draw stacks, "+hidden+" hidden frames, and scoped memory growth/restoration");

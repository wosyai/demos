import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindRelayParts,bindSceneRenderPolicy,nativeEffectGraphics,nativeGraphicsScope,nativeWebGLPort,nativeWasmInterlinks} from "../web/browser-boundary.mjs";
const [relayFile,renderFile]=process.argv.slice(2);
const moduleFor=file=>new WebAssembly.Module(readFileSync(file));
const Relay=moduleFor(relayFile),Render=moduleFor(renderFile),scope=nativeGraphicsScope();
assert(!WebAssembly.Module.imports(Relay).some(entry=>entry.name==="spark_packet"));
const fakeProducer=module=>Object.fromEntries(WebAssembly.Module.imports(module).map(entry=>[entry.name,()=>0]));
let visible=false,frame=0;
const expectLane=n=>Math.sin(frame*971+n*0.37)*0.731+Math.cos(frame*5.4+n);
const engine={...fakeProducer(Relay),...fakeProducer(Render),flight_record_value:i=>i===15?1:0,kit_status:()=>2,
 debris_pose(i){return [51,1,2,3,1,0,0,0,1,0,.21][i]??0;},
 relay_part_descriptor(slot,i){return (slot===1?[1,52,4,5,6,.4,.13,1]:[2,53,7,8,9,.7,-3.02,0])[i];},
 field_debris_count(){return 2;},
 scan_value(slot,lane){return +(slot===8&&lane===4);},
 field_debris(i,lane){return [54+i*13,10+i,11,12,0,0,-1,0,1,0,.23][lane]??0;},
 field_ready(i){return +(i===8001);},
 relay_effects(i){
 if(i===11)return +visible;
 if(i===13)return (frame%29)/28;
 return expectLane(i-14);
}};
const receiver=await bindRelayParts(Relay,nativeWasmInterlinks(Relay,[["relay_parts_scene",0],["earth_residency_scene",0]],
 new Map([[0,engine]])),scope);
const render=await bindSceneRenderPolicy(Render,"",globalThis,nativeWasmInterlinks(Render,
 [["render_scene_engine",0],["render_scene_cargo",11],["render_scene_parts",15],["render_scene_pointer",7],["render_scene_menu",3]],
 new Map([[0,engine],[3,engine],[11,receiver.exports],[15,engine],[7,engine]])),scope);
const events=[];
let nativeView,nativeMatrix;
const gl=new Proxy({
 CULL_FACE:2884,DEPTH_WRITEMASK:2930,drawingBufferWidth:1200,drawingBufferHeight:600,canvas:{clientWidth:800},
 getUniformLocation(_program,name){return name;},
 isEnabled(){return true;},getParameter(){return true;},
 uniform3fv(loc,v){nativeView=v;events.push(["uniform3fv",loc,Array.from(v)]);},
 uniformMatrix3fv(loc,transpose,v){nativeMatrix=v;events.push(["uniformMatrix3fv",loc,transpose,Array.from(v)]);}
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
 receiver.updateEphemera(true,true);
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
// Replay exact emitted opaque rows through the previous raw uniforms and
// through the new indexed binding (hardware resource selection only).
const positions=new Float32Array(9),meshResources=[];
const manual=nativeWebGLPort(gl,42,[],meshResources);
render.withNativePort(manual,render.effectLocations,3);
const effects=nativeEffectGraphics(gl,()=>({p:42}),{create:()=>({p:42})},render);
const meshLookup=new Map([51,52,53,54,67].map((id,i)=>[id,{vao:id,count:i*3+3}]));
const native=effects.indexed(3,meshLookup,render.debrisObserved);
const sun=[.48,.35,.8];
let matrixCount=0;
receiver.packet(1,0,1,[]);
for(const [mode,field,playing,expected] of [[0,0,0,[51]],[1,0,0,[52,53]],[1,1,0,[52,53,54,67]],[1,1,1,[52,53,54]]]){
 const rows=[];
 receiver.drawDebris((...args)=>rows.push(args),mode,field,playing);
 assert.deepEqual(rows.map(row=>row[0]),expected);
 events.length=0;
 for(const [id,x,y,z,reach,radius,...axis] of rows){
  const mesh=meshLookup.get(id);
  positions.set(axis);meshResources[0]=mesh.vao;meshResources[1]=positions;
  render.withNumericRecord([x,y,z,reach,radius,...sun,...depth],render.withNativePort,manual,render.effectFrame,3,mesh.count,10);
 }
 const earlier=events.splice(0);
 native(()=>{},receiver.drawDebris,[...sun,...depth],mode,field,playing);
 assert.deepEqual(events.splice(0),earlier);
 assert.notEqual(nativeMatrix,positions);
 assert.equal(nativeMatrix.length,9);matrixCount+=rows.length;
}
assert.equal(matrixCount,10);
console.log("PASS indexed debris submits exact matrices and ordered hardware meshes through ten live draw paths");

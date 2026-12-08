import {bindApolloDiagnostics} from "./apollo-diagnostics.mjs";
import {bindApolloHandPolicy as bindApollo,bindRelayParts as bindRelay,bindAudio as bindSound,nativeWasmInterlinks} from '../../web/browser-boundary.mjs';

function scenarioLinks(bytes,engine,namespaces) {
 const module=bytes instanceof WebAssembly.Module?bytes:new WebAssembly.Module(bytes);
 // These fixtures provide test-double exports, never browser application policy.
 const exports=Object.fromEntries(WebAssembly.Module.imports(module)
  .filter(({module:namespace})=>namespaces.includes(namespace))
  .map(({name})=>[name,engine[name]??(()=>{throw new Error(`Unexpected scene callback: ${name}`);})]));
 const links=nativeWasmInterlinks(module,namespaces.map(name=>[name,17]),new Map([[17,exports]]));
 return [module,links];
}

export async function bindApolloHandPolicy(engine,bytes) {
 const [module,links]=scenarioLinks(bytes,engine,['apollo_hand_scene']);
 const live=await bindApollo(module,links);
 let probes;
 const resolve=()=>probes??=bindApolloDiagnostics(module,links);
 const expose=(port,select)=>new Proxy(port,{get(target,key,receiver){
  if(Reflect.has(target,key)||typeof key!=="string"||key==="then")return Reflect.get(target,key,receiver);
  return select(resolve())[key];
 }});
 live.arm=expose(live.arm,diagnostics=>diagnostics.arm);
 live.suitPass=expose(live.suitPass,diagnostics=>diagnostics.suitPass);
 return expose(live,diagnostics=>diagnostics);
}

export function namedDebrisFixture(port,rows=[]){
 rows.length=0;
 const occupied=[1,2].filter(slot=>port.exports.relay_debris_phase(slot)>0);
 port.drawDebris((id,x,y,z,reach,radius,...axes)=>{
  const slot=occupied.shift();
  rows.push({slot,phase:port.exports.relay_debris_phase(slot),id,center:[x,y,z],radius,axes:Float32Array.from(axes),reachable:!!reach});
 },1,0,0);
 return rows;
}
export function cargoFixture(port){
 const lane=port.exports.cargo_render_value;
 return {position:Float64Array.from([0,1,2],lane),axis:Float64Array.from([3,4,5],lane),
  spin:lane(6),glow:lane(7),fill:lane(8),located:lane(9),ready:lane(10),
  scan:lane(11),near:lane(12),phase:lane(13),door:lane(14)};
}
export async function bindRelayParts(engine,bytes) {
 let viewport;
 const record=new Proxy(Object.create(null),{get(_target,key){
  return key==="visual_record_value"?(index=>viewport?viewport[index]:engine.visual_record_value(index)):engine[key];
 }});
 const port=await bindRelay(...scenarioLinks(bytes,record,['relay_parts_scene','earth_residency_scene']));
 const {appleFrame,prepareCargo,packet}=port,poses=[];
 const withView=(camera,produce,...args)=>{
  const previous=viewport;
  viewport=new Float64Array(64);
  viewport.set(camera.eye,38);
  if(camera.optics)viewport.set(camera.optics,44);
  if(camera.roll)viewport.set(camera.roll,46);
  if(camera.basis)viewport.set(camera.basis,54);
  try{return produce(...args);}finally{viewport=previous;}
 };
 Object.defineProperty(port,"cargo",{get(){return cargoFixture(port);}});
 return Object.assign(port,{poses,
  appleFrame(asset,age,radius,camera){return !!withView(camera,appleFrame,asset,age,radius,1);},
  prepareCargo(station,asset,playing,eye){return withView({eye},prepareCargo,station,asset,playing);},
  packet(visible,camera,scan,rows){
   const dirty=withView(camera,packet,visible,scan,1,rows);
   if(dirty)namedDebrisFixture(port,poses);
   return dirty;
  },
  waypoint(...args){
   port.exports.relay_waypoint(...args);
   return Array.from({length:4},(_,lane)=>port.exports.relay_waypoint_value(lane));
  }
 });
}

export function bindAudio({module,engine,...configuration}) {
 const [compiled,links]=scenarioLinks(module,engine(),['scene']);
 return bindSound({module:compiled,links,...configuration});
}

export function bindProductionApolloHandPolicy(engine,bytes) {
 return bindApollo(...scenarioLinks(bytes,engine,['apollo_hand_scene']));
}

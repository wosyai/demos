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

export async function bindRelayParts(engine,bytes) {
 const port=await bindRelay(...scenarioLinks(bytes,engine,['relay_parts_scene','earth_residency_scene']));
 return Object.assign(port,{waypoint(...args){
  port.exports.relay_waypoint(...args);
  return Array.from({length:4},(_,lane)=>port.exports.relay_waypoint_value(lane));
 }});
}

export function bindAudio({module,engine,...configuration}) {
 const [compiled,links]=scenarioLinks(module,engine(),['scene']);
 return bindSound({module:compiled,links,...configuration});
}

export function bindProductionApolloHandPolicy(engine,bytes) {
 return bindApollo(...scenarioLinks(bytes,engine,['apollo_hand_scene']));
}

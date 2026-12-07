import {bindApolloHandPolicy as bindApollo,bindRelayParts as bindRelay,nativeWasmInterlinks} from '../../web/browser-boundary.mjs';

function scenarioLinks(bytes,engine,namespaces) {
 const module=new WebAssembly.Module(bytes);
 // These fixtures provide test-double exports, never browser application policy.
 const exports=Object.fromEntries(WebAssembly.Module.imports(module)
  .filter(({module:namespace})=>namespaces.includes(namespace))
  .map(({name})=>[name,engine[name]??(()=>{throw new Error(`Unexpected scene callback: ${name}`);})]));
 const links=nativeWasmInterlinks(module,namespaces.map(name=>[name,17]),new Map([[17,exports]]));
 return [module,links];
}

export function bindApolloHandPolicy(engine,bytes) {
 return bindApollo(...scenarioLinks(bytes,engine,['apollo_hand_scene']));
}

export function bindRelayParts(engine,bytes) {
 return bindRelay(...scenarioLinks(bytes,engine,['relay_parts_scene','earth_residency_scene']));
}

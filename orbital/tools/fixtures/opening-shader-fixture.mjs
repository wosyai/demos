import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {nativeResourcePort,nativeShaderSourcePort,loadNativeResources} from '../../web/browser-boundary.mjs';

export async function preparedOpeningShaders({
 root=new URL(process.env.ORBITAL_SOURCE_ROOT??'../../',import.meta.url),
 artifact=process.env.ORBITAL_OPENING_WASM??new URL('../../components/flight_session/.wosy/artifacts/shell/dev/main/main',import.meta.url),
 overrides=new Map()
}={}){
 const compiled=new WebAssembly.Module(readFileSync(artifact)),imports=Object.create(null);
 for(const {module,name,kind} of WebAssembly.Module.imports(compiled)){
  if(kind!=="function")throw new Error("Unexpected imported opening fixture resource");
  (imports[module]??=Object.create(null))[name]=()=>{throw new Error("Unrelated opening shader proof import");};
 }
 const port=nativeResourcePort(),shaders=nativeShaderSourcePort();
 Object.assign(imports,port.imports,shaders.imports);
 const wasm=new WebAssembly.Instance(compiled,imports).exports;
 port.attach(wasm.memory);shaders.attach(wasm.memory);assert.equal(wasm.main(),0);
 const resources=new Map();
 await loadNativeResources(slot=>{
  const name=port.name(wasm.opening_asset_name,slot);
  if(!/^web\/shaders\/[A-Za-z0-9_.-]+\.glsl$/.test(name))throw new TypeError("Non-shader fixture resource");
  return name;
 },wasm.opening_shader_load,name=>readFileSync(new URL(name,root),"utf8"),
 (slot,source)=>resources.set(slot,overrides.has(slot)?overrides.get(slot):source));
 return Object.assign((name,packets,...args)=>shaders.produce(resources,packets,wasm[name],...args),{wasm});
}

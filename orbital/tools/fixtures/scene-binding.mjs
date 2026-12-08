// Synthetic provider is deliberately not part of the runtime browser ABI.
export async function bindSceneFixture(bind,source,label="",environment=globalThis){
 const module=source instanceof WebAssembly.Module?source:await WebAssembly.compile(source);
 return bind(module,label,environment,{render_scene_engine:Object.fromEntries(WebAssembly.Module.imports(module)
  .filter(entry=>entry.module==="render_scene_engine").map(({name})=>[name,()=>{
   throw Error("The isolated test has no Engine presentation fixture: "+name);
  }]))});
}

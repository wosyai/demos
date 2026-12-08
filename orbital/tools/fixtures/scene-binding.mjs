// Synthetic provider is deliberately not part of the runtime browser ABI.
export async function bindSceneFixture(bind,source,label="",environment=globalThis,overrides={},scope){
 const module=source instanceof WebAssembly.Module?source:await WebAssembly.compile(source);
 const links={};
 for(const {module:namespace,name} of WebAssembly.Module.imports(module))if(namespace.startsWith("render_scene_")&&namespace!=="render_scene_browser")
  (links[namespace]??={})[name]=()=>{throw Error("The isolated test has no linked fixture: "+name);};
 return bind(module,label,environment,{...links,...overrides},scope);
}

// Synthetic provider is deliberately not part of the runtime browser ABI.
export async function bindSceneFixture(bind,source,label="",environment=globalThis){
 const module=source instanceof WebAssembly.Module?source:await WebAssembly.compile(source);
 return bind(module,label,environment,{render_scene_engine:{visual_record_value(){
  throw Error("The isolated test has no Engine presentation fixture");
 }}});
}

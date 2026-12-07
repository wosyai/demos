import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";
const module=new WebAssembly.Module(readFileSync(process.argv[2]));
function instance(){
 const registered=[],calls=[];
 const port=nativeDocument({documentElement:{},defaultView:{addEventListener(...args){registered.push(args);}}});
 const hooks={...port.imports,mission_browser:{effect(op){calls.push(["effect",op]);}},native_numeric_record:{number_at(){throw new Error("Unexpected native observation");},present(){return 0;}},mission_scene:{
  interface_actions:()=>16,interception_guidance:()=>5,debris_control(op){calls.push(["debris",op]);return 1;}
 }};
 for(const {module:ns,name} of WebAssembly.Module.imports(module))(hooks[ns]??={})[name]??=()=>0;
 const wasm=new WebAssembly.Instance(module,hooks).exports;
 port.attach(wasm.memory);wasm._start();
 return {port,wasm,registered,calls};
}
for(const acquire of [false,true])for(const live of [0,1])for(const deck of [0,1]) {
 const reference=instance(),candidate=instance();
 const initial=app=>[app.wasm.mission_hud_touch(1,1,0,0),app.wasm.mission_hud_touch(1,1,1,0)];
 for(const side of [reference,candidate]){
  if(acquire)assert.equal(side.wasm.mission_touch_dispatch(0,0,73,1,1,initial(side)[0],1),1);
  side.calls.length=0;
 }
 const args=[live,deck,...initial(reference),1];
 reference.wasm.mission_keyboard_blur();
 for(let i=0;i<2;i++)reference.wasm.mission_touch_run(3,i,0,live,deck,args[2+i],1);
 candidate.port.registerEvents((slot,op,event)=>{
  assert.deepEqual([slot,op,event.type],[0,0,"blur"]);candidate.wasm.mission_input_blur(...args);
 },candidate.wasm.mission_blur_binding);
 assert.equal(candidate.registered.length,1);
 assert.equal(candidate.registered[0][0],"blur");
 candidate.registered[0][1]({type:"blur"});
 assert.deepEqual(candidate.calls,reference.calls,{acquire,live,deck});
 assert.equal(candidate.wasm.mission_hud_capture(5,0,0,0,0,0,0),0);
}
console.log("PASS WOSY authors blur registration, keyboard reset and ordered owned touch releases");

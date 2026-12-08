import {bindPointerIntent as nativeReceiver} from "../../web/browser-boundary.mjs";
// Historic numeric effects are fixture observations only. Production uses
// the engine's actual WebAssembly exports for all three calls.
export async function bindPointerIntent(bytes,camera,look,stick,useRay,view,pickPoint=()=>{},
 eventOutput=()=>{throw Error("Unexpected test input effect");},
 requestLock=()=>{throw Error("Unexpected test pointer-lock request");}){
 const module=bytes instanceof WebAssembly.Module?bytes:await WebAssembly.compile(bytes);
 return nativeReceiver(module,camera,look,stick,{pointer_runtime:{
  input_key_at(slot,held,at){eventOutput(3,slot,held,at);},
  network_release(){eventOutput(6,0,0,0);},
  world_use_ray:useRay,
 }},view,pickPoint,eventOutput,requestLock);
}

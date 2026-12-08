import {bindPointerIntent as nativeReceiver} from "../../web/browser-boundary.mjs";
// Historic numeric effects are fixture observations only. Production uses
// the engine's actual WebAssembly exports for all three calls.
export async function bindPointerIntent(bytes,camera,look,stick,useRay,view,pickPoint=()=>{},
 eventOutput=()=>{throw Error("Unexpected test input effect");},
 requestLock=()=>{throw Error("Unexpected test pointer-lock request");}){
 const module=bytes instanceof WebAssembly.Module?bytes:await WebAssembly.compile(bytes);
 let openingPose;
 return nativeReceiver(module,camera,stick,{pointer_runtime:{
  visual_record_value:()=>0,camera_mode:()=>0,interface_lens:()=>1,
  input_key_at(slot,held,at){eventOutput(3,slot,held,at);},
  network_release(){eventOutput(6,0,0,0);},
  tick(_dt,_keys,x,y){openingPose=[x,y];},
  input_pointer_at:look,
  input_release_at(){},
  world_use_ray:useRay,
 }},view,pickPoint,(slot,command,value,at)=>{
  if(slot!==19){eventOutput(slot,command,value,at);return;}
  if(!openingPose)throw Error("Expected native opening pose before repaint");
  const [x,y]=openingPose;openingPose=null;look(x,y,2,at);
 },requestLock);
}

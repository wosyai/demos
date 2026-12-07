import {createFlightTraceTransport as nativeTrace} from '../../web/browser-boundary.mjs';

export function createFlightTraceTransport(session,frame,hooks={},query){
 const trace=nativeTrace(session,frame,hooks,query);
 const require=(name,args)=>{
  if(typeof hooks[name]!=="function")throw Error("Unexpected engine call in flight fixture: "+name);
  return hooks[name](...args);
 };
 const receipt=(kind,...data)=>hooks.lifecycleEffect?.(kind,...Array.from({length:4},(_,i)=>data[i]??0));
 trace.imports.flight_runtime={
  frame_input_alpha:(...fields)=>require("inputFrame",fields),
  interface_command(code){
   if(code===3||code===5)return require("panelCommand",[code]);
   receipt(session()?.flight_activity(6)?46:20,code);return 0;
  },
  select_deck:deck=>receipt(1,deck),
  tick:(...fields)=>receipt(2,...fields),
  frame_enter_exercise:(...fields)=>receipt(11,...fields),
  opening_attitude:portrait=>receipt(18,portrait),
  input_advance:(...fields)=>{receipt(29,...fields);return 0;},
  hud_view:()=>{receipt(33);return 0;},
  select_arm:arm=>receipt(35,arm),
  celestial_profile:()=>receipt(38),
  material_profile:()=>receipt(39),
  interface_pause_back:(...fields)=>require("panelBack",fields),
  camera_pause_toggle:(...fields)=>require("cameraToggle",fields),
  camera_gesture_effects:(...fields)=>require("cameraGesture",fields),
 };
 return trace;
}

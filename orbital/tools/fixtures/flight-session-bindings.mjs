import {createFlightTraceTransport as nativeTrace} from '../../web/browser-boundary.mjs';

export function createFlightTraceTransport(session,frame,hooks={},query){
 const trace=nativeTrace(session,frame,hooks,query);
 const require=(name,args)=>{
  if(typeof hooks[name]!=="function")throw Error("Unexpected engine call in flight fixture: "+name);
  return hooks[name](...args);
 };
 trace.imports.flight_runtime={
  frame_input_alpha:(...fields)=>require("inputFrame",fields),
  interface_command:(...fields)=>require("panelCommand",fields),
  interface_pause_back:(...fields)=>require("panelBack",fields),
  camera_pause_toggle:(...fields)=>require("cameraToggle",fields),
  camera_gesture_effects:(...fields)=>require("cameraGesture",fields),
 };
 return trace;
}

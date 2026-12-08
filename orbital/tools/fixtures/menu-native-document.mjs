// Rendering-only tests do not drive the native keyboard or register page
// events. Link the same port for those imports so changes in the native ABI
// cannot be hidden behind test-only no-op implementations.
import {nativeDocument} from "../../web/browser-boundary.mjs";
export function isolatedMenuDocument(){
 return {...nativeDocument({documentElement:{}}).imports.native_document,
  text(){},has_attribute(){return 1;},erase_attribute(){},set_attribute(){},
  hidden(){},disabled(){},aria(){},class_toggle(){},focus_matches(){return 0;},
  stage_text(){},stage_integer(){},present_text(){},select_node(){}
 };
}

// Some narrowly focused tests do not ask for a DOM composition. Fail loudly if
// their isolated link ever becomes responsible for a real presentation.
export function isolatedMenuSurface(){
 const unexpected=()=>{throw Error("This isolated test did not provide a live DOM surface");};
 return {select_row:unexpected,node_field:unexpected,motion_field:unexpected,position:unexpected,panel:unexpected,row:unexpected,text:unexpected};
}

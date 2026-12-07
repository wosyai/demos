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

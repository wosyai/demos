import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";
const effects=[];let secondary=0;
const port=nativeDocument({documentElement:{}});
const module=new WebAssembly.Module(readFileSync(process.argv[2]));
const imports={...port.imports,native_numeric_record:{number_at(){throw new Error("Unexpected native observation");},present(){return 0;}},mission_scene:{
 debris_pose:()=>1,interface_actions:()=>8,
 debris_control(i){effects.push(["debris",i]);},
 secondary_input(...args){effects.push(["secondary",...args]);return secondary;},
},mission_browser:{effect:i=>effects.push(i)}};
for(const {module:space,name} of WebAssembly.Module.imports(module))(imports[space]??={})[name]??=()=>0;
const app=new WebAssembly.Instance(module,imports).exports;
port.attach(app.memory);app._start();
const run=(intent,down,live,ready,expected)=>{
 port.observeEvent({preventDefault(){effects.push("default");}},app.mission_keyboard_dispatch,intent,down,live,ready,1,1,0);
 assert.deepEqual(effects.splice(0),expected);
};
run(0,1,1,1,[]);
run(4,1,0,1,[]);
run(4,1,1,0,[0,1,2,3,"default"]);
run(4,1,1,1,[["debris",4],1,2,3,"default"]);
run(2,0,0,1,[["debris",2],1,2,3]);
secondary=8;run(6,1,1,1,[["secondary",2,1,1,0,0],"default"]);
secondary=5;run(6,1,1,1,[["secondary",2,1,1,0,0],4,5,1,3]);
secondary=13;run(6,1,1,1,[["secondary",2,1,1,0,0],"default",4,5,1,3]);
assert.equal(app.mission_secondary_receipt(0,1,1,0,0,0),5);
assert.deepEqual(effects.splice(0),[["secondary",0,1,1,0,0]],"a HUD query must not schedule another HUD refresh");
assert.equal(app.mission_secondary_receipt(1,1,1,0,71,0),5);
assert.deepEqual(effects.splice(0),[["secondary",1,1,1,0,71],4,5,1,3]);
secondary=0;
assert.equal(app.mission_secondary_receipt(1,1,1,0,71,0),0);
assert.deepEqual(effects.splice(0),[["secondary",1,1,1,0,71]],"a stale clicked receipt does not update the browser");

app.mission_keyboard_blur();
assert.deepEqual(effects.splice(0),[["debris",2],1,2,3]);
const touch=app.mission_hud_touch(1,1,0,0);
const click=ready=>port.observeEvent({stopPropagation(){effects.push("stop");}},
 app.mission_touch_run,2,0,33,1,1,touch,ready);
click(0);assert.deepEqual(effects.splice(0),["stop",0,1,2,3]);
click(1);assert.deepEqual(effects.splice(0),[["debris",4],"stop",1,2,3]);
console.log("PASS authored mission keyboard, touch, blur, default, release, startup and presentation ordering");

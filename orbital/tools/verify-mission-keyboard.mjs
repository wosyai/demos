import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";
const effects=[];let secondary=0;
const port=nativeDocument({documentElement:{}});
const module=new WebAssembly.Module(readFileSync(process.argv[2]));
const imports={...port.imports,mission_scene:{
 debris_pose:()=>1,
 debris_control(i){effects.push(["debris",i]);},
 secondary_input(...args){effects.push(["secondary",...args]);return secondary;},
},mission_keyboard_browser:{effect:i=>effects.push(i)}};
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
console.log("PASS authored mission shortcut, default, release, startup and native presentation ordering");

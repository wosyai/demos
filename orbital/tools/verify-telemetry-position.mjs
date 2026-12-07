import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";

const css=new Map([["color","cyan"]]);const edits=[];
const style={
 getPropertyValue:name=>css.get(name)??"",
 setProperty(name,value){css.set(name,value);edits.push(["set",name,value]);},
 removeProperty(name){css.delete(name);edits.push(["remove",name]);},
};
const port=nativeDocument({documentElement:{},getElementById:id=>id==="flight-instrument"?{style}:null});
const module=new WebAssembly.Module(readFileSync(process.argv[2]));
const imports={...port.imports};
for(const {module:space,name} of WebAssembly.Module.imports(module))(imports[space]??={})[name]??=()=>0;
const menu=new WebAssembly.Instance(module,imports).exports;
port.attach(menu.memory);menu._start();
menu.flight_telemetry_position(0,0,0,0);
assert.deepEqual(edits,[]);
for(const [left,top,width] of [[14.25,-3,482],[0,15.25,403],[399.5,0,73.125]]){
 menu.flight_telemetry_position(1,left,top,width);
 assert.deepEqual(Object.fromEntries(css),{color:"cyan",left:left+"px",top:top+"px",width:width+"px",right:"auto",bottom:"auto","max-width":"none"});
 const snapshot=edits.length;
 menu.flight_telemetry_position(1,left,top,width);
 assert.equal(edits.length,snapshot,"no redundant native writes");
}
menu.flight_telemetry_position(0,0,0,0);
assert.deepEqual(Object.fromEntries(css),{color:"cyan"});
console.log("PASS actual WOSY controls pixel positions, clearing, keyword styles and native mutation suppression");

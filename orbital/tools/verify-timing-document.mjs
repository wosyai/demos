import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";

const names=["timing-panel","timing-start","timing-save","timing-readout"];
const nodes=new Map(names.map(id=>[id,{
 hidden:true,attributes:new Map(),events:new Map(),
 setAttribute(name,value){this.attributes.set(name,value);},
 addEventListener(name,callback){assert(!this.events.has(name));this.events.set(name,callback);},
 click(){if(!this.disabled)this.events.get("click")?.({target:this});}
}]));
const port=nativeDocument({documentElement:{},getElementById:id=>nodes.get(id)});
const module=new WebAssembly.Module(readFileSync(process.argv[2]));
const imports={...port.imports};
for(const {module:space,name} of WebAssembly.Module.imports(module))(imports[space]??={})[name]??=()=>0;
const menu=new WebAssembly.Instance(module,imports).exports;
port.attach(menu.memory);menu._start();
const [panel,start,save,readout]=names.map(id=>nodes.get(id));
const dispatched=[];
port.registerEvents((slot,code,event)=>dispatched.push([slot,code,event.target]),menu.timing_document_mount);
assert.equal(panel.hidden,false);
assert.equal(panel.attributes.get("aria-label"),"Local timing diagnostics");
assert.equal(start.textContent,"Record trace");
assert.equal(save.textContent,"Save trace");
assert.equal(save.disabled,true);
save.click();assert.deepEqual(dispatched,[]);
assert.equal(port.lookupNode(menu.timing_document_start),start);
start.click();assert.deepEqual(dispatched,[[0,0,start]]);
menu.timing_document_state(1);
assert.equal(start.textContent,"Stop trace");
assert.equal(save.disabled,true);
menu.timing_document_state(2);
assert.equal(start.textContent,"Record trace");
assert.equal(save.disabled,false);
save.click();assert.deepEqual(dispatched,[[0,0,start],[1,0,save]]);
port.renderProvidedText("1280×720 backing · rAF P90 16.7 ms",menu.timing_document_readout);
assert.equal(readout.textContent,"1280×720 backing · rAF P90 16.7 ms");
console.log("PASS WOSY owns timing diagnostics display, controls, save admission and exact destination");

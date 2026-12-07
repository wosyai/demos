import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {nativeDocument} from "../web/browser-boundary.mjs";
const edits=[],keys=["objective","help","compact-help","equipment-prompt","exercise"];
const nodes=Object.fromEntries(keys.map(key=>{
 let textContent="",hidden=false;
 return [key,{
  get textContent(){return textContent;},set textContent(value){edits.push([key,"text",value]);textContent=value;},
  get hidden(){return hidden;},set hidden(value){edits.push([key,"hidden",value]);hidden=value;},
 }];
}));
const view={closest:()=>null};
const dom=nativeDocument({documentElement:{},getElementById:key=>key==="view"?view:nodes[key]});
const compiled=new WebAssembly.Module(readFileSync(process.argv[2])),imports=Object.create(null);
for(const {module,name,kind} of WebAssembly.Module.imports(compiled)){
 assert.equal(kind,"function");
 (imports[module]??=Object.create(null))[name]=()=>0;
}
const menu=new WebAssembly.Instance(compiled,{...imports,...dom.imports}).exports;
dom.attach(menu.memory);menu._start();
assert.equal(dom.observeFocus(null,menu.touch_event_group),0);
assert.equal(dom.observeFocus(view,menu.touch_event_group),1);
assert.equal(dom.observeFocus({closest:selector=>selector===".thumb-zone"?{}:null},menu.touch_event_group),2);
assert.equal(dom.observeFocus({closest:()=>null},menu.touch_event_group),0);
for(const [run,[compact,prompt]] of [["",""],["Short",""],["","Grip"],["Short","Grip"]].entries()){
 const objective="Objective "+run,tip="Tip "+run,section="Section "+run;
 const saved=Object.fromEntries(keys.map(key=>[key,nodes[key].textContent]));
 const next={objective,help:tip,"compact-help":compact,"equipment-prompt":prompt,exercise:section};
 edits.length=0;
 dom.renderProvidedTexts([section,objective,tip,compact,prompt],menu.hud_copy_document,compact.length,prompt.length);
 const order=[];
 for(const key of keys.slice(0,3))if(saved[key]!==next[key])order.push([key,"text",next[key]]);
 order.push(["compact-help","hidden",!compact],["equipment-prompt","hidden",!prompt]);
 for(const key of keys.slice(3))if(saved[key]!==next[key])order.push([key,"text",next[key]]);
 assert.deepEqual(edits,order);
}
assert.throws(()=>dom.renderProvidedTexts(["a",0],menu.hud_copy_document,0,0),/Invalid native text field/);
assert.throws(()=>dom.renderProvidedTexts(Array(2),menu.hud_copy_document,0,0),/Invalid native text field/);
assert.throws(()=>dom.renderProvidedTexts(["valid"],()=>{throw Error("native error");}),/native error/);
assert.equal(dom.renderProvidedTexts(["fresh"],()=>3),3);
console.log("PASS typed WOSY presentation owns all five field identities, exact change/visibility ordering, missing-empty states, invalid value rejection and clean reuse");

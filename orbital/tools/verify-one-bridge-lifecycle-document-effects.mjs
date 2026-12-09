import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";
const href="https://example.test/orbital/", operations=[];
const documents=new Map(Object.entries({
 "wosy-application":{toggleAttribute(...args){operations.push(args)}},
 "wosy-boot-announcement":{textContent:"loading"},
 "wosy-plaque-summary":{hidden:true},
 "intro":{hidden:false},
 "pause":{close(){operations.push(["close"])},showModal(){operations.push(["show"])}},
 "view":{focus(options){operations.push(["focus",options.preventScroll])}}
}));
const document={getElementById(id){return documents.get(id)??null;}};
const box=browserPort({document,location:{href},URL,fetch,WebAssembly});
const binary=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(binary,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const effect=world.opening_lifecycle_document_effect;
assert.equal(effect(7,1),1);assert.equal(effect(7,0),1);
assert.equal(effect(13,1),1);assert.equal(documents.get("intro").hidden,true);
assert.equal(effect(49,0),1);assert.equal(documents.get("intro").hidden,false);
assert.equal(effect(16,0),1);assert.equal(documents.get("wosy-boot-announcement").textContent,"");
assert.equal(effect(19,0),1);assert.equal(documents.get("wosy-plaque-summary").hidden,false);
assert.equal(effect(30,0),1);assert.equal(effect(21,0),1);assert.equal(effect(47,0),1);assert.equal(effect(25,0),1);
assert.deepEqual(operations,[["data-wosy-intro",true],["data-wosy-intro",false],["show"],["close"],["close"],["focus",true]]);
for(const lane of [26,27,900])assert.equal(effect(lane,0),-1);
documents.delete("pause");assert.equal(effect(30,0),0);
console.log("PASS WOSY lifecycle dispatches real DOM-only effects and rejects operations not implemented by this port");

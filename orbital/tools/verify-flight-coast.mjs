import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
function load(file,required={}){
 const m=new WebAssembly.Module(readFileSync(file));
 const imports={};
 for(const {module,name} of WebAssembly.Module.imports(m))
  (imports[module]??={})[name]=required[module]?.[name]??(()=>0);
 return new WebAssembly.Instance(m,imports).exports;
}
const menu=load(process.argv[3]);
const effects=[];
let hint=0,kit=0,input=0;
const session=load(process.argv[2],{flight_menu:menu,flight_runtime:{
 hud_view(){effects.push("read");return 0;},
 hud_record_value(lane){assert.equal(lane,22);return hint;},
 kit_status:()=>kit,input_status:()=>input,
 input_coast_at:at=>effects.push(["at",at]),
 input_action:code=>effects.push(["reset",code])
}});
let tested=0;
for(const request of [0,1,2])for(const active of [0,1])for(const playing of [0,1])
for(hint of [0,16,48])for(kit of [0,1,2])for(input of [0,2,8,10])for(const repeated of [0,1]){
 const allowed=active===1&&playing===1&&Boolean(hint&16)&&kit!==2;
 const accepted=(request===1&&allowed&&!repeated)||(request===0&&active&&playing&&!allowed&&Boolean(input&2));
 effects.length=0;session.flight_coast_dispatch(request,active,playing,repeated,26.625);
 assert.deepEqual(effects,accepted?["read",["at",26.625]]:["read"]);
 effects.length=0;session.flight_coast_reconcile(active,playing);
 assert.deepEqual(effects,active&&playing&&!allowed&&Boolean(input&2)?[["reset",2]]:[]);
 tested+=2;
}
console.log("PASS "+tested+" WOSY coast timing and native engine command receipts");

import fs from "node:fs";
import assert from "node:assert/strict";
import crypto from "node:crypto";
function sample(path){
 const mod=new WebAssembly.Module(fs.readFileSync(path));let e;
 const mission=[],touch=[];
 const imports={};
 for(const {module,name} of WebAssembly.Module.imports(mod))(imports[module]??={})[name]=
  name==="mission_copy"?(p,n)=>mission.push(Buffer.from(new Uint8Array(e.memory.buffer,p,n))):
  name==="mission_touch_copy"?(p,n)=>touch.push(Buffer.from(new Uint8Array(e.memory.buffer,p,n))):()=>0;
 e=new WebAssembly.Instance(mod,imports).exports;e._start();
 e.mission_hud_copy();e.mission_hud_touch_labels();
 return {mission:Buffer.concat(mission),touch:Buffer.concat(touch),imports:WebAssembly.Module.imports(mod)};
}
const [before,after]=process.argv.slice(2).map(sample);
assert.deepEqual(before.mission,after.mission);
assert.deepEqual(before.touch,after.touch);
assert.deepEqual(before.imports.map(x=>x.module+":"+x.name).sort(),after.imports.map(x=>x.module+":"+x.name).sort());
for(const name of ["mission","touch"]){
 const b=after[name];assert(b.toString("utf8").includes("�")===false);
 console.log(name,b.length,b.toString("utf8").split("\n").length,crypto.createHash("sha256").update(b).digest("hex"));
}

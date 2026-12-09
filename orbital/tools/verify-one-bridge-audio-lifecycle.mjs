import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {join} from "node:path";

const [candidate, original] = process.argv.slice(2);
const bytes=readFileSync(join(candidate,"suit-audio.wasm"));
assert.deepEqual(bytes,readFileSync(original),"actual packaged audio bytes");
const module=new WebAssembly.Module(bytes);
const observed=[];
const imports = Object.create(null);
for(const {module:space,name,kind} of WebAssembly.Module.imports(module)){
 assert.equal(kind,"function");
 const group=imports[space]??=Object.create(null);
 group[name] = space==="sound"&&name==="continuous" ? value=>observed.push(value) :
  (..._fields)=>{throw new Error(`Unexpected isolated lifecycle import ${space}.${name}`);};
}
const audio=new WebAssembly.Instance(module,imports).exports;
audio.__original_main();
assert.equal(audio.audio_output(5,1,0,0,0),1,"a running voice output is allowed initially");
assert.equal(audio.audio_output(1,0,0,0,0),1,"pause asks the host to stop existing output");
assert.equal(audio.audio_output(5,1,0,0,0),0,"pause suppresses new voices");
assert.equal(audio.audio_output(1,1,0,0,0),0,"resume leaves real voices available");
assert.equal(audio.audio_output(5,1,0,0,0),1);
audio.audio_reset();
assert.deepEqual(observed,[0],"reset clears continuous suit output");
console.log("PASS exact packaged WOSY suit audio suppresses voices on pause, resumes and clears continuous output");

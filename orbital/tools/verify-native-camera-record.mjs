import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {pathToFileURL} from "node:url";
const {bindSceneRenderPolicy,nativeNumericRecord,nativeWebGLPort}=await import(pathToFileURL(process.argv[2]));
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const scene=await bindFixture(await readFile(process.argv[3]));
const events=[];
const gl=new Proxy({}, {get(target,name){return (...args)=>{events.push([name,...args]);if(name==="getUniformLocation")return args[1];};}});
const port=nativeWebGLPort(gl,"p");
const call=(produce,...args)=>scene.withNativePort(port,produce,...args);
call(scene.cameraLocations); assert(events.length>0);events.length=0;
const row=new Float64Array(64);
for(let sample=0;sample<512;sample++){
 for(let i=0;i<64;i++)row[i]=(i*31007+sample*1481)%1009/61;
 const optics=[row[44]*1.17,row[45]*1.35],eva=sample%2;
 call(scene.cameraCommands,row[38],row[39],row[40],row[54],row[55],row[56],row[57],...optics,eva,row[46],row[47]);
 const previous=events.splice(0);
 scene.withNumericRecord(row,()=>call(scene.cameraRecord,...optics,eva));
 assert.deepEqual(events.splice(0),previous);
}
assert.throws(()=>scene.withNumericRecord(new Float64Array(1),()=>call(scene.cameraRecord,1,1,0)),RangeError);
assert.throws(()=>call(scene.cameraRecord,1,1,0),RangeError);
const other=nativeNumericRecord(),read=other.imports.native_numeric_record.float_at;
const supplied=new Float32Array([1.25,3.5]);
assert.equal(other.withRecord(supplied,()=>read(0)),1.25);
assert.equal(other.withRecord(supplied,()=>{
 assert.throws(()=>other.withRecord(new Float64Array(6),()=>read(6)),RangeError);
 return read(1);
}),3.5);
assert.throws(()=>read(0),RangeError);
console.log("512 exact WOSY camera WebGL projections; unrelated typed scalar input and strict scope restoration pass");

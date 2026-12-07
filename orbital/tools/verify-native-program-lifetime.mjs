import assert from "node:assert/strict";
import {compileWebGLProgram,nativeProgramRecipes} from "../web/browser-boundary.mjs";
const groups=new Map([[33,new Map([[8,"vertex text"]])],[44,new Map([[6,"fragment text"]])]]);
const describe=(slot,lane)=>slot===-1?1:[33,8,44,6][lane];
const plan=nativeProgramRecipes(groups,describe),sourcePair=plan.sources;
assert.deepEqual(sourcePair(0),["vertex text","fragment text"]);
assert.throws(()=>sourcePair("0"),RangeError);
function context(fail) {
 const heard=[],program={p:17};
 return {heard,program,VERTEX_SHADER:1,FRAGMENT_SHADER:2,
  createProgram:()=>fail==="program allocation"?null:program,
  createShader:i=>fail==="shader allocation"&&i===2?null:{i},
  shaderSource:(h,source)=>heard.push(["source",h.i,source]),
  compileShader:h=>heard.push(["compile",h.i]),
  getShaderParameter:h=>fail!==h.i,
  getShaderInfoLog:h=>`compile diagnostic ${h.i}`,
  attachShader:(_p,h)=>heard.push(["attach",h.i]),
  deleteShader:h=>heard.push(["deleteShader",h.i]),
  linkProgram:()=>heard.push(["link"]),
  getProgramParameter:()=>fail!=="link",
  getProgramInfoLog:()=>"link diagnostic",
  deleteProgram:p=>{assert.equal(p,program);heard.push(["deleteProgram"]);},
 };
}
const run=gl=>plan.create(0,(...sources)=>compileWebGLProgram(gl,...sources));
const good=context();assert.equal(run(good),good.program);
assert.deepEqual(good.heard.filter(x=>x[0].startsWith("delete")),[["deleteShader",1],["deleteShader",2]]);
const fails=[["shader allocation",/shader allocation/,[1]],[1,/compile diagnostic 1/,[1]],[2,/compile diagnostic 2/,[1,2]],["link",/link diagnostic/,[1,2]]];
for(const [fault,error,drop] of fails){
 const gl=context(fault);assert.throws(()=>run(gl),error);
 assert.deepEqual(gl.heard.filter(x=>x[0]==="deleteShader").map(x=>x[1]),drop);
 assert.equal(gl.heard.filter(x=>x[0]==="deleteProgram").length,1);
}
assert.throws(()=>run(context("program allocation")),/program allocation/);
console.log("Native shader program keeps successful handles and disposes exactly once after shader allocation/compile and link errors");

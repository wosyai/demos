import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {composeShader,nativeShaderSourcePort} from "../web/browser-boundary.mjs";
const root=new URL(process.env.ORBITAL_SOURCE_ROOT??"../",import.meta.url);
const names=[[18,"host-view-1"],[45,"wosy-wall-plaque-wosy-vertex-1"],[46,"wosy-wall-plaque-wosy-fragment-2"]];
const raw=new Map(names.map(([id,filename])=>[id,readFileSync(new URL(`web/shaders/${filename}.glsl`,root),"utf8")]));
const mod=new WebAssembly.Module(readFileSync(process.argv[2])),imports=Object.create(null);
for(const {module,name} of WebAssembly.Module.imports(mod))(imports[module]??=Object.create(null))[name]=()=>0;
const native=nativeShaderSourcePort();
const shell=new WebAssembly.Instance(mod,{...imports,...native.imports}).exports;
native.attach(shell.memory);assert.equal(shell.main(),0);
for(const values of [
 [1,0.51,0.64,0.031,0.2,0.6,1,0.44,0.5],
 [-0,2,0.000013,-0.02,0.6,0.75,0.9,1,0.25]
]){
 const number=Float64Array.from(values);
 const output=native.produce(raw,new Map([[0,number]]),shell.opening_plaque_sources,45,46);
 assert.equal(output.get(0),composeShader(raw.get(45),raw.get(18)));
 assert.equal(output.get(1),composeShader(raw.get(46),...values.map(n=>Number.isInteger(n)?n.toFixed(1):String(n))));
}
assert.throws(()=>native.produce(raw,new Map([[0,new Float64Array(1)]]),shell.opening_plaque_sources,45,46),/Native shader decimal is unavailable/);
console.log("PASS exact lazy plaque shaders and generic decimal contract");

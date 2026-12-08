import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindRelayParts,nativeGraphicsScope,nativeWasmInterlinks,nativeWebGLPort} from "../web/browser-boundary.mjs";
const module=new WebAssembly.Module(readFileSync(process.argv[2]));
const scope=nativeGraphicsScope();
const data={field:0,center:[.75,-.125,-10],basis:[.6,.8,0,-.48,.36,.8],angle:1.3,ready:0};
const mock=Object.fromEntries(WebAssembly.Module.imports(module).filter(x=>["relay_parts_scene","earth_residency_scene"].includes(x.module)).map(({name})=>[name,()=>0]));
Object.assign(mock,{field_prop(id,i){assert.equal(id,12);if(i===16)return data.field?8013:0;if(i<=3)return data.center[i-1];return data.basis[i-4];},
 field_ready(id){assert.equal(id,8013);return data.ready;},
 opening_prop(_age,i){return i===3?data.angle:data.center[i];}});
const relay=await bindRelayParts(module,nativeWasmInterlinks(module,[["relay_parts_scene",0],["earth_residency_scene",0]],new Map([[0,mock]])),scope);
const values=[];
const fake=new Proxy({getUniformLocation(_p,name){return name;},
 uniform2fv(name,span){values.push([name,...span]);},uniform3fv(name,span){values.push([name,...span]);},
 uniformMatrix3fv(name,transpose,span){assert.equal(transpose,false);assert.equal(span.buffer,relay.exports.memory.buffer);values.push([name,...span]);}},
 {get(o,k){return o[k]??((...args)=>{values.push(args);});}});
const port=nativeWebGLPort(fake,"apple");
relay.withNativeGraphics(port,relay.appleDrawLocations);
const eq=(lanes,desired)=>{
 const actual=values.find(x=>x[0]===lanes);
 assert(actual,lanes);
 assert.equal(actual.length,desired.length+1);
 for(let i=0;i<desired.length;i++)assert(Math.abs(actual[i+1]-desired[i])<2e-7,`${lanes}[${i}]: ${actual[i+1]} vs ${desired[i]}`);
};
let active=0,rejected=0;
for(const field of [0,1])for(const ready of [0,1])for(const angle of [-3.2,-.4,0,1.8,6.9,29.1])
 for(const center of [[0,0,-10],[.75,-.125,-10],[-65,0,-4],[0,0,3]])for(const axis of [
 [.6,.8,0,-.48,.36,.8],[.36,.48,.8,-.8,.6,0],[0,0,1,1,0,0]]){
 Object.assign(data,{field,ready,angle,center,basis:axis});
 assert.equal(relay.exports.apple_render_frame(0,1,.15,0,0,0,1,0,1,0,1,0,1,1),0);
 const visible=relay.exports.apple_render_frame(1,1,.15,0,0,0,1,0,1,0,1,0,1,1);
 assert.equal(visible,center[2]<0&&Math.abs(center[0])<-center[2]?1:0);
 if(!visible){rejected++;continue;}
 if(active===2)relay.exports.memory.grow(1);
 values.length=0;
 relay.withNativeGraphics(port,relay.appleDrawFrame,1.02,.11,.5,-.9,1.3);
 eq("depthClip",[1.02,.11]);eq("center",center);eq("rigid",[field]);eq("reachable",[field?ready:0]);eq("sun",[.5,-.9,1.3]);eq("map",[5]);
 if(field){const [ax,ay,az,bx,by,bz]=axis;
  eq("worldBasis",Float32Array.from([...axis,ay*bz-az*by,az*bx-ax*bz,ax*by-ay*bx]));
  assert.equal(values.find(([name])=>name==="spin"),undefined);
 }else{
  eq("spin",Float32Array.from([Math.cos(angle),Math.sin(angle)]));
  assert.equal(values.find(([name])=>name==="worldBasis"),undefined);
 }
 for(let i=0;i<3;i++)assert.equal(relay.appleCenter(i),center[i]);
 active++;
}
assert.equal(active,144);assert.equal(rejected,144);
console.log(`PASS ${active} rendered opening/rigid Apple uniforms incl. original backed matrix, ${rejected} frustum rejections`);

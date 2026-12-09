import assert from "node:assert/strict";
import {readFileSync} from "node:fs";

const [flightPath,pointerPath]=process.argv.slice(2);
const engine=new WebAssembly.Module(readFileSync(flightPath));
const pointer=new WebAssembly.Module(readFileSync(pointerPath));

function scenario(zone,dx,dy){
 const port=(module,resolve)=>Object.fromEntries(
  [...new Set(WebAssembly.Module.imports(module).map(row=>row.module))].map(space=>[space,Object.fromEntries(
   WebAssembly.Module.imports(module).filter(row=>row.module===space)
    .map(({name})=>[name,resolve(space,name)]))]));
 const flight=new WebAssembly.Instance(engine,port(engine,(space,name)=>
  space==="wasi_snapshot_preview1" ? code=>{throw Error("Flight exited "+code);} : ()=>0)).exports;
 flight._start();flight.select_deck(1);
 const receipts=[];
 const policy=new WebAssembly.Instance(pointer,port(pointer,(space,name)=>{
  if(space==="pointer_view"&&name==="stick")return (lane,width,x,y,ux,uy,time)=>{
   receipts.push({lane,x,y,ux,uy});
   flight.input_stick_at(lane,width,x,y,time);
  };
  if(space==="pointer_math"&&name==="pointer_sqrt")return Math.sqrt;
  return ()=>{throw Error("Unexpected external call "+space+"."+name);};
 })).exports;
 policy._start?.();
 const dt=1000/60;
 for(let i=0;i<4;i++)flight.frame_input_alpha(dt,1,(i+1)*dt);
 const initial=Array.from({length:5},(_,i)=>flight.flight_record_value(i));
 assert.equal(policy.pointer_thumb(3,zone,400,dx,dy),1);
 for(let i=4;i<40;i++)flight.frame_input_alpha(dt,1,(i+1)*dt);
 const position=Array.from({length:3},(_,i)=>flight.flight_record_value(i)-initial[i]);
 const yaw=initial[3],c=Math.cos(yaw),s=Math.sin(yaw);
 const pitch=initial[4],heading=position[0]*s-position[2]*c;
 return {x:position[0]*c+position[2]*s,y:position[1],forward:heading,
  cameraUp:position[1]*Math.cos(pitch)-heading*Math.sin(pitch),receipts};
}

const up=scenario(0,31,-36);
assert.equal(up.receipts.length,1);
assert.deepEqual({lane:up.receipts[0].lane,x:up.receipts[0].x,y:up.receipts[0].y},{lane:0,x:0,y:-36});
assert(up.forward>.08&&Math.abs(up.x)<.01&&Math.abs(up.cameraUp)<.01,"left stick moves forward, ignoring lateral drag");
const right=scenario(1,36,0);
assert(right.x>.08&&Math.abs(right.forward)<.01&&Math.abs(right.y)<.01,"right stick moves sideways");
const rise=scenario(1,0,-36);
assert(rise.y>.08&&Math.abs(rise.x)<.01&&Math.abs(rise.forward)<.01,"right stick moves vertically");
console.log("PASS native WOSY mobile thrust policy: left advances, right strafes/rises; no capture or browser qualification");

import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {createFlightTraceTransport} from "./fixtures/flight-session-bindings.mjs";
const module=new WebAssembly.Module(readFileSync(process.argv[2]));
for(const branded of [0,1]){
 const commands=[];
 let wasm;
 const transport=createFlightTraceTransport(()=>wasm,()=>[],{lifecycleEffect:(id,...args)=>commands.push([id,...args])});
 wasm=new WebAssembly.Instance(module,transport.imports).exports;
 assert.equal(wasm.main(),0);
 wasm.flight_fatal_dispatch(branded);
 assert.deepEqual(commands,[],"healthy startup emits no fatal actions");
 assert.equal(wasm.flight_activity(5),4,"first recorded failure is not suppressed");
 const expected=[];
 for(let i=0;i<wasm.flight_fatal_step(-1,branded);i++){
  const code=wasm.flight_fatal_step(i,branded);if(code)expected.push([42+code,0,0,0,0]);
 }
 wasm.flight_fatal_dispatch(branded);
 assert.deepEqual(commands,expected,"fatal route must preserve the WOSY model order");
 assert.equal(wasm.flight_activity(5),0,"repeat failure cannot start another native transaction");
 assert.equal(wasm.flight_activity(7),0,"playability is revoked regardless of underlying frame state");
}
console.log("PASS exact WOSY fatal transaction in both configured entry modes");

import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {browserPort} from "../platform/browser.mjs";

const required=new WebAssembly.Module(readFileSync("components/flight_session/.wosy/artifacts/app/dev/main/main"));
const rows=WebAssembly.Module.imports(required);
const ports=["flight_runtime","flight_menu","flight_relay","flight_trace_view"];
// Only tests function registration, never the production session or its effects.
// The binder also requires real callbacks preserved across Flight Session profiles.
const providerOnly={
 flight_runtime:["quality_adapt","field_begin","frame_camera_step","visual_record_value","network_status","flight_record_value","relay_render_ready","interface_lens"],
 flight_menu:["relay_asset_request","relay_asset_ready","relay_asset_native_receipt"],
 flight_relay:["relay_live_observed","apple_center","scene_plaque_dismissal"],
 flight_trace_view:[],
};
const providers=Object.fromEntries(ports.map(port=>[port,Object.fromEntries(
 [...new Set([...rows.filter(row=>row.module===port).map(row=>row.name),...providerOnly[port]])]
  .map((name,index)=>[name,()=>index+1]))]));
const life=Object.fromEntries([
 "opening_lifecycle_fact","opening_lifecycle_effect",
 "opening_frame_fact","opening_frame_effect","probe_exit"
].map((key,index)=>[key,()=>index+1]));
const removed=rows.find(row=>row.module==="flight_runtime").name;
const broken={...providers.flight_runtime};delete broken[removed];
const seen=[];
const transport={lifecycle_fact(lane){return lane+0.25},frame_fact(lane){return lane+2},
 lifecycle_effect(...args){seen.push(args)},frame_effect(op,a,b){return op+a+b}};
const document={...providers,broken,life,transport,application:Object.create(null),lifecycle:Object.create(null)};
const href="https://example.test/orbital/";
const box=browserPort({document,location:{href},URL,fetch,WebAssembly});
const file=readFileSync(process.argv[2]??".wosy/artifacts/single_browser_world/dev/main/main");
const {instance}=await WebAssembly.instantiate(file,{...box.imports,
 wasi_snapshot_preview1:{proc_exit(code){throw Error("Unexpected WASI exit "+code)}}});
const world=instance.exports;box.attach(world);world.main();
const abi=box.imports.browser, root=abi.root(0), encoder=new TextEncoder();
const at=world.memory.buffer.byteLength-64;
function handle(key){
 const bytes=encoder.encode(key);new Uint8Array(world.memory.buffer).set(bytes,at);
 return abi.get(root,at,bytes.length);
}
const [engine,menu,relay,trace]=ports.map(handle), app=handle("application");
const absent=handle("broken");
assert.equal(world.opening_bind_application(app,absent,menu,relay,trace),0);
assert.equal(Object.keys(document.application).length,0);
assert.equal(world.opening_bind_application(app,engine,menu,relay,trace),1);
for(const port of ports)for(const [name,provider] of Object.entries(providers[port]))
 assert.equal(document.application[port][name],provider,port+"."+name);
const lifecycle=handle("lifecycle"), provider=handle("life");
assert.equal(world.opening_bind_lifecycle(lifecycle,absent),0);
assert.equal(Object.keys(document.lifecycle).length,0);
assert.equal(world.opening_bind_lifecycle(lifecycle,provider),1);
for(const kind of ["lifecycle","frame"])for(const method of ["fact","effect"])
 assert.equal(document.lifecycle["flight_"+kind+"_browser"][method],life["opening_"+kind+"_"+method]);
assert.equal(document.lifecycle.wasi_snapshot_preview1.proc_exit,life.probe_exit);
assert.equal(world.opening_session_state(),0);
assert.equal(world.opening_selected_options(),-1);
assert.equal(world.opening_begin_session(0,0,engine,menu,relay,trace,provider),-1);
assert.equal(world.opening_session_state(),-1);
assert.equal(world.opening_selected_options(),-1);
assert.equal(world.opening_begin_session(0,0,engine,menu,relay,trace,provider),-1);
const actual=handle("transport");
assert.equal(world.opening_install_lifecycle(absent),0);
assert.equal(world.opening_install_lifecycle(actual),1);
assert.equal(world.opening_install_lifecycle(actual),0);
assert.equal(world.opening_lifecycle_fact(3),3.25);
assert.equal(world.opening_frame_fact(3),5);
assert.equal(world.opening_frame_effect(7,0.25,0.5),7.75);
world.opening_lifecycle_effect(4,1.25,2,3,4);
assert.deepEqual(seen,[[4,1.25,2,3,4]]);
for(const owned of [actual,provider,lifecycle,absent,app,trace,relay,menu,engine,root])abi.release(owned);
console.log("PASS actual WOSY binders resolve every canonical application import and fail closed when one is absent");

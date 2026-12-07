import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {requireNativeFunctions} from '../web/browser-boundary.mjs';
import {createFlightTraceTransport} from './fixtures/flight-session-bindings.mjs';
let session;
let frame=new Float32Array(38);
const transport=createFlightTraceTransport(()=>session,()=>frame);
session=(await WebAssembly.instantiate(readFileSync(process.argv[2]),transport.imports)).instance.exports;
assert.equal(session.main(),0);
const title=transport.text(()=>session.timing_trace_filename(0));
assert.equal(title,'orbital-frame-trace.json');
assert.equal(transport.text(()=>session.timing_trace_filename(1)),'application/json');
for(const [id,label] of [[0,"The indexed station mesh"],[5,"The Apollo material"],[12,"The starfield"],[13,"The Moon texture"]]){
 assert.equal(transport.text(()=>session.flight_required_asset_copy(id)),label+" could not load. Reload to try again.");
}
assert.equal(session.timing_trace_toggle(),1);
frame.set([2,4,1],15);frame[9]=3;
assert.ok(session.timing_trace_frame(1000,1,1280,720)&1);
frame[9]=2;
assert.ok(session.timing_trace_frame(1016.67,1,1280,720)&1);
assert.equal(session.timing_trace_frame(1020,0,1280,720)&1,0);
assert.equal(session.timing_trace_toggle(),2);
const report=JSON.parse(transport.text(()=>session.timing_trace_report(1)));
assert.deepEqual(report,{
 format:'orbital-raf-v1',rendererClass:'software rasterizer',
 samples:[[0,1000,1280,720,2,4,3,1],[16.7,16.7,1280,720,2,4,2,1]],
 columns:['elapsedMs','rafDeltaMs','backingWidth','backingHeight','deck','leg','phase','locked']
});
const p=session.timing_value(2);
assert.equal(transport.text(()=>session.timing_trace_readout(1280,720)),`1280×720 backing · rAF P90 ${p.toFixed(1)} ms`);
assert.equal(session.timing_trace_toggle(),1);
assert.deepEqual(JSON.parse(transport.text(()=>session.timing_trace_report(0))).samples,[]);
frame=null;
assert.ok(session.timing_trace_frame(2000,1,1280,720)&1);
assert.deepEqual(JSON.parse(transport.text(()=>session.timing_trace_report(0))).samples[0].slice(4),[null,null,null,null]);
const projected=[];
const raw=[
 [473.125,.7,1,0],undefined,[390,844,780,1688],undefined,
 [1,2,3],[4,5,6,7],[8,9],[10,11],
 Float32Array.from({length:38},(_,i)=>i/4),[1,1,72.25,6.75],
];
const capture=(enable,t)=>transport.opening(raw,()=>session.opening_observation(enable,t),e=>projected.push(e));
capture(0,0);assert.equal(projected.length,0);
for(let i=0;i<7;i++)capture(1,.73);
assert.equal(projected.length,6,'first-frame quota belongs to WOSY, not the browser sink');
assert.deepEqual(projected[0],{
 reportedAt:473.125,tracedAppleSeconds:.7,appleDraw:true,appleCenter:null,stockEyeSeat:false,
 viewport:[390,844,780,1688],wallTexture:undefined,eye:[1,2,3],basis:[4,5,6,7],optics:[8,9],roll:[10,11],
 pose:[0,.25,.5,.75,1],hudHeld:true,openingPhase:'starting',oxygen:72.25,fuel:6.75,leg:4
});
raw[1]=[7,8,9];raw[3]=[600,400];capture(1,1);
assert.deepEqual(projected.at(-1).appleCenter,[7,8,9]);
assert.deepEqual(projected.at(-1).wallTexture,[600,400]);
raw[1]=[0,,9];raw[9]=[1,undefined,NaN,0];
capture(1,1.02);
assert.deepEqual(projected.at(-1).appleCenter,[0,null,9]);
assert.equal(projected.at(-1).openingPhase,'');
assert.equal(projected.at(-1).oxygen,null);
assert.equal(projected.at(-1).fuel,0);

const componentFailures=[
 [3,"Scene render policy could not be downloaded."],
 [4,"Mission HUD could not be downloaded."],
 [5,"The station engine could not be downloaded."],
 [6,"Relay parts presentation could not be downloaded."],
 [7,"Spacecraft art could not be downloaded."],
 [8,"Suit audio could not be downloaded."],
 [9,"Network warning policy could not be downloaded."],
 [10,"Menu presentation could not be downloaded."],
 [11,"Flight marker policy could not be downloaded."],
 [12,"Flight HUD could not be downloaded."],
 [13,"Pointer intent could not be downloaded."],
 [14,"Apollo hand presentation could not be downloaded."],
 [15,"Drift presentation could not be downloaded."],
 [16,"Contact presentation could not be downloaded."],
 [17,"Turned mesh could not be downloaded."],
 [18,"Visor text presentation could not be downloaded."],
 [19,"Plaque policy could not be downloaded."],
];
for(const [id,expected] of componentFailures){
 assert.equal(transport.text(()=>session.flight_startup_diagnostic(id)),expected);
}
assert.equal(transport.text(()=>session.flight_startup_diagnostic(-1)),"");
assert.equal(transport.text(()=>session.flight_startup_diagnostic(20)),"");

const enginePlan=transport.text(session.flight_engine_contract);
const engineMethods=["camera_advance","camera_scrub","camera_pause_toggle","camera_gesture_effects","interface_command","interface_actions","context_action","interface_lens","mission_message","mission_target","mission_bearing","visor_alert","visor_alert_value","relay_part_descriptor","relay_part_focus","relay_part_take","cooling_latch_action","cooling_fixture_ready","cargo_cycle","cargo_scene","cargo_guidance","cargo_shell","cargo_cycle_action","cargo_compartment","cargo_event","opening_prop","scan_contacts","scan_value","spare_descriptor","world_use_ray","world_pick_blocked","world_pick_target","field_debris_count","field_debris","field_prop","field_focus","field_ready","field_grip","field_begin","field_event","field_event_strength","secondary_input","interception_guidance","power_part","power_reseat","power_action","avatar_object_pose","avatar_object_motion"];
assert.deepEqual(enginePlan.split("\n"),["The station engine is missing ",...engineMethods]);
const exports=Object.fromEntries(engineMethods.map(method=>[method,()=>0]));
requireNativeFunctions(exports,enginePlan);
delete exports.camera_scrub;
delete exports.power_action;
assert.throws(()=>requireNativeFunctions(exports,enginePlan),/The station engine is missing camera_scrub\./);
requireNativeFunctions({update_series:()=>0,draw_plot:()=>0},"Plot function \nupdate_series\ndraw_plot");
assert.throws(()=>requireNativeFunctions({},"Malformed"),TypeError);

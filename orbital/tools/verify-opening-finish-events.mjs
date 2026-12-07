import assert from "node:assert/strict";
import {readFileSync} from "node:fs";

import {nativeBoot,nativeBootExports,registerNativeBootEvents} from "../web/browser-boundary.mjs";
const subscriptions=[],observed=[];
const target=id=>({addEventListener(type,handler,options){subscriptions.push([id,type,handler,options]);}});
const ids=["start","training","reentry","view"];
const nodes=new Map(ids.map(id=>[id,target(id)]));
const document={
 defaultView:target("window"),documentElement:{setAttribute(){},removeAttribute(){}},
 getElementById:id=>nodes.get(id)
};
const page={dataset:{wosyShell:readFileSync(process.argv[2]).toString("base64"),wosyAssets:"{}"}};
await nativeBoot(document,page,()=>{},"?entry=orbital");
const wasm=nativeBootExports(document);
assert.ok(wasm);
registerNativeBootEvents(document,(slot,operation,event)=>observed.push([slot,operation,event]),wasm.opening_finish_events,0);
assert.deepEqual(subscriptions.map(([id,type,,options])=>[id,type,options.capture]),[
 ["start","click",true],["training","click",true],["reentry","click",true],
 ["view","pointerdown",true],["window","blur",false],
]);
const inputs=subscriptions.map(([,type],i)=>({type,timeStamp:321+i}));
subscriptions.forEach(([, ,handler],i)=>handler(inputs[i]));
assert.deepEqual(observed,[[0,0,inputs[0]],[0,0,inputs[1]],[0,0,inputs[2]],[1,0,inputs[3]],[2,15,inputs[4]]]);
console.log("PASS real WOSY authors all five audio activation and blur subscriptions with original order and options");
subscriptions.length=0;observed.length=0;
const controls=["view","render-quality","camera","push-off","coast","reset","quality-toggle","relay-asset-retry"];
const triggerTypes=["webglcontextlost","change","click","click","click","click","click","click"];
for(const id of controls)nodes.set(id,target(id));
registerNativeBootEvents(document,(slot,operation,event)=>observed.push([slot,operation,event]),wasm.opening_transport_events,0);
assert.deepEqual(subscriptions.map(([id,type,,options])=>[id,type,Boolean(options?.capture)]),controls.map((id,i)=>[id,triggerTypes[i],false]));
const transportInputs=controls.map((_id,i)=>({type:triggerTypes[i],timeStamp:1000+i}));
subscriptions.forEach(([, ,handler],i)=>handler(transportInputs[i]));
assert.deepEqual(observed,[[4,0,transportInputs[0]],[5,0,transportInputs[1]],[0,20,transportInputs[2]],[1,1,transportInputs[3]],[2,1,transportInputs[4]],[0,5,transportInputs[5]],[3,1,transportInputs[6]],[6,5,transportInputs[7]]]);
console.log("PASS real WOSY supplies camera, reset, propulsion, coast and quality route bindings with unchanged event identity");

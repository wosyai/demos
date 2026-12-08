import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindPointerIntent} from "./fixtures/pointer-fixture.mjs";
const output=[];
const pointer=await bindPointerIntent(readFileSync(process.argv[2]),()=>0,()=>{},()=>{},()=>0,()=>{},()=>{},(...receipt)=>output.push(receipt));
const wheel=(overrides,expected)=>{
 const v={active:1,playing:1,meta:0,alt:0,cancelable:1,control:0,delta:-1,camera:0,lens:1.2,event:50,now:51,units:0,height:700,...overrides};
 pointer.observe({metaKey:v.meta,altKey:v.alt,ctrlKey:v.control,cancelable:v.cancelable,deltaY:v.delta,deltaMode:v.units,timeStamp:v.event},
  pointer.pointer_observe_wheel,v.active,v.playing,v.camera,v.lens,v.now,v.height);
 assert.deepEqual(output.splice(0),expected,JSON.stringify(v));
};
wheel({},[[0,1,0,50],[2,2,-1,50]]);
wheel({cancelable:0,units:1,event:51,now:53},[[2,2,-16,51]]);
wheel({cancelable:0,event:173,now:175},[]);
wheel({control:1,delta:3,units:2,event:175,now:175},[[0,1,0,175],[1,6,2100,175]]);
wheel({control:1,cancelable:0,event:177,now:178},[]);
wheel({delta:2,lens:1,event:190,now:191},[[0,1,0,190],[1,6,2,190]]);
wheel({delta:2,lens:1.8,camera:1,event:194,now:197},[[0,1,0,194],[1,6,2,194]]);
for(const change of [{active:0},{playing:0},{meta:1},{alt:1},{delta:NaN},{event:NaN},{now:800},{event:60,now:55}]){
 wheel(change,[]);
}
console.log("PASS WOSY emits exact wheel prevention, continuation, zoom, gesture and no-op receipts");

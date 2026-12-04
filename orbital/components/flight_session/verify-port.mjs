import {createFlightTraceTransport} from "../../web/scene-render-policy.mjs";
import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
const bind=p=>WebAssembly.instantiate(readFileSync(p),createFlightTraceTransport(()=>null,()=>null).imports).then(x=>x.instance.exports);
const [previous,next]=await Promise.all([bind(process.argv[2]),bind(process.argv[3])]);
let last=0,states=0,clock=0,routes=0,gates=0,rand=16367141;
const random=n=>{rand=(Math.imul(rand,1664525)+1013904223)>>>0;return rand%n;};
const oldClock=(cmd,t)=>{
 if(cmd===1){last=t;return 0;}
 if(!last)last=t;
 const p=Math.max(0,t-last);if(t>last)last=t;return p;
};
for(const t of [0,-0,NaN,Infinity,Infinity,-Infinity,0,1,0]){
 for(const cmd of [0,1,0]){assert.equal(next.frame_clock(cmd,t),oldClock(cmd,t));clock++;}
}
for(let i=0;i<20000;i++){
 const cmd=random(11)===0?1:0,t=(i*11.6)+random(500)-250;
 assert.equal(next.frame_clock(cmd,t),oldClock(cmd,t));clock++;
 const mode=random(20);const a=random(2),b=random(3);
 assert.equal(next.session(mode,t,a,b),previous.session(mode,t,a,b));states++;
}
for(const reset of [0,1])for(const ready of [0,1])for(const brand of [0,1])for(const playing of [0,1])for(const entry of [0,1])for(const deck of [0,1,2]){
 const expected=reset&&!ready?-1:reset&&brand&&!playing?-2:entry===1?2:deck;
 assert.equal(next.exercise_request(reset,ready,brand,playing,entry,deck),expected);routes++;
}
for(const active of [0,1])for(const play of [0,1])for(const visible of [0,1]){
 const expected=(active&&play?1:0)|(active&&play&&visible?2:0);
 assert.equal(next.frame_gate(active,play,visible),expected);gates++;
}
console.log(JSON.stringify({clock,states,routes,gates}));

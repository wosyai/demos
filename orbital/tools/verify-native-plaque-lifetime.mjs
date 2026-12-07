import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindPlaquePolicy,nativeDocument} from '../web/browser-boundary.mjs';
const latest=new Map(),events=[];
let next=0,prevented=0;
const realm={
 setTimeout(run,delay){const token=++next;latest.set(token,{run,delay});return token;},
 clearTimeout(token){latest.delete(token);},
};
const ids=["wosy-plaque-summary","wosy-controls-action","wosy-plaque-link","wosy-start-action"];
const wasm=readFileSync(process.argv[2]);
const policyFor=coarse=>{
 const nodes=new Map(ids.map(id=>[id,{textContent:""}]));
 const document={documentElement:{},defaultView:realm,getElementById:id=>nodes.get(id)};
 return bindPlaquePolicy(wasm,coarse,nativeDocument(document)).then(policy=>({policy,nodes}));
};
for(const coarse of [false,true]){
 const {policy,nodes}=await policyFor(coarse);
 const [summary,control,link,start]=ids.map(id=>nodes.get(id));
 policy.documentCopy(1);
 assert.match(summary.textContent,/^Wosy is a systems programming language for agents\./);
 assert.match(summary.textContent,/Maintaining data centers in space with our bare hands\.$/);
 assert.equal(control.textContent,"Controls");
 assert.equal(link.textContent,"Wosy on GitHub");
 const html=readFileSync(new URL("../index.html",import.meta.url),"utf8");
 assert.ok(html.includes('id="wosy-plaque-link" href="'+policy.words[9]+'"'));
 assert.equal(start.textContent,"Start Mission");
 assert.equal(policy.wasm.plaque_state(4,1,0,1,0),3);
 policy.documentCopy(0);
 assert.equal(control.textContent,"Back to Intro");
 assert.ok(summary.textContent.includes(coarse?"Left stick: Strafe / rise / fall":"A / D + ↑ / ↓: Move"));
 assert.ok(summary.textContent.endsWith("Short burns. Thrust opposite your drift to brake."));
 assert.equal(policy.wasm.plaque_state(4,1,0,1,0),3);
 policy.documentCopy(0);
 assert.equal(control.textContent,"Controls");
}
const {policy}=await policyFor(false);
const w=policy.wasm,event={preventDefault(){prevented++;}};
const probe=(op,slot,fact=1)=>w.plaque_probe(op,slot,2,fact,.15,.2,.3,.4,.010,10,0);
const open=slot=>{probe(0,slot);probe(1,slot);probe(2,slot);assert.equal(probe(9,slot),2);};
const dispatch=(op,slot,pointer=53,failed=0)=>policy.nativeEvent(event,(...x)=>events.push(x),
 op,slot,failed,pointer,1,0,1,1,0,1,7,9);
for(const slot of [0,1,2]){
 open(slot);dispatch(0,slot);dispatch(3,slot,73);
 assert.equal(latest.size,0,'another pointer cannot start a keepalive');
 dispatch(3,slot);assert.equal(latest.size,1);
 const work=[...latest.values()][0];assert.equal(work.delay,280);
 assert.equal(probe(9,slot,0),0,'an active lease holds the projected node');
 work.run();latest.clear();
 assert.equal(probe(9,slot,0),1,'WOSY releases the leased view at expiry');
}
open(1);dispatch(0,1);dispatch(3,1);assert.equal(latest.size,1);
dispatch(4,1);assert.deepEqual(events.splice(0),[[1,18]]);
assert.equal(latest.size,0);assert.equal(prevented,0);
assert.equal(probe(9,1,0),1);
open(2);dispatch(0,2);dispatch(3,2);dispatch(4,2,53,1);
assert.equal(latest.size,0);assert.equal(prevented,1);assert.equal(events.length,0);
dispatch(7,0);assert.deepEqual(events,[[0,0]]);
console.log('PASS real WOSY plaque leases, native 280ms expiry, touch identity and exact click receipts');

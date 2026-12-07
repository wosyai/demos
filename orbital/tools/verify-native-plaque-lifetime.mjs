import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindPlaquePolicy,nativeDocument} from '../web/browser-boundary.mjs';
const latest=new Map(),events=[];
let next=0,prevented=0;
const realm={
 setTimeout(run,delay){const token=++next;latest.set(token,{run,delay});return token;},
 clearTimeout(token){latest.delete(token);},
};
const policy=await bindPlaquePolicy(readFileSync(process.argv[2]),false,nativeDocument({documentElement:{},defaultView:realm}));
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

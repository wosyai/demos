import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
const bytes=readFileSync(process.argv[2]);
const browser=Object.fromEntries(['look','camera','stick','use_ray','view'].map(name=>[name,()=>0]));
const {instance}=await WebAssembly.instantiate(bytes,{pointer_view:browser});instance.exports._start();
const capture=instance.exports.desktop_capture, look=instance.exports.desktop_look_source;
for (const [fn,args,expected] of [
 [capture,[2,0,1,1],0],[capture,[0,0,0,1],0],[capture,[0,0,1,1],2],[capture,[0,0,1,1],1],
 [capture,[1,0,1,1],0],[look,[1,0,1,0,0],2],[capture,[0,0,1,1],2],[capture,[2,1,1,1],5],
 [look,[1,1,0,1,0],1],[capture,[2,0,1,1],4],[capture,[2,0,1,1],0],[look,[1,0,1,0,0],0],
 [capture,[3,0,1,1],0],[look,[1,0,1,0,0],2],[look,[1,0,1,1,0],0],[look,[1,0,1,0,1],0],
 [look,[0,1,1,0,0],0],[capture,[2,1,1,0],3],
]) assert.equal(fn(...args),expected);
console.log('18 desktop capture/escape/fallback checks passed');
let cases=0;
for(let flags=0;flags<128;flags++){
 const a=Array.from({length:7},(_,i)=>flags>>i&1);
 const [view,fromPause,avatar,eva,paused,active,playing]=a;
 const expected=avatar&&eva&&(fromPause?paused:active&&playing)?(view?3:2):0;
 assert.equal(instance.exports.camera_select_request(...a),expected);cases++;
}
for(const receipt of [-1,0,1,2])for(const before of [0,1])for(const after of [0,1])for(let cmd=0;cmd<9;cmd++){
 const expected=receipt<=0?0:before!==after?1:cmd===3||cmd===6?2:3;
 assert.equal(instance.exports.camera_gesture_effect(receipt,before,after,cmd),expected);cases++;
}
console.log(cases+' camera selection/gesture cases passed');

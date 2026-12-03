import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
const bytes=readFileSync(process.argv[2]);
const browser=Object.fromEntries(['look','camera','stick','use_ray','view'].map(name=>[name,()=>0]));
let xy;browser.pick_point=(x,y)=>{xy=[x,y]};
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

const pick=instance.exports.pick_from_presented;
const frame=[0,800,600,800,600,10,20,400,300,10,20,400,300];
for(const [x,y,expected] of [[210,170,[0,0]],[10,20,[-1,1]],[410,170,null],[210,320,null],[NaN,170,null],[210,Infinity,null]]){
 xy=null;assert.equal(pick(...frame,x,y),expected?1:0);assert.deepEqual(xy,expected);
}
for(const index of [0,1,2,3,4,5,6,7,8,9,10,11,12]){
 const changed=frame.slice();changed[index]++;xy=null;assert.equal(pick(...changed,210,170),-1);assert.equal(xy,null);
}
console.log('19 presented-frame pointer cases passed');

let pressCases=0;
for(const active of [0,1])for(const button of [-1,0,1,2])
 for(const [touch,mouse] of [[0,0],[1,0],[0,1]])for(const room of [0,1])
  for(const playing of [0,1])for(const locked of [0,1]){
   const expected=!active||button!==0?0:touch?1:!room?0:mouse&&playing?(locked?3:4):2;
   assert.equal(instance.exports.pointer_press(active,button,touch,mouse,room,playing,locked),expected);
   pressCases++;
  }
capture(3,0,1,1);
let moveCases=0;
for(let mask=0;mask<64;mask++)for(const x of [-20,0,20,Infinity,NaN])for(const y of [-20,0,20,-Infinity,NaN]){
 const [active,playing,locked,target,buttons,touch]=Array.from({length:6},(_,i)=>mask>>i&1);
 const enabled=active&&playing&&Number.isFinite(x)&&Number.isFinite(y);
 const expected=!enabled?0:locked?1:target&&!buttons&&!touch?2:0;
 assert.equal(instance.exports.desktop_motion(active,playing,locked,target,buttons,touch,x,y),expected);
 moveCases++;
}
console.log({pressCases,moveCases});

let pixelCases=0;
for(const size of [1,2,31,390,844,1920,8192]){
 for(const point of [-Infinity,-2,-1,-.999,-.5,0,.998,1,1.01,Infinity,NaN]){
  const old=Math.min(size-1,Math.max(0,Math.floor((point+1)*size*.5)))|0;
  assert.equal(instance.exports.equipment_pixel(point,size),old);
  pixelCases++;
 }
}
for(let red=0;red<256;red++)for(const id of [0,1,3,7,302,550]){
 assert.equal(instance.exports.equipment_hit(red,id),red===255?id:0);
}
console.log({pixelCases,equipmentReceiptCases:256*6});

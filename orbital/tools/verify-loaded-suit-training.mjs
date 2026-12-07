import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';

const [enginePath,sessionPath]=process.argv.slice(2);
const engineModule=new WebAssembly.Module(readFileSync(enginePath));
const sessionModule=new WebAssembly.Module(readFileSync(sessionPath));
function launch(module, required) {
 const bridge={};
 for(const {module:ns,name} of WebAssembly.Module.imports(module))
  (bridge[ns]??={})[name]=required[ns]?.[name]??(ns==='wasi_snapshot_preview1'&&name==='proc_exit'
   ? code=>{throw Error('required WOSY module exited: '+code);}
   : ()=>0);
 return new WebAssembly.Instance(module,bridge).exports;
}

for(const [track,slot,expected] of [
 ['training',1,'f88a094177e25078542594c03399b49c54b49bfecf83b9ea9221f31954779f5b'],
 ['EVA',0,'b8ec15b1ef361da556f167d8773f1bc07f521a89fe3b161c475e584fdde838ae'],
 ['reentry',2,'45fc0e00973854802cc208ab5e0177874d09f7f4b2260e168e5d4c4b20504ae3'],
]){
 let handCalls=0,state,visual,suitReceipt=0,entered=false;
 const engine=launch(engineModule,{orbital:{
  hands(){handCalls++;},
  frame(p,n){state=new Float32Array(engine.memory.buffer,p,n).slice();},
  visual(p,n){visual=new Float64Array(engine.memory.buffer,p,n).slice();},
 }});
 engine._start();
 const session=launch(sessionModule,{flight_runtime:{...engine,select_arm(arm){suitReceipt=arm;engine.select_arm(arm);},frame_enter_exercise(x,y){entered=true;engine.frame_enter_exercise(x,y);}},flight_lifecycle_browser:{
  fact(i){return [0,0,0,0,0,0,1280,720,0,0,0,0,1,64,0,23,0,0,0,1][i]??0;},
  effect(){},
 }});
 session.flight_lifecycle(0,0,0,0,0);
 session.flight_lifecycle(2,0,0,0,0); // receipt sent after either suit renderer loads
 session.flight_lifecycle(4,slot,1,0,1);
 assert.equal(suitReceipt,1,track);assert(entered,track);
 const inputs=[4,8,16,32,2,1,0], hash=createHash('sha256');
 for(let i=0;i<3600;i++){
  engine.tick(1/60,inputs[Math.floor(i/60)%inputs.length],(i%7-3)*.0005,(i%11-5)*.0003);
  if(i%10===0){
   engine.project_visual(.63,16/9,2);
   hash.update(Buffer.from(state.buffer));hash.update(Buffer.from(visual.buffer));
  }
 }
 assert.equal(hash.digest('hex'),expected,track+' keeps exact state and camera');
 assert.equal(handCalls,0,track+' with a loaded suit has no consumer for the old geometry');
 if(slot===1){
  engine.select_arm(0);engine.tick(0,0,0,0);
  assert.equal(handCalls,1,'the standalone engine observer remains supported');
 }
}
console.log('PASS actual loaded-suit Training/EVA/reentry lifecycle: identical state/camera and zero unused hand meshes');

import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
const deck=process.argv[2],receipt=JSON.parse(fs.readFileSync(path.join(deck,'preview-receipt.json')));
const hudOverride=process.argv[3],engineOverride=process.argv[4];
const mod=id=>new WebAssembly.Module(fs.readFileSync(id==='flight_hud'&&hudOverride?hudOverride:id==='engine'&&engineOverride?engineOverride:path.join(deck,receipt.files['wasm/'+id+'.wasm'].url)));
const decode=new TextDecoder("utf-8",{fatal:true});
function load(id,namespace="",callbacks={},linked={}){
 const m=mod(id),i={};
 for(const {module,name} of WebAssembly.Module.imports(m))(i[module]??={})[name]=(...a)=>(module===namespace?callbacks[name]?.(...a):undefined)??0;
 const e=new WebAssembly.Instance(m,{...i,...linked}).exports;e._start?.();return e;
}
const menu=load('menu'),session=load('session');
function keyCode(s){const word=i=>(s.charCodeAt(i)||0)+(s.charCodeAt(i+1)||0)*65536+(s.charCodeAt(i+2)||0)*4294967296;
 return menu.keyboard_code(s.length,word(0),word(3),word(6),word(9));
}
const maxSpeed=f=>Math.max(...f.slice(5,8).map(Math.abs));
function scenario(branded,coarse,attempt){
 let frame,hud,labels, e,w;
 e=load('engine','orbital',{frame(p,n){frame=Array.from(new Float32Array(e.memory.buffer,p,n));},hud_view(p,n){hud=Array.from(new Float64Array(e.memory.buffer,p,n));}});
 const pointer=load('pointer','pointer_view',{
  camera(op,value){return e.camera_gesture(op,value,0);},
  stick(zone,width,x,y){e.input_stick(zone,width,x,y);}
 },{pointer_runtime:e});
 w=load('flight_hud','flight_view',{text(s,p,n){
  assert(s>=0&&s<labels.length&&n>=0&&n<=512,"valid HUD text record");
  const value=decode.decode(new Uint8Array(w.memory.buffer,p,n));
  assert(!value.includes("\0"),"HUD text may not include unrelated binary data");
  labels[s]+=value;
 }},{flight_hud_engine:e});
 const key=(s,down)=>{
  const packet=menu.keyboard_flight(keyCode(s),Number(down),1,1,0,0,0,e.kit_status());
  const action=pointer.keyboard_dispatch(packet,Number(down));
  if(action>>4===1)e.input_key(action&15,1);
  if(action>>4===2)e.input_key(action&15,0);
  if(action>>4===5)return e.context_action();
  return action;
 };
 const read=()=>{
  e.hud_view();labels=Array(8).fill('');
  const r=hud;
  w.flight_packet(r[15],frame[16],r[16],r[17],r[18],r[19],r[20],r[21],r[22],r[6],r[5],Number(coarse),r[8],e.kit_status(),r[4]);
  const full=labels;
  labels=Array(5).fill("");
  w.flight_native_observe(1,Number(coarse));
  assert.deepEqual(labels,[4,0,1,3,6].map(i=>full[i]),"linked flight HUD must expose the same five visor fields");
  assert.deepEqual(hud,hud.map((_,lane)=>e.hud_record_value(lane)));
  assert.deepEqual(frame,frame.map((_,lane)=>e.flight_record_value(lane)));
  return full.filter(Boolean);
 };
 e.frame_enter_exercise(Number(session.exercise_entry(1,0)),1);
 if(branded)e.opening_attitude(Number(session.opening_portrait(coarse?390:1280,coarse?844:720)));
 let clock=0;
 const step=()=>{clock+=1000/60;return e.frame_input_alpha(1000/60,1,clock);};
 // After the opening UI hands control to EVA, canonical policy resets inputs and the fixed accumulator.
 e.input_clear();e.input_advance(0,0);
 const start=[...frame.slice(0,8)],startHint=read();
 for(let i=0;i<90;i++)step();
 const idle=[...frame.slice(0,8)],idleHint=read();
 if(branded&&attempt==='aim-then-forward'){
  if(coarse){
   assert.equal(pointer.free_begin(4,1,1,50,50),1);
   assert.equal(pointer.free_move(4,1,253,186),1,'touch drag enters the real look route');
   assert.equal(pointer.free_end(4,1,0,253,186),0,'drag is not a tap');
  }else{
   for(let i=0;i<5;i++){
    const source=pointer.desktop_motion(1,1,0,1,0,0,212/5,136/5);
    assert.ok(source,'desktop mouse motion over the playable canvas is admitted');
    pointer.pointer_look(2,source-1,212/5,136/5);
   }
  }
  const before=frame.slice(3,5);step();
  assert.ok(Math.hypot(frame[3]-before[0],frame[4]-before[1])>.1,'the announced input actually turns the head');
 }
 if(coarse){
  assert.equal(pointer.thumb_input(2,1,8,1,1,1,390,300,720),1);
  assert.equal(pointer.thumb_input(3,1,8,1,1,1,390,300,678),1);
 }else key('ArrowUp',true);
 let reached=-1,reachHint=[],offer=0;
 for(let i=0;i<240;i++){
  step();if(frame[10]===1){reached=i+1;reachHint=read();offer=hud[8];break;}
 }
 if(coarse){assert.equal(pointer.thumb_input(4,1,8,1,1,1,390,300,678),1);e.input_release(1);}else key('ArrowUp',false);
 let selected=0;
 if(reached>0){
  if(coarse){/* After a successful browser pick; this fixture does not render it. */e.equipment_activate(offer);selected=offer;}
  else selected=key('Space',true);
  for(let i=0;i<60&&frame[9]!==2;i++)step();
 }
 const reachedGrip=frame[9]===2;
 const hint=coarse?'Drag to aim at the lit rail. Right stick forward.':'Mouse to aim at the lit rail. ↑ to thrust.';
 if(!process.env.ORBITAL_FIRST_RAIL_MEASURE_ONLY)assert(startHint.includes(hint)&&idleHint.includes(hint),'launch copy names the actual look input before thrust');
 assert(maxSpeed(idle)<1e-12,'fresh EVA does not drift to the rail without an input');
 const expected=!branded||attempt==='aim-then-forward';
 assert.equal(reachedGrip,expected,'the intended first rail accepts the matched desktop/touch route');
 if(expected){
  assert.equal(reached,55,'canonical thrust reaches grip range at the existing fixed-step pace');
  assert.equal(selected,2,'both routes select the real first rail');
  assert(reachHint.includes(coarse?'Tap the highlighted metal of the rail to grip it.':'Press Space to grip it.'));
 }
 console.log(JSON.stringify({branded,coarse,attempt,start,idle,startHint,idleHint,reached,reachedGrip,selected,reachHint,last:frame.slice(0,11)}));
}
for(const coarse of [false,true])for(const branded of [false,true]){
 scenario(branded,coarse,'forward');
 if(branded)scenario(branded,coarse,'aim-then-forward');
}

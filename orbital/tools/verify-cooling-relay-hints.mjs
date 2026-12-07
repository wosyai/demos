import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {nativeWasi} from '../web/browser-boundary.mjs';

export function bindCoolingHints(engine) {
 const load=env=>readFileSync(process.env[env]);
 let secondaryCopy='', menu;
 const keyboardOnly=env=>{
  const mod=new WebAssembly.Module(load(env)), imports={};
  for(const {module,name} of WebAssembly.Module.imports(mod))
   (imports[module]??={})[name]=module==='menu_view'&&name==='text'
    ? (slot,part,p,n)=>{secondaryCopy+=new TextDecoder().decode(new Uint8Array(menu.memory.buffer,p,n));}
    : ()=>{throw Error('Unexpected keyboard import: '+name)};
  return new WebAssembly.Instance(mod,imports).exports;
 };
 menu=keyboardOnly('ORBITAL_MENU_WASM');
 const pointer=keyboardOnly('ORBITAL_POINTER_WASM');
 menu._start?.();pointer._start?.();
 const strings=[],touch=[];
 const copy=(buffer,p,n)=>buffer.push(new TextDecoder().decode(new Uint8Array(hud.memory.buffer,p,n)));
 let hud,row;
 hud=new WebAssembly.Instance(new WebAssembly.Module(load('ORBITAL_MISSION_WASM')),{
  wasi_snapshot_preview1:nativeWasi("Mission HUD"),
native_numeric_record:{number_at(){throw new Error("Unexpected native observation");},present(){return 0;}},  mission_scene:engine,
  mission_browser:{effect(){throw new Error("Unexpected keyboard effect");}},
  native_document:{event_effect(){throw new Error("Unexpected DOM event effect");},listen(){throw new Error('Unexpected event declaration');},listen_global(){throw new Error('Unexpected global event declaration');},hidden(){throw new Error('Unexpected touch visibility');},text_slice(){throw new Error('Unexpected touch label');}},
  mission_view:{
   mission_text_slot(){},mission_display(){},
   mission_prompt:(p,n)=>row=Array.from(new Float64Array(hud.memory.buffer,p,n)),
   mission_copy:(p,n)=>copy(strings,p,n),mission_touch_copy:(p,n)=>copy(touch,p,n),
   mission_metric_text(){},mission_metric_integer(){}
  }
 }).exports;
 hud._start?.();hud.mission_hud_copy();hud.mission_hud_touch_labels();
 const labels=strings.join('').split('\n'),buttons=touch.join('').split('\n');
 function keyCode(code){
  const word=i=>(code.charCodeAt(i)||0)+(code.charCodeAt(i+1)||0)*65536+(code.charCodeAt(i+2)||0)*4294967296;
  return menu.keyboard_code(code.length,word(0),word(3),word(6),word(9));
 }
 return {
  checkRelayService(){
   const packet=engine.mission_message();
   assert.equal(packet&255,6,'read the normal intact Relay service cue after refill');
   const reachable=Boolean(packet&16384), job=(packet>>12)&3;
   for(const coarse of [0,1]){
    assert.equal(hud.mission_hud_view(coarse,0,1,1,0,0,0,100),1);
    const [objective,help,compact,prompt]=row.slice(1,5).map(i=>labels[i]);
    console.log('RELAY CONTROL CUE',JSON.stringify({reachable,job,coarse,objective,help,compact,prompt}));
    assert.equal(objective,'Service the relay');
    assert.match(help,job===0?/dish dial/:/dish lock/);
    if(process.env.ORBITAL_HUD_MEASURE_ONLY)continue;
    assert.equal(prompt,reachable?(coarse?'Tap a service control within reach.':'Press Space at the service controls.'):(coarse?'Tap “Release berth”.':'Shift+E to release.'));
    if(reachable&&!coarse){
     const key=menu.keyboard_flight(keyCode('Space'),1,1,1,0,0,0,engine.kit_status());
     assert.equal(pointer.keyboard_dispatch(key,1)>>4,5,'promised key dispatches the real nearby equipment action');
    }
   }
  },
  checkDockBrake(result){
   assert.equal(hud.mission_hud_notice(result,100),1);
   for(const coarse of [0,1]){
    assert.equal(hud.mission_hud_view(coarse,0,1,1,0,0,0,110),1);
    const [objective,help,compact,prompt]=row.slice(1,5).map(i=>labels[i]);
    console.log('DOCK BRAKE CUE',JSON.stringify({coarse,objective,help,compact,prompt}));
    if(!process.env.ORBITAL_HUD_MEASURE_ONLY){
     assert.equal(help,'Thrust opposite your drift until speed is 0.3 m/s or less.');
     assert.equal(compact,'Thrust against drift');
    }
   }
  },
  reverseKey(down){
   const action=pointer.keyboard_dispatch(menu.keyboard_flight(keyCode('ArrowDown'),Number(down),1,1,0,0,0,engine.kit_status()),Number(down));
   assert.equal(action>>4,down?1:2);
   engine.input_key(action&15,Number(down));
  },
  checkWrongRelayPart(docked){
   for(const coarse of [0,1]){
    assert.equal(hud.mission_hud_view(coarse,0,1,1,0,0,0,100),1);
    const [objective,help,compact,prompt]=row.slice(1,5).map(i=>labels[i]);
    console.log('WRONG RELAY PART',JSON.stringify({docked,coarse,objective,help,compact,prompt}));
    assert.equal(objective,'Wrong part');
    if(process.env.ORBITAL_HUD_MEASURE_ONLY)continue;
    if(docked){
     assert.equal(help,'Release the berth, then drop the keyboard. Pick up the dish under Relay.');
     assert.equal(compact,'Release, then drop the keyboard');
     assert.equal(prompt,coarse?'Tap “Release berth”.':'Shift+E to release.');
    }else{assert.equal(prompt,coarse?'Tap “Drop part”.':'Press Q to drop the keyboard.');}
   }
  },
  dropWrongRelayPart(coarse){
   assert.equal(engine.network_route(2),0);
   assert.equal(engine.secondary_input(0,1,1,0,0),3);
   if(coarse){
    secondaryCopy='';
    const button=menu.secondary_packet(3,0,1);
    assert.equal(button,3);
    assert.equal(secondaryCopy,'Drop part');
    assert.equal(engine.secondary_input(1,1,1,0,button),3);
   }else{
    assert.equal(menu.keyboard_mission(keyCode('KeyQ'),1,0,0,0,1),6);
    assert.equal(engine.secondary_input(2,1,1,0,0),11);
   }
  },
  checkPowerPrerequisite(locked){
   for(const coarse of [0,1]){
    assert.equal(hud.mission_hud_view(coarse,0,1,1,0,0,0,100),1);
    const [objective,help,compact,prompt]=row.slice(1,5).map(i=>labels[i]);
    console.log('POWER PREREQUISITE',JSON.stringify({locked,coarse,objective,help,compact,prompt}));
    if(process.env.ORBITAL_HUD_MEASURE_ONLY)continue;
    assert.equal(Boolean(engine.mission_message()&32768),locked);
    if(locked){
     assert.equal(objective,'Relay service incomplete');
     assert.equal(help,'Release the berth and return to Relay. Power unlocks after Relay is secured.');
     assert.equal(compact,'Release for Relay');
     assert.equal(prompt,coarse?'Tap “Release berth”.':'Shift+E to release.');
    }else{
     assert.equal(objective,'Isolate Power');
     assert.equal(help,'Open the breaker before touching the module.');
     assert.equal(prompt,'');
    }
   }
  },
  checkPowerRecovery(docked){
   for(const coarse of [0,1]){
    assert.equal(hud.mission_hud_view(coarse,0,1,1,0,0,0,100),1);
    const [objective,help,compact,prompt]=row.slice(1,5).map(i=>labels[i]);
    assert.equal(objective,'Recover the module');
    console.log('POWER HUD',JSON.stringify({docked,coarse,objective,help,compact,prompt}));
    if(process.env.ORBITAL_HUD_MEASURE_ONLY)continue;
    if(docked){
     assert.equal(help,'Release the berth before grabbing the loose module.');
     assert.equal(compact,'Release the berth');
     assert.equal(prompt,coarse?'Tap “Release berth”.':'Shift+E to release.');
    }else{
     assert.equal(help,'Aim at the loose module, then click or tap it when in reach.');
     assert.equal(compact,'Aim and select the module.');
     assert.equal(prompt,'');
    }
   }
  },
  check(which){
   for(const coarse of [0,1]){
    assert.equal(hud.mission_hud_view(coarse,0,1,1,0,0,0,100),1);
    const [objective,help,compact,prompt]=row.slice(1,5).map(i=>labels[i]);
    console.log('COOLING HUD',JSON.stringify({which,coarse,objective,help,compact,prompt}));
    if(process.env.ORBITAL_HUD_MEASURE_ONLY)continue;
    if(which==='ready-relay'){
     assert.equal(prompt,coarse?'Tap “Release berth”.':'Shift+E to release.');
     assert.equal(objective,'Ready for the relay');
     assert.match(help,/follow the visor marker to Relay/);
     assert.equal(compact,'Release for Relay');
    }else{
     const object=which==='socket-remote'?'socket':'latch';
     assert.match(help,new RegExp('toward the marked '+object));
     assert.match(help,/Stay docked/);
     assert.equal(compact,'Move closer to the '+object+'.');
     assert.equal(prompt,coarse?'Use the movement stick. Stay tethered.':'Use the movement keys. Stay tethered.');
    }
   }
  },
  rejectQ(){
   assert.equal(engine.network_route(2),1);
   const intent=menu.keyboard_mission(keyCode('KeyQ'),1,0,0,0,1);
   assert.equal(intent,6,'Q routes to a secondary action');
   assert.equal(engine.secondary_input(2,1,1,0,0),0);
   assert.equal(engine.network_route(2),1,'Q cannot release the Cooling berth');
  },
  releaseByKeyboard(site=1){
   assert.equal(engine.network_route(2),site);
   const packet=menu.keyboard_flight(keyCode('KeyE'),1,1,1,0,8,0,engine.kit_status());
   assert.equal(pointer.keyboard_dispatch(packet,1)>>4,6,'Shift+E routes to berth release');
   engine.network_release(); // browser adapter's mechanical invocation
   assert.equal(engine.network_route(2),0);
  },
  releaseByTouch(site=1){
   assert.equal(engine.network_route(2),site);
   const options=[0,1].map(i=>hud.mission_hud_touch(1,1,i,0));
   const i=options.findIndex(v=>(v&255)===2);
   assert(i>=0);
   assert.equal(buttons[(options[i]>>8)&255],'Release berth');
   assert.equal(hud.mission_hud_apply_touch(2,1,1,i,options[i],1),1);
   assert.equal(engine.network_route(2),0);
  }
 };
}

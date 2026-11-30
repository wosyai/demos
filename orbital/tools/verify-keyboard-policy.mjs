import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {browserKeyCode} from '../web/keyboard_transport.mjs';
const w=new WebAssembly.Module(readFileSync(process.argv[2]));
const imports={};
for(const {module,name} of WebAssembly.Module.imports(w))(imports[module]??={})[name]=()=>0;
const {keyboard_flight:f,keyboard_mission:m,_start}=new WebAssembly.Instance(w,imports).exports;
_start();
const move=new Map([["KeyA",0],["ArrowLeft",1],["KeyD",2],["ArrowRight",3],["KeyW",4],["ArrowUp",5],["KeyS",6],["ArrowDown",7],["ShiftLeft",10],["ShiftRight",11]]);
const opener=new Map([["ArrowLeft",40],["ArrowRight",41],["ArrowUp",42],["ArrowDown",43]]);
const shortcut=new Map([["KeyG",1],["KeyK",3],["KeyB",4],["KeyR",5]]);
function flight(code,down,active,playing,modified,blocked,repeat,kit){
 const slot=move.get(code);
 if(!down)return slot===undefined?0:33+slot;
 if(!active||modified||(blocked&1))return 0;
 if(!playing)return opener.get(code)??0;
 if(code==='KeyX')return 44;
 if(code==='KeyE'&&(blocked&8)&&kit===2)return repeat?256:302;
 if(code==='KeyE'||code==='Space'){
  if((blocked&2)||(code==='Space'&&(blocked&4)))return 0;
  return repeat?256:301;
 }
 return slot===undefined?0:257+slot;
}
function mission(code,down,modified,blocked,repeat,active){
 if(!down)return code==='KeyG'?2:0;
 if(modified||(blocked&1)||repeat)return 0;
 return shortcut.get(code)??(code==='KeyQ'&&active&&!(blocked&2)?6:0);
}
let total=0;
for(const code of new Set([...move.keys(),...shortcut.keys(), 'KeyX','KeyE','Space','KeyQ','Escape','KeyZ','Unidentified',''])){
 const id=browserKeyCode({code});
 for(let mask=0;mask<1024;mask++){
  const args=[mask&1,mask>>1&1,mask>>2&1,mask>>3&1,mask>>4&15,mask>>8&1,(mask>>9&1)*2];
  assert.equal(f(id,...args),flight(code,...args),[code,...args].join('/'));
  const ma=[args[0],args[3],args[4]&3,args[5],args[1]&&args[2]];
  assert.equal(m(id,...ma),mission(code,...ma),[code,...ma].join('/'));
  total+=2;
 }
}
console.log(total+' candidate commands match the former JavaScript across blocked focus, phases, movement, shortcuts, release and repeats');

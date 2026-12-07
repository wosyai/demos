import './fixtures/browser-shader-fetch.mjs';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import vm from 'node:vm';
import {nativeWasi,nativeDocument} from '../web/browser-boundary.mjs';
const w=new WebAssembly.Module(readFileSync(process.argv[2]));
const plaqueLink={},plaqueStart={},plaqueControls={};
const ids={"wosy-plaque-link":plaqueLink,"wosy-start-action":plaqueStart,"wosy-controls-action":plaqueControls};
const bindings=[],calls=[],browserEvents=[];
const routes=[
 ["menu",0,7],["resume",0,8],["pause-options",0,17],["pause-controls",0,18],["pause-back",0,19],
 ["pause-restart",0,6],["start",0,4],["training",1,4],["reentry",2,4],
];
for(const [id] of routes)ids[id]={addEventListener:(type,action)=>bindings.push([id,type,action])};
const menuDOM=nativeDocument({documentElement:{},getElementById:id=>ids[id]??null,defaultView:{addEventListener:(type,call)=>browserEvents.push([type,call])}});
const imports={wasi_snapshot_preview1:nativeWasi('Menu Presentation'),...menuDOM.imports};
for(const {module,name} of WebAssembly.Module.imports(w))(imports[module]??={})[name]??=()=>0;
const {keyboard_flight:f,keyboard_mission:m,keyboard_escape:esc,_start}=new WebAssembly.Instance(w,imports).exports;
_start();
const menuPolicy=new WebAssembly.Instance(w,imports).exports;
menuDOM.attach(menuPolicy.memory);menuPolicy._start();
menuDOM.registerEvents((slot,command,event)=>calls.push([event.origin,slot,command]),menuPolicy.flight_command_document);
assert.deepEqual(bindings.map(([id,type])=>[id,type]),routes.map(([id])=>[id,"click"]));
for(const [origin,,action] of bindings)action({origin});
assert.deepEqual(calls,routes);
const routesByEvent={keydown:[[0,1],[1,1],[2,1]],keyup:[[0,0],[1,0],[2,0]]};
const browserCalls=[];
menuDOM.registerEvents((slot,edge,event)=>browserCalls.push([event.type,slot,edge]),menuPolicy.keyboard_document_bindings);
assert.deepEqual(browserEvents.map(([event])=>event),["keydown","keyup","keyup","keydown","keydown","keyup"]);
for(const type of ["keydown","keyup"])for(const [event,run] of browserEvents)if(event===type)run({type});
for(const [event,routes] of Object.entries(routesByEvent))
 assert.deepEqual(browserCalls.filter(([type])=>type===event).map(([,slot,edge])=>[slot,edge]),routes);
const host=readFileSync(new URL('../web/host.mjs',import.meta.url),'utf8');
const encoder=host.slice(host.indexOf('function keyCode('),host.indexOf('function flightKeyboard('));
const {keyCode,keyMods,keyboardFocus,escapeKey}=vm.runInNewContext(
 encoder+'\n({keyCode,keyMods,keyboardFocus,escapeKey})',{menuPolicy,menuDOM});
for(const [key,expected] of [["Escape",1],["Esc",0],["escape",0],["EscapeX",0],["Escape\0",0]]){
 assert.equal(escapeKey({key}),expected);
}
for(let facts=0;facts<4096;facts++)for(const plaque of [null,plaqueLink,plaqueStart,plaqueControls]){
 const target=["select","input","textarea","[contenteditable]"];
 const ancestor=["button","select","input","dialog","textarea","[contenteditable]","a"];
 const node=plaque??{};
 const read=(features,i,name)=>features.indexOf(name)>=0&&Boolean(facts&1<<(i+features.indexOf(name)));
 node.matches=name=>read(target,0,name);
 node.closest=name=>read(ancestor,4,name)?node:null;
 const shift=Boolean(facts&2048);
 const expectedFlight=Number((facts&15)!==0||plaque!==null) |
  (Number(!!(facts&(16|32|64|128|512)))<<1) | (Number(!!(facts&1024))<<2) | (Number(shift)<<3);
 const expectedMission=Number(!!(facts&(16|64|128|256|512))) | (Number(!!(facts&32))<<1);
 assert.equal(keyboardFocus(0,node,shift),expectedFlight);
 assert.equal(keyboardFocus(1,node,shift),expectedMission);
}
const known=["","KeyA","ArrowLeft","KeyD","ArrowRight","KeyW","ArrowUp","KeyS","ArrowDown","ShiftLeft","ShiftRight","KeyX","KeyE","Space","KeyG","KeyK","KeyB","KeyR","KeyQ"];
const variations=new Set(known);
for(const code of known.slice(1)){
 for(let i=0;i<code.length;i++){
  for(const c of ['\0','A','a','\uffff','\ud800',String.fromCharCode(code.charCodeAt(i)+256)])
   variations.add(code.slice(0,i)+c+code.slice(i+1));
  variations.add(code.slice(0,i)+code.slice(i+1));
 }
 variations.add(code+'\0');variations.add('\0'+code);variations.add(code+'Extra');
}
for(const code of variations)assert.equal(keyCode({code}),Math.max(0,known.indexOf(code)),JSON.stringify(code));
for(let bits=0;bits<8;bits++)
 assert.equal(keyMods({altKey:!!(bits&1),ctrlKey:!!(bits&2),metaKey:!!(bits&4)}),Number(bits!==0));
console.log(variations.size+' exact UTF-16 code cases and 8 browser modifier masks');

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
 const id=keyCode({code});
 for(let mask=0;mask<1024;mask++){
  const args=[mask&1,mask>>1&1,mask>>2&1,mask>>3&1,mask>>4&15,mask>>8&1,(mask>>9&1)*2];
  assert.equal(f(id,...args),flight(code,...args),[code,...args].join('/'));
  const ma=[args[0],args[3],args[4]&3,args[5],args[1]&&args[2]];
  assert.equal(m(id,...ma),mission(code,...ma),[code,...ma].join('/'));
  total+=2;
 }
}
console.log(total+' candidate commands match the former JavaScript across blocked focus, phases, movement, shortcuts, release and repeats');

let was=false,until=0;
function baselineEscape(event,modified,repeat,playing,phase,active,dialog,panel,now){
 if(event===1||event===2){was=false;return 0;}
 if(event===3){if(active&&playing){until=now+250;return 2;}return 0;}
 if(event===4){if(!was&&now>=until){was=true;return 259;}return 256;}
 if(event!==0||modified)return 0;
 if(!playing)return phase===1?257:0;
 if(!active&&dialog&&panel>1&&!repeat&&!was){was=true;return 260;}
 if(active){if(!repeat&&!was){was=true;return 258;}return 256;}
 return dialog&&(repeat||was||now<until)?256:0;
}
let seed=7291,now=0;
const rand=n=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)>>>16)%n;
const escaped=new Set();
for(let i=0;i<40000;i++){
 now+=rand(75);
 const args=[rand(5),rand(2),rand(2),rand(2),rand(4),rand(2),rand(2),rand(4),now];
 const a=baselineEscape(...args);
 assert.equal(esc(...args),a,args.join('/'));
 escaped.add(a);
}
assert.deepEqual([...escaped].sort((a,b)=>a-b),[0,2,256,257,258,259,260]);
console.log('40000 Escape events match former Chrome handling, including native dialog, boot, repeats and lock loss');

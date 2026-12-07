import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {pathToFileURL} from "node:url";
const {nativeBoot,nativeBootExports,registerNativeBootEvents,bindSwitch}=await import(pathToFileURL(process.argv[2]));
const sequence=[],device=[],store=[];
let selected=null,muted=false,pressed=null;
const button={
 setAttribute(key,value){assert.equal(key,"aria-pressed");pressed=value;},
 addEventListener(type,handler){sequence.push(type);assert.equal(selected,null);selected=handler;}
};
const document={
 defaultView:{},documentElement:{setAttribute(){},removeAttribute(){}},
 getElementById:id=>id==="pause-suit-audio"?button:undefined
};
await nativeBoot(document,{dataset:{wosyShell:readFileSync(process.argv[3]).toString("base64"),wosyAssets:"{}"}},()=>{},"?entry=orbital");
const wasm=nativeBootExports(document);
assert.ok(wasm);
const audio={
 setMuted(value){device.push(["mute",value]);},
 setActive(value){device.push(["active",value]);},
 unlock(event){device.push(["unlock",event]);return Promise.resolve(true);}
};
const policy={
 key:"sample",
 preference(op,n,cp){assert.ok(op!==0||(n===0&&cp===0));return op===1?(muted?49:48):+muted;},
 switch(op,trusted,repeat){
  if(op===2){if(!trusted)return 0; muted=!muted;return muted?3:5;}
  if(op===0){assert.equal(repeat,0);return trusted;}
  if(op===1){device.push(["result",trusted]);return trusted;}
  return 0;
 },
 mute(){return muted;}
};
const storage={getItem:()=>null,setItem:(key,value)=>store.push([key,value])};
const sound=bindSwitch({policy,audio,button,storage});
assert.equal(selected,null);
registerNativeBootEvents(document,(_slot,_op,event)=>sound.toggle(event),wasm.opening_sound_events);
assert.deepEqual(sequence,["click"]);
selected({isTrusted:false});assert.equal(device.length,1);assert.equal(store.length,0);
const turnOff={isTrusted:true};selected(turnOff);
assert.equal(pressed,"true");
const turnOn={isTrusted:true};selected(turnOn);
await new Promise(resolve=>setImmediate(resolve));
assert.equal(pressed,"false");
assert.deepEqual(device,[["mute",false],["mute",true],["mute",false],["active",true],["unlock",turnOn],["result",1]]);
assert.deepEqual(store,[["sample","1"],["sample","0"]]);
console.log("PASS authored sound control forwards original trusted activation and exact browser mute/storage effects");

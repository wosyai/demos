import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {pathToFileURL} from "node:url";
const {nativeBoot,nativeBootExports,registerNativeBootEvents,bindAudio,bindSwitch}=await import(pathToFileURL(process.argv[2]));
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
 voices:()=>0,clock:()=>-1,emit:()=>0,setArc(){},
 setMuted(value){device.push(["mute",value]);},
 setActive(value){device.push(["active",value]);},
 unlock(event){device.push(["unlock",event]);return Promise.resolve(true);}
};
const module=new WebAssembly.Module(readFileSync(process.argv[4]));
const links={scene:{}};
for(const {module:namespace,name} of WebAssembly.Module.imports(module))
 if(namespace==="scene")links.scene[name]=()=>assert.fail("The sound toggle must not inspect gameplay");
const key="wosy.orbital.soundMuted";
const storage={getItem(k){assert.equal(k,key);return null;},setItem:(key,value)=>store.push([key,value])};
const policy=await bindAudio({module,links,device:audio,storage:()=>storage});
const sound=bindSwitch({policy,audio,button});
assert.equal(selected,null);
registerNativeBootEvents(document,(_slot,_op,event)=>sound.toggle(event),wasm.opening_sound_events);
assert.deepEqual(sequence,["click"]);
selected({isTrusted:false});assert.equal(device.length,1);assert.equal(store.length,0);
const turnOff={isTrusted:true};selected(turnOff);
assert.equal(pressed,"false");
const turnOn={isTrusted:true};selected(turnOn);
await new Promise(resolve=>setImmediate(resolve));
assert.equal(pressed,"true");
assert.deepEqual(device,[["mute",false],["mute",true],["mute",false],["active",true],["unlock",turnOn]]);
assert.deepEqual(store,[[key,"1"],[key,"0"]]);
assert.equal(sound.ready(),true);
const restore=await bindAudio({module,links,device:audio,storage:()=>({getItem:()=> "1"})});
const restored=bindSwitch({policy:restore,audio,button});
assert.equal(restored.enabled(),false);
assert.equal(pressed,"false");
const unavailable=await bindAudio({module,links,device:audio,storage:()=>{throw new Error("Storage denied");}});
const usable=bindSwitch({policy:unavailable,audio,button});
assert.equal(usable.enabled(),true);
assert.equal(pressed,"true");
usable.toggle({isTrusted:true});
assert.equal(usable.enabled(),false);
console.log("PASS authored sound control forwards original trusted activation and exact browser mute/storage effects");

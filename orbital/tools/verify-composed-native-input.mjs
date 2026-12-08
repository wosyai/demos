import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {bindPointerIntent} from "./fixtures/pointer-fixture.mjs";
import {nativeDocument,nativeWasi} from "../web/browser-boundary.mjs";
const [menuPath,pointerPath]=process.argv.slice(2);
const windowHandlers=new Map();
const view={addEventListener(type,callback){
 const group=windowHandlers.get(type)??[];
 group.push(callback);windowHandlers.set(type,group);
}};
const port=nativeDocument({documentElement:{},defaultView:view});
const wasm=new WebAssembly.Module(readFileSync(menuPath));
const linked={...port.imports,wasi_snapshot_preview1:nativeWasi("Input fixture")};
for(const {module,name} of WebAssembly.Module.imports(wasm))(linked[module]??={})[name]??=()=>0;
const menu=new WebAssembly.Instance(wasm,linked).exports;
port.attach(menu.memory);menu._start();
const effects=[],actions=[];
const pointer=await bindPointerIntent(readFileSync(pointerPath),()=>0,()=>{},()=>{},()=>0,()=>{},()=>{},(slot,command,v,t)=>{
 effects.push([slot,command,v,t]);
 if(slot===0)port.imports.native_document.event_effect(command);
});
port.registerEvents((slot,down,input)=>{
 actions.push(slot);
 if(slot!==0)return;
 const id=menu.keyboard_native_code();
 const packet=menu.keyboard_flight(id,down,1,1,0,input.blocked??0,0,input.kit??0);
 pointer.keyboard_route(packet,down,2,0,input.timeStamp);
},menu.keyboard_document_bindings);
const run=(type,code,timeStamp,kit=0,blocked=0)=>{
 actions.length=0;effects.length=0;
 let prevented=0;
 for(const callback of windowHandlers.get(type))callback({code,key:"",timeStamp,kit,blocked,preventDefault(){prevented++;}});
 assert.deepEqual(actions,[0,1,2]);
 assert.equal(prevented,effects.filter(([slot])=>slot===0).length);
 return effects.map(x=>[...x]);
};
assert.deepEqual(run("keydown","KeyA",23),[[0,1,0,23],[3,0,1,23]]);
assert.deepEqual(run("keyup","KeyA",26),[[3,0,0,26]]);
assert.deepEqual(run("keydown","KeyE",71,2,8).slice(-3),[[6,0,0,0],[7,0,0,71],[8,0,0,71]]);
console.log("PASS raw native Window keyboard → WOSY menu → WOSY pointer → platform action receipts");

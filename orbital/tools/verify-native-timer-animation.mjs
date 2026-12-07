import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {nativeDocument,nativeWasi} from '../web/browser-boundary.mjs';
let ordinal=0;const scheduled=new Map(),calls=[],fired=[];
const realm={
 setTimeout(run,delay){const id=++ordinal;scheduled.set(id,{run,delay});return id;},
 clearTimeout(id){scheduled.delete(id);},
};
const node={hidden:true,textContent:'',
 getAnimations(){return [{cancel(){calls.push("cancel");}}];},
 animate(rows,time){calls.push({rows,time});},
};
const port=nativeDocument({documentElement:{},defaultView:realm,getElementById:id=>id==="visor-zoom"?node:null});
const memory=new WebAssembly.Memory({initial:1});
port.attach(memory);
new TextEncoder().encodeInto("visor-zoom",new Uint8Array(memory.buffer));
const native=port.imports.native_document;
port.bindTimers(slot=>fired.push(slot));
native.timer_start(8,43);const stale=scheduled.get(1).run;
native.timer_start(3,29);native.timer_start(8,70);
stale();assert.equal(fired.length,0);
scheduled.get(3).run();assert.deepEqual(fired,[8]);
native.timer_cancel(3);assert.equal(scheduled.has(2),false);
assert.equal(native.animation_available(0,10),1);
native.animation_begin(0,10);
native.animation_opacity(0,.65);native.animation_opacity(1,.25);
native.animation_play(700);
assert.deepEqual(calls.splice(0),['cancel',{rows:[{offset:0,opacity:.65},{offset:1,opacity:.25}],time:700}]);
assert.throws(()=>native.animation_opacity(0,1),/keyframe/);

if(process.argv[2]){
 const mod=await WebAssembly.compile(readFileSync(process.argv[2]));
 const open=nativeDocument({documentElement:{},defaultView:realm,getElementById:id=>id==="visor-zoom"?node:null});
 const imports={...open.imports,wasi_snapshot_preview1:nativeWasi("Menu")};
 for(const {module,name} of WebAssembly.Module.imports(mod))(imports[module]??={})[name]??=()=>0;
 const e=new WebAssembly.Instance(mod,imports).exports;open.attach(e.memory);e._start?.();open.bindTimers(e.zoom_document_timer);
 const emit=(notify,zoom,active,first,reduced=0)=>open.renderText(e.zoom_document_flash,notify,zoom,active,first,reduced);
 scheduled.clear();
 emit(0,3,1,1);emit(1,3,0,1);emit(1,3,1,0);
 assert.equal(calls.length,0);assert.equal(scheduled.size,0);assert.equal(node.hidden,true);
 emit(1,3,1,1);
 assert.match(node.textContent,/^VISOR 3(?:[.,]0)?×$/);
 assert.equal(node.hidden,false);
 assert.deepEqual(calls.splice(0),['cancel',{
   rows:[{offset:0,opacity:1},{offset:.6,opacity:1},{offset:1,opacity:0}],time:1200,
 }]);
 const timer=[...scheduled.values()][0];assert.equal(timer.delay,1200);
 emit(1,4,1,1,1);
 assert.equal(calls.length,0);timer.run();assert.equal(node.hidden,false);
 [...scheduled.values()].at(-1).run();assert.equal(node.hidden,true);
 emit(1,2,1,1,1);e.zoom_document_hide();assert.equal(node.hidden,true);
}
console.log("PASS generic native timers and opacity frames; optional exact WOSY zoom timing");

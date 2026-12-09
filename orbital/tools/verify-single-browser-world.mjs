import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {readFile} from "node:fs/promises";
import {resolve} from "node:path";
import {runBrowserModule} from "../platform/browser.mjs";
const path=resolve(process.argv[2]), read=name=>readFile(resolve(path,name));
const documentHtml=await readFile(resolve(path,"index.html"),"utf8");
const speedRole=documentHtml.includes('id="flight-speed-numeric"')?"flight-speed-numeric":"flight-speed";
const pinnedRelay=documentHtml.match(/<meta id="assets\/relay-debris\.mesh" data-wosy-resource="\.\/(relay-debris\.[0-9a-f]{16}\.mesh)">/)?.[1];
const readRuntime=async name=>{
 if(name!=="relay-debris.mesh"||!pinnedRelay)return read(name);
 const bytes=await read(pinnedRelay);
 assert.equal(pinnedRelay,`relay-debris.${createHash("sha256").update(bytes).digest("hex").slice(0,16)}.mesh`);
 return bytes;
};
const sources=new Map(await Promise.all(["sky-vertex.glsl","sky-fragment.glsl","station-vertex.glsl","station-fragment.glsl","orbital-engine.wasm","earth.jpg","moon-relief.webp","flight-labels.wasm","suit-audio.wasm","cargo-policy.wasm","turned-mesh.wasm","cartridge-vertex.glsl","cartridge-fragment.glsl","power-vertex.glsl","power-fragment.glsl","pressure-skin.jpg","cargo-fascia.jpg","thermal-panel.jpg","debris-policy.wasm","relay-debris.mesh","debris-vertex.glsl","debris-fragment.glsl","mission-copy.wasm"].map(async name=>[name,await readRuntime(name)])));
const withApollo=process.argv.includes("--apollo");
if(withApollo){
 for(const name of ["apollo-pose.wasm","apollo-weighted-vertex.glsl","apollo-weighted-fragment.glsl",
  "apollo-body-atlas.webp","apollo-body-rig.json","apollo-body.vertices","apollo-body.indices"])sources.set(name,await read(name));
}

const wasmName=documentHtml.match(/data-wasm="\.\/(main\.[0-9a-f]{16}\.wasm)"/)?.[1];
assert(wasmName,"test the WOSY entry actually referenced by the package");
const wasm=new WebAssembly.Module(await readFile(resolve(path,wasmName)));
function environment(failing=""){
 const effects=[],fetches=[],listeners=new Map(),pointer=new Map(),frameCallbacks=[],metrics=new Map();
 const gl={
  drawingBufferWidth:384,drawingBufferHeight:720,
  isContextLost(){return false;},getError(){return 0;},
  getParameter(code){assert.equal(code,3386);return Int32Array.of(2048,4096);},
  createShader:kind=>({kind}),shaderSource:(shader,s)=>{shader.source=s;},compileShader:shader=>effects.push(["compile",shader.kind,shader.source]),
  getShaderParameter:(_shader,parameter)=>parameter===35713,
  createProgram:()=>({objects:[]}),attachShader:(program,shader)=>program.objects.push(shader),linkProgram:program=>effects.push(["link",program.objects.length]),
  getProgramParameter:(_program,parameter)=>parameter===35714,deleteShader:()=>{},deleteProgram:()=>{},
  createVertexArray:()=>({}),createBuffer:()=>({}),deleteVertexArray:()=>{},bindVertexArray() {},bindBuffer() {},
  bufferData(target,data,usage){
   if(target===35345){
    assert.equal(usage,35048);assert.equal(data.length,1424);assert(data.every(Number.isFinite));
    effects.push(["apollo-palette",createHash("sha256").update(new Uint8Array(data.buffer,data.byteOffset,data.byteLength)).digest("hex")]);
   }else if(usage===35048){
    assert.equal(target,34962);assert(data instanceof Float32Array&&data.length>0&&data.length%24===0);
    effects.push(["pressure-glove",data.length,Array.from(data.subarray(0,12))]);
   }else{
    assert.equal(usage,35044);
    const payload=data.length===55800?createHash("sha256").update(new Uint8Array(data.buffer,data.byteOffset,data.byteLength)).digest("hex"):null;
    effects.push(["GPU",target,data.length,data.buffer,payload]);
   }
  },
  bufferSubData(target,offset,data){
   if(target===35345){
    assert.equal(offset,0);assert.equal(data.length,1424);assert(data.every(Number.isFinite));
    effects.push(["apollo-palette",createHash("sha256").update(new Uint8Array(data.buffer,data.byteOffset,data.byteLength)).digest("hex")]);
   }else effects.push(["GPU update",target,offset,data.length]);
  },
  getUniformBlockIndex(_program,name){assert.equal(name,"ApolloJoints");return 0;},
  uniformBlockBinding(_program,index,slot){assert.equal(index,0);assert.equal(slot,3);},
  bindBufferBase(target,slot,buffer){assert.equal(target,35345);assert.equal(slot,3);assert(buffer);},
  enableVertexAttribArray(){},vertexAttribPointer(){},clear(){},depthMask(){},enable(){},disable(){},
  drawElements(mode,count,indexType,offset){effects.push(["indexed-draw",mode,count,indexType,offset]);},
  getUniformLocation:(_program,field)=>({field}),useProgram:()=>{},
  createTexture(){return {};},activeTexture(unit){effects.push(["unit",unit]);},bindTexture(){},texParameteri(){},
  texImage2D(target,level,internal,layout,type,bitmap){
   assert.equal(target,3553);assert.equal(level,0);assert.equal(internal,layout);assert.equal(type,5121);
   assert(bitmap.bytes.equals(sources.get(bitmap.name)));effects.push(["surface-upload",bitmap.name,layout]);
  },
  generateMipmap(){},deleteTexture(){},uniform1i(loc,v){effects.push([loc.field,v]);},
  uniformMatrix3fv:(loc,transpose,body)=>{assert.equal(transpose,false);assert.equal(body.length,9);effects.push([loc.field,...body]);},
  uniform4f:(loc,...args)=>effects.push([loc.field,...args]),
  uniform1f:(loc,value)=>effects.push([loc.field,value]),
  uniform2f:(loc,...args)=>effects.push([loc.field,...args]),uniform3f:(loc,...args)=>effects.push([loc.field,...args]),
  viewport:(...args)=>effects.push(["viewport",...args]),drawArrays:(...args)=>effects.push(["draw",...args])
 };
 const canvas={
  clientWidth:384,clientHeight:720,
  get width(){return gl.drawingBufferWidth;},set width(n){gl.drawingBufferWidth=n;},
  get height(){return gl.drawingBufferHeight;},set height(n){gl.drawingBufferHeight=n;},
  addEventListener(kind,callback){pointer.set(kind,callback);},
  getContext(kind){assert.equal(kind,"webgl2");return gl;}
 };
 class AudioContext {
  sampleRate=48000;
  state="suspended";
  currentTime=1;
  destination={};
  constructor(){effects.push(["audio-context"]);}
  resume(){this.state="running";effects.push(["audio-resume"]);return Promise.resolve();}
  createGain(){return {gain:{value:0},connect(){},disconnect(){}};}
  createBuffer(channels,frames,rate){
   assert.equal(channels,1);assert.equal(rate,48000);
   const track=new Float32Array(frames);
   return {getChannelData(lane){assert.equal(lane,0);return track;}};
  }
  createBufferSource(){
   const target={playbackRate:{value:0},events:new Map(),connect(){},disconnect(){},
    addEventListener(name,x){this.events.set(name,x);},
    removeEventListener(name,x){assert.equal(this.events.get(name),x);this.events.delete(name);},
    start(){effects.push(["audio-start",this,this.buffer.getChannelData(0)]);},stop(){}};
   return target;
  }
 }
 const nodes=new Map();
 const document={
  createTextNode(value){return {value};},
  title:"loading",addEventListener(kind,listener){listeners.set(kind,listener);},
  getElementById(id){
   if(id!=="view"){
    if(id==="pause-suit-audio"&&!documentHtml.includes('id="pause-suit-audio"'))return null;
    if(id==="flight-speed-numeric"&&speedRole!==id)return null;
    assert(["pause-suit-audio","flight-status","flight-speed","flight-speed-numeric","flight-fuel","flight-fuel-capacity","flight-oxygen","objective","tip","action","short","section","marker","instruction","systems","sound-toggle","audio-caption","flight-context","flight-push","world-waypoint","flight-undock","early-flight","mission-flight","mission-section","mission-objective","mission-help","mission-compact","mission-action"].includes(id), `Unexpected native world fixture role: ${id}`);
    if(!nodes.has(id))nodes.set(id,{isSameNode(candidate){return this===candidate;},
      style:{setProperty(key,value){metrics.set(id+":"+key,value);}},set textContent(value){metrics.set(id,String(value));},
      appendChild(node){metrics.set(id,(metrics.get(id)??"")+node.value);},
      set hidden(value){metrics.set(id+":hidden",value);},
      setAttribute(key,value){metrics.set(id+":"+key,value);},
      addEventListener(kind,call){listeners.set(id+":"+kind,call);}});
    return nodes.get(id);
   }
   return canvas;
  }
 };
 const modules=new Map();
 const typeRuntime={compile:WebAssembly.compile,instantiate:async (...args)=>{
  try{const instance=await WebAssembly.instantiate(...args);if(instance.exports?.cargo_guidance)modules.set("engine",instance.exports);return instance;}catch(e){effects.push(["instantiate-error",e.message]);throw e;}
 }};
 const prefs=new Map();
 const api={document,WebAssembly:typeRuntime,TextDecoder,AudioContext,DataView,Float32Array,Uint16Array,
  localStorage:{getItem:key=>prefs.get(key)??null,setItem(key,value){prefs.set(key,value);}},devicePixelRatio:1,createImageBitmap(blob){
  return Promise.resolve({...blob,close(){effects.push(["surface-close",blob.name]);}});
 },requestAnimationFrame(callback){frameCallbacks.push(callback);return frameCallbacks.length;},location:{href:"https://test.invalid/local/index.html"},fetch(url){
  const name=url.split("/").at(-1);fetches.push(name);
  const bytes=sources.get(name),ok=!!bytes&&name!==failing;
  return Promise.resolve({ok,text:()=>Promise.resolve(bytes.toString("utf8")),json:()=>Promise.resolve(JSON.parse(bytes.toString("utf8"))),arrayBuffer:()=>Promise.resolve(Uint8Array.from(bytes).buffer),blob:()=>Promise.resolve({name,bytes})});
 }};
 return {api,effects,fetches,listeners,pointer,frameCallbacks,metrics,canvas,prefs,modules};
}
async function finish(app){
 for(let i=0;i<100&&app.world_ready()===1;i++)await new Promise(resolve=>setTimeout(resolve,1));
}
const live=environment(),app=await runBrowserModule(wasm,live.api);
assert.equal(app.world_ready(),1);
await finish(app);assert.equal(app.world_ready(),2);
assert.deepEqual(live.fetches,["sky-vertex.glsl","sky-fragment.glsl","earth.jpg","moon-relief.webp","pressure-skin.jpg","cargo-fascia.jpg","thermal-panel.jpg","station-vertex.glsl","station-fragment.glsl","flight-labels.wasm","orbital-engine.wasm"]);
const shaded=live.effects.filter(([tag])=>tag==="compile").map(([tag,kind,body])=>[tag,kind,Buffer.from(body)]);
for(const name of ["sky","station"])for(const [kind,stage] of [[35633,"vertex"],[35632,"fragment"]]){
 assert(shaded.some(([,seen,body])=>kind===seen&&body.equals(sources.get(name+"-"+stage+".glsl"))));
}
assert.deepEqual(live.effects.filter(([tag])=>tag==="surface-upload"),[["surface-upload","earth.jpg",6407],["surface-upload","moon-relief.webp",6408],["surface-upload","pressure-skin.jpg",6407],["surface-upload","cargo-fascia.jpg",6407],["surface-upload","thermal-panel.jpg",6407]]);
assert.deepEqual(live.effects.filter(([tag])=>tag==="surface-close"),[["surface-close","earth.jpg"],["surface-close","moon-relief.webp"],["surface-close","pressure-skin.jpg"],["surface-close","cargo-fascia.jpg"],["surface-close","thermal-panel.jpg"]]);
const gpu=live.effects.filter(([tag])=>tag==="GPU");
assert(gpu.length>1);assert(gpu.every(([,target,len])=>[34962,34963].includes(target)&&len>0));
assert.equal(gpu[0][3],gpu[1][3]);
let consumed=0;
const event={code:"ArrowLeft",preventDefault(){++consumed;}};
const initial=[0,1,2].map(i=>app.world_state(i));
live.listeners.get("keydown")(event);
for(let i=0;i<=32;i++){
 assert.equal(live.frameCallbacks.length,1);
 live.frameCallbacks.shift()(i*1000/60);
}
assert(live.effects.filter(([name])=>name==="draw").length>=33);
for(const [name,unit] of [["pressureMap",5],["fasciaMap",6],["thermalMap",7]]){
 assert(live.effects.some(([shaderKey,lane])=>shaderKey===name&&lane===unit));
}
assert(["FREE FLOAT","DRIFT","THRUST","HULL CONTACT"].includes(live.metrics.get("flight-status")));
assert(Number(live.metrics.get(speedRole))>=0,`the real package renders numeric speed into ${speedRole}`);
assert(Number(live.metrics.get("flight-fuel"))>0);
assert.equal(Number(live.metrics.get("flight-fuel-capacity")),50);
assert(Number(live.metrics.get("flight-oxygen"))>590&&Number(live.metrics.get("flight-oxygen"))<=600,"oxygen displays the seconds lane, not remaining propellant");
assert(Number(live.metrics.get("flight-oxygen"))>0);
assert((live.metrics.get("objective")??"").length>6);
assert((live.metrics.get("section")??"").length>3);
assert.equal(live.metrics.get("systems"),"SYSTEMS ONLINE");
for(let i=0;i<100&&!live.listeners.has("sound-toggle:click");i++)await new Promise(resolve=>setTimeout(resolve,1));
assert(live.fetches.includes("suit-audio.wasm"));
for(let i=0;i<150&&app.world_cargo_status()===1;i++)await new Promise(resolve=>setTimeout(resolve,1));
assert.equal(app.world_cargo_status(),2,JSON.stringify(live.effects.filter(([tag])=>tag==="instantiate-error")));
for(let i=0;i<150&&app.world_debris_status()===1;i++)await new Promise(resolve=>setTimeout(resolve,1));
assert.equal(app.world_debris_status(),2,JSON.stringify(live.effects.filter(([tag])=>tag==="instantiate-error")));
{
 const start=live.effects.length;
 assert.equal(app.opening_indexed_scene_begin(384,720,0.82),1);
 app.opening_indexed_scene_submit(1,12,2,3,1,0.24,1,0,0,0,1,0,0,0,-1);
 assert.equal(app.opening_indexed_scene_end(),1);
 const effects=live.effects.slice(start);
 assert(effects.some(([name,...basis])=>name==="bodyAxes"&&basis.join(",")==="1,0,0,0,1,0,0,0,-1"));
 assert(effects.some(([name,mode,count,format])=>name==="indexed-draw"&&mode===4&&count===1404&&format===5123));
 assert.equal(app.opening_indexed_scene_begin(384,720,0.82),1);
 const prior=live.effects.length;
 app.opening_indexed_scene_submit(8,12,2,3,1,0.24,1,0,0,0,1,0,0,0,1);
 assert.equal(app.opening_indexed_scene_end(),-1);
 assert(!live.effects.slice(prior).some(([name])=>name==="indexed-draw"));
 live.effects.splice(start);
 console.log("PASS canonical Relay indexed submissions preserve their complete pose on the original validated mesh");
}
for(let i=0;i<150&&app.world_mission_status()===1;i++)await new Promise(resolve=>setTimeout(resolve,1));
assert.equal(app.world_mission_status(),2,JSON.stringify(live.effects.filter(([tag])=>tag==="instantiate-error")));
const relayMeshUploads=live.effects.filter(([tag,target,n,bytes])=>tag==="GPU"&&bytes?.byteLength===126712).map(([,target,n])=>[target,n]);
assert.deepEqual(relayMeshUploads.flatMap(([target,n])=>[target,n]),[
 34962,12636,34963,1404,34962,3114,34963,660,34962,414,34963,96,34962,1278,34963,264,
 34962,3816,34963,822,34962,5616,34963,1218,34962,2340,34963,402]);

assert(live.effects.some(([tag,target,width,,digest])=>tag==="GPU"&&target===34962&&width===55800&&digest==="8d5e2b2adab45e72d9bcc60cb329eb0dcab0663346b0167202db93e240169d31"),
 "actual WOSY turned mesh uploads the original cartridge geometry");
assert(live.listeners.has("sound-toggle:click"),"world loads actual WOSY sound policy: "+JSON.stringify(live.effects.filter(([tag])=>tag==="instantiate-error")));
assert(!live.effects.some(([tag])=>tag==="audio-context"),"no sound context without explicit activation");
live.listeners.get("keydown")({code:"Tab",type:"keydown",isTrusted:true,preventDefault(){}});
await new Promise(resolve=>setTimeout(resolve,0));
assert(live.effects.some(([tag])=>tag==="audio-resume"));
assert.equal(app.sound_cue(2,1,.6,1,0),1);
const played=live.effects.find(([tag])=>tag==="audio-start");
assert(played&&played[2].some(x=>Math.abs(x)>.001),"native node receives one actual synthesized cue");
assert.equal(app.sound_count(),1);
played[1].events.get("ended")({});
assert.equal(app.sound_count(),0);
const toggle=live.listeners.get("sound-toggle:click");
toggle({isTrusted:true,currentTarget:live.api.document.getElementById("sound-toggle")});
assert.equal(live.prefs.get("wosy.orbital.soundMuted"),"1");
assert.equal(app.sound_cue(2,1,.6,2,0),0);
assert.equal(live.metrics.get("sound-toggle:aria-pressed"),"false");
toggle({isTrusted:true,currentTarget:live.api.document.getElementById("sound-toggle")});
assert.equal(live.prefs.get("wosy.orbital.soundMuted"),"0");
assert.equal(live.metrics.get("sound-toggle:aria-pressed"),"true");
const draws=live.effects.filter(([name])=>name==="indexed-draw");
assert(draws.length>=66&&draws.length%33===0,"at least two independent stock meshes submitted per frame");
assert(draws.every(([,mode,count,shape,offset])=>mode===4&&count>0&&shape===5123&&offset===0));
live.listeners.get("keyup")(event);
assert.equal(consumed,1);
assert(Math.hypot(...initial.map((old,i)=>app.world_state(i)-old))>.01);
let dragged=0;
const motion=(kind,facts={})=>live.pointer.get(kind)({pointerType:"mouse",button:0,preventDefault(){++dragged;},...facts});
const yaw=app.world_state(3);
assert.equal(app.world_clicks(),0);
motion("pointermove",{movementX:30,movementY:0});
motion("pointerup");
assert.equal(app.world_clicks(),0);
motion("pointerdown");motion("pointermove",{movementX:40,movementY:0});motion("pointerup");
assert.equal(dragged,1,"the normal drag reached the WOSY pointer route");
for(let frame=33;frame<=39;frame++)live.frameCallbacks.shift()(frame*1000/60);
assert(Math.abs(app.world_state(3)-yaw)>.01, "normal drag changed camera heading");
assert.equal(app.world_clicks(),0);
motion("pointerdown");motion("pointercancel");motion("pointerup");
assert.equal(app.world_clicks(),0);
motion("pointerdown");motion("pointerup");
assert.equal(app.world_clicks(),1);
const wheel=(deltaY,flags={})=>live.pointer.get("wheel")({deltaY,deltaMode:0,cancelable:true,preventDefault(){++dragged;},...flags});
const render=(frame)=>live.frameCallbacks.shift()(frame*1000/60);
wheel(-240,{ctrlKey:true});render(40);
assert(Math.abs(live.effects.filter(([label])=>label==="camera").at(-1)[3]-.82)<1e-12,"browser pinch gesture leaves the game field unchanged");
const controls=dragged;
wheel(-240);render(41);
assert.equal(dragged,controls+1);
const field=live.effects.filter(([label])=>label==="camera").at(-1)[3];
assert(field<.55&&field>.50);
assert.equal(live.effects.filter(([label])=>label==="viewField").at(-1)[1],field);
live.api.devicePixelRatio=2;render(42);
assert.deepEqual([live.canvas.width,live.canvas.height],[768,1440]);
live.api.devicePixelRatio=20;render(43);
assert.deepEqual([live.canvas.width,live.canvas.height],[2048,3840]);
assert.deepEqual(live.effects.findLast(([label])=>label==="viewport"),["viewport",0,0,2048,3840]);
assert.equal(app.world_sky(4.1,.605,.29),1);
const latest=live.effects.slice(-12);
assert.deepEqual(latest.findLast(([label])=>label==="camera"),["camera",4.1,.605,.29]);
assert.deepEqual(live.effects.at(-1),["draw",4,0,3]);
assert(live.effects.some(([label,x,y,z,r])=>label==="globe"&&[x,y,z,r].every(Number.isFinite)&&r>0));
if(withApollo){
 for(let i=0;i<150&&app.world_apollo_status()===1;i++)await new Promise(resolve=>setTimeout(resolve,1));
 assert.equal(app.world_apollo_status(),2,JSON.stringify(live.effects.filter(([tag])=>tag==="instantiate-error")));
 assert(live.effects.some(([tag,name])=>tag==="surface-upload"&&name==="apollo-body-atlas.webp"));
 live.listeners.get("keydown")({code:"ArrowRight",preventDefault(){}});
 for(let i=44;i<56;i++)render(i);
 assert(live.effects.some(([tag,mode,count,kind,offset])=>tag==="indexed-draw"&&mode===4&&count===81636&&kind===5123&&offset===0));
 const palettes=live.effects.filter(([tag])=>tag==="apollo-palette");
 assert(new Set(palettes.map(([,hash])=>hash)).size>1,"actual one-bridge package submits live changing Apollo palettes");
 console.log("PASS one-bridge Orbital renders actual Apollo textures and indexed vertices with moving native palettes");
 live.listeners.get("keyup")({code:"ArrowRight",preventDefault(){}});
}
const mission=environment(), flight=await runBrowserModule(wasm,mission.api);
await finish(flight);assert.equal(flight.world_ready(),2);
let missionFrame=0;
const fly=(frames=1)=>{
 for(let i=0;i<frames;i++)mission.frameCallbacks.shift()((missionFrame++)*1000/60);
};
const key=(phase,code)=>mission.listeners.get(phase)({code,type:phase,isTrusted:true,repeat:false,preventDefault(){}});
const orbitalPointer=(phase)=>mission.pointer.get(phase)({pointerType:"mouse",button:0,preventDefault(){}});
fly(2);
for(let i=0;i<100&&!mission.listeners.has("sound-toggle:click");i++)await new Promise(resolve=>setTimeout(resolve,1));
key("keydown","Tab");await new Promise(resolve=>setTimeout(resolve,0));
assert(mission.effects.some(([event])=>event==="audio-resume"));
orbitalPointer("pointerdown");orbitalPointer("pointerup");fly(2);
assert.equal(flight.world_state(9),0,"out-of-reach click must not take a rail");
key("keydown","KeyW");key("keydown","ShiftLeft");
for(let i=0;i<400&&flight.world_state(10)!==1;i++)fly();
assert.equal(flight.world_state(10),1,"the real rail becomes reachable using only browser inputs");
key("keyup","KeyW");key("keyup","ShiftLeft");
assert.equal(flight.world_state(9),0,"mere proximity does not take a rail");
const heard=mission.effects.filter(([tag])=>tag==="audio-start").length;
orbitalPointer("pointerdown");orbitalPointer("pointerup");
for(let i=0;i<72&&flight.world_state(9)!==2;i++)fly();
assert.equal(flight.world_state(9),2,"deliberate mouse click secures the real rail");
assert.equal(mission.metrics.get("objective"),"Airlock rail secured");
assert(mission.effects.filter(([tag])=>tag==="audio-start").length>heard, "the real rail contact triggers native suit audio through real engine events");
assert(mission.effects.some(([label,mode,,count])=>label==="draw"&&mode===4&&count>72),"genuine animated pressurized gloves are submitted to WebGL");
const glovePoses=mission.effects.filter(([label])=>label==="pressure-glove").map((entry)=>JSON.stringify(entry[2]));
assert(new Set(glovePoses).size>1,"native glove mesh reflects multiple unmistakably different physical poses");
assert(mission.effects.some(([name,active])=>name==="targetReceipt"&&active===1),"authored target is sent to the GPU surface highlight");
assert.equal(mission.metrics.get("flight-push:hidden"),false);
const interact=mission.listeners.get("flight-context:click");
interact({isTrusted:false});fly(2);
assert.equal(flight.world_state(9),2,"synthetic click does not change live game");
interact({isTrusted:true});
for(let i=0;i<160&&flight.world_state(9)!==0;i++)fly();
assert.equal(flight.world_state(9),0,"deliberate click releases the rail");
assert.equal(flight.world_state(16),1,"normal release unlocks the next rail in mission state");
assert.equal(mission.metrics.get("objective"),"Approach the scaffold rail");
assert.equal(mission.metrics.get("world-waypoint:hidden"),false);
assert(["0","1"].includes(mission.metrics.get("world-waypoint:data-edge")));
assert(mission.metrics.get("world-waypoint:--waypoint-x")>=0&&mission.metrics.get("world-waypoint:--waypoint-x")<=100);
assert(mission.metrics.get("world-waypoint:--waypoint-y")>=0&&mission.metrics.get("world-waypoint:--waypoint-y")<=100);
assert.equal(mission.metrics.get("flight-push:hidden"),true);
const boosting=environment(), assist=await runBrowserModule(wasm,boosting.api);
await finish(assist);assert.equal(assist.world_ready(),2);
let boostTime=0;
const poseCheck=process.argv.includes("--limb-physics");
const ankles=[null,null];
let legFrames=0, bootResponse=0, measuredCarry=0;
const boostFrame=()=>{
 boosting.frameCallbacks.shift()((boostTime++)*1000/60);
 if(!poseCheck)return;
 const suit=boosting.modules.get("engine");
 if(!suit||assist.world_state(15)!==1)return;
 const distance=(a,b)=>Math.hypot(...a.map((v,i)=>v-b[i]));
 for(let side=0;side<2;side++){
  const point=n=>[0,1,2].map(i=>suit.eva_leg_sample(side,n+i));
  const h=point(1),k=point(4),toe=point(10),ankle=[toe[0],toe[1],toe[2]-.17];
  assert(Math.abs(distance(h,k)-.42)<.0002&&Math.abs(distance(k,ankle)-.41)<.0002,"leg bones retain their fixed lengths");
  if(!ankles[side])ankles[side]=ankle;
  bootResponse=Math.max(bootResponse,distance(ankle,ankles[side]));
 }
 legFrames++;
 if(suit.spare_descriptor(0)===2){
  const yaw=assist.world_state(21),pitch=assist.world_state(22);
  const sy=Math.sin(yaw),cy=Math.cos(yaw),sp=Math.sin(pitch),cp=Math.cos(pitch);
  const right=[cy,0,sy],up=[-sy*sp,cp,cy*sp],front=[sy*cp,sp,-cy*cp];
  const shoulder=right.map((v,i)=>assist.world_state(i)-.255*v-.167*up[i]+.085*front[i]);
  const pole=right.map((v,i)=>-.51*v-up[i]);
  suit.avatar_object_pose(...shoulder,...shoulder,...pole,...front);
  const fromWrist=[0,1,2].map(i=>suit.avatar_object_motion(i)+.11*suit.avatar_object_motion(i+3));
  if(suit.avatar_object_motion(8)===2){
   assert(distance(fromWrist,[2,3,4].map(suit.spare_descriptor))<.002,"coolant tracks the solved hand while carrying");
   measuredCarry++;
  }
 }
};
const boostKey=(event,code)=>boosting.listeners.get(event)({code,repeat:false,preventDefault(){}});
const activate=element=>boosting.listeners.get(element+":click")({isTrusted:true});
boostFrame();boostFrame();assert.equal(boosting.metrics.get("flight-push:hidden"),true);
activate("flight-push");boostFrame();
assert.equal(assist.world_state(9),0,"no free-floating push from a hidden control");
boostKey("keydown","KeyW");boostKey("keydown","ShiftLeft");
for(let i=0;i<400&&assist.world_state(10)!==1;i++)boostFrame();
assert.equal(assist.world_state(10),1);
boostKey("keyup","KeyW");boostKey("keyup","ShiftLeft");
activate("flight-context");
for(let i=0;i<72&&assist.world_state(9)!==2;i++)boostFrame();
assert.equal(assist.world_state(9),2);
assert.equal(boosting.metrics.get("flight-push:hidden"),false);
activate("flight-push");
for(let i=0;i<160&&assist.world_state(9)!==0;i++)boostFrame();
assert.equal(assist.world_state(16),1);
assert(Math.hypot(assist.world_state(6),assist.world_state(7))>.15,
 "the ordinary Push-off button communicates launch momentum from the actual rail");
const verifyPower=process.argv.includes("--power");
const verifyRelay=verifyPower||process.argv.includes("--relay");
if(process.argv.includes("--mission")||process.argv.includes("--cooling")||verifyRelay){
 const heldKeys=new Set();
 function commands(next){
  for(const old of heldKeys)if(!next.includes(old)){boostKey("keyup",old);heldKeys.delete(old);}
  for(const n of next)if(!heldKeys.has(n)){boostKey("keydown",n);heldKeys.add(n);}
 }
 function driftTo(goal,tolerance=.09){
  for(let i=0;i<900;i++){
   const [x,y,z,yaw,pitch,vx,vy,vz]=Array.from({length:8},(_,j)=>assist.world_state(j));
   const p=[x,y,z],velocity=[vx,vy,vz];
   if(Math.hypot(...goal.map((v,j)=>v-p[j]))<tolerance&&Math.hypot(...velocity)<.09){commands([]);return;}
   const [ax,ay,az]=goal.map((g,j)=>Math.max(-.6,Math.min(.6,(g-p[j])*1.65-2.55*velocity[j])));
   const c=Math.cos(yaw),q=Math.sin(yaw),f=(ax*q-az*c)/Math.cos(pitch),h=ay-f*Math.sin(pitch),r=ax*c+az*q;
   const next=["ShiftLeft"];
   if(r>.06)next.push("ArrowRight");if(r<-.06)next.push("ArrowLeft");
   if(f>.06)next.push("KeyW");if(f<-.06)next.push("KeyS");
   if(h>.06)next.push("ArrowUp");if(h<-.06)next.push("ArrowDown");
   commands(next);boostFrame();
  }
  assert.fail("normal route cannot reach "+goal+" from "+Array.from({length:11},(_,j)=>assist.world_state(j)));
 }
 function goUnder(before,next){
  driftTo([.14,-1.28,before+.65]);
  driftTo([.14,-1.28,next+.76]);
  driftTo([.06,-.025,next+.76]);
 }
 function reachMode(mode,max){
  for(let frame=0;frame<max&&assist.world_state(9)!==mode;frame++)boostFrame();
  assert.equal(assist.world_state(9),mode);
 }
 goUnder(-1.59,-3.43);
 assert.equal(assist.world_state(10),1,"reach the scaffold with ordinary desktop inputs");
 assert.equal(boosting.metrics.get("objective"),"Scaffold rail in reach");
 activate("flight-context");reachMode(2,100);
 assert.equal(boosting.metrics.get("objective"),"Scaffold rail secured");
 activate("flight-push");reachMode(0,160);
 assert.equal(assist.world_state(16),2);
 goUnder(-3.43,-4.88);
 assert.equal(assist.world_state(10),1,"reach the cargo brace with ordinary desktop inputs");
 activate("flight-context");reachMode(2,100);
 assert.equal(boosting.metrics.get("objective"),"Transport lock in reach");
 assert.equal(assist.world_state(17),0,"approach and holding do not lock cargo");
 activate("flight-context");
 for(let frame=0;frame<120&&assist.world_state(17)!==1;frame++)boostFrame();
 assert.equal(assist.world_state(17),1,"an explicit third-rail action locks the genuine cargo pin");
 const measure=boosting.modules.get("engine");
 for(let i=0;i<150&&(assist.world_cargo_status()===1||assist.world_debris_status()===1||assist.world_mission_status()===1);i++)await new Promise(resolve=>setTimeout(resolve,1));
 assert.equal(assist.world_cargo_status(),2,"the full cargo renderer is available during the mission");
 function playUntil(condition,max,name){
  for(let i=0;i<max&&!condition();i++)boostFrame();
  assert(condition(),name+" "+Array.from({length:8},(_,i)=>assist.world_state(i)).join(","));
 }
 activate("flight-context");reachMode(0,200);
 playUntil(()=>assist.world_state(0)>.78,240,"released from cargo brace");
 driftTo([1.63,-.04,-4.19]);
 assert(measure.interface_actions()&512,"real fill console is reachable");
 assert.equal(boosting.metrics.get("mission-objective"),"Fill the coolant cartridge");
 assert.equal(boosting.metrics.get("mission-flight:hidden"),false);
 assert.equal(boosting.metrics.get("early-flight:hidden"),true);
 assert(boosting.effects.some(([field,id])=>field==="cargoControl"&&id===4202),"the physical fill lever enables the one blue material");
 activate("flight-context");
 playUntil(()=>measure.cargo_cycle(0)===2,500,"complete the genuine fill cycle");
 playUntil(()=>measure.cargo_guidance(0)===6,500,"hand off to outer hatch");
 driftTo([1.62,-.22,-2.18]);driftTo([.12,-.14,-2.16]);
 assert(measure.interface_actions()&1024,"physically reach hatch lever");
 assert(boosting.effects.some(([field,id])=>field==="cargoControl"&&id===4201),"the physical hatch lever enables the same blue material");
 activate("flight-context");
 playUntil(()=>measure.spare_descriptor(0)===1,1600,"release the real coolant cartridge");
 assert.equal(measure.spare_descriptor(0),1,"proximity cannot pick up the cartridge automatically");
 driftTo([.20,.21,-2.12]);
 let reachable=measure.spare_descriptor(8)===1;
 for(let block=0;block<20&&!reachable;block++){
  for(let i=0;i<35&&!measure.spare_descriptor(8);i++)boostFrame();
  reachable=measure.spare_descriptor(8)===1;
  if(!reachable){driftTo([.20,.21,-2.12]);reachable=measure.spare_descriptor(8)===1;}
 }
 assert(reachable,"the real drifting coolant reaches the available side of the hatch");
 assert.equal(measure.spare_descriptor(0),1);
 activate("flight-context");
 playUntil(()=>measure.spare_descriptor(0)===2,60,"genuine explicit coolant pickup");
 boostFrame();
 const grip=[2,3,4].map(measure.spare_descriptor);
 const receipt=boosting.effects.findLast(([name])=>name==="center");
 assert(receipt&&Math.hypot(...grip.map((value,i)=>value-receipt[i+1]))<.02,"renderer uses the actual grip center");
 console.log("PASS real coolant fill, hatch release and click pickup, all through normal controls; cartridge follows the grip");
 if(process.argv.includes("--cooling")||verifyRelay){
  for(const route of [14,15,16]){
   if(measure.cargo_guidance(0)===route)driftTo([1,2,3].map(measure.cargo_guidance),.047);
  }
  assert.equal(measure.cargo_guidance(0),8,"left the ship and now navigate to the real Cooling satellite");
  const dock=[1,2,3].map(measure.cargo_guidance);
  function cruiseTo(goal,max=1.6,tolerance=.11,stopSpeed=.14){
   for(let i=0;i<12000;i++){
    const [x,y,z,yaw,pitch,vx,vy,vz]=Array.from({length:8},(_,j)=>assist.world_state(j));
    const difference=goal.map((g,j)=>g-[x,y,z][j]),range=Math.hypot(...difference),v=[vx,vy,vz];
    if(range<tolerance&&Math.hypot(...v)<stopSpeed){commands([]);return;}
    const speed=Math.min(max,.92*Math.sqrt(range),range*1.25);
    const [ax,ay,az]=difference.map((d,j)=>2.05*(d*speed/Math.max(range,.02)-v[j]));
    const c=Math.cos(yaw),s=Math.sin(yaw),f=(ax*s-az*c)/Math.cos(pitch),h=ay-f*Math.sin(pitch),r=ax*c+az*s;
    const next=[];
    if(Math.abs(r)+Math.abs(f)+Math.abs(h)<.55)next.push("ShiftLeft");
    if(r>.035)next.push("ArrowRight");if(r<-.035)next.push("ArrowLeft");
    if(f>.035)next.push("KeyW");if(f<-.035)next.push("KeyS");
    if(h>.035)next.push("ArrowUp");if(h<-.035)next.push("ArrowDown");
    commands(next);boostFrame();
    if(i%200===0&&boosting.effects.length>3000)boosting.effects.splice(0,boosting.effects.length-3000);
   }
   assert.fail("normal spaceflight cannot reach "+goal+" from "+Array.from({length:8},(_,j)=>assist.world_state(j)));
  }
  cruiseTo([dock[0],dock[1],dock[2]+.86]);
  activate("flight-context");boostFrame();
  activate("flight-context");boostFrame();
  assert.equal(measure.cargo_guidance(0),12,"normal interactions mount and refill at the real Cooling coupler");
  for(const [route,phase] of [[12,3],[13,4]]){
   assert.equal(measure.cargo_guidance(0),route);
   const site=[1,2,3].map(measure.cargo_guidance);
   cruiseTo([site[0],site[1],site[2]+.90],.60,.105);
   assert.equal(measure.spare_descriptor(0),phase-1,"arrival alone cannot seat or lock the coolant");
   activate("flight-context");
   playUntil(()=>measure.spare_descriptor(0)===phase,90,"explicit Cooling interaction changes actual cartridge phase");
  }
  boostFrame();
  assert.equal(measure.mission_message()&255,8,"engine now returns the completed Cooling objective");
  assert.equal(boosting.metrics.get("mission-objective"),"Ready for the relay");
  assert.equal(boosting.metrics.get("flight-undock:hidden"),false,"normal Undock control is exposed at the real satellite");
  assert.equal(measure.network_route(2),1);
  activate("flight-undock");boostFrame();
  assert.equal(measure.network_route(2),0,"ordinary control releases the physical tether after installation");
  assert.equal(boosting.metrics.get("flight-undock:hidden"),true);
  console.log("PASS the live desktop route carried, seated and locked the real coolant from Kestrel to Cooling with no gameplay shortcut");
  if(verifyRelay){
   cruiseTo([43.66,17.8,-29.5],1.,.14);
   cruiseTo([-37.4,-22.6,-36],2.,.14);
   cruiseTo([-37.4,-22.6,-41.23],1.,.14);
   cruiseTo([-37.4,-21.19,-41.23],.50,.13);
   assert.equal(measure.network_route(2),0,"approach alone does not dock at Relay");
   activate("flight-context");boostFrame();
   assert.equal(measure.network_route(2),2,"normal interaction docks at the physical Relay coupler");
   activate("flight-context");boostFrame();
   assert.equal(measure.mission_message()&255,6,"refilling advances the actual engine handoff to service the relay");
   assert.equal(measure.relay_effects(4),1,"the game recognizes the painted and loaded debris assets");
   assert.equal(boosting.metrics.get("mission-objective"),"Service the relay");
   console.log("PASS the normal desktop route crosses from Cooling to Relay, docks, refills and shows the original service objective");
   assert.equal(measure.network_route(5),0,"arrival and refill do not service Relay");
   activate("flight-undock");boostFrame();
   assert.equal(measure.network_route(2),0);
   cruiseTo([-37.4,-22.6,-41.23],.65,.14);
   cruiseTo([-36.00,-22.6,-41.45],.65,.10);
   cruiseTo([-36.00,-21.30,-41.45],.40,.06);
   activate("flight-context");boostFrame();
   assert.equal(measure.network_route(2),2,"alternate ordinary Relay berth reaches the real coupler");
   activate("flight-context");boostFrame();
   assert.equal(measure.network_route(4),1);
   for(const step of [1,2]){
    assert.equal(Boolean(measure.mission_message()&16384),true,"the real Relay control is within reach");
    assert.equal(measure.network_route(5),step-1,"approach alone cannot progress the Relay repair");
    activate("flight-context");boostFrame();
    assert.equal(measure.network_route(5),step,"real Relay service control advances the original mechanism");
   }
   assert.equal(measure.network_route(2),2);
   console.log("PASS Relay dish adjusted and locked using its real service controls after ordinary release, flight and re-dock");
   if(verifyPower){
    activate("flight-undock");boostFrame();
    assert.equal(measure.network_route(2),0);
    cruiseTo([-36.00,-22.60,-41.45],.55,.12);
    cruiseTo([-37.40,-22.60,-41.23],.65,.12);
    cruiseTo([-37.40,-22.60,-36.00],1.20,.15);
    const power=[0,1,2].map(i=>measure.mission_target(3,i));
    cruiseTo([power[0],power[1],power[2]+6.0],2.10,.14);
    cruiseTo([power[0],power[1],power[2]+1.08],.50,.095);
    activate("flight-context");boostFrame();
    assert.equal(measure.network_route(2),3,"ordinary pilot docks at Power");
    assert.equal(measure.network_route(4),0,"the newly docked berth has not yet refilled");
    activate("flight-context");boostFrame();
    assert.equal(measure.network_route(4),1,"Power context uses the same refill step as Cooling and Relay");
    assert.equal(measure.power_part(0),0,"refilling does not isolate Power");
    const socket=[1,2,3].map(i=>measure.power_part(i));
    activate("flight-undock");boostFrame();
    cruiseTo([socket[0]-.4,socket[1],socket[2]+1.15],.5,.11);
    activate("flight-context");boostFrame();
    assert.equal(measure.network_route(2),3,"re-docked near the service controls");
    activate("flight-context");boostFrame();
    assert.equal(measure.network_route(4),1);
    for(const step of [1,2]){
     activate("flight-context");boostFrame();
     assert.equal(measure.power_part(0),step,"ordinary control advances Power phase "+step+" from "+Array.from({length:3},(_,i)=>assist.world_state(i)));
    }
    for(let i=0;i<40;i++)boostFrame();
    const powerUniform=boosting.effects.findLastIndex(([name])=>name==="halfExtent");
    assert(powerUniform>0&&boosting.effects[powerUniform][1]>.1,"the physical released module is rendered while it drifts");
    const modulePosition=boosting.effects[powerUniform-1];
    assert(modulePosition[0]==="center"&&Math.hypot(...[1,2,3].map(i=>measure.power_part(i)-modulePosition[i]))<.02,
     "the original rendered module tracks the actual drifting body");
    activate("flight-undock");boostFrame();
    assert.equal(measure.network_route(2),0);
    const moving=[1,2,3].map(i=>measure.power_part(i));
    cruiseTo([moving[0],moving[1]+.12,moving[2]+.80],.45,.055);
    playUntil(()=>measure.power_part(7)===304,30,"ordinary controls reach the real power module");
    activate("flight-context");boostFrame();
    assert.equal(measure.power_part(0),3,"explicit context action picks up the real module");
    const bodyYaw=assist.world_state(21),bodyPitch=assist.world_state(22);
    const forward=[Math.sin(bodyYaw)*Math.cos(bodyPitch),Math.sin(bodyPitch),-Math.cos(bodyYaw)*Math.cos(bodyPitch)];
    const align=socket.map((v,i)=>v-.91*forward[i]+(i===1?.12:0));
    cruiseTo(align,.22,.027,.024);
    playUntil(()=>measure.power_part(7)===303,25,"seat-ready only at real socket; gap="+measure.power_reseat(4)+" speed="+measure.power_reseat(5));
    activate("flight-context");boostFrame();
    assert.equal(measure.power_part(0),4,"real module is now seated");
    cruiseTo([socket[0]-.4,socket[1],socket[2]+1.15],.5,.11);
    activate("flight-context");boostFrame();assert.equal(measure.network_route(2),3);
    activate("flight-context");boostFrame();
    activate("flight-context");boostFrame();
    assert.equal(measure.power_part(0),5,"restore the real Power breaker after reseating");
    assert.equal(measure.mission_message()&255,1);
    assert.equal(boosting.metrics.get("mission-objective"),"All stations restored");
    console.log("PASS one bridge: the complete normal Cooling to Relay to Power mission restores all three stations");
   }


  }
 }
 console.log("PASS keyboard and DOM controls reach all three rails and secure the physical cargo pin, without scene shortcuts");
}
if(process.argv.includes("--field-render-fixture")){
 // A renderer receipt integration test with an intentionally seeded state.
 // This does not establish or change how the production opening starts the field.
 const fieldEngine=boosting.modules.get("engine");
 for(let i=0;i<150&&assist.world_debris_status()===1;i++)await new Promise(resolve=>setTimeout(resolve,1));
 assert.equal(assist.world_debris_status(),2,"original field mesh assets are resolved for this isolated fixture");
 fieldEngine.field_begin(0);
 assert.equal(fieldEngine.field_prop(0,0),2,"the engine fixture has constructed the original physical field");
 const baseline=boosting.effects.length;
 boostFrame();
 const receipts=boosting.effects.slice(baseline);
 const centers=receipts.filter(([name])=>name==="center");
 for(let i=0;i<12;i++){
  const pose=[1,2,3].map(lane=>fieldEngine.field_prop(i,lane));
  assert(centers.some((row)=>Math.hypot(...pose.map((v,axis)=>v-row[axis+1]))<.02),
    "original field mesh "+i+" must draw at its physical WOSY position");
 }
 console.log("PASS isolated field renderer: all 12 physical props use original meshes and their own committed WOSY pose");
}
if(poseCheck){
 assert(legFrames>200&&bootResponse>.08,"both legs move measurably in the normal EVA controls");
 assert(measuredCarry>100,"normal physical cartridge carry uses the solved wrist");
 console.log("PASS physical limb solver:",legFrames,"integrated frames, boot motion",bootResponse.toFixed(3),"m, and",measuredCarry,"hand-bound coolant frames");
}
{
 const keyboardOnly=environment(), simulation=await runBrowserModule(wasm,keyboardOnly.api);
 await finish(simulation);
 let frame=0;
 const advance=()=>keyboardOnly.frameCallbacks.shift()(frame++*1000/60);
 const key=(edge,code)=>keyboardOnly.listeners.get(edge)({code,preventDefault(){}});
 const pose=()=>[0,1,2].map(lane=>simulation.world_state(lane));
 const difference=(b,a)=>Math.hypot(...b.map((value,lane)=>value-a[lane]));
 for(let i=0;i<3;i++)advance();
 const initial=pose(), heading=simulation.world_state(3);
 key("keydown","KeyA");for(let i=0;i<36;i++)advance();key("keyup","KeyA");
 const left=simulation.world_state(3);
 assert(Math.abs(left-heading)>.10,"A must rotate the camera");
 assert(difference(pose(),initial)<.015,"A must not translate the astronaut");
 key("keydown","KeyD");for(let i=0;i<36;i++)advance();key("keyup","KeyD");
 assert((simulation.world_state(3)-left)*(left-heading)<0,"D rotates in the opposite direction");
 assert(difference(pose(),initial)<.015,"D must not translate the astronaut");
 key("keydown","KeyW");for(let i=0;i<36;i++)advance();key("keyup","KeyW");
 assert(difference(pose(),initial)>.05,"W must translate instead of changing camera direction");
 console.log("PASS isolated native keyboard: A/D rotate without translation; W thrusts");
}
const failure=environment("orbital-engine.wasm"),unavailable=await runBrowserModule(wasm,failure.api);
await finish(unavailable);assert.equal(unavailable.world_ready(),-1);
assert.equal(failure.frameCallbacks.length,1);
failure.frameCallbacks.shift()(0);
assert.equal(failure.frameCallbacks.length,0);
console.log("PASS integrated one-bridge Orbital candidate: procedural sky, genuine simulation, desktop DOM key flow, real airlock interaction and audio, and stock station GPU draw");

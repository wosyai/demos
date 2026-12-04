// Shader compilation consumes only authored GLSL and the supplied argument values.
// This API deliberately rejects missing wire slots instead of supplying default GLSL.
export async function readShader(url) {
 const response = await fetch(url);
 if(!response.ok)throw new Error("Shader source unavailable: "+url.pathname+" ("+response.status+")");
 return response.text();
}
export function composeShader(source,...values) {
 return source.replace(/\{\{orbital:(\d+)\}\}/g,(_,slot)=>{
  if(Number(slot)>=values.length)throw new Error("Missing shader source slot "+slot);
  return values[Number(slot)];
 });
}
// Declarative shader input holes name the WOSY packet, lanes, and GLSL lexical precision.
// No coefficient, geometry, mix or choice is implemented by this renderer.
export function bindShader(source,packets,includes={}){
 return source.replace(/\{\{([A-Za-z]+):([A-Za-z]+|\d+)(?::(\d+):(\d+))?\}\}/g,(_,kind,lane,length,places)=>{
  if(kind==="include"){
   if(typeof includes[lane]!=="string")throw Error("Missing shader include "+lane);
   return includes[lane];
  }
  const packet=packets[kind],count=Number(length),start=Number(lane);
  if(!packet||!Number.isInteger(start)||!(count>0)||start+count>packet.length)throw Error("Missing shader packet lanes: "+kind+":"+lane);
  return Array.from(packet.subarray(start,start+count),value=>value.toFixed(Number(places))).join(",");
 });
}


// Abortable native wait. A WOSY receipt supplies both timeout and next action.
export async function waitForSuit(bodyPromise,timeout){
 let timer;
 try{
  return await Promise.race([bodyPromise,new Promise((_,reject)=>{
   timer=setTimeout(()=>reject(Error("The EVA suit did not finish loading.")),timeout);
  })]);
 }finally{clearTimeout(timer);}
}

// WebAudio handles, storage and browser activation belong to this boundary.
export function createSuitAudio(options = {}) {
  const browser = options.browser ?? globalThis;
  const createContext = options.createContext ?? (() => new browser.AudioContext());
  let synthesis, ctx, master;
  const buffers = new Map(), voices = new Set();
  const command=(op,x=0,y=0,z=0,level=0)=>synthesis?.output(op,+x,+y,+z,level)??0;
  const running=()=>ctx?.state==="running";
  let liveArc,liveArcGain,arcLoop;
  function bufferFor(kind,looping=false) {
    const plan=synthesis.renderPlan(kind,ctx.sampleRate,looping);
    const buffer=ctx.createBuffer(1,plan.length,ctx.sampleRate);
    plan.copyTo(buffer.getChannelData(0));
    return buffer;
  }
  function stopArc() {
    if (!liveArc) return;
    const src=liveArc,gain=liveArcGain;
    liveArc=liveArcGain=null;
    gain.gain.value=0;
    try { src.stop(); } catch {}
  }
  function setArc(level) {
    const effect=command(4,running(),!!liveArc,!!arcLoop,level);
    if(!effect){stopArc();return;}
    if(effect!==1){
      if(effect===3)arcLoop=bufferFor(command(8),true);
      const src=ctx.createBufferSource(),gain=ctx.createGain();
      src.buffer=arcLoop;src.loop=true;gain.gain.value=0;
      src.connect(gain).connect(master);
      src.onended=()=>{src.disconnect();gain.disconnect();};
      liveArc=src;liveArcGain=gain;src.start();
    }
    liveArcGain.gain.value=synthesis.arcGain(level);
  }
  function silence() {
    stopArc();
    for (const s of [...voices]) { try { s.stop(); } catch {} }
  }
  function setMuted(value) {
    const muted=!!value,silent=command(0,muted);
    if (master) master.gain.value = synthesis.masterGain(muted);
    if (silent) silence();
  }
  function setActive(value) {
    if(command(1,value))silence();
  }
  async function unlock(evt) {
    const activation=browser.navigator?.userActivation?.isActive;
    if(!synthesis?.unlock(evt?.type??"",+!!evt?.isTrusted,+!!evt?.repeat,activation==null?-1:+activation))return false;
    try {
      if (!ctx) {
        ctx = createContext(); master = ctx.createGain();
        master.gain.value = synthesis.masterGain(command(7)); master.connect(ctx.destination);
      }
      if (ctx.state !== "running") await ctx.resume();
      return Boolean(command(6,running()));
    } catch { return false; }
  }
  const reset=silence;
  function emit(kind,contact,strength,serial,haptic) {
    const effect=command(5,running(),haptic);
    if(!effect)return 0;
    const src = ctx.createBufferSource(), gain = ctx.createGain();
    if(command(9,buffers.has(kind)))buffers.set(kind,bufferFor(kind));
    src.buffer = buffers.get(kind);
    src.playbackRate.value = synthesis.playback(strength);
    gain.gain.value = synthesis.gain(strength,contact);
    src.connect(gain).connect(master);
    src.onended = () => { voices.delete(src); src.disconnect(); gain.disconnect(); };
    voices.add(src);  src.start();
    if (effect===2) {
      options.onHapticHint?.({ kind: "contact", strength, serial });
    }
    return true;
  }
  async function dispose() {
    if (!command(2)) return; silence(); buffers.clear(); master?.disconnect();
    if (ctx && ctx.state !== "closed") await ctx.close();
  }
  return { setSynthesis:api=>{synthesis=api;command(0,false);}, clock:()=>ctx?.state==="running"?ctx.currentTime:-1, voices:()=>voices.size, unlock, emit, setArc, setMuted, setActive, reset, dispose };
}

export async function bindAudio({module,engine,device,continuousRelay=false,present=()=>{}}) {
 const names=["network_route","cargo_event","field_event","field_event_strength","suit_event","power_part","relay_effects"];
 let policy, target, nativeEventType;
 const scene=Object.fromEntries(names.map(name=>[name,(n)=>engine()[name](n)]));
 const instance=await WebAssembly.instantiate(module,{scene,audio_event:{unit_at:index=>nativeEventType.charCodeAt(index)},sound:{
   caption:(p,n)=>present(new TextDecoder().decode(new Uint8Array(policy.memory.buffer,p,n))),voices:device.voices,clock:device.clock,continuous:v=>device.setArc(v),
   pcm:(offset,p,count)=>{
    target.set(new Float32Array(policy.memory.buffer,p,count),offset);
   },
   cue:(k,p,s,id,h)=>Number(device.emit(k,p,s,id,h))
 }});
 policy=(instance.instance??instance).exports;policy.__original_main();
 device.setSynthesis?.({
  renderPlan(kind,rate,looping){
   const length=policy.audio_buffer_length(kind,rate,Number(looping));
   return {length,copyTo(channel){
    target=channel;
    try{policy.audio_render(kind,rate);}finally{target=null;}
   }};
  },
  unlock(type,trusted,repeat,activation){
   nativeEventType=type;
   try{return policy.audio_unlock(type.length,trusted,repeat,activation);}finally{nativeEventType=null;}
  },
  output:policy.audio_output,gain:policy.audio_gain,playback:policy.audio_playback,arcGain:policy.audio_arc_gain,masterGain:policy.audio_master_gain
 });
 return {sample:()=>policy.audio_sample(Number(continuousRelay)),reset:()=>{policy.audio_reset();device.reset();},
   switch:policy.audio_switch,preference:policy.audio_preference,mute:op=>Boolean(policy.audio_mute(op))};
}
export function bindSwitch({policy,audio,button,storage,invalidate=()=>{}}) {
 const key="wosy.orbital.soundMuted";let saved,pending=null;
 try{saved=storage?.getItem(key);}catch{}
 const apply=muted=>{audio.setMuted(muted);button.setAttribute?.("aria-pressed",String(Boolean(policy.preference(2,0,0))));invalidate();};
 apply(Boolean(policy.preference(0,saved?.length??0,saved?.charCodeAt(0)??0)));
 const activate=e=>{
  if(!policy.switch(0,+!!e?.isTrusted,+!!e?.repeat))return pending??Promise.resolve(!!policy.switch(3,0,0));
  audio.setActive(true);pending=Promise.resolve(audio.unlock(e)).then(ok=>!!policy.switch(1,+(ok===true),0),()=>!!policy.switch(1,0,0)).finally(()=>{pending=null;});return pending;
 };
 button.addEventListener("click",e=>{
  const outcome=policy.switch(2,+!!e.isTrusted,0);if(!(outcome&1))return;
  const muted=!!(outcome&2);apply(muted);
  try{storage?.setItem(key,String.fromCharCode(policy.preference(1,0,0)));}catch{}
  if(outcome&4)activate(e);
 });
 return {activate,ready:()=>!!policy.switch(3,0,0),enabled:()=>!policy.mute(-1)};
}

// Pointer events are raw browser facts and semantic ownership stays with WOSY.
export async function bindPointerIntent(bytes,camera,look,stick,useRay,view,pickPoint){
 const wasm=(await WebAssembly.instantiate(bytes,{pointer_view:{camera,look,stick,use_ray:useRay,view,pick_point:pickPoint??(()=>{})}})).instance.exports;
 wasm._start();
 return wasm;
}

// Raw native event transport. WOSY owns both registrations and counts.
export function createPointerContacts(policy,reportFailure) {
 const event=(op,id,active=0,up=0,x=0,y=0)=>{
  const command=policy()?.contact_event(op,id,active,up,x,y)??0;
  if(command<0)reportFailure();
  return command;
 };
 return {
  touchDown:id=>event(1,id),
  touchUp:id=>event(2,id),
  releaseRoute:(nativeTouch,id)=>event(6,id,nativeTouch),
  touchCount:()=>policy()?.active_touches()??0,
  beginFree:(e,active)=>event(3,e.pointerId,active,0,e.clientX,e.clientY)===1,
  moveFree:e=>event(4,e.pointerId,0,0,e.clientX,e.clientY),
  endFree:(e,up)=>event(5,e.pointerId,0,up,e.clientX,e.clientY)===1,
  canMouse:active=>event(7,0,active)===1,
  beginMouse:e=>event(8,e.pointerId,0,0,e.clientX,e.clientY),
  moveMouse(e,phase){policy().mouse_input(3,e.pointerId,0,0,phase,e.clientX,e.clientY);},
  endMouse(e,up){return policy().mouse_input(up?4:5,e.pointerId,0,0,0,e.clientX,e.clientY)===1;},
  clear(){policy()?.pointer_event(0,0,0,0,0,0,0);}
 };
}

// Native WebGL transaction boundary; callers apply their WOSY receipt only after success.
export function nativeWasi(component){
 return {proc_exit(code){throw Error(component+" exited: "+code);}};
}
export function requireCleanGpu(gl){
 if(gl.isContextLost()||gl.getError()!==gl.NO_ERROR||gl.isContextLost())throw Error("WebGL upload failed.");
}

export async function bindSceneRenderPolicy(bytes,shadow_bias,label=""){
 let wire,eyeRow,wasm,packet={},gripRow,earthCss;
 let colorEffect,overlayEffect;
 const {instance}=await WebAssembly.instantiate(bytes,{render_scene_browser:{
  color_command:command=>colorEffect(command)??0,
  overlay_command:command=>overlayEffect(command)??0,
  grip_uniforms(...values){gripRow=values;},
  shadow_bias,renderer_char:i=>label.charCodeAt(i),earth_css_char:i=>earthCss.charCodeAt(i),
  suit_wire(p,n,e,m){
   if(n!==38||m!==3)throw Error("Bad suit packet");
   wire=new Float64Array(wasm.memory.buffer,p,n);
   eyeRow=new Float64Array(wasm.memory.buffer,e,m);
  }
 }});
 wasm=instance.exports;
 wasm._start();wasm.scene_suit_wire();
 const api=Object.fromEntries(Object.keys(wasm).filter(k=>k.startsWith("scene_")).map(k=>[
  k.slice(6).replace(/_(.)/g,(_,c)=>c.toUpperCase()),wasm[k]
 ]));
 return {...api,bias:api.shadowBias,
  executeColor(passes,apple,body,pick,effect){
   colorEffect=effect;
   try{return wasm.scene_render_color(passes,apple,body,pick);}
   finally{colorEffect=null;}
  },
  executeOverlays(effect){
   overlayEffect=effect;
   try{return wasm.scene_render_overlays();}
   finally{overlayEffect=null;}
  },
  cssInset(raw){
   earthCss=raw;
   try{return wasm.scene_css_inset(raw.length);}
   finally{earthCss=undefined;}
  },
  materialTiles(asset){
   const tile=(ordinal,lane)=>wasm.scene_material_tile(asset,ordinal,lane);
   return Array.from({length:tile(0,0)},(_,ordinal)=>[1,2,3,4,5,6,7].map(lane=>tile(ordinal,lane)));
  },
  earthAsset(raw,sky){
   earthCss=raw;
   try{
    const receipt=lane=>wasm.scene_earth_css(lane,raw.length,+sky);
    return {effects:receipt(0),url:raw.slice(receipt(1),receipt(2))};
   }finally{earthCss=undefined;}
  },
  grip(passes,p){
   wasm.scene_grip(passes,p[0],p[1],p[2],p[3],p[12],p[4]);
   return gripRow;
  },
  suit(viewport,transfer,pose,eye){
   const flags=wasm.scene_suit_packet(viewport,transfer);
   if(flags&1){
    wire.set(pose);eyeRow.set(eye);wasm.scene_suit_rebase();
    pose=wire;eye=eyeRow;
   }
   packet.flags=flags;packet.pose=pose;packet.eye=eye;return packet;
  }
 };
}


// The session provides complete UTF-8 report and HUD streams. This adapter
// only borrows native frame facts and copies byte spans out of WASM memory.
export function createFlightTraceTransport(getSession,getFrame,frameHooks={}){
 let target,openingFacts,openingRow,publishOpeningRecord;
 const imports={wasi_snapshot_preview1:nativeWasi("Flight Session"),flight_frame_browser:{
  fact:index=>frameHooks.fact(index),effect:(...fields)=>frameHooks.effect(...fields),
 },flight_trace_view:{
  bytes(address,length){
   if(!target)throw Error("A WOSY timing output was not requested.");
   target.push(new Uint8Array(getSession().memory.buffer,address,length).slice());
  },
  frame_lane:lane=>getFrame()?.[lane]??NaN,
  opening_value:(bank,lane)=>Number(openingFacts[bank]?.[lane]),
  opening_length:bank=>openingFacts[bank]?.length??-1,
  opening_field(key,keyLength,kind,data,count){
   const memory=getSession().memory.buffer,decoder=new TextDecoder();
   const name=decoder.decode(new Uint8Array(memory,key,keyLength));
   const numeric=()=>new Float64Array(memory,data,count);
   const wire=[()=>undefined,()=>null,()=>Boolean(numeric()[0]),()=>numeric()[0],
    ()=>Array.from(numeric()),()=>decoder.decode(new Uint8Array(memory,data,count))];
   openingRow[name]=wire[kind]();
  },
  opening_done(){publishOpeningRecord(openingRow);},
 }};
 function collect(emit){
  const out=[];target=out;
  try{emit();return out;}
  finally{target=null;}
 }
 return {imports,collect,opening(facts,observe,publish){
  openingFacts=facts;openingRow={};publishOpeningRecord=publish;
  try{
   if(observe()<0)throw Error("WOSY opening diagnostic storage unavailable.");
  }finally{openingFacts=null;openingRow=null;publishOpeningRecord=null;}
 },text(emit){
  const decoder=new TextDecoder();
  return collect(emit).map(span=>decoder.decode(span,{stream:true})).join("")+decoder.decode();
 }};
}

// Typed receipt boundaries: DOM rectangles or native borrowed GPU buffer views.

// Canvas/CSS boundary: collect typed rectangles returned by Wosy.
export function createHologramLayout(getPolicy) {
 let rows=null;
 const view={rect(slot,x,y,w,h){rows[slot]=[x,y,w,h];}};
 const insets=s=>[Number(s.left),Number(s.right),Number(s.top),Number(s.bottom)];
 return {
  view,
  waypoint(layout,target){
   rows=[];
   getPolicy().waypoint_zone(layout.width,layout.height,target.edge,target.x,target.y,...layout.route,...layout.status);
   const [rect]=rows;
   rows=null;
   return rect;
  },
  menu(width,height,safe,count){
   rows=[];
   getPolicy().menu_zones(width,height,...insets(safe),count);
   const [menu,panel,...all]=rows;
   rows=null;
   return {menu,panel,rows:all};
  },
  visor(width,height,coarse,safe,leaveWindow,statusSlot){
   rows=[];
   const ok=getPolicy()?.visor_zones(width,height,coarse,...insets(safe),leaveWindow,statusSlot);
   const [route,status,meta]=rows;
   rows=null;
   if(!ok)return null;
   const [alertW,alertH,portrait,low]=meta;
   return {route,status,alertW,alertH,width,height,portrait:!!portrait,low:!!low};
  }
 };
}

// Browser boundary: immutable asset/memory transfer and receipt binding only.
export async function bindSpacecraftArt(engine,wasm,bytes){
 let e,mesh,ranges=[],verticesView,elementsView;
 let assemblyViews,rangeSource,visibleRows;
 const {instance}=await WebAssembly.instantiate(wasm,{ship_scene:engine,ship_io:{
  range_bound:(i,lane)=>rangeSource[i].bounds[lane<3?0:1][lane%3],
  select_range:i=>visibleRows.push(rangeSource[i]),
  static_index:i=>elementsView[i],
  static_word:i=>verticesView[i],
  asset_section(offset,p,n){new Uint8Array(e.memory.buffer,p,n).set(new Uint8Array(bytes,offset,n));},
  assembly_section(tag,p,n){const source=assemblyViews[tag];new Uint8Array(e.memory.buffer,p,n).set(new Uint8Array(source.buffer,source.byteOffset,n));},
  mesh(p,n,q,m){mesh={vertices:new Float32Array(e.memory.buffer,p,n),elements:new Uint16Array(e.memory.buffer,q,m)};},
  range(site,start,count,lx,ly,lz,hx,hy,hz){ranges[site-1]={start,count,bounds:[[lx,ly,lz],[hx,hy,hz]]};}
 },wasi_snapshot_preview1:{proc_exit(code){throw Error("Spacecraft exited: "+code);}}});
 e=instance.exports;e._start();
 if(e.load_static_asset(bytes.byteLength)!==1)throw Error("Unexpected spacecraft mesh bytes");
 function capture(vertices,elements,receipt,label,...layout){
  verticesView=vertices;elementsView=elements;
  try{if(!receipt(...layout,vertices.length,elements.length))throw Error(`Invalid Wosy ${label} extent`);}
  finally{verticesView=elementsView=undefined;}
 }
 return {
  assemble(vertices,elements){
   assemblyViews=[vertices,elements];
   try{if(e.load_assembly(vertices.byteLength,elements.byteLength)!==1)throw Error("Spacecraft input exceeds transfer buffer");}
   finally{assemblyViews=undefined;}
   mesh=null;ranges=[];
   if(e.assemble(vertices.length,elements.length)!==1||!mesh)throw Error("Invalid Wosy spacecraft assembly receipt");
   return {...mesh,ranges};
  },
  captureHull:(vertices,elements)=>capture(vertices,elements,e.capture_hull,"hull"),
  captureRoom:(vertices,elements)=>capture(vertices,elements,e.capture_room,"room"),
  captureRoomSlice:(id,base,start,vertices,elements)=>capture(vertices,elements,e.capture_room_slice,"room slice",id,base,start),
  invalidateRoom:()=>e.invalidate_room(),
  roomVisible(station,{eye,basis,optics,roll}){
   return e.room_visible(station,...eye,...basis,...optics,...roll)===1;
  },
  hullVisible({eye,basis,optics,roll}){
   return e.hull_visible(...eye,...basis,...optics,...roll)===1;
  },
  rackRedraw(exterior,changed,{eye,basis,optics,roll}){
   return e.rack_redraw(exterior,changed,...eye,...basis,...optics,...roll)===1;
  },
  visible(ranges,{eye,basis,optics,roll}){
   rangeSource=ranges;visibleRows=[];
   try{e.collect_visible_ranges(ranges.length,...eye,...basis,...optics,...roll);return visibleRows;}
   finally{rangeSource=visibleRows=null;}
  }
 };
}

export async function bindTurnedMesh(bytes,engine){
 let model,power=null;
 const output={
  buffer(pointer,length,count){
   model={data:new Float32Array(api.memory.buffer,pointer,length).slice(),count};
  },
  power(_tag,x,y,z,sx,sy,sz,reach){
   position[0]=x;position[1]=y;position[2]=z;extent[0]=sx;extent[1]=sy;extent[2]=sz;
   power={position,extent,reach};
  },
  turn(c,s){rotation[0]=c;rotation[1]=s;}
 };
 const position=new Float32Array(3),extent=new Float32Array(3),rotation=new Float32Array(2);
 const {instance}=await WebAssembly.instantiate(bytes,{scene:{power_part:i=>engine.power_part(i)},mesh:output});
 const api=instance.exports;api.__original_main();
 function read(id){
  model=null;
  const count=api.mesh_model(id);
  if(!model||count!==model.count)throw Error("Unexpected turned mesh schema");
  return model.data;
 }
 return {cartridge:read(1),power:read(2),powerVertices:api.mesh_layout(2,0),
  rotation(yaw){api.cartridge_turn(yaw);return rotation;},
  powerPose(visible){power=null;api.power_pose(Number(visible));return power;}};
}

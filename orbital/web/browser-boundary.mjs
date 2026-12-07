// Shader compilation consumes only authored GLSL and the supplied argument values.
// This API deliberately rejects missing wire slots instead of supplying default GLSL.
export async function readShader(url) {
 const response = await fetch(url);
 if(!response.ok)throw new Error("Shader source unavailable: "+url.pathname+" ("+response.status+")");
 return response.text();
}
export function composeShader(source,...values) {
 return source.replace(/\{\{@(\d+)\}\}/g,(_,slot)=>{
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


// Owns temporary strings and native packet inputs for one synchronous build.
// Compiled WOSY selects the shader resources, arguments and ordering.
export function nativeShaderSourcePort(){
 let memory,active=null;
 const decoder=new TextDecoder("utf-8",{fatal:true});
 function read(p,n){
  if(!memory||!Number.isSafeInteger(n)||n<1||n>128)throw new RangeError("Invalid native shader argument name");
  const name=decoder.decode(new Uint8Array(memory.buffer,p,n));
  if(!/^[A-Za-z]+$/.test(name))throw new RangeError("Invalid native shader argument name");
  return name;
 }
 function state(){
  if(!active)throw new Error("Native shader composition is not running");
  return active;
 }
 function source(scope,id){
  const value=(id<0?scope.results.get(-1-id):scope.resources.get(id));
  if(typeof value!=="string")throw new ReferenceError("Native shader source is unavailable");
  return value;
 }
 function begin(source){
  const scope=state();
  if(scope.step)throw new Error("Nested native shader composition");
  scope.step={source,args:[],includes:Object.create(null),packets:Object.create(null)};
 }
 function template(step){
  if(typeof step.source!=="string")throw new TypeError("Native shader template is required");
  return step.source;
 }
 function transaction(){
  const scope=state();
  if(!scope.step)throw new Error("Native shader composition is not open");
  return scope.step;
 }
 function complete(id,render){
  if(!Number.isInteger(id)||id<0||id>255)throw new RangeError("Invalid native shader result handle");
  const scope=state(),step=transaction();
  if(scope.results.has(id))throw new RangeError("Duplicate native shader result handle");
  scope.results.set(id,render(step));
  scope.step=null;
 }
 return {
  attach(value){memory=value;},
  produce(resources,packets,compose,...args){
   if(active||typeof compose!=="function")throw new TypeError("Invalid native shader producer");
   const scope={resources,packets,results:new Map(),step:null};
   active=scope;
   try{
    compose(...args);
    if(scope.step)throw new Error("Native shader composition did not finish");
    return scope.results;
   }finally{active=null;}
  },
  imports:{native_shader:{
   begin:id=>begin(source(state(),id)),
   begin_concat:()=>begin(null),
   include(id,p,n){
    const step=transaction(),name=read(p,n);
    if(Object.hasOwn(step.includes,name))throw new RangeError("Duplicate native shader include name");
    step.includes[name]=source(state(),id);
   },
   packet(id,p,n){
    const scope=state(),step=transaction(),name=read(p,n);
    if(Object.hasOwn(step.packets,name))throw new RangeError("Duplicate native shader packet name");
    const value=scope.packets.get(id);
    if(!ArrayBuffer.isView(value)||typeof value.subarray!=="function")throw new ReferenceError("Native shader packet is unavailable");
    step.packets[name]=value;
   },
   append(id){transaction().args.push(source(state(),id));},
   append_empty(){transaction().args.push("");},
   append_decimal(packet,lane){
    const values=state().packets.get(packet),value=values?.[lane];
    if(!ArrayBuffer.isView(values)||!Number.isInteger(lane)||lane<0||!Number.isFinite(value))
     throw new RangeError("Native shader decimal is unavailable");
    transaction().args.push(Number.isInteger(value)?value.toFixed(1):String(value));
   },
   bind(id){complete(id,op=>bindShader(template(op),op.packets,op.includes));},
   compose(id){complete(id,op=>composeShader(template(op),...op.args));},
   concatenate(id){complete(id,op=>{
    if(op.source!==null)throw new TypeError("Native shader concatenation must not have a template");
    return op.args.join("");
   });},
  }},
 };
}

// Abortable native wait. A WOSY receipt supplies both timeout and next action.
export function nativeDownload(document,bytes,name,type,hold){
 if(!name||!type||!Number.isInteger(hold)||hold<0)throw new RangeError("Invalid native download declaration");
 const realm=document.defaultView;
 const url=realm.URL.createObjectURL(new realm.Blob(bytes,{type}));
 try{
  const link=document.createElement("a");
  link.href=url;link.download=name;link.click();
 }finally{
  realm.setTimeout(()=>realm.URL.revokeObjectURL(url),hold);
 }
}
export async function waitForNativeResource(bodyPromise,timeout,timeoutMessage){
 let timer;
 try{
  return await Promise.race([bodyPromise,new Promise((_,reject)=>{
   timer=setTimeout(()=>reject(Error(timeoutMessage)),timeout);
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
    const buffer=ctx.createBuffer(plan.channels,plan.length,ctx.sampleRate);
    for(let index=0;index<plan.channels;index++)plan.copyTo(buffer.getChannelData(index),index);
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
      options.onHapticHint?.({ kind:synthesis.hapticKind(),strength,serial });
    }
    return true;
  }
  async function dispose() {
    if (!command(2)) return; silence(); buffers.clear(); master?.disconnect();
    if (ctx && ctx.state !== "closed") await ctx.close();
  }
  return { setSynthesis:api=>{synthesis=api;command(0,false);}, clock:()=>ctx?.state==="running"?ctx.currentTime:-1, voices:()=>voices.size, unlock, emit, setArc, setMuted, setActive, reset, dispose };
}

export function nativeStringStorage(getStorage){
 let memory,text="";
 const decoder=new TextDecoder("utf-8",{fatal:true});
 function read(pointer,length){
  if(!memory||pointer<0||length<0||length>16384||pointer+length>memory.buffer.byteLength)
   throw new RangeError("Invalid native storage span");
  return decoder.decode(new Uint8Array(memory.buffer,pointer,length));
 }
 return {attach:value=>{memory=value;},imports:{native_string_storage:{
  select(pointer,length){
   const key=read(pointer,length);
   try{text=getStorage()?.getItem(key)??"";}catch{text="";}
  },
  length:()=>text.length,
  unit_at:index=>text.charCodeAt(index)||0,
  write(pointer,length,value,size){
   const key=read(pointer,length),content=read(value,size);
   try{getStorage()?.setItem(key,content);}catch{}
  }
 }}};
}

export async function bindAudio({module,links,device,continuousRelay=false,present=()=>{},storage=()=>undefined}) {
 let policy,target,nativeEventType,hapticKind,switchApply,switchActivate;
 const preferences=nativeStringStorage(storage);
 const decoder=new TextDecoder("utf-8",{fatal:true}),span=(p,n)=>decoder.decode(new Uint8Array(policy.memory.buffer,p,n));
 const instance=await WebAssembly.instantiate(module,{wasi_snapshot_preview1:nativeWasi("Suit audio"),...links,...preferences.imports,native_audio_switch:{apply:(...args)=>switchApply(...args),activate:()=>switchActivate()},audio_event:{unit_at:index=>nativeEventType.charCodeAt(index)},sound:{
   caption:(p,n)=>present(span(p,n)),haptic_kind:(p,n)=>{hapticKind=span(p,n);},voices:device.voices,clock:device.clock,continuous:v=>device.setArc(v),
   pcm:(offset,p,count)=>{
    if(!(target instanceof Float32Array)||offset<0||count<0||offset+count>target.length)
     throw new RangeError("Invalid native PCM sample span");
    target.set(new Float32Array(policy.memory.buffer,p,count),offset);
   },
   cue:(k,p,s,id,h)=>Number(device.emit(k,p,s,id,h))
 }});
 policy=instance.exports;preferences.attach(policy.memory);policy.__original_main();
 device.setSynthesis?.({
  renderPlan(kind,rate,looping){
   const length=policy.audio_buffer_length(kind,rate,Number(looping));
   const channels=policy.audio_pcm_channels(kind,rate,Number(looping));
   if(!Number.isSafeInteger(channels)||channels<1||length<1)throw new RangeError("Invalid native PCM buffer layout");
   return {length,channels,copyTo(channel,index){
    if(!(channel instanceof Float32Array)||channel.length!==length||!Number.isInteger(index)||index<0||index>=channels)
     throw new RangeError("Invalid native PCM channel");
    const previous=target;target=channel;
    try{if(!policy.audio_render_channel(kind,rate,index))throw new RangeError("PCM channel was not produced");}
    finally{target=previous;}
   }};
  },
  hapticKind(){
   hapticKind=null;policy.audio_haptic_kind();
   if(!hapticKind)throw new ReferenceError("Native haptic hint name was not supplied");
   const name=hapticKind;hapticKind=null;return name;
  },
  unlock(type,trusted,repeat,activation){
   nativeEventType=type;
   try{return policy.audio_unlock(type.length,trusted,repeat,activation);}finally{nativeEventType=null;}
  },
  output:policy.audio_output,gain:policy.audio_gain,playback:policy.audio_playback,arcGain:policy.audio_arc_gain,masterGain:policy.audio_master_gain
 });
 return {sample:()=>policy.audio_sample(Number(continuousRelay)),reset:()=>{policy.audio_reset();device.reset();},
   switch:policy.audio_switch,mute:op=>Boolean(policy.audio_mute(op)),
   configureSwitch(apply,activate){
    if(switchApply)throw new Error("Native switch already attached");
    switchApply=apply;switchActivate=activate;policy.audio_load_switch();
   },toggle:policy.audio_toggle_route};

}
export function bindSwitch({policy,audio,button,invalidate=()=>{}}) {
 let pending=null,event=null;
 const activate=e=>{
  if(!policy.switch(0,+!!e?.isTrusted,+!!e?.repeat))return pending??Promise.resolve(!!policy.switch(3,0,0));
  audio.setActive(true);pending=Promise.resolve(audio.unlock(e)).then(ok=>!!policy.switch(1,+(ok===true),0),()=>!!policy.switch(1,0,0)).finally(()=>{pending=null;});return pending;
 };
 policy.configureSwitch((muted,pressed)=>{
  audio.setMuted(Boolean(muted));button.setAttribute?.("aria-pressed",String(Boolean(pressed)));invalidate();
 },()=>activate(event));
 return {activate,toggle(e){
  const outer=event;event=e;
  try{policy.toggle(+!!e?.isTrusted);}finally{event=outer;}
 },ready:()=>!!policy.switch(3,0,0),enabled:()=>!policy.mute(-1)};
}

// Native pointer-lock lifecycle: the caller decides when to request it.
export function nativePointerLock(target,notifyRejected){
 return ()=>{
  try{
   target.focus({preventScroll:true});
   target.requestPointerLock()?.catch(notifyRejected);
   return 1;
  }catch{return 0;}
 };
}

// Pointer events are raw browser facts and semantic ownership stays with WOSY.
export async function bindPointerIntent(bytes,camera,look,stick,useRay,view,pickPoint,eventOutput=()=>{throw new Error("Native input receipt sink unavailable");},requestLock=()=>{throw new Error("Native pointer lock capability unavailable");}){
 const wasm=(await WebAssembly.instantiate(bytes,{pointer_view:{camera,look,stick,use_ray:useRay,view,pick_point:pickPoint??(()=>{}),event_output:eventOutput,request_pointer_lock:requestLock},wasi_snapshot_preview1:nativeWasi("Pointer controls")})).instance.exports;
 wasm._start();
 return wasm;
}

// Native WebGL transaction boundary; callers apply their WOSY receipt only after success.
export function requireNativeFunctions(exports,plan){
 const [prefix,...keys]=plan.split("\n");
 if(!prefix||!keys.length||keys.some(name=>!/^[A-Za-z_]\w*$/.test(name)))
  throw TypeError("Invalid native module contract");
 for(const name of keys)if(typeof exports[name]!=="function")throw Error(prefix+name+".");
}
export function nativeWasi(component){
 return {proc_exit(code){throw Error(component+" exited: "+code);}};
}
export function requireCleanGpu(gl){
 if(gl.isContextLost()||gl.getError()!==gl.NO_ERROR||gl.isContextLost())throw Error("WebGL upload failed.");
}

export function compileWebGLProgram(gl,vertex,fragment){
 const p=gl.createProgram();
 if(!p)throw Error("Native WebGL program allocation failed");
 let ready=false;
 try{
  for(const [kind,source] of [[gl.VERTEX_SHADER,vertex],[gl.FRAGMENT_SHADER,fragment]]){
   const shader=gl.createShader(kind);
   if(!shader)throw Error("Native WebGL shader allocation failed");
   try{
    gl.shaderSource(shader,source);gl.compileShader(shader);
    if(!gl.getShaderParameter(shader,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(shader));
    gl.attachShader(p,shader);
   }finally{gl.deleteShader(shader);}
  }
  gl.linkProgram(p);
  if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));
  ready=true;
  return p;
 }finally{if(!ready)gl.deleteProgram(p);}
}
// Fixed WebGL operations. Slot identities and values are prescribed by the
// producer; these bindings do not know which part of the game is drawing.
export function nativeWebGLPort(gl,program,locations=[],resources=[]){
 const operations=[
  ()=>gl.useProgram(program),
  (loc,x)=>gl.uniform1i(loc,x),
  (loc,x,y)=>gl.uniform2fv(loc,[x,y]),
  (loc,x,y,z)=>gl.uniform3f(loc,x,y,z),
  (loc,x,y,z,w)=>gl.uniform4f(loc,x,y,z,w),
  (slot,unit)=>{gl.activeTexture(gl.TEXTURE0+unit);gl.bindTexture(gl.TEXTURE_2D,resources[slot]);},
  (loc,x)=>gl.uniform1f(loc,x),
  (loc,x,y,z,w)=>gl.uniform4fv(loc,[x,y,z,w]),
  (loc,x,y,z)=>gl.uniform3fv(loc,[x,y,z]),
  slot=>gl.bindVertexArray(resources[slot]),
  (_,enabled)=>gl.depthMask(Boolean(enabled)),
  (_,state,enabled)=>enabled?gl.enable(state):gl.disable(state),
  (_,src,dst)=>gl.blendFunc(src,dst),
  (_,mode,first,count)=>gl.drawArrays(mode,first,count),
  (_,mode,count,type,offset)=>gl.drawElements(mode,count,type,offset),
  (slot,unit)=>{gl.activeTexture(gl.TEXTURE0+unit);gl.bindTexture(gl.TEXTURE_2D_ARRAY,resources[slot]);},
  slot=>gl.bindFramebuffer(gl.FRAMEBUFFER,resources[slot]),
  (_,x,y,width,height)=>gl.viewport(x,y,width,height),
  (_,mask)=>gl.clear(mask),
  (_,factor,units)=>gl.polygonOffset(factor,units),
  (_,near,far)=>gl.depthRange(near,far),
  (_,compare)=>gl.depthFunc(compare),
  (index,x,y,z,w)=>gl.vertexAttrib4f(index,x,y,z,w),
  (_,width,height,internal,layout)=>gl.texImage2D(gl.TEXTURE_2D,0,internal,width,height,0,layout,gl.UNSIGNED_BYTE,null),
  (slot,target)=>gl.bindBuffer(target,resources[slot]),
  (_,width,height,format,levels)=>gl.texStorage2D(gl.TEXTURE_2D,levels,format,width,height),
  (_,name,value)=>gl.texParameteri(gl.TEXTURE_2D,name,value),
  (slot,attachment,level)=>gl.framebufferTexture2D(gl.FRAMEBUFFER,attachment,gl.TEXTURE_2D,resources[slot],level),
  (_,buffer)=>gl.drawBuffers([buffer]),
  (_,buffer)=>gl.readBuffer(buffer),
  slot=>gl.bindTexture(gl.TEXTURE_2D,resources[slot]),
  (index,r,g,b,a)=>gl.clearBufferfv(gl.COLOR,index,[r,g,b,a]),
  (index,value)=>gl.clearBufferfv(gl.DEPTH,index,[value]),
  (_,r,g,b,a)=>gl.colorMask(Boolean(r),Boolean(g),Boolean(b),Boolean(a)),
  slot=>gl.bindRenderbuffer(gl.RENDERBUFFER,resources[slot]),
  (_,format,width,height)=>gl.renderbufferStorage(gl.RENDERBUFFER,format,width,height),
  (slot,attachment)=>gl.framebufferRenderbuffer(gl.FRAMEBUFFER,attachment,gl.RENDERBUFFER,resources[slot]),
  (loc,source)=>gl.uniformMatrix3fv(loc,false,resources[source]),
  (loc,source)=>gl.uniform3fv(loc,resources[source]),
  (loc,x,y)=>gl.uniform2f(loc,x,y),
  slot=>{if(resources[slot]==null)resources[slot]=gl.createBuffer();},
  (slot,target,usage)=>gl.bufferData(target,resources[slot],usage),
  (slot,target,offset)=>gl.bufferSubData(target,offset,resources[slot]),
  (slot,target,index)=>gl.bindBufferBase(target,index,resources[slot]),
  (_,unit)=>gl.activeTexture(gl.TEXTURE0+unit),
  (_,target,bytes,usage)=>gl.bufferData(target,bytes,usage),
  (loc,source)=>gl.uniform3uiv(loc,resources[source]),
  (slot,x,y,z,w)=>gl.vertexAttribI4ui(slot,x,y,z,w),
  (slot,internal,layout,type)=>gl.texImage2D(gl.TEXTURE_2D,0,internal,layout,type,resources[slot]),
  ()=>gl.generateMipmap(gl.TEXTURE_2D),
  (slot,internal,layout,width,height)=>gl.texImage2D(gl.TEXTURE_2D,0,internal,width,height,0,layout,gl.UNSIGNED_BYTE,resources[slot]),
  (loc,source)=>gl.uniform1iv(loc,resources[source]),
  (target,name,value)=>gl.texParameteri(target,name,value),
 ];
 const read=[
  ()=>Number(gl.getParameter(gl.DEPTH_WRITEMASK)),()=>Number(gl.isEnabled(gl.CULL_FACE)),
  ()=>gl.drawingBufferWidth,()=>gl.canvas.clientWidth,()=>gl.checkFramebufferStatus(gl.FRAMEBUFFER),()=>gl.drawingBufferHeight,
 ];
 return {
  execute(opcode,slot,x,y,z,w){
   const command=operations[opcode],resource=opcode===5||opcode===9||opcode===15||opcode===16||opcode===24||opcode===27||opcode===30||opcode===34||opcode===36||(opcode>=40&&opcode<=43)||opcode===48||opcode===50;
   const uniform=(opcode>=1&&opcode<=4)||(opcode>=6&&opcode<=8)||(opcode>=37&&opcode<=39)||opcode===46||opcode===51;
   const copiedSource=opcode===37||opcode===38||opcode===46||opcode===51,byteSource=opcode===41||opcode===42||opcode===50;
   if(!command||(resource&&!(slot in resources))||(uniform&&!(slot in locations))||
      (copiedSource&&(!Number.isInteger(x)||!(x in resources)))||
      (byteSource&&!ArrayBuffer.isView(resources[slot]))||(opcode===48&&resources[slot]==null)||
      (opcode===46&&(!(resources[x] instanceof Uint32Array)||resources[x].length!==3))||
      (opcode===51&&!(resources[x] instanceof Int32Array)))
    throw new RangeError("Invalid native WebGL opcode or slot");
   return command(resource||opcode===22||opcode===31||opcode===32||opcode===47||opcode===52?slot:(locations[slot]??null),x,y,z,w);
  },
  attribute(index,count,type,normalized,stride,offset){
   gl.enableVertexAttribArray(index);gl.vertexAttribPointer(index,count,type,Boolean(normalized),stride,offset);
  },
  volumeStorage(...fields){gl.texStorage3D(...fields);},
  volumeUpload(slot,...fields){
   if(resources[slot]==null)throw new RangeError("Invalid native texture data slot");
   gl.texSubImage3D(...fields,resources[slot]);
  },
  integerAttribute(index,count,type,stride,offset){
   gl.enableVertexAttribArray(index);gl.vertexAttribIPointer(index,count,type,stride,offset);
  },
  bindBlock(binding,name){
   if(!Number.isInteger(binding)||binding<0)throw new RangeError("Invalid native WebGL block binding");
   gl.uniformBlockBinding(program,gl.getUniformBlockIndex(program,name),binding);
  },
  defineUniform(slot,name){
   if(slot<0||slot>=256||slot in locations)throw new RangeError("Invalid native WebGL location declaration");
   locations[slot]=gl.getUniformLocation(program,name);
  },
  query(id){
   const operation=read[id];
   if(!operation)throw new RangeError("Invalid native WebGL observation");
   return operation();
  },
 };
}
// A module may use this without knowing any other component or host object.
export function nativeWebGLDispatch(){
 let receiver,memory;
 const utf8=new TextDecoder('utf-8',{fatal:true});
 return {
  attach(wasmMemory){memory=wasmMemory;},
  imports:{native_webgl:{
   execute(...record){
    if(!receiver)throw new Error("Native WebGL command outside a submission");
    receiver.execute(...record);
   },
   attribute(...fields){
    if(!receiver)throw new Error("Native WebGL attribute outside a submission");
    receiver.attribute(...fields);
   },
   volume_storage(...fields){
    if(!receiver)throw new Error("Native WebGL storage outside a submission");
    receiver.volumeStorage(...fields);
   },
   volume_upload(...fields){
    if(!receiver)throw new Error("Native WebGL upload outside a submission");
    receiver.volumeUpload(...fields);
   },
   integer_attribute(...fields){
    if(!receiver)throw new Error("Native WebGL integer attribute outside a submission");
    receiver.integerAttribute(...fields);
   },
   define_uniform(pointer,length,slot){
    if(!receiver||!memory||length<1||length>4096)throw new Error("Invalid native WebGL location declaration");
    receiver.defineUniform(slot,utf8.decode(new Uint8Array(memory.buffer,pointer,length)));
   },
   block_binding(pointer,length,slot){
    if(!receiver||!memory||length<1||length>4096)throw new Error("Invalid native WebGL block name");
    receiver.bindBlock(slot,utf8.decode(new Uint8Array(memory.buffer,pointer,length)));
   },
   query(id){
    if(!receiver)throw new Error("Native WebGL observation outside a submission");
    return receiver.query(id);
   },
  }},
  withNativePort(port,produce,...args){
   const previous=receiver;
   receiver=port;
   try{return produce(...args);}
   finally{receiver=previous;}
  },
 };
}
// Apply one query update to the current URL. The producer owns keys,
// values, and whether a field is removed.
export function nativeUrlHistory(environment){
 let memory;
 const decode=new TextDecoder("utf-8",{fatal:true});
 const bytes=(p,n)=>{
  if(!memory||n<0||n>4096)throw new RangeError("Invalid native URL update span");
  return decode.decode(new Uint8Array(memory.buffer,p,n));
 };
 return {attach(buffer){memory=buffer;},imports:{native_url_history:{
  replace_query(p,n,v,w,set){
   const key=bytes(p,n),url=new URL(environment.location.href);
   if(set)url.searchParams.set(key,bytes(v,w));else url.searchParams.delete(key);
   environment.history.replaceState(null,"",url);
  }
 }}};
}
export function nativeNumericRecord(){
 let input;
 return {imports:{native_numeric_record:{
  float_at(index){
   if(!input||!Number.isInteger(index)||index<0||index>=input.length)
    throw new RangeError("Invalid native numeric record index");
   return input[index];
  }
 }},withRecord(values,produce,...args){
  if(!(values instanceof Float64Array||values instanceof Float32Array)||typeof produce!=="function")
   throw new TypeError("Invalid native numeric record");
  const previous=input;input=values;
  try{return produce(...args);}finally{input=previous;}
 }};
}
// One synchronous exchange. A producer can borrow the original records or
// replace a slot with an independent snapshot. Slots and extents are receipts.
export function nativeBufferExchange(){
 let memory,exchange;
 const records=[Float32Array,Float64Array,Uint8Array,Int32Array];
 function view(slot,kind,address,count){
  if(!memory||!exchange||!Number.isSafeInteger(slot)||slot<0||slot>=exchange.inputs.length||
     !Number.isSafeInteger(address)||address<0||!Number.isSafeInteger(count)||count<0)
   throw new RangeError("Invalid native exchange address");
  const Type=records[kind],input=exchange.inputs[slot];
  if(!Type||!(input instanceof Type)||input.length!==count||
     address+count*Type.BYTES_PER_ELEMENT>memory.buffer.byteLength)
   throw new RangeError("Invalid native exchange record shape");
  return new Type(memory.buffer,address,count);
 }
 return {attach(value){if(!(value instanceof WebAssembly.Memory))throw new TypeError("Native exchange memory unavailable");memory=value;},
  imports:{native_buffer_exchange:{
   read(slot,kind,address,count){view(slot,kind,address,count).set(exchange.inputs[slot]);},
   publish(slot,kind,address,count){const span=view(slot,kind,address,count);exchange.outputs[slot]=span.slice();},
  }},
  withRecords(inputs,produce,...args){
   if(!Array.isArray(inputs)||typeof produce!=="function")throw new TypeError("Invalid native exchange receipt");
   const previous=exchange;exchange={inputs,outputs:inputs.slice()};
   try{return {value:produce(...args),records:exchange.outputs};}finally{exchange=previous;}
  }
 };
}

// Native adapter: the producer owns readiness, upload order, GPU flags, and
// commit; this adapter reports only Image/Canvas/WebGL outcomes.
export function nativeArrayTexture({gl,document,texture,slot,images,source,recipe,receipt,asset,done,failed,alive,bitmap=createImageBitmap}){
 let drawing;
 const target=gl.TEXTURE_2D_ARRAY;
 const put=(layer,mip,size,value)=>gl.texSubImage3D(target,mip,0,0,layer,size,size,1,gl.RGBA,gl.UNSIGNED_BYTE,value);
 function canvasWrite(image,tiles){
  drawing??=document.createElement("canvas");
  const ctx=drawing.getContext("2d");
  for(const [x,y,w,h,size,layer,mip] of tiles){
   if(drawing.width!==size||drawing.height!==size){drawing.width=drawing.height=size;}
   ctx.clearRect(0,0,size,size);ctx.drawImage(image,x,y,w,h,0,0,size,size);
   put(layer,mip,size,drawing);
  }
 }
 async function process(){
  if(!alive())return;
  const id=receipt(1,0,0,0);
  if(id<0)return;
  try{
   const flags=receipt(3,id,0,0),image=images[id],tiles=recipe(id);
   const side=receipt(3,id,1,0),layers=receipt(3,id,2,0);
   const select=()=>{
    requireCleanGpu(gl);
    gl.activeTexture(gl.TEXTURE0+slot);gl.bindTexture(target,texture);
    if(flags&1)gl.texImage3D(target,0,gl.RGBA8,side,side,layers,0,gl.RGBA,gl.UNSIGNED_BYTE,null);
   };
   if(flags&8){
    await image.decode();
    const decoded=await Promise.allSettled(tiles.map(([x,y,w,h])=>bitmap(image,x,y,w,h,{premultiplyAlpha:"none",colorSpaceConversion:"none"})));
    try{
     if(!alive())return;
     const fault=decoded.find(row=>row.status==="rejected");
     if(fault)throw fault.reason;
     select();
     decoded.forEach(({value},i)=>{const [,,,,size,layer,mip]=tiles[i];put(layer,mip,size,value);});
    }finally{
     for(const row of decoded)if(row.status==="fulfilled")row.value.close();
    }
   }else{select();canvasWrite(image,tiles);}
   if(flags&2)gl.generateMipmap(target);
   if(flags&4)gl.texParameteri(target,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR);
   requireCleanGpu(gl);
   if(!receipt(2,id,0,0))throw Error("Missing texture upload receipt.");
   done();void process();
  }catch(error){failed(asset(id),error);}
 }
 for(const [id,image] of images.entries()){
  image.onload=()=>{
   if(!alive())return;
   if(!receipt(0,id,image.naturalWidth,image.naturalHeight)){
    failed(asset(id),Error("Invalid texture dimensions."));return;
   }
   void process();
  };
  image.onerror=error=>failed(asset(id),error);
 }
 source(images);
}

export function nativeImageTextures({gl,document,describe,seed,withPort,transfer,url,weight,published,failed,alive,makeImage=()=>new Image()}){
 const textures=Array.from({length:describe(-1,0)},(_,slot)=>{
  const texture=gl.createTexture(),pixels=Uint8Array.from({length:seed(slot,-1)},(_,lane)=>seed(slot,lane));
  nativeResourceTransfer(gl,withPort,texture,pixels,transfer,slot,0);
  return texture;
 });
 requireCleanGpu(gl);
 for(let row=0;row<describe(-1,1);row++){
  if(!describe(row,0))continue;
  const slot=describe(row,1),source=describe(row,2),failure=describe(row,3),quality=describe(row,4);
  const image=makeImage();
  image.onerror=error=>{if(alive())failed(failure,error);};
  image.onload=()=>{
   if(!alive())return;
   try{
    requireCleanGpu(gl);
    const facts=[image.width,image.height],choice=quality?weight(0,quality,...facts):1;
    if(!choice)return;
    let pixels=image;
    if(choice===2){
     pixels=document.createElement("canvas");
     pixels.width=weight(1,quality,...facts);pixels.height=weight(2,quality,...facts);
     const ctx=pixels.getContext("2d");
     ctx.imageSmoothingQuality=["low","medium","high"][weight(4,quality,...facts)];
     ctx.drawImage(image,0,0,pixels.width,pixels.height);
    }
    nativeResourceTransfer(gl,withPort,textures[slot],pixels,transfer,slot,1);
    requireCleanGpu(gl);
    published(slot,quality,facts);
   }catch(error){failed(failure,error);}
  };
  image.src=url(source);
 }
 return textures;
}
export async function bindSceneRenderPolicy(bytes,label="",environment=globalThis){
 let wasm,packet={},earthCss;
 let colorEffect,overlayEffect,replaceTarget;
 const dispatch=nativeWebGLDispatch(),history=nativeUrlHistory(environment),numeric=nativeNumericRecord(),exchange=nativeBufferExchange();
 const {instance}=await WebAssembly.instantiate(bytes,{...dispatch.imports,...history.imports,...numeric.imports,...exchange.imports,wasi_snapshot_preview1:nativeWasi("Scene rendering"),render_scene_browser:{
  color_command:command=>colorEffect(command)??0,
  overlay_command:command=>overlayEffect(command)??0,
  replace_target:(width,variant)=>replaceTarget(width,variant),
  renderer_char:i=>label.charCodeAt(i),earth_css_char:i=>earthCss.charCodeAt(i),
 }});
 wasm=instance.exports;dispatch.attach(wasm.memory);history.attach(wasm.memory);exchange.attach(wasm.memory);
 wasm._start();
 const api=Object.fromEntries(Object.keys(wasm).filter(k=>k.startsWith("scene_")).map(k=>[
  k.slice(6).replace(/_(.)/g,(_,c)=>c.toUpperCase()),wasm[k]
 ]));
 return {...api,withNativePort:dispatch.withNativePort,withNumericRecord:numeric.withRecord,
  executeColor(passes,apple,body,pick,age,effect){
   colorEffect=effect;
   try{return wasm.scene_render_color(passes,apple,body,pick,age);}
   finally{colorEffect=null;}
  },
  replaceShadow(profile,replace) {
   replaceTarget=replace;
   try{return wasm.scene_shadow_replace(profile);}
   finally{replaceTarget=null;}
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
  suit(viewport,transfer,pose,eye){
   const {value,records}=exchange.withRecords([pose,eye],wasm.scene_suit_prepare,viewport,transfer);
   packet.flags=value;[packet.pose,packet.eye]=records;return packet;
  }
 };
}


// The session provides complete UTF-8 report and HUD streams. This adapter
// only borrows native frame facts and copies byte spans out of WASM memory.
export function createFlightTraceTransport(getSession,getFrame,frameHooks={},query=nativeUrlQuery("")){
 let target,openingFacts,openingRow,publishOpeningRecord;
 const frameFact=lane=>getFrame()?.[lane];
 const openingFact=(bank,lane)=>{
  const value=openingFacts?.[bank]?.[lane];
  return typeof value==="boolean"?+value:value;
 };
 const finitePayload=value=>Number.isFinite(value)?value:0;
 const imports={...query.imports,wasi_snapshot_preview1:nativeWasi("Flight Session"),flight_frame_browser:{
  fact:index=>frameHooks.fact(index),effect:(...fields)=>frameHooks.effect(...fields),
  input_frame:(...fields)=>frameHooks.inputFrame(...fields),
 },flight_lifecycle_browser:{
  fact:index=>frameHooks.lifecycleFact(index),effect:(...fields)=>frameHooks.lifecycleEffect(...fields),
  panel_command:code=>frameHooks.panelCommand(code),panel_back:()=>frameHooks.panelBack(),
  camera_toggle:(...facts)=>frameHooks.cameraToggle(...facts),camera_gesture:(...facts)=>frameHooks.cameraGesture(...facts),
 },flight_trace_view:{
  bytes(address,length){
   if(!target)throw Error("A WOSY timing output was not requested.");
   target.push(new Uint8Array(getSession().memory.buffer,address,length).slice());
  },
  frame_present:lane=>+Number.isFinite(frameFact(lane)),
  frame_lane:lane=>finitePayload(frameFact(lane)),
  opening_present:(bank,lane)=>+Number.isFinite(openingFact(bank,lane)),
  opening_value:(bank,lane)=>finitePayload(openingFact(bank,lane)),
  opening_length:bank=>openingFacts[bank]?.length??-1,
  opening_field(key,keyLength,kind,data,count,present){
   const memory=getSession().memory.buffer,decoder=new TextDecoder();
   const name=decoder.decode(new Uint8Array(memory,key,keyLength));
   const numeric=()=>new Float64Array(memory,data,count);
   const wire=[()=>undefined,()=>null,()=>Boolean(numeric()[0]),()=>numeric()[0],
    ()=>Array.from(numeric(),(value,slot)=>present&(1<<slot)?value:null),()=>decoder.decode(new Uint8Array(memory,data,count))];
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
export async function bindSpacecraftArt(module,links,bytes){
 let e,mesh,verticesView,elementsView;
 let assemblyViews,drawRange;
 const instance=await WebAssembly.instantiate(module,{...links,ship_io:{
  select_range:(count,first)=>drawRange(count,first),
  static_index:i=>elementsView[i],
  static_word:i=>verticesView[i],
  asset_section(offset,p,n){new Uint8Array(e.memory.buffer,p,n).set(new Uint8Array(bytes,offset,n));},
  assembly_section(tag,p,n){const source=assemblyViews[tag];new Uint8Array(e.memory.buffer,p,n).set(new Uint8Array(source.buffer,source.byteOffset,n));},
  mesh(p,n,q,m){mesh={vertices:new Float32Array(e.memory.buffer,p,n).slice(),elements:new Uint16Array(e.memory.buffer,q,m).slice()};},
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
   mesh=null;
   if(e.assemble(vertices.length,elements.length)!==1||!mesh)throw Error("Invalid Wosy spacecraft assembly receipt");
   return mesh;
  },
  inspectRangeValue:e.mesh_range_value,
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
  drawRanges({eye,basis,optics,roll},submit){
   if(drawRange||typeof submit!=="function")throw new TypeError("Invalid native draw range receiver");
   drawRange=submit;
   try{e.collect_visible_ranges(...eye,...basis,...optics,...roll);}
   finally{drawRange=null;}
  }
 };
}

export async function bindTurnedMesh(module,links){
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
 const instance=await WebAssembly.instantiate(module,{wasi_snapshot_preview1:nativeWasi("Turned mesh"),...links,mesh:output});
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

// Core geometry API handles.
export function bindBrowserEffects(gl,program,shaders,policy){
 function mesh(role,vertices,indices){
  const vao=gl.createVertexArray();
  gl.bindVertexArray(vao);
  if(vertices){
   const stride=policy.fxLayout(role,-1,1);
   gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());
   gl.bufferData(gl.ARRAY_BUFFER,vertices,gl.STATIC_DRAW);
   for(let i=0,n=policy.fxLayout(role,-1,0);i<n;i++){
    const location=policy.fxLayout(role,i,0),extent=policy.fxLayout(role,i,1),offset=policy.fxLayout(role,i,2);
    gl.enableVertexAttribArray(location);
    gl.vertexAttribPointer(location,extent,gl.FLOAT,false,stride,offset);
   }
  }
  if(indices){
   gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,gl.createBuffer());
   gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,indices,gl.STATIC_DRAW);
  }
  gl.bindVertexArray(null);
  return vao;
 }
 function make(role){
  const shader=program(shaders.get(role*2),shaders.get(role*2+1));
  const resources=[],port=nativeWebGLPort(gl,shader.p,[],resources);
  const execute=(program,...args)=>policy.withNativePort(port,program,...args);
  execute(policy.effectLocations,role);
  function draw(vao,count){
   resources[0]=vao;
   execute(policy.effectCommands,role,count);
  }
  return {shader,execute,draw,resources};
 }
 return {
  reentry(vertices,count){
   const role=0,{execute,draw}=make(role),vao=mesh(role,vertices);
   return (sample,basis,optics,roll)=>{
    execute(policy.fxReentry,...sample.subarray(0,14),...basis,...optics,...roll);
    draw(vao,count);
   };
  },
  power(model){
   const role=1,vao=mesh(role,model.power),{shader,execute,draw}=make(role);
   return (bind,clip,sun,center,extent,reach)=>{
    bind(shader);gl.uniform2fv(shader.depthClip,clip);
    execute(policy.fxPower,...center,...extent,...sun,Number(reach));
    draw(vao,model.powerVertices);
   };
  },
  cartridge(model,count){
   const role=2,vao=mesh(role,model.cartridge),{shader,execute,draw}=make(role);
   return (bind,clip,sun,center,extent,heading,reach,fill)=>{
    bind(shader);gl.uniform2fv(shader.depthClip,clip);
    execute(policy.fxCartridge,...center,...extent,...model.rotation(heading),...sun,Number(Boolean(reach)),fill);
    draw(vao,count);
   };
  },
  async debris(asset,decode,cache,deadline,diagnostic){
   const response=await fetch(asset,{signal:AbortSignal.timeout(deadline),cache});
   if(!response.ok)throw Error(diagnostic);
   const meshes=decode(await response.arrayBuffer()),role=3;
   const {shader,execute,draw,resources}=make(role);
   const native=new Map(Array.from(meshes,([id,{verts,indices}])=>[id,{vao:mesh(role,verts,indices),count:indices.length}]));
   return (bind,clip,sun,pose)=>{
    const row=native.get(pose?.id);if(!row)return;
    bind(shader);gl.uniform2fv(shader.depthClip,clip);
    resources[1]=pose.axes;
    execute(policy.fxDebris,...pose.center,Number(pose.reachable),pose.radius,...sun);
    draw(row.vao,row.count);
   };
  },
  sparks(){
   const role=4,{shader,execute,draw,resources}=make(role);
   const vao=gl.createVertexArray();
   return (bind,clip,frame)=>{
    bind(shader);gl.uniform2fv(shader.depthClip,clip);
    resources[1]=frame.points;
    execute(policy.fxSparks,frame.strength);
    draw(vao,policy.sparkCount());
   };
  }
 };
}

// Contact atlas: Canvas2D and WebGL receipt sink.
export async function bindContactLayout(module,links,sink){
 let rows,policy;
 const decode=new TextDecoder();
 const instance=await WebAssembly.instantiate(module,{...links,contact_ink:sink.ink,contact_scene:{
  field(i,lane){return Number(rows[i][lane]);},
 },wasi_snapshot_preview1:{proc_exit(code){throw Error("Contact presentation exited: "+code);}},contact_view:{
  vertices(effect,pointer,length,count,w,h){
   sink.vertices({effect,span:new Float32Array(policy.memory.buffer,pointer,length).slice(),count,w,h});
  },
  copy(i,lane,pointer,length){
   sink.text(i,lane,decode.decode(new Uint8Array(policy.memory.buffer,pointer,length)));
  },
  number(i,value){sink.text(i,1,String(value));},
  theme(i,key,p,n){sink.theme?.(i,key,decode.decode(new Uint8Array(policy.memory.buffer,p,n)));},
 }});
 policy=instance.exports;policy._start();policy.contact_theme();
 const packet=(source,w,h,scan,cargoScan)=>{
  rows=source;
  return policy.contact_layout(rows.length,scan,cargoScan,w,h);
 };
 packet.paint=policy.contact_ink;packet.atlas=policy.contact_atlas;return packet;
}

export async function createContactInk(gl,program,module,links,vertex,fragment,{canvasFactory=()=>document.createElement("canvas")}={}){
 const sheet=canvasFactory(),ctx=sheet.getContext("2d");
 if(!ctx)throw Error("Contact text surface unavailable");

 const p=program(vertex,fragment);
 const vao=gl.createVertexArray(),vbo=gl.createBuffer(),tex=gl.createTexture();
 const uSurface=gl.getUniformLocation(p.p,"surface"),uSheet=gl.getUniformLocation(p.p,"sheet");
 gl.bindVertexArray(vao);gl.bindBuffer(gl.ARRAY_BUFFER,vbo);
 gl.vertexAttribPointer(0,4,gl.FLOAT,false,16,0);gl.enableVertexAttribArray(0);gl.bindVertexArray(null);
 gl.activeTexture(gl.TEXTURE10);gl.bindTexture(gl.TEXTURE_2D,tex);
 for(const name of [gl.TEXTURE_MIN_FILTER,gl.TEXTURE_MAG_FILTER])gl.texParameteri(gl.TEXTURE_2D,name,gl.LINEAR);
 for(const name of [gl.TEXTURE_WRAP_S,gl.TEXTURE_WRAP_T])gl.texParameteri(gl.TEXTURE_2D,name,gl.CLAMP_TO_EDGE);
 let pending,draw;

 const path=["beginPath","closePath","stroke","fill",null,"save","restore"];
 const point=["moveTo","lineTo","translate"];
 const styles=[],fonts=[],properties=["shadowColor","strokeStyle","fillStyle"];
 const ink={path(code){ctx[path[code]]();},point(code,x,y){ctx[point[code]](x,y);},
  rect(x,y,w,h){ctx.fillRect(x,y,w,h);},style(i){const [key,value]=styles[i];ctx[properties[key]]=value;},
  width(w){ctx.lineWidth=w;},blur(b){ctx.shadowBlur=b;},
  text(slot,lane,x,y,max){ctx.font=fonts[lane];ctx.fillText(text[lane][slot],x,y,max);}
 };
 function upload(){
  ctx.clearRect(0,0,width,height);contactPacket.paint();
  for(const lane of text)lane.fill("");
  gl.activeTexture(gl.TEXTURE10);gl.bindTexture(gl.TEXTURE_2D,tex);gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,sheet);
 }
 const contactPacket=await bindContactLayout(module,links,{ink,
  theme(i,key,value){if(key<0)fonts[i]=value;else styles[i]=[key,value];},
  vertices(receipt){pending=receipt;},
  text(i,lane,value){text[lane][i]+=value;},
 });
 const [width,height,maxSlots,vertexBytes]=[0,1,2,4].map(contactPacket.atlas);
 const text=[new Array(maxSlots).fill(""),new Array(maxSlots).fill("")];
 sheet.width=width;sheet.height=height;
 gl.bindBuffer(gl.ARRAY_BUFFER,vbo);gl.bufferData(gl.ARRAY_BUFFER,vertexBytes,gl.DYNAMIC_DRAW);
 return {
  prepare(rows,w,h,scan,cargoScan){
   pending=undefined;
   const dirty=contactPacket(rows,w,h,scan,cargoScan);
   if(!dirty)return false;
   requireCleanGpu(gl);
   if(dirty&2)upload();
   if(pending?.effect===1){
    gl.bindBuffer(gl.ARRAY_BUFFER,vbo);gl.bufferSubData(gl.ARRAY_BUFFER,0,pending.span);
   }
   requireCleanGpu(gl);
   if(pending)draw=pending.effect===1?{count:pending.count,w:pending.w,h:pending.h}:undefined;
   return true;
  },
  render(){
   if(!draw)return;
   const depth=gl.isEnabled(gl.DEPTH_TEST),cull=gl.isEnabled(gl.CULL_FACE),blend=gl.isEnabled(gl.BLEND),mask=gl.getParameter(gl.DEPTH_WRITEMASK);
   const old=[gl.BLEND_SRC_RGB,gl.BLEND_DST_RGB,gl.BLEND_SRC_ALPHA,gl.BLEND_DST_ALPHA].map(k=>gl.getParameter(k));
   gl.disable(gl.DEPTH_TEST);gl.disable(gl.CULL_FACE);gl.enable(gl.BLEND);gl.depthMask(false);gl.blendFunc(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA);
   gl.useProgram(p.p);gl.activeTexture(gl.TEXTURE10);gl.bindTexture(gl.TEXTURE_2D,tex);
   gl.uniform1i(uSheet,10);gl.uniform2f(uSurface,draw.w,draw.h);gl.bindVertexArray(vao);gl.drawArrays(gl.TRIANGLES,0,draw.count);gl.bindVertexArray(null);
   gl.blendFuncSeparate(...old);gl.depthMask(mask);
   if(depth)gl.enable(gl.DEPTH_TEST);if(cull)gl.enable(gl.CULL_FACE);if(!blend)gl.disable(gl.BLEND);
  }
 };
}

export async function bindDriftPolicy(module,links,gl,program,vertex,fragment){
 let bind;
 const owner=program(vertex,fragment);
 const vao=gl.createVertexArray();
 if(!vao)throw Error("Native vertex array unavailable");
 const port=nativeWebGLPort(gl,owner.p,[],[vao,null]),dispatch=nativeWebGLDispatch();
 const instance=await WebAssembly.instantiate(module,{...dispatch.imports,...links,drift_view:{
  bind_camera:()=>bind(owner),
 }});
 const policy=instance.exports;dispatch.attach(policy.memory);
 policy._start();dispatch.withNativePort(port,policy.drift_locations);
 return {
  clear:policy.drift_clear,
  step(camera,clip,raster,active,playing,station,hidden,mode,tracked,now,frame){
   bind=camera;
   try{
    dispatch.withNativePort(port,policy.drift_packet,active,playing,station,hidden,mode,tracked,now,
     frame[0],frame[1],frame[2],frame[5],frame[6],frame[7],...clip,raster);
   }finally{bind=null;}
  }
 };
}

// WebGL depth and pixel-readback sink.
// Bind pick and highlight to the same authored station surfaces; bounds and
// actionability are supplied by the current Wosy mission state.
export function bindEquipment(gl,locations,row,visible,scenePolicy){
 if(!locations.selectionPort){
  locations.selectionPort=nativeWebGLPort(gl,locations.p);
  scenePolicy.withNativePort(locations.selectionPort,scenePolicy.equipmentLocations);
 }
 return scenePolicy.withNativePort(locations.selectionPort,scenePolicy.equipmentCommands,visible,row[8],...row.subarray(9,15));
}
export function equipmentPicker(gl,program,drawWorld,pick,scenePolicy){
 const fbo=gl.createFramebuffer(),color=gl.createRenderbuffer(),depth=gl.createRenderbuffer(),sample=new Uint8Array(4);
 const port=nativeWebGLPort(gl,program.p,[],[fbo,null,color,depth]);
 const submit=(...args)=>scenePolicy.withNativePort(port,...args);
 try{
  if(!fbo||!color||!depth||!submit(scenePolicy.pickTarget))
   throw Error("Equipment selection buffer is unavailable");
  submit(scenePolicy.pickLocations);
 }catch(error){
  if(color)gl.deleteRenderbuffer(color);
  if(depth)gl.deleteRenderbuffer(depth);
  if(fbo)gl.deleteFramebuffer(fbo);
  throw error;
 }
 return (x,y,camera,row)=>{
  const {w,h,eye,basis,optics,roll,depthClip,eva,drawOccluder}=camera;
  try{
   submit(scenePolicy.pickPass,0,-pick.equipment_pixel(x,w),-pick.equipment_pixel(y,h),w,h);
   submit(scenePolicy.pickCamera,...eye,...basis,...optics,...roll,...depthClip);
   bindEquipment(gl,program,row,false,scenePolicy);drawOccluder(program);
   submit(scenePolicy.pickPass,1,0,0,w,h);
   const id=bindEquipment(gl,program,row,true,scenePolicy);
   drawWorld(program,eva);
   gl.readPixels(0,0,1,1,gl.RGBA,gl.UNSIGNED_BYTE,sample);
   return pick.equipment_hit(sample[0],id);
  }finally{
   submit(scenePolicy.pickPass,2,0,0,w,h);
  }
 };
}

// Canvas path/text and native observation sink.
const ALIGN=["left","center","right"];
// Write a CSS numeric value selected by the producer, never a feature ID.
export function nativeDOMStyle(){
 let node,memory;
 const decode=new TextDecoder('utf-8',{fatal:true});
 return {
  attach(wasmMemory){memory=wasmMemory;},
  imports:{native_dom:{style_pixel(address,length,value,precision){
   if(!node||!memory||length<1||length>64||precision<0||precision>8||!Number.isFinite(value))
    throw new RangeError("Invalid native CSS pixel operation");
   const name=decode.decode(new Uint8Array(memory.buffer,address,length));
   if(!/^[a-z][a-z-]*$/.test(name))throw new RangeError("Invalid native CSS property");
   const css=value.toFixed(precision)+"px";
   if(node.style.getPropertyValue(name)!==css)node.style.setProperty(name,css);
  }}},
  submit(target,produce,...args){
   const previous=node;node=target;
   try{return produce(...args);}
   finally{node=previous;}
  },
 };
}
const color=(r,g,b,a)=>"rgba("+r+","+g+","+b+","+a+")";

// Wire tags describe raw JavaScript values only. WOSY performs normalization,
 // comparison, grouping and memo ownership.
function appendObservation(wire,value){
 if(value===undefined||typeof value==="symbol"||typeof value==="function"){wire.push(0);return;}
 if(value===null){wire.push(1);return;}
 if(typeof value==="boolean"){wire.push(value?3:2);return;}
 if(typeof value==="number"){wire.push(4,value);return;}
 if(typeof value==="string"){
  wire.push(5,value.length);
  for(let i=0;i<value.length;i++)wire.push(value.charCodeAt(i));
  return;
 }
 if(Array.isArray(value)){
  wire.push(6,value.length);
  for(const item of value)appendObservation(wire,item);
  return;
 }
 const keys=Object.keys(value);wire.push(7,keys.length);
 for(const key of keys){appendObservation(wire,key);appendObservation(wire,value[key]);}
}
export function createControlInkTransport(style=nativeDOMStyle()){
 let ctx,copy,gradient,knobs,memory,fields;
 const observation={
  length:i=>fields[i].length,
  lane:(i,at)=>fields[i][at],
 };
 function observe(values,callback,rawKnobs){
  fields=values.map(value=>{const row=[];appendObservation(row,value);return row;});
  if(rawKnobs)fields.push(rawKnobs);
  try{
   const result=callback();
   if(result<0)throw Error("WOSY presentation observation storage unavailable.");
   return result;
  }finally{fields=null;}
 }
 const decoder=new TextDecoder();
 const view={
  op(code){
   if(code===0)ctx.beginPath();
   else if(code===1)ctx.closePath();
   else if(code===2)ctx.fill();
   else if(code===3)ctx.save();
   else if(code===4)ctx.restore();
   else if(code===5)ctx.fillStyle=gradient;
  },
  line_cap(value){ctx.lineCap=["butt","round","square"][value];},
  point(code,x,y){if(code===0)ctx.moveTo(x,y);else ctx.lineTo(x,y);},
  arc(x,y,r,start,end){ctx.arc(x,y,r,start,end);},
  color(kind,r,g,b,a){ctx[kind===0?"fillStyle":"strokeStyle"]=color(r,g,b,a);},
  stroke(width){ctx.lineWidth=width;ctx.stroke();},
  gradient(x,y,x1,y1){gradient=ctx.createLinearGradient(x,y,x1,y1);},
  stop(frac,r,g,b,a){gradient.addColorStop(frac,color(r,g,b,a));},
  text(slot,x,y,size,max,weight,align,address,length){
   const face=decoder.decode(new Uint8Array(memory.buffer,address,length));
   ctx.font=weight+" "+size+"px "+face;ctx.textAlign=ALIGN[align];
   ctx.fillText(copy[slot],x,y,max);
  },
  thumb(index,x,y,r){knobs.set([x,y,r],index*3);},
 };
 function paint(policy,canvas,kind,rect,words,focus,hover,caption,danger,value,mark){
  ctx=canvas;copy=words;memory=policy.memory;
  try{policy.ink_item(kind,...rect,focus,hover,caption,danger,value,mark);}
  finally{ctx=null;copy=null;gradient=null;memory=null;}
 }
 return {observe,imports:{...style.imports,wasi_snapshot_preview1:nativeWasi("Menu Presentation"),menu_ink_view:view,menu_observation_view:observation},
 paint(policy,canvas,item){
  paint(policy,canvas,item.kind,item.rect,[item.label,item.value,item.mark],!!item.focus,!!item.hover,
   item.caption==null?-1:Number(item.caption),!!item.danger,!!item.value,!!item.mark);
 },
 paintPanel(policy,canvas,panel){
  paint(policy,canvas,0,panel.rect,[panel.tag,panel.title,panel.status],0,0,-1,0,0,0);
 },knob(policy,target,index,rect,motion){
  knobs=target;
  try{policy.ink_thumb(index,...rect,...motion);}
  finally{knobs=null;}
 }};
}

export function createHologramControls(gl,program,sources,policy,transport,{canvasFactory=()=>document.createElement("canvas")}={}){
 const sheet=canvasFactory(),ctx=sheet.getContext("2d");
 if(!ctx)throw Error("Hologram controls could not create an ink surface");
 const p=program(...sources);
 const vao=gl.createVertexArray(),texture=gl.createTexture();
 const sampler=gl.getUniformLocation(p.p,"ink"),dusk=gl.getUniformLocation(p.p,"dusk"),layoutSize=gl.getUniformLocation(p.p,"layoutSize"),stickData=gl.getUniformLocation(p.p,"knobs[0]");
 gl.activeTexture(gl.TEXTURE8);gl.bindTexture(gl.TEXTURE_2D,texture);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
 let fade=0,cssWidth=0,cssHeight=0;
 const thumbs=new Float32Array(6),nextThumbs=new Float32Array(6);
 return {
  prepare({width,height,visible,panel,items,density}){
   const gate=policy.menu_ink_receipt(0,visible,0,width,height);
   if(gate!==2)return gate===1;
   cssWidth=width;cssHeight=height;
   nextThumbs.fill(0);
   const staticItems=items.map(item=>{
    const slot=policy.menu_ink_receipt(1,item.kind,0,0,0);
    if(slot<0)return item;
    const {motion,...rest}=item;
    transport.knob(policy,nextThumbs,slot,rest.rect,motion);
    return rest;
   });
   const inkPlan=transport.observe([[width,height,density,panel,staticItems]],policy.menu_observe,nextThumbs);
   thumbs.set(nextThumbs);
   if(inkPlan!==2)return inkPlan===1;
   const nextFade=policy.ink_veil(panel!==null);
   requireCleanGpu(gl);
   const [w,h,sx,sy]=[0,1,2,3].map(lane=>policy.menu_ink_canvas(lane,width,height,density,panel!==null));
   if(sheet.width!==w)sheet.width=w;if(sheet.height!==h)sheet.height=h;
   ctx.setTransform(sx,0,0,sy,0,0);ctx.clearRect(0,0,width,height);
   if(panel)transport.paintPanel(policy,ctx,panel);
   for(const item of staticItems)transport.paint(policy,ctx,item);
   gl.activeTexture(gl.TEXTURE8);gl.bindTexture(gl.TEXTURE_2D,texture);
   gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,sheet);
   requireCleanGpu(gl);
   policy.menu_observed();fade=nextFade;
   return true;
  },
  render(){
   if(!policy.menu_ink_receipt(4,0,0,0,0))return;
   const hadDepth=gl.isEnabled(gl.DEPTH_TEST),hadCull=gl.isEnabled(gl.CULL_FACE),hadBlend=gl.isEnabled(gl.BLEND),depthMask=gl.getParameter(gl.DEPTH_WRITEMASK);
   const old=[gl.BLEND_SRC_RGB,gl.BLEND_DST_RGB,gl.BLEND_SRC_ALPHA,gl.BLEND_DST_ALPHA].map(k=>gl.getParameter(k));
   gl.disable(gl.CULL_FACE);gl.disable(gl.DEPTH_TEST);gl.depthMask(false);
   gl.enable(gl.BLEND);gl.blendFunc(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA);
   gl.useProgram(p.p);gl.activeTexture(gl.TEXTURE8);gl.bindTexture(gl.TEXTURE_2D,texture);
   gl.uniform1i(sampler,8);gl.uniform1f(dusk,fade);gl.uniform2f(layoutSize,cssWidth,cssHeight);gl.uniform3fv(stickData,thumbs);
   gl.bindVertexArray(vao);gl.drawArrays(gl.TRIANGLES,0,3);gl.bindVertexArray(null);
   gl.blendFuncSeparate(...old);gl.depthMask(depthMask);
   if(!hadBlend)gl.disable(gl.BLEND);if(hadDepth)gl.enable(gl.DEPTH_TEST);if(hadCull)gl.enable(gl.CULL_FACE);
  }
 };
}

// Boot buffer and WebGL draw sink.
export function createVisorBoot(gl,program,sources,art,drawRecords){
 const p0=program(...sources);
 const p=p0.p,vao=gl.createVertexArray(),buf=gl.createBuffer();
 const vp=gl.getUniformLocation(p,'viewport'),progress=gl.getUniformLocation(p,'progress');
 gl.bindVertexArray(vao);gl.bindBuffer(gl.ARRAY_BUFFER,buf);
 for(const [i,sz,offset] of [[0,2,0],[1,2,8],[2,3,16]]){
  gl.enableVertexAttribArray(i);gl.vertexAttribPointer(i,sz,gl.FLOAT,false,28,offset);
 }
 gl.bindVertexArray(null);
 let count=0;
 return (phase,{width,height,safe},panels)=>{
  if(!art.bootObserve(width,height,safe,panels)){
   const mesh=art.boot(width,height,safe,panels);
   gl.bindBuffer(gl.ARRAY_BUFFER,buf);gl.bufferData(gl.ARRAY_BUFFER,mesh,gl.STATIC_DRAW);
   count=drawRecords(mesh.length);art.bootObserved();
  }
  if(!count)return false;
  gl.useProgram(p);gl.uniform2f(vp,width,height);gl.uniform1f(progress,art.progress(phase));
  gl.disable(gl.DEPTH_TEST);gl.depthMask(false);gl.enable(gl.BLEND);
  gl.blendFuncSeparate(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA,gl.ONE,gl.ONE_MINUS_SRC_ALPHA);
  gl.bindVertexArray(vao);gl.drawArrays(gl.TRIANGLES,0,count);
  gl.disable(gl.BLEND);gl.depthMask(true);gl.enable(gl.DEPTH_TEST);
  return true;
 };
}

// Visor canvas and packed uniform sink.
export async function bindVisorText(bytes){
 let policy,ctx,encoded,lines,state;
 const encoder=new TextEncoder(),decoder=new TextDecoder("utf-8",{fatal:true,ignoreBOM:true});
 const bytesAt=(address,length)=>new Uint8Array(policy.memory.buffer,address,length);
 function fieldBytes(source,id){
  const cache=state.encoded[source];
  if(cache.has(id))return cache.get(id);
  const raw=[()=>state.words[id],()=>state.art.label(id)][source]();
  const value=raw==null?null:encoder.encode(String(raw));
  cache.set(id,value);
  return value;
 }
 const {instance}=await WebAssembly.instantiate(bytes,{visor_text_canvas:{
  fill_source(address,length){bytesAt(address,length).set(encoded);},
  width(address,length){return ctx.measureText(decoder.decode(bytesAt(address,length))).width;},
  line(address,length){
   const text=decoder.decode(bytesAt(address,length));
   if(state)ctx.fillText(text,state.x,state.y);else lines.push(text);
  },
 },visor_panel_canvas:{
  size(source,id){return BigInt(fieldBytes(source,id)?.byteLength??-1);},
  field(source,id,address,length){bytesAt(address,length).set(fieldBytes(source,id));},
  art(method,slot,a,b,c,d){
   const art=state.art;
   if(method===0)return art.inkMetrics(slot)[a];
   if(method===1)return art.textWidth(slot,a);
   if(method===2)return art.layoutRule(slot,a,b);
   return art.type(slot,a,b,c,d)[method-3];
  },
  font(x,y,size,weight,tone,accent,address,length){
   state.x=x;state.y=y;
   ctx.font=weight+' '+size+'px '+decoder.decode(bytesAt(address,length));
   ctx.fillStyle=state.art.color(tone,accent);
  },
  tint(property,palette,accent){
   ctx[["fillStyle","strokeStyle","shadowColor"][property]]=state.art.color(palette,accent);
  },
  primitive(op,a,b,c,d){
   const actions=[
    ()=>ctx.save(),()=>ctx.restore(),
    ()=>tracePath(ctx,state.art.path(a,b,c)),()=>ctx.stroke(),
    ()=>{ctx.lineWidth=a;},()=>{ctx.shadowBlur=a;},
    ()=>ctx.arc(a,b,c,0,d),()=>ctx.closePath(),()=>ctx.fill(),()=>ctx.beginPath()
   ];
   actions[op]();
  },
  scrim_color(address,length){ctx.fillStyle=decoder.decode(bytesAt(address,length));},
  bar(...facts){
   state.art.segments(...facts,(x,y,w,h,_reserved,op)=>{
    const actions=[
     ()=>ctx.fillRect(x,y,w,h),
     ()=>{ctx.fillStyle=state.art.color(x,y);},
     ()=>{ctx.shadowBlur=x;}
    ];
    actions[op]();
   });
  },
 },wasi_snapshot_preview1:{proc_exit(code){throw Error("Visor text presentation exited: "+code);}}});
 policy=instance.exports;policy._start();
 const fit=(context,value,maxWidth,role=0,height=0,start=0,prompt=false)=>{
  ctx=context;encoded=encoder.encode(String(value??''));lines=[];
  policy.visor_text(encoded.length,maxWidth,role,height,start,prompt);
  return lines;
 };
 fit.panel=(context,art,tile,layout,report,width,height)=>{
  ctx=context;
  const t=report.telemetry??{};
  const words=[report.section,report.objective,report.help,report.compact,report.prompt,report.contact,report.alert,report.zoom,
   t.state,t.speed,t.fuel,t.oxygen,t.altitude,t.capacity,t.other];
  state={art,words,encoded:[new Map(),new Map()]};
  ctx.save();
  try{policy.visor_panel(tile,width,height,layout.status[2],layout.status[3],layout.low,layout.portrait,report.burn,t.fuelRatio??-1);}
  finally{ctx.restore();state=null;}
 };
 fit.samePrompt=(first,second)=>{
  state={words:[first,second],encoded:[new Map(),new Map()]};
  try{return Boolean(policy.visor_same_prompt(0,1));}
  finally{state=null;}
 };
 return fit;
}
function tracePath(ctx,pts){
 ctx.beginPath();for(const [x,y,op] of pts)ctx[["moveTo","lineTo"][op]](x,y);
}
function contents(ctx,paint,layout,report,tile,art){
 const {width,height,clearWidth,clearHeight,sx,sy}=art.tile(tile,layout);
 ctx.clearRect(0,0,clearWidth,clearHeight);
 ctx.save();ctx.scale(sx,sy);
 try{paint.panel(ctx,art,tile,layout,report,width,height);}finally{ctx.restore();}
}

// One WebGL draw for curved visor glass and WOSY direction marks.
export function createVisorInstrument(gl,program,sources,{fitText,art,canvasFactory=()=>document.createElement('canvas')}={}){
 const layers=[0,1,2].map(()=>{
  const sheet=canvasFactory(),ctx=sheet.getContext('2d');
  if(!ctx)throw Error('Visor text canvas is unavailable');
  return {sheet,ctx};
 });
 const pipeline=program(...sources);
 const prog=pipeline.p??pipeline;
 const atlas=gl.createTexture(),vao=gl.createVertexArray();
 const loc=name=>gl.getUniformLocation(prog,name);
 const v=loc('viewport'),z=loc('zones[0]'),tc=loc('texCoords[0]'),mt=loc('motion[0]'),inkLoc=loc('visorInk'),surfaceLoc=loc('detached'),revealLoc=loc('inkReveal');
 gl.activeTexture(gl.TEXTURE6);gl.bindTexture(gl.TEXTURE_2D,atlas);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
 const hardware=gl.getParameter(gl.MAX_TEXTURE_SIZE);
 if(!Number.isInteger(hardware)||hardware<1)throw Error("Visor texture limit is unavailable");
 let drawLayout=null,wire=null;
 function prepare({layout,report,detached=false,density=1}){
  if(!layout)return Boolean(art.cache(0)&8);
  const r=report;
  const snapshot=[
   layout.route[2],layout.route[3],layout.low,layout.portrait,r.section,r.objective,r.help,r.compact,r.prompt,r.contact,
   layout.status[2],layout.status[3],r.telemetry,r.zoom,r.burn,
   layout.alertW,layout.alertH,r.alert,layout,r.target,r.marker,r.warning,detached,
  ];
  const plan=art.observe(snapshot,density,hardware,!!r.alert),raster=plan>>>8;
  for(const [i,l] of layers.entries()){
   if(plan&16){
    const [,,width,height,scale]=art.raster(i,raster);
    l.sheet.width=width;l.sheet.height=height;
    l.ctx.setTransform(scale,0,0,scale,0,0);
   }
   if(plan&(1<<i))contents(l.ctx,fitText,layout,r,i,art);
  }
  if(plan&8){drawLayout={...layout,detached};wire=art.packedCompose(drawLayout,r);}
  return Boolean(plan&8);
 }
 function render(reveal=1){
  const plan=art.cache(1),raster=plan>>>8;
  if(!(plan&8))return false;
  const d=drawLayout;
  if(plan&23)requireCleanGpu(gl);
  gl.activeTexture(gl.TEXTURE6);gl.bindTexture(gl.TEXTURE_2D,atlas);
  if(plan&16){
   const [width,height]=art.raster(3,raster);
   gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA8,width,height,0,gl.RGBA,gl.UNSIGNED_BYTE,null);
   requireCleanGpu(gl);
   art.cache(2,0,0,0,16);
  }
  for(const [i,l] of layers.entries()){
   if(!(plan&(1<<i)))continue;
   const [x,y]=art.raster(i,raster);
   gl.texSubImage2D(gl.TEXTURE_2D,0,x,y,gl.RGBA,gl.UNSIGNED_BYTE,l.sheet);
   requireCleanGpu(gl);
   art.cache(2,0,0,0,1<<i);
  }
  gl.useProgram(prog);gl.uniform1i(inkLoc,6);gl.uniform1f(revealLoc,reveal);gl.uniform1i(surfaceLoc,Number(d.detached));gl.uniform2f(v,d.width,d.height);
  gl.uniform4fv(z,wire.zones);gl.uniform4fv(tc,wire.coords);gl.uniform1fv(mt,wire.motion);gl.bindVertexArray(vao);
  gl.disable(gl.DEPTH_TEST);gl.depthMask(false);gl.enable(gl.BLEND);
  gl.blendFuncSeparate(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA,gl.ONE,gl.ONE_MINUS_SRC_ALPHA);
  gl.drawArrays(gl.TRIANGLES,0,art.drawRecords());
  gl.disable(gl.BLEND);gl.depthMask(true);gl.enable(gl.DEPTH_TEST);
  return true;
 }
 return {prepare,render};
}

// Readable on demand, not a live countdown. Behind takes precedence over projection.

// Native decoded image and WebGL resource transactions.

// Ground truth is the same VIIRS acquisition at two scales. Only the visible
// fine luminance pages live on the GPU; the base photograph owns global color.
export function earthDetail(gl,program,invalidate,query,residency,tileMount) {
 const slots=residency.raster(1,1),levels=residency.raster(1,2);
 const resizeQuality=["pixelated","low","medium","high"][residency.raster(1,4)];
 const resources=[null,residency.pages,null],port=nativeWebGLPort(gl,program,[],resources);
 const issue=(produce,...lanes)=>residency.withPort(port,produce,...lanes);
 issue(residency.locations);
 let gpu=gl.createTexture(),pixelAngle=1;
 const bind=(texture=gpu)=>{resources[0]=texture;issue(residency.bind,0);};
 const allocate=(texture,full)=>{resources[0]=texture;issue(residency.allocate,full);};
 function readFault(stage){
   const errors=[];
   let lost=gl.isContextLost();
   while(!lost){
     const error=gl.getError();
     if(error===gl.NO_ERROR)break;
     errors.push(error);
     lost=error===gl.CONTEXT_LOST_WEBGL||gl.isContextLost();
   }
   lost=lost||gl.isContextLost();
   if(lost||errors.length)console.error("Earth WebGL",stage,{lost,errors});
   return lost?-3:errors.length?-1:0;
 }
 if(!gpu||readFault("before placeholder allocation"))throw Error("Earth texture initialization started with a WebGL error");
 allocate(gpu,0);
 if(readFault("placeholder allocation"))throw Error("Earth texture initialization failed");
 function upload(layer,transfer,image,mips){
   // Existing WebGL errors belong to the commands before this transaction.
   const prior=readFault("before tile upload");
   if(prior)return residency.uploadResult(0,prior===-3,0);
   let candidate=null,mayHaveOverwritten=false;
   try{
     if(transfer===2){
       candidate=gl.createTexture();
       if(!candidate)return residency.uploadResult(1,readFault("texture creation")===-3,0);
       allocate(candidate,1);
       const allocationFault=readFault("atlas allocation");
       if(allocationFault)return allocationFault;
     }
     bind(candidate??gpu);
     const bindingFault=readFault("tile texture binding");
     if(bindingFault)return bindingFault;
     mayHaveOverwritten=candidate===null;
     try {
       for(const [level,source] of [image,...mips].entries()){
        resources[2]=source;
        issue(residency.texels,layer,level);
       }
     }finally{resources[2]=null;}
     const fault=readFault("tile mip upload");
     if(fault)return residency.uploadResult(1,fault===-3,mayHaveOverwritten);
     if(candidate){
       const priorTexture=gpu;
       gpu=candidate;candidate=null;
       residency.uploadCommitted(transfer);
       gl.deleteTexture(priorTexture);
     }
     return 1;
   }catch{
     const fault=readFault("WebGL exception");
     return residency.uploadResult(1,fault===-3,mayHaveOverwritten);
   }finally{
     if(candidate)gl.deleteTexture(candidate);
   }
 }
 function load(layer,id,key) {
   const image=new Image();
   const finish=(status)=>{
     const receipt=gl.isContextLost()?-3:status;
     if(residency.finish(layer,id,receipt,performance.now()))invalidate();
     pump();
   };
   image.onload=async()=>{
     const mips=[];let status=0;
     try{
       if(!residency.current(layer,id))return;
       // Resize away from the GL path; never rebuild the other eight layers' mips.
       for(let m=1;m<levels;m++){const w=residency.side(m);
         mips.push(await createImageBitmap(image,{resizeWidth:w,resizeHeight:w,resizeQuality}));}
       const transfer=residency.upload(layer,id);
       if(!transfer)return;
       status=upload(layer,transfer,image,mips);
     }catch{status=gl.isContextLost()?-3:-1;}finally{for(const bmp of mips)bmp.close();finish(status);}
   };
   image.onerror=()=>finish(-1);
   image.src=new URL(key,tileMount).href;
 }
 function pump(){
   const now=performance.now();
   for(let request=residency.next(now);request;request=residency.next(now))load(...request);
 }
 function update(height){
   const {row,scanned}=query(performance.now(),height);
   pixelAngle=row[0];
   if(!scanned)return;
   residency.update(row.subarray(1,1+slots));
   pump();
 }
 return {update,bind(){
   resources[0]=gpu;
   if(issue(residency.present,pixelAngle)){
    requireCleanGpu(gl);
    residency.uniform(1);
   }
 }};
}

// Native JSON facts and binary buffer transfer ports.

// Native JSON observation: a strict pointer to an own property or array lane.
// Numeric tag/value, array length and UTF-16 are platform facts only.
export function nativeJsonFields(){
 const decoder=new TextDecoder("utf-8",{fatal:true}),paths=new Map();
 let memory,source,active=false,selected="";
 const integer=/^(0|[1-9][0-9]*)$/;
 function path(pointer,length){
  if(!memory||!Number.isSafeInteger(pointer)||pointer<0||
     !Number.isSafeInteger(length)||length<1||length>512)throw new RangeError("Invalid native JSON address");
  const key=decoder.decode(new Uint8Array(memory.buffer,pointer,length));
  let tokens=paths.get(key);
  if(tokens)return tokens;
  if(key[0]!=="/"||/~(?:[^01]|$)/.test(key))throw new RangeError("Invalid native JSON path");
  tokens=key.slice(1).split("/").map(x=>x.replaceAll("~1","/").replaceAll("~0","~"));
  if(paths.size<128)paths.set(key,tokens);
  return tokens;
 }
 function field(pointer,length,index,slot,component){
  if(!active)throw new ReferenceError("Native JSON source unavailable");
  let value=source;
  for(const token of path(pointer,length)){
   const lane=token==="$0"?String(index):token==="$1"?String(slot):token==="$2"?String(component):token;
   if(value===null||typeof value!=="object"||
      (Array.isArray(value)&&!integer.test(lane))||!Object.hasOwn(value,lane))return undefined;
   value=value[lane];
  }
  return value;
 }
 return {
  attach(value){if(!(value instanceof WebAssembly.Memory))throw new TypeError("Native JSON memory unavailable");memory=value;},
  withSource(value,callback){const prev=source,selectedBefore=selected,wasActive=active;source=value;active=true;selected="";
   try{return callback();}finally{source=prev;active=wasActive;selected=selectedBefore;}},
  unit(index){return selected.charCodeAt(index)||0;},
  imports:{native_json_fields:{read(pointer,length,index,slot,component,op){
   const value=field(pointer,length,index,slot,component);
   if(op===0)return value===undefined?0:Number.isFinite(value)?1:value===null?3:2;
   if(op===1)return Number.isFinite(value)?value:0;
   if(op===2)return Array.isArray(value)?value.length:value===undefined? -1: -2;
   if(op===3)return Number(value!==undefined);
   if(op===4)return Number(value!==undefined&&value!==null);
   if(op===5){selected=typeof value==="string"?value:"";return value===undefined||typeof value==="string"?selected.length:-1;}
   if(op===6)return value===true?1:(value===false||value===undefined?0:-1);
   if(op===7)return value===undefined?-1:(Number.isFinite(value)&&value>=0?value:-2);
   throw new RangeError("Unknown native JSON observation");
  }}}
 };
}

export async function bindRelayParts(module,links) {
 const nativeGraphics=nativeWebGLDispatch();
 function named(s,fn,mmu){name=typeof s==="string"?s:"";try{return fn(mmu?-name.length:name.length);}finally{name=null;}}
 let earthPages;
 const poses=[],waypointRow=new Float64Array(4);
 let earthRequest;
 const rock={id:0,center:new Float64Array(3),axes:new Float32Array(9),radius:0};
 const sparks={visible:true,strength:0,points:new Float32Array(60)};
 const ephemera={rock:null,sparks:null};
 const fieldPool=[],fieldRows=[];
 const apple={center:new Float64Array(3),axes:new Float32Array(9),spin:new Float32Array(2)};
 const cargo={position:new Float64Array(3),axis:new Float64Array(3)};
 let packedInput,packedOutput,vertexLayout,whitePixel,skinPorts,stockUpload,activePrimitive,borrowedAsset,assetResult,integerRows;
 let ink,appleParts,appleImages,assetData,assetMeshes,appleIndices;
 let name,arms,joints,weights,triangles,covered,kept,keptLength,paletteBases,bodyHash,hierarchy,equipment;
 let hierarchyMemory, hierarchyMatrices=new Map();
 const matrixLane=p=>{
  if(hierarchyMemory!==policy.memory.buffer){hierarchyMemory=policy.memory.buffer;hierarchyMatrices.clear();}
  let row=hierarchyMatrices.get(p);
  if(!row){row=new Float64Array(hierarchyMemory,p,16);hierarchyMatrices.set(p,row);}
  return row;
 };
 const index=value=>policy.glb_index(Number.isFinite(value)?value:-1);
 const jsonFields=nativeJsonFields();
 const graphText=new TextDecoder();
 const instance=await WebAssembly.instantiate(module,{wasi_snapshot_preview1:nativeWasi("Relay parts"),...nativeGraphics.imports,...jsonFields.imports,...links,earth_residency_view:{
  launch(layer,id,address,length){earthRequest=[layer,id,graphText.decode(new Uint8Array(policy.memory.buffer,address,length))];},
  page(layer,id){earthPages[layer]=id;},
 },relay_guide_view:{
  waypoint(route,x,y,edge){waypointRow[0]=route;waypointRow[1]=x;waypointRow[2]=y;waypointRow[3]=edge;}
 },relay_parts_view:{
  clear(){poses.length=0;},
  pose(slot,phase,id,x,y,z,reach,radius,...axes){poses.push({slot,phase,id,center:[x,y,z],radius,axes:new Float32Array(axes),reachable:!!reach});},
  ink(id,x,y,distance,level,kind,reserved0,reserved1,offered){ink.push([id,x,y,distance,level,kind,reserved0,reserved1,!!offered]);},
 },ephemera_view:{
  rock(id,x,y,z,ax,ay,az,bx,by,bz,cx,cy,cz,radius){
   rock.id=id;rock.radius=radius;
   rock.center[0]=x;rock.center[1]=y;rock.center[2]=z;
   rock.axes[0]=ax;rock.axes[1]=ay;rock.axes[2]=az;rock.axes[3]=bx;rock.axes[4]=by;rock.axes[5]=bz;
   rock.axes[6]=cx;rock.axes[7]=cy;rock.axes[8]=cz;
  },
  spark(strength){sparks.strength=strength;},
  knot(index,value){sparks.points[index]=value;},
  field(slot,id,px,py,pz,ax,ay,az,bx,by,bz,cx,cy,cz,radius,reachable){
   const row=fieldPool[slot]??={center:new Float64Array(3),axes:new Float32Array(9)};
   row.id=id;row.radius=radius;row.reachable=reachable;
   row.center[0]=px;row.center[1]=py;row.center[2]=pz;
   row.axes[0]=ax;row.axes[1]=ay;row.axes[2]=az;row.axes[3]=bx;row.axes[4]=by;row.axes[5]=bz;
   row.axes[6]=cx;row.axes[7]=cy;row.axes[8]=cz;
   fieldRows.push(row);
  },
 },debris_asset_buffer:{
  word(at){return assetData.getInt32(at,true);},
  coordinate(at){return assetData.getFloat32(at,true);},
  index(at){return assetData.getUint16(at,true);},
  mesh(id,vertexStart,vertexLength,indexStart,indexLength){
   const bytes=assetData.buffer;
   assetMeshes.set(id,{verts:new Float32Array(bytes,vertexStart,vertexLength),indices:new Uint16Array(bytes,indexStart,indexLength)});
  },
 },apollo_upload_graph:{
  image(index){stockUpload.images.push(index);},
  part(flags,image,accessor,format,sleeveJoints,sleeveWeights,...color){
   activePrimitive={flags,image,accessor,format,sleeveJoints,sleeveWeights,color,attributes:[]};
   stockUpload.primitives.push(activePrimitive);
  },
  vertex(slot,accessor,width,format,integer){activePrimitive.attributes.push({slot,accessor,width,format,integer});},
  apple_part(position,normals,uv,accessor,format,texture,painted,...shade){
   stockUpload.primitives.push({position,normals,uv,accessor,format,texture,painted,shade});
  },
 },glb_material_browser:{
  attribute(slot,p,n,width,integer){
   vertexLayout.push({slot,key:new TextDecoder().decode(new Uint8Array(policy.memory.buffer,p,n)),width,integer});
  },
  white_pixel(p,n){whitePixel=new Uint8Array(policy.memory.buffer,p,n).slice();},
 },native_asset_spans:{
  integer_lane(group,value){
   if(!integerRows||group<0||group>1023)throw new RangeError("Invalid native integer lane.");
   (integerRows[group]??=[]).push(value);
  },
  typed_view(type,start,length){
   const Type=components[type];
   if(!borrowedAsset||!Type)throw new TypeError("Native typed asset storage unavailable.");
   assetResult=new Type(borrowedAsset,start,length);
  },
  blob_view(start,length,units){
   if(!borrowedAsset)throw new TypeError("Native typed asset storage unavailable.");
   const type=String.fromCharCode(...Array.from({length:units},(_,i)=>jsonFields.unit(i)));
   assetResult=new Blob([new Uint8Array(borrowedAsset,start,length)],{type});
  },
 },apple_packed_browser:{
  input(pointer,start,length){new Uint8Array(policy.memory.buffer,pointer,length).set(new Uint8Array(packedInput,start,length));},
  output(pointer,length,tag){
   const Type={5121:Uint8Array,5123:Uint16Array,5125:Uint32Array,5126:Float32Array}[tag];
   packedOutput=new Type(policy.memory.buffer,pointer,length).slice();
  }
 },apple_image_input:{source:at=>appleImages[at].texture},apple_asset_buffer:{
  triangle_index(index){return appleIndices[index];},
  position_words(part){return appleParts[part].pos.length;},
  read(part,index,axis){return appleParts[part].pos[index*3+axis];},
  write(part,index,x,y,z){
   const pos=appleParts[part].pos,at=index*3;
   pos[at]=x;pos[at+1]=y;pos[at+2]=z;
  },
 },apollo_equipment_view:{
  gear_source(p){matrixLane(p).set(equipment.gear);},
  pivot_source(id,p){matrixLane(p).set(equipment.controls[id].pivot);},
  effect(slot,p){equipment.palette.set(matrixLane(p),slot*16);},
  mount_effect(id,p){equipment.controls[id].mount=Array.from(matrixLane(p));},
 },apollo_hierarchy_input:{
  root(i){return index(hierarchy.roots[i]);},
  required_at(i){return index(hierarchy.required[i]);},
  child_count(n){const children=hierarchy.nodes[n]?.children;return children===undefined?0:Array.isArray(children)?children.length:-1;},
  child(n,i){return index(hierarchy.nodes[n].children[i]);},
  row_of(n){return hierarchy.rows[n];},
  node_at(i){return hierarchy.order[i];},
  parent(n){return hierarchy.parents[n];},
  retry_child(n){return hierarchy.cursors[n];},
  end_row(n){return hierarchy.ends[n];},
  entered(n,parent,row){hierarchy.rows[n]=row;hierarchy.order[row]=n;hierarchy.parents[n]=parent;},
  advanced(n,i){hierarchy.cursors[n]=i;},
  completed(n,row){hierarchy.ends[n]=row;},
  root_matrix(p){matrixLane(p).set(hierarchy.base);},
  world_matrix(n,p){matrixLane(p).set(hierarchy.world[n]);},
  local_matrix(n,p){matrixLane(p).set(hierarchy.locals[n]);},
  publish(n,p){
   const from=matrixLane(p),target=hierarchy.world[n];
   for(let i=0;i<16;i++)target[i]=from[i];
  },
 },apollo_palette_view:{
  banks(...values){paletteBases=values;},
  source_joint(index,worldAddress,inverseAddress,lanes){
   const mem=policy.memory.buffer;
   new Float64Array(mem,worldAddress,lanes).set(skinPorts.joints[skinPorts.order[index]]);
   new Float64Array(mem,inverseAddress,lanes).set(skinPorts.bind[index]);
  },
  skin_packet(address,lanes){skinPorts.output.set(new Float32Array(policy.memory.buffer,address,lanes));},
 },apollo_asset_buffer:{
  word(i){return assetData.getInt32(i>>>0,true);},
  latin(i){return name==null?jsonFields.unit(i):name.charCodeAt(i);},
  hash_byte(i){return bodyHash[i];},
  joint(i){return arms[joints[i]]??0;},
  weight(i){return weights[i];},
  vertex(i,yes){covered[i]=yes;},
  triangle_index(i){return triangles[i];},
  covered(i){return covered[i]??0;},
  keep(a,b,c){kept[keptLength++]=a;kept[keptLength++]=b;kept[keptLength++]=c;},
 },apple_frame_view:{
  opening(x,y,z,c,s){
   apple.center[0]=x;apple.center[1]=y;apple.center[2]=z;
   apple.rigid=0;apple.reachable=0;apple.spin[0]=c;apple.spin[1]=s;
  },
  rigid(x,y,z,ax,ay,az,bx,by,bz,cx,cy,cz,ready){
   apple.center[0]=x;apple.center[1]=y;apple.center[2]=z;
   apple.rigid=1;apple.reachable=ready;
   apple.axes[0]=ax;apple.axes[1]=ay;apple.axes[2]=az;apple.axes[3]=bx;apple.axes[4]=by;apple.axes[5]=bz;
   apple.axes[6]=cx;apple.axes[7]=cy;apple.axes[8]=cz;
  },
 },cargo_presentation_view:{
  view(near,phase,fill,located,x,y,z,nx,ny,nz,spin,door,glow,ready,scan){
   cargo.position[0]=x;cargo.position[1]=y;cargo.position[2]=z;
   cargo.axis[0]=nx;cargo.axis[1]=ny;cargo.axis[2]=nz;
   cargo.near=near;cargo.phase=phase;cargo.fill=fill;cargo.located=located;cargo.spin=spin;cargo.door=door;cargo.glow=glow;cargo.ready=ready;cargo.scan=scan;
  }
 }});
 const policy=instance.exports;
 nativeGraphics.attach(policy.memory);jsonFields.attach(policy.memory);policy._start();
 earthPages=new Int32Array(policy.earth_tile_raster(1,1));
 policy.earth_tile_pages();
 const earth={withPort:nativeGraphics.withNativePort,locations:policy.earth_tile_locations,bind:policy.earth_tile_bind,allocate:policy.earth_tile_allocate,texels:policy.earth_tile_texels,present:policy.earth_tile_present,raster:policy.earth_tile_raster,side:policy.earth_tile_mip_side,pages:earthPages,update(ids){for(const [i,id] of ids.entries())policy.earth_tile_wanted(i,id);},
  current:policy.earth_tile_current,upload:policy.earth_tile_upload,uploadResult:policy.earth_tile_upload_result,uploadCommitted:policy.earth_tile_upload_committed,finish:policy.earth_tile_finish,version:policy.earth_tile_version,uniform:policy.earth_tile_uniform,
  next(now){earthRequest=null;policy.earth_tile_next(now);return earthRequest;}};
 function documentIntegerRows(json,produce){
  const previous=integerRows;
  integerRows=[];
  try{
   if(!jsonFields.withSource(json,produce))throw Error("Invalid native asset integer rows.");
   return integerRows;
  }finally{integerRows=previous;}
 }
 function plannedUpload(json,produce){
  stockUpload={images:[],primitives:[]};
  try{
   if(!jsonFields.withSource(json,produce)||!stockUpload.primitives.length)throw Error("Invalid or empty WOSY glTF upload plan.");
   return stockUpload;
  }finally{stockUpload=null;activePrimitive=null;}
 }
 function documentAsset(json,bytes,produce,packed,base,bin,index){
  const previous=[borrowedAsset,assetResult,packedInput,packedOutput];
  borrowedAsset=bytes;packedInput=bytes;assetResult=null;packedOutput=null;
  try{
   if(!jsonFields.withSource(json,()=>produce(packed,base,bin,index)))throw Error("Invalid native asset byte span.");
   const result=assetResult??packedOutput;
   if(!result)throw new ReferenceError("Native asset receipt unavailable.");
   return result;
  }finally{[borrowedAsset,assetResult,packedInput,packedOutput]=previous;}
 }
 return {poses,cargo,ephemera,apple,earth,
 withNativeGraphics:nativeGraphics.withNativePort,
 assetTextureBegin:policy.asset_texture_begin,assetTextureImage:policy.asset_texture_image,assetUntexturedTexel:policy.asset_untextured_texel,
 assetMeshBegin:policy.asset_mesh_begin,assetMeshAttribute:policy.asset_mesh_attribute,assetMeshElements:policy.asset_mesh_elements,
 appleDrawLocations:policy.apple_draw_locations,appleDrawFrame:policy.apple_draw_frame,appleDrawPart:policy.apple_draw_part,
 sceneVisibility:policy.scene_visibility,sceneContactMask:policy.scene_contact_mask,
 plaqueDismissal:policy.scene_plaque_dismissal,
 waypoint(...fields){policy.relay_waypoint(...fields);return waypointRow;},
 decodeDebris(bytes){
  assetData=new DataView(bytes);assetMeshes=new Map();
  try{
   const status=policy.debris_decode(bytes.byteLength);
   if(status!==1)throw Error("Invalid relay debris asset ("+status+").");
   return assetMeshes;
  }finally{assetData=null;assetMeshes=null;}
 },inspectApple(bytes){
  assetData=new DataView(bytes);
  try{
   const length=policy.apple_glb_header(bytes.byteLength);
   if(length<0)throw Error("Invalid apple GLB.");
   return {length,offset:policy.apple_glb_section(bytes.byteLength,length,0),base:policy.apple_glb_section(bytes.byteLength,length,1),bin:policy.apple_glb_section(bytes.byteLength,length,2)};
  }finally{assetData=null;}
 },applePolicy:policy.apple_asset_policy,appleAssetView:policy.apple_glb_view,appleAssetAccessor:policy.apple_glb_accessor,
 appleStart:policy.apple_embedded_start,appleAccessorLane:policy.apple_accessor_lane,applePrimitive:policy.apple_glb_primitive,appleAccessShape:policy.apple_glb_shape,
 appleNode(count,node){return !!jsonFields.withSource({nodes:[node]},()=>policy.apple_json_node(count,0));},
 appleAttributes(pos,normal,uv,indices){
  appleIndices=indices;
  try{return !!policy.apple_glb_attributes(pos.length,normal.length,uv.length,indices.length,
   pos instanceof Float32Array&&normal instanceof Float32Array&&uv instanceof Float32Array,
   indices instanceof Uint8Array||indices instanceof Uint16Array||indices instanceof Uint32Array);}
  finally{appleIndices=null;}
 },
 appleImageRequest(parts,index){
  appleImages=parts;
  try{return policy.apple_image_request(index,parts.length);}
  finally{appleImages=null;}
 },
 stockUploadPlan:json=>plannedUpload(json,policy.apollo_upload_plan),
 appleUploadPlan:json=>plannedUpload(json,policy.apple_upload_plan),
 appleLayout(){
  const count=policy.apple_vertex_layout(-1,0);
  return Array.from({length:count},(_,slot)=>({slot:policy.apple_vertex_layout(slot,0),width:policy.apple_vertex_layout(slot,1),type:policy.apple_vertex_layout(slot,2)}));
 },
 appleMaterial(image){
  return {texture:policy.apple_material_binding(image,0),painted:policy.apple_material_binding(image,1)};
 },
 apolloVertexLayout(){
  vertexLayout=[];
  try{policy.apollo_vertex_layout(0);return vertexLayout;}
  finally{vertexLayout=null;}
 },
 whitePixel(){
  whitePixel=null;policy.apple_white_pixel();
  if(!whitePixel)throw Error("Missing WOSY untextured texel.");
  return whitePixel;
 },
 indexFormat:policy.glb_index_format,
 glbScene:policy.glb_scene,apolloLocalSource:policy.apollo_local_source,
 glbArity:entry=>named(entry,policy.glb_arity),
 appleDecodedAccessor(bytes,...fields){
  packedInput=bytes;packedOutput=null;
  try{
   if(!policy.apple_decode_accessor(...fields)||!packedOutput)throw Error("Invalid apple accessor range.");
   return packedOutput;
  }finally{packedInput=null;packedOutput=null;}
 },
 appleBlankUV(lanes){
  packedOutput=null;
  try{
   if(!policy.apple_blank_uv(lanes)||!packedOutput)throw Error("Invalid apple UV extent.");
   return packedOutput;
  }finally{packedOutput=null;}
 },
 appleCheckedAccessor:policy.apple_checked_accessor,appleUvSpan:policy.apple_uv_span,
 apolloCheckedAccessor:policy.apollo_checked_accessor,apolloImageStart:policy.apollo_image_start,
 apolloMatrixCount:policy.apollo_matrix_count,apolloMatrixLane:policy.apollo_matrix_lane,
 apolloMesh:entry=>named(entry,policy.apollo_mesh_flags),
 apolloGloveJoint:(entry,mmu)=>named(entry,policy.apollo_glove_joint,mmu),
 apolloStock(digest){
  bodyHash=digest?new Uint8Array(digest):null;
  try{return !!policy.apollo_stock_hash(bodyHash?.length??0);}
  finally{bodyHash=null;}
 },
 apolloEquipment(palette,frame,gear,controls){
  equipment={palette,gear,controls};
  try{return {plume:policy.apollo_equipment(frame[23],frame[24],frame[25]),controls};}
  finally{equipment=null;}
 },
 apolloHierarchy(nodes,roots,locals,required){
  const world=Array.from({length:nodes.length},()=>Array(16).fill(0));
  const fresh=()=>new Int32Array(nodes.length);
  const table={nodes,roots,locals,required,world,rows:fresh().fill(-1),order:fresh(),
   parents:fresh(),cursors:fresh(),ends:fresh(),base:null};
  const call=(fn,...args)=>{
   hierarchy=table;
   try{return fn(...args);}
   finally{hierarchy=null;}
  };
  const count=call(policy.apollo_hierarchy_prepare,nodes.length,roots.length,required.length);
  if(count<0)throw Error("Invalid Apollo hierarchy.");
  return {world,
   solve(base){table.base=base;try{call(policy.apollo_hierarchy_apply,count);}finally{table.base=null;}},
   install(node,matrix){
    const target=world[node];
    for(let i=0;i<16;i++)target[i]=matrix[i];
    call(policy.apollo_hierarchy_descendants,node);
   }
  };
 },
 apolloSkin(bind){
  return (joints,order,output)=>{
   skinPorts={joints,order,bind,output};
   try{policy.apollo_palette_assembled();}
   finally{skinPorts=null;}
  };
 },
 documentStockSkin:json=>documentIntegerRows(json,policy.glb_stock_skin_plan),
 documentAssetAccessor:(json,bytes,...plan)=>documentAsset(json,bytes,policy.glb_document_accessor,...plan),
 documentAssetImage:(json,bytes,...plan)=>documentAsset(json,bytes,policy.glb_document_image,...plan),
 apolloContainer(bytes){
  assetData=new DataView(bytes);
  try{
   const json=policy.apollo_glb_json_length(bytes.byteLength);
   if(json<0)throw Error("Invalid Apollo GLB.");
   return {json,offset:policy.apollo_glb_section(json,0),base:policy.apollo_glb_section(json,1),bin:policy.apollo_glb_section(json,2)};
  }finally{assetData=null;}
 },
 apolloNode:policy.apollo_mesh_node,apolloAccessorStart:policy.apollo_accessor_start,apolloRange:policy.apollo_byte_range,apolloAccess:policy.apollo_access,
 apolloSleeve(names,j,w,i){
  joints=j;weights=w;triangles=i;kept=new i.constructor(i.length);keptLength=0;
  covered=new Uint8Array(policy.apollo_sleeve_vertices(j.length));
  try{
   arms=Uint8Array.from(names,entry=>{
    name=typeof entry==="string"?entry:"";return policy.apollo_arm_joint(name.length);
   });
   if(!policy.apollo_sleeve(j.length,w.length,i.length))throw Error("Invalid Apollo skin weights.");
   return kept.subarray(0,keptLength);
  }finally{name=arms=joints=weights=triangles=covered=kept=null;}
 },
 normalizeApple(parts,radius){
  appleParts=parts;
  try{return !!policy.apple_normalize(parts.length,radius);}
  finally{appleParts=null;}
 },appleFrame(asset,age,radius,camera){
  return !!policy.apple_render_frame(asset,age,radius,...camera.eye,...camera.basis,...camera.roll,...camera.optics);
 },updateEphemera(active,playing,deck,kit){
  const flags=policy.relay_live_frame(active,playing,deck,kit);
  ephemera.rock=flags&1?rock:null;ephemera.sparks=flags&2?sparks:null;
  return !!(flags&4);
 },fieldFrame(visible,playing){
  fieldRows.length=0;policy.field_render_frame(visible,playing);return fieldRows;
 },prepareCargo(station,asset,playing,eye){
  return policy.cargo_render_packet(station,asset,playing,...eye);
 },packet(visible,camera,scan,rows){
  ink=rows;
  return policy.relay_parts_packet(visible,scan,...camera.eye,...camera.basis,...camera.roll,...camera.optics);
 }};
}

// Typed browser-facing Apollo ports.

export async function bindApolloHandPolicy(module,links){
 const nativeGraphics=nativeWebGLDispatch();
 let handInput,palette,shift,orientation,held,wireAddress,wireLanes,armResult,plume,shellTarget,tubePoints,tubeRadii,batchGroups,batchResult,catalogRows,catalogMaterials,catalogTube,catalogControls,catalogGroups;
 let digitRows,posePorts,gloveTags,gloveWords;
 const nameDecoder=new TextDecoder();
 const viewBasis=new Float64Array(4);
 const instance=await WebAssembly.instantiate(module,{...nativeGraphics.imports,...links,
 apollo_solve_view:{
  read:(...args)=>posePorts.read(...args),pose_fact:(...args)=>posePorts.poseFact(...args),joint_index(prefix,prefixLength,suffix,suffixLength){
   const memory=wasm.memory.buffer;
   return posePorts.jointIndex(nameDecoder.decode(new Uint8Array(memory,prefix,prefixLength))+nameDecoder.decode(new Uint8Array(memory,suffix,suffixLength)));
  },
  select_contact:kind=>posePorts.selectContact(kind),knuckle_count:side=>posePorts.knuckleCount(side),knuckle_row:(...args)=>posePorts.knuckleRow(...args),
  style:(...args)=>posePorts.style(...args),
  equipment:(...m)=>posePorts.equipment(m),
  write:(kind,joint,...m)=>posePorts.write(kind,joint,m),
  report_vector:(side,lane,...v)=>posePorts.reportVector(side,lane,v),
  report_scalar:(...args)=>posePorts.reportScalar(...args)
 },
 apollo_camera_math:{result(a,b,c,d){viewBasis[0]=a;viewBasis[1]=b;viewBasis[2]=c;viewBasis[3]=d;}},
 apollo_glove_view:{
  tag(i){return gloveTags[i];},
  words(side,a,b,c){gloveWords[side]=new Uint32Array([a,b,c]);},
 },
 apollo_digit_input:{sample(row,index){return digitRows[row][index];}},
 apollo_body_catalog:{
  control(side,part,lane){const {stem,handle}=catalogControls[side];return [stem,handle][part][lane];},
  material(i,a,b,c,d){catalogMaterials[i]=[a,b,c,d];},
  group_field(i,lane){return catalogGroups[i][lane];},
  group_create(i,j,m,f,d){catalogGroups[i]=[j,m,f,d,catalogMaterials[m]];},
  ellipsoid(j,m,f,d,x,y,z,a,b,c,group){catalogRows.push(["shell",j,[x,y,z],a,b,c,catalogMaterials[m],f,d,group]);},
  bevel(j,m,f,x,y,z,a,b,c,r,group){catalogRows.push(["box",j,[x,y,z],[a,b,c],catalogMaterials[m],f,r,group]);},
  tube_begin(j,m,f,s,c,group){catalogTube=["tube",j,[],[],catalogMaterials[m],f,s,Boolean(c),group];},
  tube_point(x,y,z,r){catalogTube[2].push([x,y,z]);catalogTube[3].push(r);},
  tube_end(){catalogRows.push(catalogTube);catalogTube=null;},
 },apollo_batch_view:{
  info(i,field){
   const g=batchGroups[i];
   if(field===0)return g.first;
   if(field===1)return g.detail;
   if(field===2)return g.buf.length;
   return g.joint;
  },
  lane(g,address){return batchGroups[g].buf[address];},
  material(g,lane){return batchGroups[g].color[lane];},
  vertices(vertexAddress,vertexLanes,jointAddress,jointLanes){
   const memory=wasm.memory.buffer;
   batchResult.vertices=new Float32Array(memory,vertexAddress,vertexLanes).slice();
   batchResult.joints=new Uint8Array(memory,jointAddress,jointLanes).slice();
  },
  index(i){batchResult.indices.push(i);},
  packed_elements(pointer,count){batchResult.elements=new Uint16Array(wasm.memory.buffer,pointer,count).slice();},
  range_span(...r){batchResult.ranges.push(r);},
  counts(len,nearCount,closeCount,packed){Object.assign(batchResult,{len,nearCount,closeCount,packed});},
 },apollo_shell_view:{
  vertex(x,y,z,a,b,c){shellTarget.push(x,y,z,a,b,c);},
  tube_input(i,lane){return lane===3?tubeRadii[i]:tubePoints[i][lane];},
 },apollo_plume_view:{
  mesh(p,n,count){plume={span:new Float32Array(wasm.memory.buffer,p,n).slice(),count};},
 },apollo_arm_view:{
  wire(p,n){if(n!==64)throw Error("Invalid Apollo arm packet");wireAddress=p;wireLanes=n;},
  vector(x,y,z){armResult=[x,y,z];},
  matrix(...values){armResult=values;},
 },apollo_hand_input:{
  field(g,i){return handInput[g][i];}
 },wasi_snapshot_preview1:{proc_exit(code){throw Error("Apollo hand presentation exited: "+code);}},apollo_hand_view:{
  joint(offset,...values){palette.set(values,offset);},
  shift(x,y,z){shift=[x,y,z];},
  basis(ax,ay,az,bx,by,bz){orientation=[[ax,ay,az],[bx,by,bz]];},
  motion(x,y,z,a,b,c,closure,weight,phase){held={wrist:[x,y,z],palm:[a,b,c],closure,weight,phase};},
  debris(x,y,z,weight){held={target:[x,y,z],weight};},
  grip(hx,hy,hz,x,y,z,px,py,pz,weight,closure,phase){
   held={handle:[hx,hy,hz],wrist:[x,y,z],palm:[px,py,pz],weight,closure,phase};
  }
 }});
 const wasm=instance.exports;nativeGraphics.attach(wasm.memory);wasm._start();wasm.arm_wire();
 const armWire=()=>new Float64Array(wasm.memory.buffer,wireAddress,wireLanes);
 function receiveCatalog(emit,sink,controls){
  const rows=catalogRows=[],groups=catalogGroups=[];catalogMaterials=[];catalogControls=controls;
  try{emit();}finally{catalogRows=null;catalogMaterials=null;catalogTube=null;catalogControls=null;catalogGroups=null;}
  for(const [i,[joint,,first,detail,color]] of groups.entries())sink.group?.(i,joint,first,detail,color);
  for(const [kind,...args] of rows)sink[kind](...args);
 }
 function call(fn,id,a,b,c,d,p=0,q=0,r=0){
  const wire=armWire();
  if(a)wire.set(a,0);if(b)wire.set(b,16);if(c)wire.set(c,32);if(d)wire.set(d,48);
  fn(id,p,q,r);
  return armResult;
 }
 const vec=(...args)=>call(wasm.arm_vector,...args),mat=(...args)=>call(wasm.arm_matrix,...args);
 const v=(id,a,b,p)=>vec(id,a,b,null,null,p);
 const measure=(id,a,b,c)=>{const wire=armWire();wire.set(a,0);wire.set(b,16);if(c)wire.set(c,32);return wasm.arm_measure(id);};
 return {
  solvePose(ports,target,stock,contact,wrist,forward,count){
   posePorts=ports;palette=target;
   try{return wasm.suit_solve(stock,contact,wrist,forward,count);}
   finally{posePorts=null;palette=null;}
  },
  cameraBasis(heading,tilt){wasm.suit_camera_basis(heading,tilt);return viewBasis;},
  legSteps(){return Array.from({length:wasm.suit_leg_step(-1,0)},(_,step)=>[0,1,2,3].map(lane=>wasm.suit_leg_step(step,lane)));},
  helmetAnchor(){return [0,1,2,3].map(wasm.suit_helmet_anchor);},
  plumeMesh(){wasm.plume_mesh();return plume.span;},
  plumeMeshReceipt(){wasm.plume_mesh();return plume;},
  shellInto(target,joint,center,rx,ry,rz){
   shellTarget=target;
   try{wasm.suit_shell(joint,...center,rx,ry,rz);}finally{shellTarget=null;}
  },
  boxInto(target,center,half,r){
   shellTarget=target;
   try{wasm.suit_box(...center,...half,r);}finally{shellTarget=null;}
  },
  tubeInto(target,points,radii,sides,caps){
   shellTarget=target;tubePoints=points;tubeRadii=radii;
   try{wasm.suit_tube(points.length,sides,caps);}finally{shellTarget=null;tubePoints=null;tubeRadii=null;}
  },
  suitVertexBindings(){
   const size=wasm.suit_vertex_binding(-1,0);
   return Array.from({length:size},(_,row)=>Array.from({length:6},(_,lane)=>wasm.suit_vertex_binding(row,lane)));
  },
  packSuit(groups){
   batchGroups=groups;
   batchResult={vertices:[],joints:[],indices:[],ranges:[]};
   try{
    if(!wasm.suit_batch(groups.length))throw Error("Suit mesh index budget exceeded");
    return batchResult;
   }finally{batchGroups=null;batchResult=null;}
  },
  bodyCatalog:sink=>receiveCatalog(wasm.suit_body_catalog,sink),
  equipmentCatalog:(sink,controls)=>receiveCatalog(wasm.suit_equipment_catalog,sink,controls),
  rigControl:wasm.suit_rig_control, rigDefault:wasm.suit_rig_default,
  suitDirection:wasm.suit_direction, reachStep:wasm.suit_reach_step,
  refitStep:wasm.suit_refit_step,
  armSteps:path=>Array.from({length:wasm.suit_arm_step(path,-1)},(_,step)=>wasm.suit_arm_step(path,step)),
  poseChoice:wasm.suit_pose_choice, poseBlend:wasm.suit_pose_blend,
  wristRoute:wasm.suit_wrist_route, armExtent:wasm.suit_arm_extent, poseBinding:wasm.suit_pose_binding,contactOption:wasm.suit_contact_option,directionPresent:wasm.suit_direction_present,
  skeletonSize:wasm.suit_skeleton_size,jointRoute:wasm.suit_joint_route,
  gloveMasks(stock,tags){
   gloveTags=tags;gloveWords=[];
   try{wasm.suit_glove_masks(stock,tags?.length??0);return gloveWords;}
   finally{gloveTags=undefined;gloveWords=undefined;}
  },
  helmetPaletteBound:wasm.suit_helmet_palette_bound,
  paletteFloats:wasm.suit_palette_floats,
  pressureGrip:(stock,flags)=>[0,1].map(lane=>wasm.suit_grip_lane(stock,flags,lane)),
  nativeView:{withPort:nativeGraphics.withNativePort,locations:wasm.suit_view_locations,submit:wasm.suit_view_submit,lens:wasm.suit_view_lens,mesh:wasm.suit_mesh_submit,meshEpoch:wasm.suit_mesh_epoch,palettePrepare:wasm.suit_palette_prepare,paletteUpdate:wasm.suit_palette_update,
   glove:wasm.suit_glove_submit,frame:wasm.suit_frame_shader,helmet:wasm.suit_helmet_shader,plume:wasm.suit_plume_shader,plumeDraw:wasm.suit_plume_draw,meshUpload:wasm.suit_geometry_upload,jetUpload:wasm.suit_jet_upload},
  suitPass:{defaults:()=>Array.from({length:7},(_,i)=>wasm.suit_draw_defaults(i)),flags:wasm.suit_frame_flags,seatMode:wasm.suit_seat_mode,equip:wasm.suit_add_equipment,plumes:wasm.suit_plume_joints,grip:wasm.suit_active_grip,cull:wasm.suit_cull,mode:wasm.suit_pass_mode,mesh:wasm.suit_pass_mesh,range:wasm.suit_detail_range,baked:wasm.suit_baked_span,bakedBytes:wasm.suit_baked_bytes,unlitEarth:()=>Float32Array.from([0,1,2,3],wasm.suit_unlit_earth),plume:wasm.suit_show_plume},
  arm:{
   affine(...values){wasm.arm_affine(...values);return armResult;},
   carryTarget(rest,object,debris){
    const wire=armWire();
    wire.set(rest,0);
    if(object)wire.set(object.wrist,16);
    if(debris)wire.set(debris.target,32);
    wasm.avatar_carry_target(Boolean(object),Boolean(debris),object?.weight??0,debris?.weight??0);
    return armResult;
   },
   carryDirection(controller,object,rail,railActive,railWeight){
    const wire=armWire();
    wire.set(controller,0);
    if(object)wire.set(object.palm,16);
    if(railActive)wire.set(rail,32);
    wasm.avatar_carry_direction(Boolean(object),railActive,object?.weight??0,railWeight);
    return armResult;
   },
   gripStrength:wasm.avatar_grip_strength,
   legAim(joint,child,axes,first,second){
    const wire=armWire();
    wire.set(joint,0);wire.set(child,16);
    wire.set(axes.right,32);wire.set(axes.up,35);wire.set(axes.forward,38);
    wire.set(first,48);wire.set(second,51);
    wasm.avatar_leg_aim();
    return armResult;
   },
   worldBasis(grounded,eye,{right,up,forward}){
    const wire=armWire();
    wire.set(eye,0);wire.set(right,16);wire.set(up,32);wire.set(forward,48);
    wasm.avatar_world_basis(grounded?0:1);
    return armResult;
   },
   localTRS(t=[0,0,0],q=[0,0,0,1],s=[1,1,1]){
    wasm.avatar_local_trs(...t,...q,...s);
    return armResult;
   },
   reach:wasm.arm_reach,route:wasm.arm_route,contact:wasm.pose_contact,grip:wasm.pose_grip,rail:wasm.pose_rail,
   finger:wasm.finger_bend,
   digit(tag,mounted,closure,fit,rows){
    digitRows=rows;
    try{return wasm.suit_digit_input(tag,Number(mounted),closure,fit);}finally{digitRows=null;}
   },
   object(){held=null;wasm.object_grip();return held;},
   debris(){held=null;wasm.debris_reach();return held;},
   transform:(m,p)=>vec(0,m,p),
   control:(m,handle,stem)=>vec(1,m,handle,stem),
   offset:(a,b,p)=>v(2,a,b,p), mix:(a,b,p)=>v(3,a,b,p), aimMix:(a,b,p)=>v(4,a,b,p),
   offsetPair:(a,b,c,p,q)=>vec(5,a,b,c,null,p,q),
   extend:(a,b,reach,contact,stage)=>vec(6,a,b,null,null,reach,Number(contact),stage),
   delta:(a,b)=>vec(8,a,b),
   rest:(a,b,stock)=>v(9,a,b,stock),
   shoulder:(gear,side)=>vec(10,gear,null,null,null,side),
   pole:(right,up,side,stock)=>vec(11,right,up,null,null,side,stock),
   authoredWrist:p=>vec(12,p),axis:p=>vec(13,p),
   across:(rest,rotated,spread)=>vec(7,rest,rotated,spread),
   distance:(a,b)=>measure(0,a,b),chain:(a,b,c)=>measure(1,a,b,c),
   spanError:(enabled,target,a,b,c)=>wasm.arm_span_error(enabled,...target,...a,...b,...c),
   align:(m,a,b)=>mat(0,m,a,b),twist:(m,a,angle)=>mat(1,m,a,null,null,angle),
   bend:(m,a,p,q=0,r=0)=>mat(2,m,a,null,null,p,q,r),
   aim:(a,b,up,right)=>mat(3,a,b,up,right),
   mount:(m,p,weight)=>mat(4,m,p,null,null,weight),multiply:(a,b)=>mat(5,a,b),
   collar:(m,a,target,p,q)=>mat(6,m,a,target,null,p,q),
   palm:(at,hand,up,right,alignment,rail)=>mat(7,at,hand,up,right,alignment,Number(rail)),
  },
  mmu(flags,side,bends){handInput=[flags];return wasm.mmu_thumb(flags.length,side,bends);},
  hand(out,m,c,view,rail,reach,refit=false){
   palette=out;handInput=[m,c?.center,c?.wrist,c?.up,c?.direction,view];shift=null;
   wasm.rail_hand(c!==null,rail,refit,reach,c?.theta??0,c?.radius??0,c?.progress??0);
   return shift;
  },
  roll(across,forward,swing){return wasm.rail_roll(...across,...forward,swing);},
  palm(x,forward,alignment){wasm.rail_palm(...x,...forward,alignment);return orientation;},
  ambient(side,palmDepth){held=null;wasm.ambient_grip(side,palmDepth);return held;},
  proceduralDigits(){
   return Array.from({length:wasm.procedural_digit(-1,0)},(_,i)=>[wasm.procedural_digit(i,0),wasm.procedural_digit(i,1)]);
  },
  appleCollar(side,span,chain){return wasm.apple_collar(side,span,chain);},
  railValid:wasm.rail_valid
 };
}

const vec=(row,i)=>[row[i],row[i+1],row[i+2]];

export function bindAvatarRig(instance, read, handPolicy, scenePolicy){
 const checked=(method,count,...args)=>{
  const packet=read(()=>instance[method](...args));
  if(!packet||packet.length!==count)throw Error("Invalid Wosy avatar rig packet");
  return packet;
 };
 const controlRow=(lx,ly,rx,ry,reach)=>{
  const p=checked("avatar_mmu",37,lx,ly,rx,ry,reach);
  const at=(i,fit)=>({fit,stem:vec(p,i),handle:vec(p,i+3),pivot:handPolicy.arm.affine(...p.slice(i+6,i+18))});
  return [at(0,p[36]),at(18,rigControl(4,0))];
 };
 let neutral,grasps;
 const openArticulation=[];
 const {rigControl,rigDefault}=handPolicy;
 const readDefault=(v,d)=>rigDefault(v!=null,v,d);
 return {
  equipment(palette,frame,gear){
   return scenePolicy.apolloEquipment(palette,frame,gear,this.controls(frame));
  },
  objectPose(shoulder,rest,pole,forward){
   instance.avatar_object_pose(...shoulder,...rest,...pole,...forward);
   return handPolicy.arm.object();
  },
  ambientGrip(side,palmDepth){
   return handPolicy.ambient(side,palmDepth);
  },
  handPolicy,
  debrisReach(){return handPolicy.arm.debris();},
  legPosePacket(side){return Array.from({length:13},(_,field)=>instance.eva_leg_sample(side,field));},
  apolloHandRoute(reach,phase){return rigControl(0,reach)?checked("avatar_grasp_style",2,reach,0,0,2,phase,0):[0,0];},
  neutralControls(){return neutral??=controlRow(0,0,0,0,0);},
  mmuGrasps(){
   return grasps??=(()=>{
    const p=checked("avatar_mmu_grasps",44);
    return [0,22].map(i=>({translation:vec(p,i),orientation:[...p.slice(i+3,i+7)],bends:[...p.slice(i+7,i+21)],opposition:p[i+21]}));
   })();
  },
  stationGripPacket(frame,apolloFirstRail=false){
   return checked("avatar_grip",16,frame[0],frame[1],frame[2],frame[12],frame[13],frame[14],frame[8],frame[19],handPolicy.railValid(frame[15],frame[29],apolloFirstRail,frame[19],frame[16]));
  },
  stationGripContact(p){
   if(!p[0])return null;
   const wrist=vec(p,6),direction=vec(p,9);
   return {center:vec(p,1),radius:p[4],theta:p[5],wrist,direction,up:vec(p,13),progress:p[12]};
  },
  stationGrip(frame,apolloFirstRail=false){
   return this.stationGripContact(this.stationGripPacket(frame,apolloFirstRail));
  },
  trainingWrist(rest,endpoint,up,weight){
   return vec(checked("avatar_training_wrist",3,...rest,...endpoint,...up,weight),0);
  },
  approach(rest,c,weight,releasing){
   return vec(checked("avatar_approach",3,...rest,...c.center,...c.wrist,c.progress,weight,c.radius,Number(releasing)),0);
  },
  axes(frame){
   const p=checked("avatar_facing",18,readDefault(frame[21],frame[3]),readDefault(frame[22],frame[4]),frame[3],frame[4]);
   const at=i=>({forward:vec(p,i),up:vec(p,i+3),right:vec(p,i+6)});
   return {body:at(0),head:at(9)};
  },
  controls(frame){
   return controlRow(rigDefault(Boolean(frame[33]),frame[33],0),rigDefault(Boolean(frame[34]),frame[34],0),rigDefault(Boolean(frame[35]),frame[35],0),rigDefault(Boolean(frame[36]),frame[36],0),rigDefault(Boolean(frame[8]),frame[8],0));
  },
  railArticulation(reach,spanError,registered,side,phase=0,rail=0){
   const authored=()=>{
    const p=checked("avatar_grasp_style",17,reach,spanError,Number(registered),rigControl(2,side),phase,rail);
    return {collar:p[0],collarBlend:p[1],palm:p[2],flex:[...p.slice(3,8)],heldFingerFlex:[...p.slice(8)]};
   };
   return rigControl(1,reach)?(openArticulation[side]??=authored()):authored();
  },
  elbow(shoulder,wrist,upper,fore,pole){
   const p=checked("avatar_elbow",7,...shoulder,...wrist,upper,fore,...pole);
   return {elbow:vec(p,0),wrist:vec(p,3),wristError:p[6]};
  }
 };
}

// Apollo glTF facts, mesh bindings and native draw handles.
// GLB semantic names and lane layouts for the typed WOSY pose receipt.
const sideName=["Left","Right"];
const armDiagnostic=["shoulder","elbow","wrist","palm","requested"];
const legDiagnostic=["hip","knee","ankle","ball"];

function resolvePose(suit,frame,options,stock){
 const {rig,palette}=suit;
 const arms=[{},{}],legs=[{},{}],legPackets=[],stylePackets=[];
 let contact,controls,routeStyle,plume,helmetForward;
 const names=side=>sideName[side];
 const profile=side=>suit.mmuGrip[names(side)];
 const knuckles=side=>suit.knuckles[names(side)];
 const readers=[
  (_side,n)=>frame[n],(_side,n)=>options.wrist[n],(_side,n)=>options.gripForward[n],
  null,(side,n)=>(legPackets[side]??=rig.legPosePacket(side))[n],null,
  (side,n)=>profile(side).local[n],(side,n)=>profile(side).bends[n],
  (joint,n)=>suit.globals[joint][n],
 ];
 const contactProperty=["center","wrist","up","direction","radius","theta","progress"];
 const controlProperty=["stem","handle","fit","mount"];
 const contactSource=[
  ()=>options.contact,()=>rig.stationGrip(frame),()=>rig.stationGrip(frame,true)
 ];
 const ports={
  read(kind,side,lane){return readers[kind](side,lane);},
  jointIndex(key){
   const id=suit.names.get(key);
   if(id===undefined)throw Error("Incomplete Apollo skeleton: "+key);
   return id;
  },
  selectContact(kind){contact=contactSource[kind]();return Number(Boolean(contact));},
  poseFact(group,side,field,lane){
   if(group===0){
    if(field===7)return Number(contact.direction!=null);
    const value=contact[contactProperty[field]];
    return field<4?value?.[lane]:value;
   }
   if(group===1){
    const value=controls[side][controlProperty[field]];
    return field===2?value:value[lane];
   }
   if(group===2){
    const row=profile(side);
    return field===0?Number(Boolean(row)):field===1?row.thumb[0]:field===3?row.opposition:row.thumb[1][lane];
   }
   if(group===4)return routeStyle[field];
   const row=stylePackets[side];
   const value=row[["collar","collarBlend","palm","flex","heldFingerFlex"][field]];
   return field<3?value:value[lane];
  },
  knuckleCount(side){return knuckles(side).length;},
  knuckleRow(side,row,lane){return knuckles(side)[row][lane];},
  style(side,reach,span,registered,phase,leg){
   if(side<0){routeStyle=rig.apolloHandRoute(reach,phase);return;}
   stylePackets[side]=rig.railArticulation(reach,span,Boolean(registered),side,phase,leg);
  },
  equipment(gear){
   const result=rig.equipment(palette,frame,gear);
   plume=result.plume;
   controls=result.controls;
  },
  write(kind,joint,matrix){
   const operations=[
    ()=>suit.hierarchy.solve(matrix),
    ()=>suit.hierarchy.install(joint,matrix),
    ()=>palette.set(matrix,joint),
   ];
   operations[kind]();
  },
  reportVector(side,lane,row){
   if(side===2){helmetForward=row;return;}
   if(side<2)arms[side][armDiagnostic[lane]]=row;
   else legs[side-3][legDiagnostic[lane]]=row;
  },
  reportScalar(side,_lane,value){
   if(side<2)arms[side].error=value;
   else legs[side-3].mode=value;
  }
 };
 const option=rig.handPolicy.contactOption(options.contact!==undefined,options.contact!==null);
 const flags=rig.handPolicy.solvePose(ports,palette,stock,option,options.wrist!=null,options.gripForward!=null,frame.length);
 const pressureGrip=rig.handPolicy.pressureGrip(stock,flags);
 if(!stock)return {palette,joints:{Left:arms[0],Right:arms[1]},detailedHand:Boolean(flags&1),pressureGrip,plume};
 suit.skin(suit.globals,suit.joints,palette);
 return {palette,activeGrip:pressureGrip,pressureGrip,
  joints:{LeftLeg:legs[0],RightLeg:legs[1],Left:arms[0],Right:arms[1]},helmetForward,plume};
}

export class ApolloPose {
 constructor(asset,rig,assets){
  this.rig=rig;
  if(asset.bind.length!==rig.handPolicy.skeletonSize(1))throw Error('Unexpected Apollo skeleton');
  this.asset=asset;
  const {localTRS,axis}=rig.handPolicy.arm;
  this.skin=assets.apolloSkin(asset.bind);
  this.nodes=asset.json.nodes;
  this.local=this.nodes.map(n=>{
   const source=assets.apolloLocalSource(Boolean(n.matrix));
   return source===1?n.matrix:localTRS(n.translation,n.rotation,n.scale);
  });
  this.names=new Map(this.nodes.map((n,i)=>[n.name,i]));
  this.joints=asset.joints;
  this.hierarchy=assets.apolloHierarchy(this.nodes,asset.roots,this.local,this.joints);
  this.globals=this.hierarchy.world;
  this.palette=new Float32Array(rig.handPolicy.paletteFloats());
  const mmuProfiles=rig.mmuGrasps();
  const flags=this.joints.map(node=>assets.apolloGloveJoint(this.nodes[node].name,true));
  this.mmuGrip=Object.fromEntries(['Left','Right'].map((side,i)=>{
   const g=mmuProfiles[i],skin=rig.handPolicy.mmu(flags,i,g.bends.length),inverse=asset.bind[skin];
   if(!inverse)throw Error("Apollo MMU thumb joint missing: "+side);
   const jointAxis=axis(inverse.slice(4,7));
   if(!rig.handPolicy.directionPresent(...jointAxis))throw Error("Apollo MMU thumb axis missing: "+side);
   return [side,{...g,local:localTRS(g.translation,g.orientation),thumb:[this.joints[skin],jointAxis]}];
  }));
  this.gloveMasks=rig.handPolicy.gloveMasks(1,flags);
  this.knuckles={Left:[],Right:[]};
  this.joints.forEach((node,ib)=>{
   const tag=flags[ib],route=rig.handPolicy.jointRoute,side=route(0,tag,ib);
   if(side<0)return;
   if(!route(1,tag,ib))return;
   const inv=asset.bind[ib];
   this.knuckles[side?'Right':'Left'].push([node,tag,...axis(inv.slice(0,3))]);
  });
 }
 solve(frame,options={}){return resolvePose(this,frame,options,true);}
}

const components={5121:Uint8Array,5123:Uint16Array,5125:Uint32Array,5126:Float32Array};
export function openApolloGLB(bytes,assets){
 const {json:jsonBytes,offset:jsonOffset,base,bin}=assets.apolloContainer(bytes);
 const json=JSON.parse(new TextDecoder().decode(new Uint8Array(bytes,jsonOffset,jsonBytes)));
 const accessor=i=>assets.documentAssetAccessor(json,bytes,0,base,bin,i);
 const [[inverse],joints,roots]=assets.documentStockSkin(json);
 const ibm=accessor(inverse);
 const bind=Array.from({length:assets.apolloMatrixCount(ibm.length)},
  (_,i)=>ibm.subarray(assets.apolloMatrixLane(i,0),assets.apolloMatrixLane(i,1)));
 const image=i=>assets.documentAssetImage(json,bytes,0,base,bin,i);
 return {json,bind,image,accessor,joints,roots};
}

function requireApolloGraphics(gl,body){
 const code=gl.getError();
 if(gl.isContextLost()||code!==gl.NO_ERROR)throw Error("Apollo WebGL initialization failed ("+code+").");
 return body;
}
export function nativeResourceTransfer(gl,withPort,texture,data,produce,...args){
 return withPort(nativeWebGLPort(gl,null,[],[texture,data]),produce,...args);
}
export async function loadApolloBody(gl,url,rig,vertex,fragment,assets){
 const response=await fetch(url);
 if(!response.ok)throw Error('Apollo mesh: '+response.status);
 const raw=await response.arrayBuffer();
 // The Wosy eye registration belongs only to this exact original skin.
 const hash=await globalThis.crypto.subtle.digest("SHA-256",raw);
 if(!assets.apolloStock(hash))throw Error("Unexpected Apollo suit asset.");
 const asset=openApolloGLB(raw,assets), pose=new ApolloPose(asset,rig,assets);
 const plan=assets.stockUploadPlan(asset.json),textures=new Map([[-1,null]]);
 for(const i of plan.images){
  const pixels=await createImageBitmap(asset.image(i),{colorSpaceConversion:'none'});
  const tex=gl.createTexture();
  try{
   nativeResourceTransfer(gl,assets.withNativeGraphics,null,null,assets.assetTextureBegin,0);
   nativeResourceTransfer(gl,assets.withNativeGraphics,tex,pixels,assets.assetTextureImage,0);
  }finally{pixels.close();}
  textures.set(i,tex);
 }
 const meshes=[];
 for(const part of plan.primitives){
  const vao=gl.createVertexArray();nativeResourceTransfer(gl,assets.withNativeGraphics,vao,null,assets.assetMeshBegin);
  for(const {slot,accessor,width,format,integer} of part.attributes){
   const data=asset.accessor(accessor);
   nativeResourceTransfer(gl,assets.withNativeGraphics,gl.createBuffer(),data,assets.assetMeshAttribute,slot,width,format,+integer);
  }
  const indices=asset.accessor(part.accessor);
  const elements=gl.createBuffer();
  nativeResourceTransfer(gl,assets.withNativeGraphics,elements,indices,assets.assetMeshElements);
  let nearElements=null,nearCount=0;
  if(part.sleeveJoints>=0){
   const names=asset.joints.map(i=>asset.json.nodes[i].name);
   const sleeve=assets.apolloSleeve(names,asset.accessor(part.sleeveJoints),asset.accessor(part.sleeveWeights),indices);
   nearElements=gl.createBuffer();nearCount=sleeve.length;
   nativeResourceTransfer(gl,assets.withNativeGraphics,nearElements,sleeve,assets.assetMeshElements);
  }
  if(!textures.has(part.image))throw Error("WOSY Apollo upload plan refers to a missing native texture.");
  meshes.push({flags:part.flags,vao,first:!!(part.flags&1),elements,nearElements,nearCount,len:indices.length,
   kind:part.format,tex:textures.get(part.image),color:part.color});
 }
 if(!meshes.length)throw Error("Missing Apollo suit meshes.");
 return requireApolloGraphics(gl,renderAvatar(gl,pose,meshes,false,vertex,fragment,true));
}

function renderAvatar(gl,pose,meshes,hasEquipment,vertex,fragment,stock=false){
 const p=compileWebGLProgram(gl,vertex,fragment);
 const native=pose.rig.handPolicy.nativeView,viewResources=Array(9).fill(null);
 const viewPort=nativeWebGLPort(gl,p,[],viewResources);
 native.withPort(viewPort,native.locations,+stock);
 const gloveMasks=pose.gloveMasks;
 viewResources[7]=gloveMasks[0];viewResources[8]=gloveMasks[1];
 try{native.withPort(viewPort,native.glove);}finally{viewResources[7]=null;viewResources[8]=null;}
 const pass=pose.rig.handPolicy.suitPass,absentEarth=[0,0,0,0];
 viewResources[5]=gl.createBuffer();
 native.withPort(viewPort,native.palettePrepare,pose.palette.byteLength);
 if(pass.equip(hasEquipment))meshes.push(...rigidMesh(gl,pose.rig.handPolicy,createEquipment(pose.rig.neutralControls(),pose.rig.handPolicy)));
 const plume=createPlume(gl,pose.rig.handPolicy.plumeMeshReceipt(),native);
 const defaults=pass.defaults(),sun=defaults.slice(0,3),rollBasis=defaults.slice(3,5),clip=defaults.slice(5);
 const plumes=Array.from({length:pass.plumes(-1)},(_,i)=>({...plume,joint:pass.plumes(i)}));
 gl.bindVertexArray(null);
 let last=null,visor=null;
 return {
  stockEyeSeat:stock,
  draw(frame,{camera, optics, thirdPerson=false, sunDirection=sun, roll=rollBasis,stationSun=false,earthLighting,shadowDetail=false,depthClip=clip,...opts}){
   last=pose.solve(frame,opts);visor=null;
   const mode=pass.seatMode(thirdPerson,Boolean(opts.cameraTransfer),stock,frame[32]);
   native.withPort(viewPort,native.submit,mode,+stock,+stationSun,+shadowDetail,+Boolean(earthLighting),
    ...camera.eye,camera.yaw,camera.pitch,...optics,...roll,...depthClip,...sunDirection,
    ...last.pressureGrip,...(earthLighting??absentEarth));
   native.withPort(viewPort,native.frame,0,mode);
   viewResources[6]=last.palette;
   try{native.withPort(viewPort,native.paletteUpdate);}finally{viewResources[6]=null;}
   if(native.withPort(viewPort,native.frame,1,mode)){
    const hand=pose.rig.handPolicy,[, ...point]=hand.helmetAnchor();
    const center=hand.arm.transform(last.palette.subarray(hand.helmetPaletteBound(0),hand.helmetPaletteBound(1)),point);
    native.withPort(viewPort,native.helmet,...last.helmetForward,...center);
   }
   let materialState=0;
   native.withPort(viewPort,native.meshEpoch,0,materialState);
   for(const m of meshes){
    const command=pass.mesh(mode,Boolean(m.first),m.flags,Boolean(m.nearElements));
    if(command===1){visor=m;continue;}
    if(command===0)continue;
    viewResources[0]=m.vao;viewResources[1]=m.tex;viewResources[3]=m.nearElements;viewResources[4]=m.elements;
    const range=m.ranges?.[pass.range(mode,Boolean(last.detailedHand))];
    try{
     materialState=native.withPort(viewPort,native.mesh,materialState,mode,command,+Boolean(m.baked),+Boolean(m.tex),
      +thirdPerson,m.len,m.nearCount??0,m.closeCount??0,range?.[0]??-1,range?.[1]??0,m.kind??0,...(m.color??absentEarth));
    }finally{
     viewResources[0]=null;viewResources[1]=null;viewResources[3]=null;viewResources[4]=null;
    }
   }
   native.withPort(viewPort,native.meshEpoch,1,materialState);
   if(native.withPort(viewPort,native.plume,0,last.plume)){
    for(const m of plumes){
     viewResources[0]=m.vao;
     try{native.withPort(viewPort,native.plumeDraw,m.joint,m.len);}finally{viewResources[0]=null;}
    }
    native.withPort(viewPort,native.plume,1,0);
   }
   native.withPort(viewPort,native.plume,2,0);
  },
  drawInteriorVisor(){
   viewResources[0]=visor?.vao??null;viewResources[1]=visor?.elements??null;
   try{
    native.withPort(viewPort,native.lens,+Boolean(visor),visor?.len??0,visor?.kind??0,...(visor?.color??absentEarth));
   }finally{
    viewResources[0]=null;viewResources[1]=null;
   }
  },
  diagnostics:()=>last?.joints,
 };
}

// Round the load-bearing silhouette; seams and fasteners are physical geometry.
export function nativeMeshStorage(gl,data,withPort,write){
 const vao=gl.createVertexArray(),resources=[vao,...data.map(()=>gl.createBuffer()),...data];
 withPort(nativeWebGLPort(gl,null,[],resources),write);
 return vao;
}
function rigidMesh(gl,hand,groups){
 const {vertices,indices,joints,elements,ranges,nearCount,closeCount}=hand.packSuit(groups);
 const native=hand.nativeView;
 const vao=nativeMeshStorage(gl,[elements,vertices,joints],native.withPort,native.meshUpload);
 return [{vao,len:indices.length,nearCount,closeCount,first:true,baked:true,ranges}];
}
function meshCatalog(hand,emit,controls){
 const groups=[];
 emit({
  group(i,joint,first,detail,color){groups[i]={joint,color,first,detail,buf:[]};},
  box(j,c,h,k,first,r,group){hand.boxInto(groups[group].buf,c,h,r);},
  tube(j,points,radii,k,first,sides,caps,group){hand.tubeInto(groups[group].buf,points,radii,sides,caps);},
  shell(j,center,rx,ry,rz,k,first,detail,group){hand.shellInto(groups[group].buf,j,center,rx,ry,rz);}
 },controls);
 return groups;
}
function createEquipment(neutralControls,hand){
 return meshCatalog(hand,hand.equipmentCatalog,neutralControls);
}
function createPlume(gl,{span,count},native){
 return {vao:nativeMeshStorage(gl,[span],native.withPort,native.jetUpload),len:count};
}

// Original low-poly EVA suit. No download, imported topology, texture, or bone store.
export function loadProceduralSuit(gl,rig,vertex,fragment){
 const hand=rig.handPolicy,groups=meshCatalog(hand,hand.bodyCatalog);
 return requireApolloGraphics(gl,renderAvatar(gl,new ProceduralPose(rig),rigidMesh(gl,rig.handPolicy,[...groups,...createEquipment(rig.neutralControls(),rig.handPolicy)]),true,vertex,fragment));
}

export class ProceduralPose{
 constructor(rig){this.palette=new Float32Array(rig.handPolicy.paletteFloats());this.gloveMasks=rig.handPolicy.gloveMasks(0);this.rig=rig;}
 solve(frame,options={}){return resolvePose(this,frame,options,false);}
}

// Apple browser JSON and decoded image bindings.
// One rigid prop in station coordinates, independent of the active camera.
// Preserve the exact opening position and velocity; visibility never owns its lifetime.
export function openApple(bytes,radius,policy) {
 const {length,offset:jsonOffset,base,bin}=policy.inspectApple(bytes);
 const j=JSON.parse(new TextDecoder().decode(new Uint8Array(bytes,jsonOffset,length)));
 const accessor=i=>policy.documentAssetAccessor(j,bytes,1,base,bin,i);
 const plan=policy.appleUploadPlan(j);
 const parts=plan.primitives.map(({position,normals,uv:coordinates,accessor:index,format,texture,painted,shade})=>{
  const pos=accessor(position),normal=accessor(normals);
  const uv=coordinates<0?policy.appleBlankUV(pos.length):accessor(coordinates),indices=accessor(index);
  if(!policy.appleAttributes(pos,normal,uv,indices))throw Error('Unexpected apple attribute data.');
  return {pos,normal,uv,indices,kind:format,shade,image:painted?texture:null,texture,painted};
 });
 if(!policy.normalizeApple(parts,radius))throw Error('Invalid or empty apple geometry.');
 return {parts,radius,images:plan.images,image:i=>policy.documentAssetImage(j,bytes,1,base,bin,i)};
}

export async function initApple(gl,program,vertex,fragment,radius,policy,url) {
 let renderer;
 const pending=new Map();
 try {
  const response=await fetch(url,{signal:AbortSignal.timeout(policy.applePolicy(0,0))});
  if(!response.ok)throw Error('Apple asset was not available.');
  const model=openApple(await response.arrayBuffer(),radius,policy);
  for(const image of model.images)pending.set(image,await createImageBitmap(model.image(image),{colorSpaceConversion:'none'}));
  renderer=uploadApple(gl,program,vertex,fragment,model,pending,policy.whitePixel(),policy.appleLayout(),policy);
 }finally{
  for(const bitmap of pending.values())bitmap.close();
 }
 return renderer;
}

function uploadApple(gl,program,vertex,fragment,model,bitmaps,whitePixel,attributes,policy) {
 const images=new Map(), resources=[];
 const allocate=kind=>{
   const handle=gl['create'+kind]();
   if(!handle)throw Error('Apple GL '+kind+' allocation failed.');
   resources.push([kind,handle]);return handle;
 };
 try {
 const p=program(vertex,fragment);
 resources.push(['Program',p.p]);
 const submitted=[null,null,null],port=nativeWebGLPort(gl,p.p,[],submitted);
 policy.withNativeGraphics(port,policy.appleDrawLocations);
 nativeResourceTransfer(gl,policy.withNativeGraphics,null,null,policy.assetTextureBegin,1);
 const white=allocate("Texture");
 nativeResourceTransfer(gl,policy.withNativeGraphics,white,whitePixel,policy.assetUntexturedTexel);
 images.set(-1,white);
 for(const [image,bitmap] of bitmaps) {
  const tex=allocate("Texture");
  nativeResourceTransfer(gl,policy.withNativeGraphics,tex,bitmap,policy.assetTextureImage,1);
  images.set(image,tex);
 }
 const meshes=model.parts.map(({pos,normal,uv,indices,kind,shade,texture:materialTexture,painted})=>{
  const vao=allocate("VertexArray");nativeResourceTransfer(gl,policy.withNativeGraphics,vao,null,policy.assetMeshBegin);
  const values=[pos,normal,uv];
  for(const {slot:i,width:n,type} of attributes) {
   const buf=allocate("Buffer");nativeResourceTransfer(gl,policy.withNativeGraphics,buf,values[i],policy.assetMeshAttribute,i,n,type,0);
  }
  const index=allocate("Buffer");nativeResourceTransfer(gl,policy.withNativeGraphics,index,indices,policy.assetMeshElements);
  const texture=images.get(materialTexture);
  if(!texture)throw Error("A required Apple material texture was not uploaded.");
  return {vao,num:indices.length,type:kind,shade,texture,painted};
 });
 gl.bindVertexArray(null);
 const error=gl.getError();
 if(error!==gl.NO_ERROR)throw Error('Apple GL upload failed ('+error+').');
 return (bind,clip,direction,pose)=>{
   if(!pose)return;
   bind(p);
   submitted[2]=pose.axes;
   try{
    policy.withNativeGraphics(port,policy.appleDrawFrame,+pose.rigid,+pose.reachable,...clip,...pose.center,...direction,...pose.spin);
    for(const mesh of meshes){
     submitted[0]=mesh.vao;submitted[1]=mesh.texture;
     policy.withNativeGraphics(port,policy.appleDrawPart,+mesh.painted,mesh.num,mesh.type,...mesh.shade);
    }
   }finally{submitted[2]=null;}
 };
 }catch(error){
   gl.bindVertexArray(null);
   for(const [kind,handle] of resources.reverse())gl['delete'+kind](handle);
   throw error;
 }
}

// DOM and HTML-in-Canvas plaque bindings.
// Freestanding face closes back to the ledger in station meters.
export async function bindPlaquePolicy(bytes,coarse,port){
 const decoder=new TextDecoder(),words=[],palette=[];
 let consume=null;
 let wasm,profile,rect,projected,projectedStyles,meshPacket,summary,draw,surface,cssValues,queryFact;
 const read=(p,n)=>decoder.decode(new Uint8Array(wasm.memory.buffer,p,n));
 wasm=(await WebAssembly.instantiate(bytes,{...port.imports,native_receipt:{receive(code,value){
  if(!consume)throw new Error("Native receipt scope unavailable");
  consume(code,value);
 }},wasi_snapshot_preview1:nativeWasi("Station plaque"),plaque_view:{
  query_fact:index=>Number(queryFact(index)),probe_now:()=>performance.now(),
  css_length:slot=>cssValues[slot].length,css_unit:(slot,i)=>cssValues[slot].charCodeAt(i),
  node(parent,p,n,word){draw.node(parent,read(p,n),word<0?"":words[word]);},
  style(p,n){draw.style(read(p,n));}, number(value){draw.style(String(value));},
  surface(...values){surface=values;},
  paint_color(slot){draw.style(palette[slot]);},
  copy(slot,p,n){words[slot]=decoder.decode(new Uint8Array(wasm.memory.buffer,p,n));},
  color(slot,p,n){palette[slot]=decoder.decode(new Uint8Array(wasm.memory.buffer,p,n));},
  summary_word(slot){summary+=words[slot];},
  summary_separator(p,n){summary+=decoder.decode(new Uint8Array(wasm.memory.buffer,p,n));},
  profile(...values){profile=values;},
  rect(...values){rect=values;},
  draw_buffer(address,lanes,count,...probeOffsets){
   meshPacket={wire:new Float32Array(wasm.memory.buffer,address,lanes).slice(),count,probeOffsets};
  },
  projection(...values){projected=values;},
  projection_text(slot,p,n){projectedStyles[slot]+=read(p,n);},
  projection_number(slot,value,precision){projectedStyles[slot]+=value.toFixed(precision);},
 }})).instance.exports;
 port.attach(wasm.memory);port.bindTimers(wasm.plaque_native_timer);
 wasm._start();wasm.plaque_copy(Number(coarse));wasm.plaque_palette();
 const actionKinds=Array.from({length:wasm.plaque_native_layout(0,0)},(_,index)=>words[wasm.plaque_native_layout(1,index)]);
 const forms=Array.from({length:wasm.plaque_native_layout(2,0)},(_,id)=>{
  wasm.plaque_profile(id);
  const [w,h,W,H,cx,cy,cz,planeX,planeZ,depthX,depthZ]=profile;
  const form={id,w,h,W,H,cx,cy,cz,planeX,planeZ,depthX,depthZ};
  form.uv=Object.create(null);
  actionKinds.forEach((kind,index)=>{wasm.plaque_rect(id,index);form[kind]=rect;wasm.plaque_uv(id,index);form.uv[kind]=rect;});
  return form;
 });
 return {words,forms,wasm,palette,surface,actionKinds,
 nativeEvent(event,sink,...facts){
  const previous=consume;consume=sink;
  try{return port.observeEvent(event,wasm.plaque_native_route,...facts);}
  finally{consume=previous;}
 },
 queriesReady(queries,read){
  queryFact=index=>read(queries[index]);
  try{return Boolean(wasm.plaque_query_ready());}
  finally{queryFact=null;}
 },
 style(slot,values,same,apply){
  cssValues=values;
  try{
   if(wasm.plaque_style_observe(0,slot,same)===1){
    apply();
    if(wasm.plaque_style_observe(1,slot,same)!==1)throw Error("WOSY plaque style observation storage unavailable.");
   }
  }finally{cssValues=null;}
 },art(id,page,sink){draw=sink;try{wasm.plaque_art(id,page);}finally{draw=null;}},description(page){summary="";const id=wasm.plaque_description(page);return {action:words[id],summary};},mesh(form){
  meshPacket=null;
  wasm.plaque_mesh(form.id);
  if(!meshPacket)throw Error("The Wosy plaque mesh wire is incomplete.");
  return meshPacket;
 },project(form,camera,box,kind){
  projected=null;projectedStyles=["","","","",""];
  wasm.plaque_project(form.id,actionKinds.indexOf(kind),...camera.eye,...camera.basis,...camera.roll,...camera.optics,
    box.left,box.top,box.width,box.height);
  if(!projected)return null;
  projected.push(projectedStyles[4]);
  Object.defineProperty(projected,"styles",{value:projectedStyles});
  return projected;
 }};
}
function positionPlaqueLink(link,projected,effect,write){
 if(!effect)return;
 link.hidden=effect!==2;
 if(effect!==2)return;
 const next=projected.styles;
 write(next,()=>{[link.style.left,link.style.top,link.style.width,link.style.height,link.style.clipPath]=next;});
}
export function supportsWosyWall(canvas,gl){
 return typeof gl.texElementSubImage2D==='function' &&
   typeof canvas.requestPaint==='function' &&
   typeof canvas.getElementImageDefaultSize==='function';
}
export async function prepareNativePresentationResources({fonts,image,loadFont,loadImage,timeout,timeoutMessage}){
 let timer;
 try {
  const all=Promise.all([...fonts.map(({family,url,weight})=>loadFont(family,url,weight)),loadImage(image)]);
  const resources=await Promise.race([all,new Promise((_,reject)=>{
   timer=setTimeout(()=>reject(Error(timeoutMessage)),timeout);
  })]);
  return resources[fonts.length];
 } finally {clearTimeout(timer);}
}
export async function initWosyWall(canvas,gl,program,compose,refresh,{policy,focused=()=>[],resource,missingCapabilityMessage}={}){
 if(!supportsWosyWall(canvas,gl))throw Error(missingCapabilityMessage);
 const slots=[policy.wasm.plaque_native_resource(3,0),policy.wasm.plaque_native_resource(3,1)];
 const raw=await Promise.all(slots.map(slot=>readShader(resource(slot))));
 const sources=compose(new Map(slots.map((slot,index)=>[slot,raw[index]])),Float64Array.from(policy.surface),...slots);
 // The snapshot uses canvas drawing-buffer pixels, not CSS pixels. A default
 // 300×150 buffer on a wide canvas otherwise compresses a 600×400 sign to ~107×61.
 canvas.width=policy.wasm.plaque_pixels(0,canvas.clientWidth);
 canvas.height=policy.wasm.plaque_pixels(0,canvas.clientHeight);
 canvas.setAttribute('content','drawable');
 const nativeResource=policy.wasm.plaque_native_resource;
 const mascot=await prepareNativePresentationResources({
  timeout:policy.wasm.plaque_page_recipe(0,0,1),timeoutMessage:policy.words[nativeResource(5,0)],
  image:resource(nativeResource(2,0)),
  fonts:Array.from({length:nativeResource(0,0)},(_,slot)=>({
   family:policy.words[nativeResource(4,slot)],url:resource(nativeResource(1,slot)),weight:policy.wasm.plaque_binding(2,slot)
  })),
  async loadFont(name,src,weight){
   const font=new FontFace(name,`url("${src.href}") format("woff2")`,{weight:String(weight)});
   await font.load();document.fonts.add(font);
  },
  async loadImage(src){
   const sprite=document.createElement("img");
   sprite.alt="";sprite.src=src.href;
   await sprite.decode();return sprite;
  }
 });
 const {forms,wasm,actionKinds}=policy;
 const makeArt=(form,page)=>{
  const nodes=[],styles=[];
  policy.art(form.id,page,{
   node(parent,tag,text){
    const el=tag==="img"?mascot.cloneNode():document.createElement(tag);
    if(parent>=0&&tag!=="img")el.textContent=text;
    if(parent>=0)nodes[parent].append(el);
    nodes.push(el);styles.push("");
   },
   style(fragment){styles[styles.length-1]+=fragment;}
  });
  for(let i=0;i<nodes.length;i++)nodes[i].style.cssText=styles[i];
  const art=nodes[0];art.setAttribute("drawable","");art.setAttribute("aria-hidden","true");
  canvas.append(art);return art;
 };
 const arts=Array.from({length:wasm.plaque_art_count()},(_,slot)=>{
  const form=forms[wasm.plaque_art_variant(slot,0)],page=wasm.plaque_art_variant(slot,1);
  return {slot,form,page,art:makeArt(form,page)};
 });
 const p=program(sources.get(0),sources.get(1));
 const artUniform=gl.getUniformLocation(p.p,"art"),sunUniform=gl.getUniformLocation(p.p,"sunDirection"),focusUniform=gl.getUniformLocation(p.p,"linkFocus"),linkUniform=gl.getUniformLocation(p.p,"linkBounds");
 const makeGpuMesh=form=>{
  const {wire,count,probeOffsets}=policy.mesh(form),vao=gl.createVertexArray(),vbo=gl.createBuffer();
  gl.bindVertexArray(vao);gl.bindBuffer(gl.ARRAY_BUFFER,vbo);gl.bufferData(gl.ARRAY_BUFFER,wire,gl.STATIC_DRAW);
  gl.enableVertexAttribArray(0);gl.vertexAttribPointer(0,3,gl.FLOAT,false,24,0);
  gl.enableVertexAttribArray(1);gl.vertexAttribPointer(1,3,gl.FLOAT,false,24,12);
  return {form,vao,count,probeOffsets};
 };
 const meshes=forms.map(makeGpuMesh);
 for(const item of arts){item.tex=gl.createTexture();}
 gl.bindVertexArray(null);
 await new Promise((resolve,reject)=>{
  const stop=()=>{clearTimeout(timer);canvas.removeEventListener("paint",paint);};
  function paint(){
   try{
    for(const item of arts){
     if(!wasm.plaque_upload(0,item.slot,0,0))continue;
     const {width,height}=canvas.getElementImageDefaultSize(item.art);
     if(!wasm.plaque_upload(1,item.slot,width,height))continue;
     const size=[wasm.plaque_upload_size(item.slot,0),wasm.plaque_upload_size(item.slot,1)];
     requireCleanGpu(gl);
     gl.activeTexture(gl.TEXTURE5);gl.bindTexture(gl.TEXTURE_2D,item.tex);
     gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA8,...size,0,gl.RGBA,gl.UNSIGNED_BYTE,null);
     gl.texElementSubImage2D(gl.TEXTURE_2D,0,0,0,item.art);gl.generateMipmap(gl.TEXTURE_2D);
     gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR);
     gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);
     gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);
     gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
     requireCleanGpu(gl);
     wasm.plaque_upload(2,item.slot,0,0);
    }
    if(wasm.plaque_upload(3,0,0,0)){stop();for(const item of arts)item.art.remove();resolve();}
   }catch(error){wasm.plaque_upload(4,0,0,0);stop();reject(error);}
  }
  const timer=setTimeout(()=>{wasm.plaque_upload(4,0,0,0);stop();reject(Error("The HTML-in-Canvas station sign did not paint."));},wasm.plaque_page_recipe(0,0,0));
  canvas.addEventListener("paint",paint);canvas.requestPaint();
 });
 refresh();
 let selected=arts[0];
 const actions=actionKinds.map((kind,slot)=>({kind,slot,request:null,queries:Array.from({length:wasm.plaque_native_layout(3,slot)},()=>gl.createQuery())}));
 const linkIndex=new WeakMap();
 const probe=(op,a,fact=0,row=null,now=0)=>wasm.plaque_probe(op,a.slot,row?.gpu.form.id??0,fact,
   ...(row?.projected.slice(0,4)??[0,0,0,0]),...(row?.clip??[0,0]),now);
 function projectLink(a,link,projected){
  linkIndex.set(link,a);
  positionPlaqueLink(link,projected,probe(9,a,Number(!!projected)),(values,apply)=>{
   policy.style(a.slot,values,a.lastStyled===link,apply);
   a.lastStyled=link;
  });
 }
 const admit=a=>Boolean(probe(5,a));
 function poll(){
  for(const a of actions){
   if(probe(3,a)&&policy.queriesReady(a.queries,q=>gl.getQueryParameter(q,gl.QUERY_RESULT_AVAILABLE))){
    const samples=a.queries.map(q=>Number(Boolean(gl.getQueryParameter(q,gl.QUERY_RESULT))));
    probe(2,a,wasm.plaque_clear(...samples),null,performance.now());
   }
   if(a.request)projectLink(a,a.request.link,admit(a)?a.request.projected:null);
  }
 }
 function needs(a){return Boolean(probe(4,a,0,null,performance.now()));}
 function needsProbe(){return Boolean(wasm.plaque_probe_needed());}
 const draw=(bind,clip,sun,camera,links,active,phase)=>{
  const id=wasm.plaque_layout(canvas.clientWidth,canvas.clientHeight);
  selected=arts[wasm.plaque_art_index(id,wasm.plaque_state(0,0,0,0,0))];
  const gpu=meshes[id],enabled=wasm.plaque_state(1,Number(active),phase,0,0);
  const box=canvas.getBoundingClientRect();
  for(const a of actions){
   const link=links[a.kind],projected=(enabled&(1<<a.slot))?policy.project(gpu.form,camera,box,a.kind):null;
   a.request=projected?{link,gpu,projected,clip:Array.from(clip)}:null;
   probe(0,a,Number(!!projected),a.request);
   if(!a.request)projectLink(a,link,null);
  }
  poll();
  const focus=wasm.plaque_focused(...focused());
  bind(p);gl.uniform2fv(p.depthClip,clip);gl.uniform3fv(sunUniform,sun);gl.uniform1f(focusUniform,Number(Boolean(focus)));
  gl.uniform4fv(linkUniform,gpu.form.uv[actionKinds[wasm.plaque_focus_slot(focus)]]);
  gl.activeTexture(gl.TEXTURE5);gl.bindTexture(gl.TEXTURE_2D,selected.tex);gl.uniform1i(artUniform,5);
  gl.bindVertexArray(gpu.vao);gl.drawArrays(gl.TRIANGLES,0,gpu.count);
 };
 function observe(bind,clip){
  if(!needsProbe())return;
  bind(p);gl.uniform2fv(p.depthClip,clip);gl.activeTexture(gl.TEXTURE5);gl.bindTexture(gl.TEXTURE_2D,selected.tex);
  gl.colorMask(false,false,false,false);gl.depthMask(false);gl.depthFunc(gl.LEQUAL);
  try{
   for(const a of actions){
    if(!needs(a)||!policy.queriesReady(a.queries,Boolean))continue;
    const {gpu}=a.request;gl.bindVertexArray(gpu.vao);
    for(let i=0;i<a.queries.length;i++){
     gl.beginQuery(gl.ANY_SAMPLES_PASSED,a.queries[i]);
     gl.drawArrays(gl.POINTS,gpu.probeOffsets[a.slot]+i,1);
     gl.endQuery(gl.ANY_SAMPLES_PASSED);
    }
    probe(1,a);
   }
  }finally{gl.depthFunc(gl.LESS);gl.depthMask(true);gl.colorMask(true,true,true,true);}
 }
 Object.defineProperty(draw,"textureSize",{get:()=>[wasm.plaque_upload_size(selected.slot,0),wasm.plaque_upload_size(selected.slot,1)]});
 return Object.assign(draw,{poll,observe,needsProbe,
  linkVisible(link){const a=linkIndex.get(link);return !!a&&Boolean(probe(10,a));},
  holdLink(link,held){const a=linkIndex.get(link);if(a)probe(8,a,Number(held));},
  hasAdmittedFace(kind){return admit(actions[actionKinds.indexOf(kind)]);},
  captureGesture(kind){const a=actions[actionKinds.indexOf(kind)];return admit(a)?a.request:null;},
  stillAligned(kind,guard){return Boolean(probe(6,actions[actionKinds.indexOf(kind)],Number(!!guard),guard));},
  suppress(links){for(const a of actions){a.request=null;probe(7,a);projectLink(a,links[a.kind],null);}}
 });
}

// Run a checked native resource plan. Dependencies may point only to an
// earlier group. WOSY chooses resources and ordering; native code only loads.
export async function loadNativeResources(resolve,describe,read=readShader,onSource=()=>{}){
 const count=describe(-1,-1);
 if(!Number.isInteger(count)||count<1||count>64)throw RangeError("Invalid native resource group count");
 const groups=Array.from({length:count},(_,index)=>{
  const size=describe(index,-1),after=describe(index,-2);
  if(!Number.isInteger(size)||size<1||size>64||!Number.isInteger(after)||after< -1||after>=index)
   throw RangeError("Invalid native resource group");
  const slots=Array.from({length:size},(_,i)=>describe(index,i));
  if(slots.some(slot=>!Number.isInteger(slot)||slot<0))throw RangeError("Invalid native resource slot");
  return {slots,after};
 });
 const pending=[];
 for(const {slots,after} of groups){
  const submit=()=>Promise.all(slots.map(async slot=>{
   const value=await read(resolve(slot));onSource(slot,value);return value;
  }));
  pending.push(after<0?submit():pending[after].then(submit));
 }
 return Promise.all(pending);
}
export function nativeUrlQuery(search){
 let memory;
 const fields=new URLSearchParams(search),decoder=new TextDecoder("utf-8",{fatal:true});
 function query(pointer,length){
  if(!memory||length<1||length>512)throw new RangeError("Invalid native URL query key");
  const key=decoder.decode(new Uint8Array(memory.buffer,pointer,length));
  return fields.get(key)??"";
 }
 return {attach(buffer){memory=buffer;},imports:{native_url_query:{
  value_length:(pointer,length)=>query(pointer,length).length,
  value_unit:(pointer,length,index)=>query(pointer,length).charCodeAt(index)||0,
 }}};
}

// Standard document operations on bounded, synchronously consumed UTF-8.
export function nativeTextFields(count){
 if(!Number.isInteger(count)||count<1||count>1024)throw new RangeError("Invalid text field count");
 const utf8=new TextDecoder();
 let memory,fields=null,field=-1;
 return {
  attach(value){memory=value;},
  select(slot){
   if(!fields||!Number.isInteger(slot)||slot<0||slot>=count)throw new RangeError("Invalid text field");
   field=slot;
  },
  append(pointer,length,offset=0){
   if(field<0||!memory||!Number.isInteger(pointer)||!Number.isInteger(length)||!Number.isInteger(offset)||
      pointer<0||length<0||offset<0||pointer+offset+length>memory.buffer.byteLength)throw new RangeError("Invalid text span");
   fields[field]+=utf8.decode(new Uint8Array(memory.buffer,pointer+offset,length));
  },
  collect(produce,...facts){
   if(fields)throw new Error("Nested native text fields");
   fields=Array(count).fill("");field=-1;
   try{return produce(...facts)?fields:null;}finally{fields=null;field=-1;}
  }
 };
}

export function nativeDocument(document){
 let memory,focusNode=null,staged=null,selection=null,eventBinding=null,currentEvent=null;
 const root=document.documentElement,decoder=new TextDecoder("utf-8",{fatal:true});
 const media=new Map(),timers=new Map();
 let consumeTimer=null,animation=null;
 function cancelTimer(slot){
  if(!Number.isInteger(slot)||slot<0||slot>1023)throw new RangeError("Invalid native timeout slot");
  if(timers.has(slot)){document.defaultView.clearTimeout(timers.get(slot));timers.delete(slot);}
 }
 const read=(offset,length)=>{
  if(!memory||length<0||length>16384)throw new RangeError("Invalid native document span");
  return decoder.decode(new Uint8Array(memory.buffer,offset,length));
 };
 const safeKey=(p,n)=>{
  const key=read(p,n);
  if(!/^(?:role|(?:aria|data)-[a-z][a-z0-9-]*)$/.test(key))throw new RangeError("Invalid native document attribute");
  return key;
 };
 const element=(p,n)=>{
  const node=document.getElementById(read(p,n));
  if(!node)throw new ReferenceError("Native document ID not found");
  return node;
 };
 const attribute=(p,n)=>{
  const name=read(p,n);
  if(!/^[a-z][a-z0-9-]*$/.test(name))throw new RangeError("Invalid native document data name");
  return "data-"+name;
 };
 const eventOptions=flags=>{
  if(!Number.isInteger(flags)||flags<0||flags>3)throw new RangeError("Invalid native event options");
  return {capture:!!(flags&1),...(flags&2?{passive:false}:{})};
 };
 const globalEventTarget=scope=>{
  if(scope!==0&&scope!==1)throw new RangeError("Invalid native global event target");
  return scope===0?document.defaultView:document;
 };
 const listenTarget=(target,slot,op,type,options)=>{
  const dispatch=eventBinding;
  if(!dispatch||slot<0||slot>1023||op<0||op>1023||!/^[a-z][a-z0-9:-]*$/.test(type))
   throw new RangeError("Invalid native event declaration");
  target.addEventListener(type,event=>{
   const preceding=currentEvent;currentEvent=event;
   try{return dispatch(slot,op,event);}finally{currentEvent=preceding;}
  },options);
 };
 const mediaTarget=(handle,p,n)=>{
  if(!Number.isInteger(handle)||handle<0||handle>1023||media.has(handle)||n<1||n>1024)
   throw new RangeError("Invalid native media handle");
  return document.defaultView.matchMedia(read(p,n));
 };
 const eventKey=which=>{
  if(which!==0&&which!==1)throw new RangeError("Invalid native keyboard field");
  return (which?currentEvent?.key:currentEvent?.code)??"";
 };
 return {attach(buffer){memory=buffer;},bindTimers(consume){
  if(consumeTimer||typeof consume!=="function")throw new TypeError("Invalid native timer dispatcher");
  consumeTimer=consume;
 },observeEvent(event,observe,...args){
  const preceding=currentEvent;currentEvent=event;
  try{return observe(...args);}finally{currentEvent=preceding;}
 },observeFocus(node,observe,...args){
  const preceding=focusNode;focusNode=node;
  try{return observe(...args);}finally{focusNode=preceding;}
 },lookupNode(lookup,...args){
  if(selection)throw new Error("Nested native document node lookup");
  selection={node:null};
  try{lookup(...args);return selection.node;}finally{selection=null;}
 },registerEvents(consume,produce,...args){
  if(eventBinding||typeof consume!=="function")throw new TypeError("Invalid native event binding");
  eventBinding=consume;
  try{return produce(...args);}finally{eventBinding=null;}
 },renderText(draw,...args){
  if(staged)throw new Error("Nested native document text packet");
  staged=new Map();
  try{return draw(...args);}finally{staged=null;}
 },renderProvidedTexts(rows,draw,...args){
  if(staged||typeof draw!=="function")throw new TypeError("Invalid native text input");
  const text=new Map();
  for(const [slot,value] of rows){
   if(!Number.isInteger(slot)||slot<0||slot>1023||text.has(slot)||typeof value!=="string"||value.length>16384)
    throw new RangeError("Invalid native text field");
   text.set(slot,value);
  }
  staged=text;
  try{return draw(...args);}finally{staged=null;}
},renderProvidedText(value,draw,...args){
  if(staged||typeof value!=="string")throw new TypeError("Invalid native text input");
  staged=new Map([[0,value]]);
  try{return draw(...args);}finally{staged=null;}
 },imports:{native_document:{
  timer_cancel:cancelTimer,
  timer_start(slot,delay){
   if(!consumeTimer||!Number.isFinite(delay)||delay<0||delay>2147483647)throw new RangeError("Invalid native timeout");
   cancelTimer(slot);
   const handle=document.defaultView.setTimeout(()=>{
    if(timers.get(slot)!==handle)return;
    timers.delete(slot);consumeTimer(slot);
   },delay);
   timers.set(slot,handle);
  },
  animation_available(p,n){return Number(typeof element(p,n).animate==="function");},
  animation_begin(p,n){
   if(animation)throw new Error("Native opacity animation already open");
   const node=element(p,n);for(const anim of node.getAnimations())anim.cancel();
   animation={node,frames:[]};
  },
  animation_opacity(offset,opacity){
   if(!animation||animation.frames.length>=1024||!Number.isFinite(offset)||offset<0||offset>1||
      !Number.isFinite(opacity)||opacity<0||opacity>1)throw new RangeError("Invalid native opacity keyframe");
   animation.frames.push({offset,opacity});
  },
  animation_play(duration){
   if(!animation)throw new ReferenceError("Native opacity animation is not open");
   const {node,frames}=animation;animation=null;
   if(!Number.isFinite(duration)||duration<0||!frames.length)throw new RangeError("Invalid native animation duration");
   node.animate(frames,duration);
  },
  listen(slot,op,p,n,v,w){listenTarget(element(p,n),slot,op,read(v,w));},
  listen_options(slot,op,p,n,v,w,flags){
   listenTarget(element(p,n),slot,op,read(v,w),eventOptions(flags));
  },
  listen_media(handle,slot,operation,p,n){
   const target=mediaTarget(handle,p,n);
   listenTarget(target,slot,operation,"change");
   media.set(handle,target);
  },
  declare_media(handle,p,n){media.set(handle,mediaTarget(handle,p,n));},
  media_matches(handle){
   const target=media.get(handle);
   if(!target)throw new ReferenceError("Native media handle is not registered");
   return Number(target.matches);
  },
  listen_global(scope,slot,op,v,w){
   listenTarget(globalEventTarget(scope),slot,op,read(v,w));
  },
  listen_global_options(scope,slot,op,v,w,flags){
   listenTarget(globalEventTarget(scope),slot,op,read(v,w),eventOptions(flags));
  },
  keyboard_length:which=>eventKey(which).length,
  keyboard_unit(which,index){
   if(index<0)throw new RangeError("Invalid native keyboard index");
   return eventKey(which).charCodeAt(index)||0;
  },
  event_effect(operation){
   if(!currentEvent)return;
   if(operation===0)currentEvent.stopPropagation();
   else if(operation===1)currentEvent.preventDefault();
   else if(operation===2)currentEvent.currentTarget.setPointerCapture(currentEvent.pointerId);
   else throw new RangeError("Invalid native DOM event effect");
  },
  stage_text(channel,op,p,n){
   if(!staged||channel<0||channel>1023||(op!==0&&op!==1))throw new RangeError("Invalid native document text stage");
   const text=read(p,n),previous=op?(staged.get(channel)??""):"";
   if(previous.length+text.length>16384)throw new RangeError("Native document text stage is too large");
   staged.set(channel,previous+text);
  },
  stage_integer(channel,value){
   if(!staged||channel<0||channel>1023)throw new RangeError("Invalid native document integer stage");
   const previous=staged.get(channel)??"",text=String(value);
   if(previous.length+text.length>16384)throw new RangeError("Native document text stage is too large");
   staged.set(channel,previous+text);
  },
  present_text(channel,op,p,n){
   if(!staged||channel<0||channel>1023||(op!==0&&op!==1))throw new RangeError("Invalid native document text presentation");
   if(!staged.has(channel))return;
   const node=element(p,n),text=staged.get(channel);
   if(op)node.setAttribute("aria-label",text);else if(node.textContent!==text)node.textContent=text;
  },
  broadcast_pairs(name,detail,first,count){
   if(!staged||count<0||count>32||first<0||first+2*count>1024||
     !staged.get(name)||!staged.has(detail))throw new RangeError("Invalid native document signal");
   const rows=Array.from({length:count},(_,i)=>[staged.get(first+i*2),staged.get(first+i*2+1)]);
   if(rows.some(([key,value])=>!key||value===undefined)||new Set(rows.map(([key])=>key)).size!==count)
    throw new RangeError("Invalid native document signal fields");
   const realm=document.defaultView;
   if(realm.parent!==realm)realm.parent.postMessage(Object.fromEntries(rows),realm.location.origin);
   realm.dispatchEvent(new realm.CustomEvent(staged.get(name),{detail:staged.get(detail)}));
  },
  select_node(p,n){
   if(!selection||selection.node)throw new Error("Invalid native document node selection");
   selection.node=element(p,n);
  },
  focus_matches(mode,p,n){
   if(!focusNode)return 0;
   const selector=read(p,n);
   if(mode===0)return Number(Boolean(focusNode.matches(selector)));
   if(mode===1)return Number(Boolean(focusNode.closest(selector)));
   if(mode===2)return Number(focusNode===document.getElementById(selector));
   throw new RangeError("Invalid native DOM match");
  },
  title:(p,n)=>{document.title=read(p,n);},
  text(p,n,v,w){
   const node=element(p,n),value=read(v,w);
   if(node.textContent!==value)node.textContent=value;
  },
  text_slice(p,n,v,w,offset){
   if(offset<0||offset>16384)throw new RangeError("Invalid native text slice offset");
   const node=element(p,n),value=read(v+offset,w);
   if(node.textContent!==value)node.textContent=value;
  },
  has_attribute:(p,n,k,l)=>Number(element(p,n).hasAttribute(safeKey(k,l))),
  erase_attribute:(p,n,k,l)=>element(p,n).removeAttribute(safeKey(k,l)),
  set_attribute:(p,n,k,l,v,w)=>element(p,n).setAttribute(safeKey(k,l),read(v,w)),
  aria(p,n,k,l,v,w){
   const key=read(k,l);
   if(!/^[a-z][a-z-]*$/.test(key))throw new RangeError("Invalid ARIA name");
   element(p,n).setAttribute("aria-"+key,read(v,w));
  },
  hidden:(p,n,enabled)=>{element(p,n).hidden=Boolean(enabled);},
  disabled:(p,n,enabled)=>{element(p,n).disabled=Boolean(enabled);},
  class_toggle:(p,n,v,w,enabled)=>element(p,n).classList.toggle(read(v,w),Boolean(enabled)),
  style_rotation(p,n,angle,unit){
   if(unit!==0&&unit!==1)throw new RangeError("Invalid rotation unit");
   element(p,n).style.transform="rotate("+String(angle)+(unit?"deg)":"rad)");
  },
  style_keyword(p,n,v,w,k,m){
   const style=element(p,n).style,name=read(v,w),value=read(k,m);
   if(!/^[a-z][a-z-]*$/.test(name)||!/^(?:auto|none|normal|inherit|initial|unset)?$/.test(value))
    throw new RangeError("Invalid native document style keyword");
   if(style.getPropertyValue(name)!==value){
    if(value)style.setProperty(name,value);else style.removeProperty(name);
   }
  },
  style_number(p,n,v,w,value,unit){
   const style=element(p,n).style,name=read(v,w);
   if(!/^[a-z][a-z-]*$/.test(name)||!Number.isFinite(value)||(unit!==0&&unit!==1&&unit!==2))
    throw new RangeError("Invalid native document style number");
   const css=String(value)+["","%","px"][unit];
   if(style.getPropertyValue(name)!==css)style.setProperty(name,css);
  },
  write_root_data:(p,n,v,w)=>root.setAttribute(attribute(p,n),read(v,w)),
  erase_root_data:(p,n)=>root.removeAttribute(attribute(p,n)),
  has_text:(p,n)=>Number(Boolean(element(p,n).textContent)),
  root_data_equals:(p,n,v,w)=>Number(root.getAttribute(attribute(p,n))===read(v,w)),
 }}};
}
// Wasm declares names, not origins. The packaged document supplies
// immutable relative resource URLs; this port performs only the lookup.
export function nativeResourcePort(){
 let memory,observed=null,reading=false;
 function getName(produce,...args){
  if(typeof produce!=="function")throw new TypeError("Native name producer unavailable");
  if(reading)throw new Error("Nested native name production");
  reading=true;
  try{
   produce(...args);
   if(observed===null)throw new ReferenceError("Native name not supplied");
   return observed;
  }finally{observed=null;reading=false;}
 }
 const decoder=new TextDecoder("utf-8",{fatal:true});
 return {
  attach(value){memory=value;},
  imports:{native_boot_resource:{resource_name(p,n){
   if(!reading||!memory||n<1||n>512||observed!==null)throw new RangeError("Invalid native resource name");
   observed=decoder.decode(new Uint8Array(memory.buffer,p,n));
  }}},
  resolve(resources,base,produce,...args){
   const name=getName(produce,...args);
   if(!Object.hasOwn(resources,name))throw new ReferenceError("Unknown native resource");
   const path=resources[name];
   if(typeof path!=="string"||!/^\.\/[a-z0-9][a-z0-9_.-]*\/?$/i.test(path))throw new TypeError("Invalid native resource path");
   return new URL(path,base);
  },
  name:getName
 };
}
export function assignNativeSources(handles,plan,resolve){
 const count=plan(-1);
 if(!Number.isInteger(count)||count<0||count>256)throw new RangeError("Invalid native source plan");
 for(let index=0;index<count;index++){
  const record=plan(index),handle=handles[record&255];
  if(!Number.isInteger(record)||record<0||record>0xffff||!handle)throw new RangeError("Invalid native source record");
  handle.src=resolve(record>>>8).href;
 }
}
const bootResources=new WeakMap();
export async function nativeFetchResourcePhase(plan,resolve,fetchResource){
 const count=plan(-1);
 if(!Number.isSafeInteger(count)||count<0)throw new RangeError("Invalid native resource phase length");
 const ordinals=Array.from({length:count},(_,i)=>plan(i));
 for(const id of ordinals){
  if(!Number.isSafeInteger(id)||id< -1)throw new RangeError("Invalid native resource slot");
 }
 return Promise.all(ordinals.map(id=>id===-1?null:fetchResource(resolve(id))));
}
export async function nativeFetchResources(plan,resolve,fetchResource,diagnostic){
 const count=plan(-1);
 if(!Number.isSafeInteger(count)||count<0)throw new RangeError("Invalid native resource phase length");
 const slots=new Set();
 for(let index=0;index<count;index++){
  const id=plan(index);
  if(!Number.isSafeInteger(id)||id< -1||slots.has(id))throw new RangeError("Invalid native resource slot");
  if(id>=0)slots.add(id);
 }
 const values=new Map(await Promise.all(Array.from(slots,async id=>[id,await fetchResource(resolve(id))])));
 const checked=id=>{
  const value=values.get(id);
  if(!value?.ok)throw Error(diagnostic(id));
  return value;
 };
 return {has:id=>values.has(id),checked,bytes:id=>checked(id).arrayBuffer(),
  module:async id=>WebAssembly.compile(await checked(id).arrayBuffer())};
}
export function nativeBootFetchResources(document,route,phase,diagnostic,fetchResource=fetch){
 const state=bootResources.get(document);
 if(!state)throw new Error("Native boot resources unavailable");
 return nativeFetchResources(index=>state.wasm.opening_download_slot(route,phase,index),
  slot=>nativeBootResource(document,slot),fetchResource,slot=>diagnostic(state.wasm.opening_fetch_diagnostic(slot)));
}
export function nativeBootNode(document,slot){
 const state=bootResources.get(document);
 if(!state)throw new Error("Native boot document unavailable");
 const names=state.names;
 if(!names.has(slot))names.set(slot,state.port.name(state.wasm.opening_document_node,slot));
 return document.getElementById(names.get(slot));
}
export function nativeGraphicsSurface(canvas,name,descriptor){
 const count=kind=>{
  const result=descriptor(kind,-1,0);
  if(!Number.isSafeInteger(result)||result<0||result>64)
   throw new RangeError("Invalid graphics description length");
  return result;
 };
 const contextName=name(0,0),options=Object.create(null);
 for(let i=0,n=count(1);i<n;i++){
  const key=name(1,i),flag=descriptor(1,i,0);
  if((flag!==0&&flag!==1)||Object.hasOwn(options,key))
   throw new RangeError("Invalid graphics context option");
  options[key]=Boolean(flag);
 }
 const extNames=Array.from({length:count(3)},(_,i)=>name(3,i));
 const probes=Array.from({length:count(2)},(_,i)=>{
  const provider=descriptor(2,i,0);
  if(!Number.isInteger(provider)||provider< -1||provider>=extNames.length)
   throw new RangeError("Invalid graphics capability provider");
  return [name(2,i),provider];
 });
 const context=canvas.getContext(contextName,options);
 const extensions=context?extNames.map(key=>context.getExtension(key)):[];
 const capabilities=probes.map(([key,provider])=>{
  const source=provider===-1?context:extensions[provider];
  return source?context.getParameter(source[key]):null;
 });
 return {context,capabilities,extensions:extensions.map(Boolean)};
}
export function nativeBootGraphicsSurface(document,canvas){
 const state=bootResources.get(document);
 if(!state)throw new Error("Native boot graphics surface unavailable");
 return nativeGraphicsSurface(canvas,(...args)=>state.port.name(state.wasm.opening_graphics_name,...args),
  state.wasm.opening_graphics_descriptor);
}
export function nativeBootResource(document,slot){
 const state=bootResources.get(document);
 if(!state)throw new Error("Native boot resources unavailable");
 const url=state.port.resolve(state.resources,document.baseURI,state.wasm.opening_asset_name,slot);
 const version=state.wasm.opening_resource_version(slot);
 if(version!==0)url.searchParams.set("v",String(version));
 return url;
}
export function nativeWasmInterlinks(module,links,producers){
 const native=Object.create(null),requirements=WebAssembly.Module.imports(module);
 for(const [namespace,provider] of links){
  if(typeof namespace!=="string"||Object.hasOwn(native,namespace))
   throw new RangeError("Invalid native module link namespace");
  if(!Number.isInteger(provider)||provider<0||!producers.has(provider))throw new ReferenceError("Native module link provider unavailable");
  const group=requirements.filter(entry=>entry.module===namespace);
  if(!group.length)throw new WebAssembly.LinkError("Native module link namespace is unused");
  const exports=producers.get(provider),result=Object.create(null);
  for(const {name,kind} of group){
   const value=Object.hasOwn(exports,name)?exports[name]:undefined;
   if(kind!=="function"||typeof value!=="function")throw new WebAssembly.LinkError("Native linked export unavailable");
   result[name]=value;
  }
  native[namespace]=result;
 }
 return native;
}
// Instantiation and exact initialization transport. Producers declare both
// the export name and its accepted native result independently of the module.
export async function nativeWasmModule(source,imports,initializer,attach=()=>{}){
 const {name,requireZero,delayed}=initializer;
 if(typeof name!=="string"||!name||typeof requireZero!=="boolean"||typeof delayed!=="boolean")
  throw new TypeError("Invalid native module initializer");
 const module=source instanceof WebAssembly.Module?source:await WebAssembly.compile(source);
 const declared=WebAssembly.Module.exports(module).find(item=>item.name===name);
 if(declared?.kind!=="function")throw new WebAssembly.LinkError("Native module initializer unavailable");
 const {exports}=await WebAssembly.instantiate(module,imports);
 attach(exports);
 let state=0;
 function initialize(){
  if(state!==0)throw new Error("Native module initializer was already invoked");
  state=1;
  const result=exports[name]();
  if(requireZero&&result!==0)throw new Error("Native module initialization failed");
  state=2;
 }
 if(!delayed)initialize();
 return {exports,initialize};
}
export async function nativeBootModule(document,source,consumer,producers,imports,attach=()=>{}){
 const state=bootResources.get(document);
 if(!state)throw new Error("Native module initialization plan unavailable");
 const mode=state.wasm.opening_module_initializer(consumer);
 if(!Number.isInteger(mode)||mode<0||mode>2)throw new RangeError("Native module initialization mode unavailable");
 const name=state.port.name(state.wasm.opening_module_entry,consumer);
 const module=source instanceof WebAssembly.Module?source:await WebAssembly.compile(source);
 const dependencies=nativeBootInterlinks(document,module,consumer,producers);
 if(Object.keys(dependencies).some(key=>Object.hasOwn(imports,key)))
  throw new WebAssembly.LinkError("Native and producer module namespaces overlap");
 return nativeWasmModule(module,{...imports,...dependencies},{name,requireZero:mode===1,delayed:mode===2},attach);
}
export function nativeMemoryRecords(descriptors,consume){
 const imports=Object.create(null),retained=new Map();
 let memory;
 descriptors.forEach(([name,kind,extent,stable],id)=>{
  if(typeof name!=="string"||!name||Object.hasOwn(imports,name)||
     !Number.isSafeInteger(extent)||extent< -1||extent>(1<<24)||
     (stable!==0&&stable!==1)||(stable===1&&extent<0))
   throw new RangeError("Invalid native memory record descriptor");
  const Type=kind===0?Float32Array:kind===1?Float64Array:null;
  if(!Type)throw new RangeError("Unknown native memory record type");
  const snapshot=stable===1?new Type(extent):null;
  if(snapshot)retained.set(id,snapshot);
  let source=null;
  imports[name]=(pointer,length)=>{
   if(!memory||!Number.isSafeInteger(pointer)||pointer<0||!Number.isSafeInteger(length)||length<0||
      (extent>=0&&length!==extent))throw new RangeError("Invalid native memory record");
   const buffer=memory.buffer;
   if(!source||source.buffer!==buffer||source.byteOffset!==pointer||source.length!==length)
    source=new Type(buffer,pointer,length);
   if(snapshot){snapshot.set(source);consume(id,snapshot);}
   else consume(id,source.slice());
  };
 });
 return {imports,attach(value){if(!(value instanceof WebAssembly.Memory))throw new TypeError("Native memory unavailable");memory=value;},
  retained(id){const value=retained.get(id);if(!value)throw new ReferenceError("Native memory record is not retained");return value;}};
}
export function nativeBootMemoryRecords(document,consume){
 const state=bootResources.get(document);
 if(!state)throw new Error("Native boot resources unavailable");
 const describe=state.wasm.opening_record_descriptor;
 const count=describe(-1,0);
 if(!Number.isInteger(count)||count<0||count>256)throw new RangeError("Invalid native memory record count");
 const records=nativeMemoryRecords(Array.from({length:count},(_,index)=>[
  state.port.name(state.wasm.opening_record_name,index),describe(index,0),describe(index,1),describe(index,2)
 ]),consume);
 return Object.assign(records,{view(record,index){
  const row=records.retained(record),window=state.wasm.opening_record_window;
  const first=window(record,index,0),extent=window(record,index,1);
  if(!Number.isSafeInteger(first)||first<0||!Number.isSafeInteger(extent)||extent<0||first+extent>row.length)
   throw new RangeError("Invalid native memory record window");
  return row.subarray(first,first+extent);
 }});
}
export function nativeBootInterlinks(document,module,consumer,producers){
 const state=bootResources.get(document);
 if(!state)throw new Error("Native boot module links unavailable");
 const count=state.wasm.native_module_link_provider(consumer,-1);
 const namespaces=new Set(WebAssembly.Module.imports(module).map(entry=>entry.module));
 if(!Number.isInteger(count)||count<0||count>namespaces.size)throw new RangeError("Invalid native module link count");
 const links=Array.from({length:count},(_,index)=>[
  state.port.name(state.wasm.native_module_link_namespace,consumer,index),
  state.wasm.native_module_link_provider(consumer,index)
 ]);
 return nativeWasmInterlinks(module,links,producers);
}
export function renderNativeBootText(document,text,render,...args){
 const boot=bootResources.get(document);
 if(!boot)return;
 return boot.dom.renderProvidedText(text,render,...args);
}
export function registerNativeBootEvents(document,consume,produce,...args){
 const boot=bootResources.get(document);
 if(!boot)throw new Error("Native boot event port unavailable");
 return boot.dom.registerEvents(consume,produce,...args);
}
// Source pairs come from a producer; compilation remains a native operation
// and is performed only when the binding's consumer requests the pipeline.
export function nativeProgramRecipes(groups,describe){
 const count=describe(-1,0);
 if(!Number.isSafeInteger(count)||count<1||count>256)throw new RangeError("Invalid native program recipe count");
 const sources=Array.from({length:count},(_,slot)=>{
  const row=[0,1,2,3].map(lane=>describe(slot,lane));
  if(row.some(x=>!Number.isSafeInteger(x)||x<0))throw new RangeError("Invalid native shader source receipt");
  const vertex=groups.get(row[0])?.get(row[1]),fragment=groups.get(row[2])?.get(row[3]);
  if(typeof vertex!=="string"||!vertex||typeof fragment!=="string"||!fragment)
   throw new ReferenceError("Native shader program source unavailable");
  return Object.freeze([vertex,fragment]);
 });
 function sourcePair(slot){
  if(!Number.isSafeInteger(slot)||slot<0||slot>=sources.length)throw new RangeError("Native shader program is not declared");
  return sources[slot];
 }
 return {sources:sourcePair,create:(slot,compile)=>compile(...sourcePair(slot))};
}
export function composeNativeBootShaderSources(document,resources,packets,produce,...args){
 const state=bootResources.get(document);
 if(!state)throw new Error("Native boot shader sources unavailable");
 return state.shader.produce(resources,packets,produce,...args);
}
const bootInstances=new WeakMap();
export const nativeBootExports=document=>bootInstances.get(document);
export async function nativeBoot(document,page,load,search){
 const query=nativeUrlQuery(search),dom=nativeDocument(document),port=nativeResourcePort(),shader=nativeShaderSourcePort();
 let wasm;
 try{
  const bytes=Uint8Array.from(atob(page.dataset.wosyShell),c=>c.charCodeAt(0));
  const {instance}=await WebAssembly.instantiate(bytes,{...query.imports,...dom.imports,...port.imports,...shader.imports});
  wasm=instance.exports;
  query.attach(wasm.memory);dom.attach(wasm.memory);port.attach(wasm.memory);shader.attach(wasm.memory);
  const resources=JSON.parse(page.dataset.wosyAssets??"null");
  if(!resources||typeof resources!=="object"||Array.isArray(resources))throw new TypeError("Native resource table is unavailable");
  if(wasm.main()!==0)throw new Error("Native module initialization failed");
  wasm.browser_boot_ready();
  bootResources.set(document,{port,dom,wasm,resources,shader,names:new Map()});
  bootInstances.set(document,wasm);
 }catch{
  document.documentElement.setAttribute("data-wosy-native-loader","failed");
  return;
 }
 try{await load();}
 catch{wasm.browser_boot_load_failed();}
}
const bootNode=typeof document==="object"?document.querySelector("script[data-wosy-shell][data-wosy-host]"):null;
if(bootNode)void nativeBoot(document,bootNode,()=>import(new URL(bootNode.dataset.wosyHost,document.baseURI).href),location.search);

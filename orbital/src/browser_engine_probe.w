%%start
io=namespace orbital "browser_device.w";
modules=namespace orbital "browser_wasm.w";
geometry=namespace orbital "single_browser_mesh.w";
batches=namespace orbital "single_browser_station_batches.w";
input=namespace orbital "browser_event_facts.w";
gloves=namespace orbital "single_browser_pressurized_gloves.w";
std=namespace std "bootstrap.w";
wasi=extern wasm "wasi_snapshot_preview1" { unit(i32) proc_exit; };
i32 stage=0;
bool defer_world=false;
i32() prepared_exports=fn{if(stage==4||(stage==2&&defer_world)){engine}else{0}};
i32() engine_exports=fn{engine};
i32 engine=0;
i32 device=0;
i32 native_memory=0;
i32[2] subscriptions=[0,0];
f64 clock=0.0;
i32[11] counts=[0,0,0,0,0,0,0,0,0,0,0];
std.utf8[10] events=["avatar_rig","indexed","hands","frame","visual","earth_tiles","entry_shell","hud_view","sky_art","material_art"];
std.utf8[10] receivers=["probe_rig","probe_indexed","probe_hands","probe_frame","probe_visual","probe_tiles","probe_entry_data","probe_hud","probe_sky","probe_material"];
unit(u64,i32,i32) accept=fn(kind,address,length){
 if(address<0||length<0){stage=-1;}
 else{if(length>0){counts[kind]=counts[kind]+1;};};
};
unit(i32,i32) probe_rig=fn(address,count){accept(0,address,count);};
unit(i32,i32,i32,i32,i32,i32,i32) probe_indexed=fn(vertices,words,indices,count,kind,base,start){
 if(vertices<0||words<0||words%8!=0||indices<0||count<0||count%3!=0||kind<0||kind>8||base<0||start<0){stage=-1;}
 else{
  accept(1,indices,count);
  if(device>1&&count>0&&words>0){
   geometry.MeshReceipt row={.vertices=vertices;.words=words;.elements=indices;.indices=count;.base=base;.start=start;};
   i32 accepted=batches.receive(device,native_memory,kind,row);
   if(accepted==1){counts[10]=counts[10]+1;}
   else{stage=-1;};
  };
 };
};
unit(i32,i32) probe_hands=fn(address,count){
 accept(2,address,count);
 if(device>1&&gloves.upload(device,native_memory,address,count)!=1){stage=-1;};
};
unit(i32,i32) probe_frame=fn(address,count){accept(3,address,count);};
i32 view_word_count=0;
i32() view_words=fn{view_word_count};
unit(i32,i32) probe_visual=fn(address,count){
 if(native_memory<=1||address<0||(address&7)!=0||count!=64){view_word_count=0;stage=-1;}else{
  i32 backing=io.get(native_memory,"buffer");i32 size=io.get(backing,"byteLength");
  f64 length=io.numeric(size);io.release(size);io.release(backing);
  if(core.sint_to_float<f64>(address)+512.0>length){view_word_count=0;stage=-1;}
  else{view_word_count=count;accept(4,address,count);};
 };
};
unit(i32,i32) probe_tiles=fn(address,count){accept(5,address,count);};
unit(i32,i32) probe_entry_data=fn(address,count){accept(6,address,count);};
i32 last_hud_words=0;
i32() hud_words=fn{last_hud_words};
unit(i32,i32) probe_hud=fn(address,count){
 accept(7,address,count);
 if(address>=0&&count>0){last_hud_words=count;};
};
unit(i32,i32) probe_sky=fn(address,count){accept(8,address,count);};
unit(i32,i32) probe_material=fn(address,count){accept(9,address,count);};
unit(i32) probe_exit=fn(code){stage=-1;wasi.proc_exit(code);};
bool(i32,i32,u64) install_receivers=fn(target,self,lane){
 if(lane==10){true}else{
  modules.export_install(target,events[lane],self,receivers[lane])&&install_receivers(target,self,lane+1)
 }
};
unit(i32) bind_engine=fn(module){
 i32 self=io.root(18);
 i32 imports=modules.import_object();
 i32 receiver=modules.import_object();i32 exits=modules.import_object();
 bool linked=install_receivers(receiver,self,0)&&
  modules.export_install(exits,"proc_exit",self,"probe_exit")&&
  modules.namespace_install(imports,"orbital",receiver)&&
  modules.namespace_install(imports,"wasi_snapshot_preview1",exits);
 if(!linked){stage=-1;}else{
  i32 transaction=modules.instantiate(module,imports);
  io.settle(transaction,4,91);
  io.release(transaction);
 };
 io.release(exits);io.release(receiver);io.release(imports);io.release(self);
};
i32(i32) desktop_slot=fn(event){
 u8[16] code=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
 i32 length=input.utf8_fact(event,"code",&!code);
 if(length==4&&code[0]==75&&code[1]==101&&code[2]==121){
  if(code[3]==65){0}else{if(code[3]==68){2}else{if(code[3]==87){4}else{
   if(code[3]==83){6}else{if(code[3]==69){12}else{if(code[3]==81){13}else{-1}}}}}}
 }else{if(length>=7&&code[0]==65&&code[1]==114&&code[2]==114&&code[3]==111&&code[4]==119){
  if(length==9&&code[5]==76&&code[6]==101&&code[7]==102&&code[8]==116){1}else{
   if(length==10&&code[5]==82&&code[6]==105&&code[7]==103&&code[8]==104&&code[9]==116){3}else{
    if(length==7&&code[5]==85&&code[6]==112){5}else{
     if(length==9&&code[5]==68&&code[6]==111&&code[7]==119&&code[8]==110){7}else{-1}
    }
   }
  }
 }else{if(length>=9&&code[0]==83&&code[1]==104&&code[2]==105&&code[3]==102&&code[4]==116){
  if(length==9&&code[5]==76&&code[6]==101&&code[7]==102&&code[8]==116){10}else{
   if(length==10&&code[5]==82&&code[6]==105&&code[7]==103&&code[8]==104&&code[9]==116){11}else{-1}
  }
 }else{-1}}}
};
bool(i32) editing=fn(event){
 i32 target=io.get(event,"target");
 if(target<=1){false}else{
  i32 method=io.get(target,"closest");
  bool found=if(method<=1){false}else{
   i32 query=io.string("input,textarea,select,button,[contenteditable],dialog");
   i32 match=io.call1(target,"closest",io.handle(query));
   bool controls=match>1;io.release(match);io.release(query);controls
  };
  io.release(method);io.release(target);
  found
 }
};
unit(i32,i32) desktop_key=fn(event,held){
 i32 slot=desktop_slot(event);
 bool block=input.flag(event,"altKey")||input.flag(event,"ctrlKey")||input.flag(event,"metaKey")||editing(event);
 if(slot>=0&&(!block||held==0)){
  bool repeated=input.flag(event,"repeat");
  if(held!=0){input.consume(event);};
  if(slot<12){
   if(!repeated||held==0){
    io.release(io.call2(engine,"input_key",io.scalar(core.sint_to_float<f64>(slot)),io.scalar(core.sint_to_float<f64>(held))));
   };
  }else{if(held!=0&&!repeated){if(slot==13){undock();}else{io.release(io.call0(engine,"context_action"));};};};
 };
};
unit(i32,i32) browser_event=fn(event,value){
 if(stage==2){
  if(event==70){desktop_key(value,1);};
  if(event==71){desktop_key(value,0);};
 };
 if(stage==1){
  if(event==91){stage=-1;}
  else{if(event==1){
   i32 ok=io.get(value,"ok");bool accepted=io.numeric(ok)!=0.0;io.release(ok);
   if(!accepted){stage=-1;}else{
    i32 body=io.call0(value,"arrayBuffer");io.settle(body,2,91);io.release(body);
   };
  }else{if(event==2){
   i32 module=modules.compile(value);io.settle(module,3,91);io.release(module);
  }else{if(event==3){bind_engine(value);}
  else{if(event==4){
   engine=modules.exports(value);
   native_memory=io.get(engine,"memory");
   if(defer_world){stage=4;}else{
   i32 doc=io.root(0);
   if(doc>1){
    i32 listen_method=io.get(doc,"addEventListener");
    if(listen_method>1){
      subscriptions=[io.listen(doc,"keydown",70),io.listen(doc,"keyup",71)];
    };
    io.release(listen_method);
   };
   io.release(doc);
   io.release(io.call0(engine,"_start"));
   io.release(io.call1(engine,"select_deck",io.scalar(1.0)));
   io.release(io.call4(engine,"tick",io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));
   if(stage==1){stage=2;};
   };
  };};};};};
 };
};
unit(i32) use_device=fn(context){
 if(stage==0&&context>1){
  device=io.retain(context);
  batches.setup(device);gloves.start(device);
 };
};
unit() browser_start=fn{
 if(stage==0){
  if(device<=1){
   i32 document=io.root(0);
   i32 id=io.string("view");i32 canvas=io.call1(document,"getElementById",io.handle(id));io.release(id);
   if(canvas>1){
    i32 backend=io.string("webgl2");i32 context=io.call1(canvas,"getContext",io.handle(backend));
    use_device(context);io.release(context);io.release(backend);
   };
   io.release(canvas);io.release(document);
  };
  if(device<=1){stage=-1;}else{
   stage=1;
   i32 fetch=io.root(16);i32 asset=io.string("./orbital-engine.wasm");
   i32 receipt=io.invoke1(fetch,io.handle(asset));
   io.settle(receipt,1,91);
   io.release(asset);io.release(receipt);io.release(fetch);
  };
 };
};
i32(i32) preload=fn(url){
 if(stage!=0||url<=1){0}else{
  defer_world=true;stage=1;
  i32 fetch=io.root(16);i32 receipt=io.invoke1(fetch,io.handle(url));
  io.settle(receipt,1,91);io.release(receipt);io.release(fetch);1
 }
};
i32(i32) activate_prepared=fn(context){
 if(stage!=4||!defer_world||context<=1||engine<=1||native_memory<=1){0}else{
  device=io.retain(context);
  batches.setup(device);gloves.start(device);
  io.release(io.call0(engine,"_start"));
  if(stage!=4){0}else{stage=2;1}
 }
};
i32() engine_status=fn{stage};
i32(u64) engine_count=fn(what){if(what<11){counts[what]}else{0}};
f64(f64) engine_state=fn(lane){
 if(stage!=2){0.0}else{
  i32 result=io.call1(engine,"flight_record_value",io.scalar(lane));
  f64 value=io.numeric(result);io.release(result);value
 }
};
unit(bool) draw_stock=fn(glove_landmark){
 if(stage==2&&device>1){batches.draw_all(device);if(glove_landmark){gloves.draw(device);};};
};
unit(f64,f64,f64) raster_plan=fn(width,height,ratio){
 if(stage==2){io.release(io.call4(engine,"quality_plan",io.scalar(width),io.scalar(height),io.scalar(ratio),io.scalar(1.0)));};
};
f64(f64) raster_value=fn(lane){
 if(stage!=2){0.0}else{
  i32 result=io.call1(engine,"quality_raster_value",io.scalar(lane));
  f64 value=io.numeric(result);io.release(result);value
 }
};
unit(f64,f64,f64) project_camera=fn(width,height,alpha){
 if(stage==2&&width>0.0&&height>0.0){
  io.release(io.call4(engine,"project_viewport",io.scalar(alpha),io.scalar(width),io.scalar(height),io.scalar(0.0)));
 };
};
f64(f64) camera_field=fn(lane){
 if(stage!=2){0.0}else{
  i32 result=io.call1(engine,"visual_record_value",io.scalar(lane));
  f64 value=io.numeric(result);io.release(result);value
 }
};
f64() kit=fn{
 if(stage!=2){0.0}else{
  i32 receipt=io.call0(engine,"kit_status");f64 result=io.numeric(receipt);io.release(receipt);result
 }
};
unit() observe_hud=fn{if(stage==2){io.release(io.call0(engine,"hud_view"));};};
f64(f64) flight_metric=fn(lane){
 if(stage!=2){0.0}else{
  i32 result=io.call1(engine,"hud_record_value",io.scalar(lane));
  f64 value=io.numeric(result);io.release(result);value
 }
};
unit() relay_renderer_live=fn{
 if(stage==2){io.release(io.call1(engine,"relay_render_ready",io.scalar(1.0)));};
};
f64(f64) relay_debris=fn(lane){
 if(stage!=2){0.0}else{
  i32 receipt=io.call1(engine,"debris_pose",io.scalar(lane));
  f64 result=io.numeric(receipt);io.release(receipt);result
 }
};
bool() relay_interact=fn{
 if(stage!=2){false}else{
  i32 receipt=io.call0(engine,"interface_actions");
  i32 available=core.float_to_sint_trunc<i32>(io.numeric(receipt));io.release(receipt);
  (available&16)!=0
 }
};
bool() docked=fn{
 if(stage!=2){false}else{
  i32 attached=io.call1(engine,"network_route",io.scalar(2.0));
  bool engaged=io.numeric(attached)>0.0;io.release(attached);engaged
 }
};
unit() undock=fn{if(docked()){io.release(io.call0(engine,"network_release"));};};
f64() cargo_cue=fn{
 if(stage!=2){0.0}else{
  i32 cue=io.call1(engine,"cargo_guidance",io.scalar(4.0));
  f64 result=io.numeric(cue);io.release(cue);result
 }
};
f64(f64) network_metric=fn(lane){
 if(stage!=2){0.0}else{
  i32 result=io.call1(engine,"network_status",io.scalar(lane));
  f64 value=io.numeric(result);io.release(result);value
 }
};
f64(f64,f64) lens=fn(command,pixels){
 if(stage!=2){1.0}else{
  i32 result=io.call2(engine,"interface_lens",io.scalar(command),io.scalar(pixels));
  f64 level=io.numeric(result);io.release(result);level
 }
};
unit(f64,f64) normal_mouse_look=fn(x,y){
 if(stage==2){io.release(io.call3(engine,"input_pointer",io.scalar(x),io.scalar(y),io.scalar(0.0)));};
};
unit(f64) action=fn(request){
 if(stage==2){io.release(io.call1(engine,"input_action",io.scalar(request)));};
};
unit() normal_context=fn{
 if(stage==2){io.release(io.call0(engine,"context_action"));};
};
unit(f64,f64) engine_key=fn(slot,held){
 if(stage==2){io.release(io.call2(engine,"input_key",io.scalar(slot),io.scalar(held)));};
};
unit(f64) engine_step=fn(millis){
 if(stage==2&&millis>0.0){
  clock=clock+millis;
  io.release(io.call3(engine,"frame_input_alpha",io.scalar(millis),io.scalar(1.0),io.scalar(clock)));
 };
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
text=namespace orbital "browser_cross_memory_text.w";
keyboard=namespace orbital "single_browser_opening_keyboard_facts.w";
pointer_facts=namespace orbital "single_browser_opening_pointer_facts.w";
types=extern wasm "browser" {i32(i32) kind;};
# OWNERSHIP: WOSY holds each listener and only exposes the event while its callback is running.
i32 reading=0;
i32 decoder=0;
i32 current_menu=0;
i32 dispatcher=0;
i32 group=0;
i32 receipt=0;
u64 used=0;
u64 group_start=0;
i32 proved_groups=0;
bool rejected=false;
i32[64] retained_target=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[64] retained_name=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[64] retained_callback=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[64] retained_options=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[64] retained_menu=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[64] retained_dispatcher=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[64] retained_group=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[64] retained_slot=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[64] retained_operation=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32(i32,i32,i32) begin=fn(menu,consumer,route){
 if(reading>1||menu<=1||consumer<=1||route<0||route>5||(proved_groups&(1<<route))!=0){0}else{
  i32 memory=io.get(menu,"memory");i32 entry=io.get(consumer,"opening_input_event");i32 codec=text.decoder();
  bool accepted=memory>1&&codec>1&&types.kind(entry)==9;
  io.release(entry);
  if(!accepted){io.release(codec);io.release(memory);0}
  else{reading=memory;decoder=codec;current_menu=io.retain(menu);dispatcher=io.retain(consumer);group=route;group_start=used;rejected=false;1}
 }
};
i32() finish=fn{
 if(reading<=1){0}else{
  bool complete=!rejected&&used>group_start;
  if(complete){proved_groups=proved_groups|(1<<group);}else{clear_lane(group_start);used=group_start;};
  io.release(reading);io.release(decoder);io.release(current_menu);io.release(dispatcher);
  reading=0;decoder=0;current_menu=0;dispatcher=0;group=0;group_start=0;
  if(complete){1}else{0}
 }
};
i32(i32,i32) read=fn(address,bytes){
 if(reading<=1||bytes<=0||bytes>256){0}else{text.read(decoder,reading,address,bytes)}
};
i32(i32) options=fn(bits){
 i32 item=wasm.import_object();
 io.set(item,"capture",if((bits&1)!=0){3}else{2});
 if((bits&2)!=0){io.set(item,"passive",2);};item
};
unit(i32,i32,i32,i32,i32) register=fn(target,name,slot,op,flags){
 if(reading>1&&!rejected){
  if(target<=1||name<=1||used>=64||slot<0||slot>1023||op<0||op>1023||flags<0||flags>3){
   rejected=true;
  }else{
   i32 callback=io.callback(600+core.int_trunc<i32>(used));i32 settings=options(flags);
   io.release(io.call3(target,"addEventListener",io.handle(name),io.handle(callback),io.handle(settings)));
   retained_target[used]=io.retain(target);retained_name[used]=io.retain(name);retained_callback[used]=callback;
   retained_options[used]=settings;retained_menu[used]=io.retain(current_menu);retained_dispatcher[used]=io.retain(dispatcher);
   retained_group[used]=group;retained_slot[used]=slot;retained_operation[used]=op;used=used+1;
  };
 };
};
unit(i32,i32,i32,i32,i32,i32,i32) local=fn(slot,op,p,n,event_at,event_len,flags){
 i32 key=read(p,n);i32 name=read(event_at,event_len);i32 document=io.root(0);
 i32 target=if(key>1){io.call1(document,"getElementById",io.handle(key))}else{0};
 register(target,name,slot,op,flags);
 io.release(target);io.release(document);io.release(name);io.release(key);
};
unit(i32,i32,i32,i32,i32,i32) global_options=fn(scope,slot,op,address,count,flags){
 i32 name=read(address,count);i32 target=if(scope==0){io.root(1)}else{if(scope==1){io.root(0)}else{0}};
 register(target,name,slot,op,flags);
 io.release(target);io.release(name);
};
unit(i32,i32,i32,i32,i32) global=fn(scope,slot,op,address,count){global_options(scope,slot,op,address,count,0);};
unit(i32,i32) event=fn(tag,value){
 if(tag>=600&&tag<664&&value>1&&receipt<=1){
  u64 lane=core.int_extend<u64>(tag-600);
  if(lane<used&&keyboard.begin(retained_menu[lane],value)==1){
   receipt=value;
   io.release(io.call4(retained_dispatcher[lane],"opening_input_event",
    io.scalar(core.sint_to_float<f64>(retained_group[lane])),io.scalar(core.sint_to_float<f64>(retained_slot[lane])),
    io.scalar(core.sint_to_float<f64>(retained_operation[lane])),io.scalar(core.sint_to_float<f64>(value))));
   receipt=0;keyboard.end();
  };
 };
};
bool(i32) owns_receipt=fn(owned_event){receipt>1&&owned_event==receipt};
i32() active_receipt=fn{receipt};
bool() registering=fn{reading>1};
f64(i32) event_number=fn(lane){pointer_facts.number(receipt,lane)};
i32(i32) event_pointer_type=fn(kind){pointer_facts.pointer_type(receipt,kind)};
unit(i32) effect=fn(op){
 if(receipt>1){
  if(op==0){io.release(io.call0(receipt,"stopPropagation"));}
  else{if(op==1){io.release(io.call0(receipt,"preventDefault"));}
  else{if(op==2){
   i32 target=io.get(receipt,"currentTarget");i32 pointer=io.get(receipt,"pointerId");
   i32 trusted=io.get(receipt,"isTrusted");i32 mode=io.get(receipt,"pointerType");
   i32 factory=io.root(25);i32 word=if(types.kind(mode)==3){io.construct1(factory,io.handle(mode))}else{0};
   i32 touch=io.string("touch");i32 found=if(word>1){io.call1(word,"indexOf",io.handle(touch))}else{0};
   if(trusted==3&&found>1&&io.numeric(found)==0.0&&io.utf8_length(mode)==5&&target>1&&types.kind(pointer)==2){
    io.release(io.call1(target,"setPointerCapture",io.handle(pointer)));
   };
   io.release(found);io.release(touch);io.release(word);io.release(factory);io.release(trusted);
   io.release(mode);io.release(pointer);io.release(target);
  };};};
 };
};
unit(u64) clear_lane=fn(lane){
 if(lane<used){
  io.release(io.call3(retained_target[lane],"removeEventListener",io.handle(retained_name[lane]),
   io.handle(retained_callback[lane]),io.handle(retained_options[lane])));
  io.release(retained_target[lane]);io.release(retained_name[lane]);io.release(retained_callback[lane]);
  io.release(retained_options[lane]);io.release(retained_menu[lane]);io.release(retained_dispatcher[lane]);
  clear_lane(lane+1);
 };
};
unit() clear=fn{clear_lane(0);used=0;proved_groups=0;};
bool() ready=fn{(proved_groups&53)==53};
bool() mission_ready=fn{(proved_groups&8)!=0};
bool(i32,i32) install_mission=fn(imports,owner){
 i32 document=io.get(imports,"native_document");
 bool linked=document>1&&wasm.export_install(document,"listen",owner,"opening_mission_listen")&&
  wasm.export_install(document,"listen_global",owner,"opening_menu_event_listen_global")&&
  wasm.export_install(document,"event_effect",owner,"opening_menu_event_effect");
 io.release(document);linked
};
bool(i32,i32) install=fn(target,owner){
 wasm.export_install(target,"listen_options",owner,"opening_menu_event_listen_options")&&
 wasm.export_install(target,"listen_global",owner,"opening_menu_event_listen_global")&&
 wasm.export_install(target,"listen_global_options",owner,"opening_menu_event_listen_global_options")&&
 wasm.export_install(target,"event_effect",owner,"opening_menu_event_effect")
};
%%end

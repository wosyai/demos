%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
text=namespace orbital "browser_cross_memory_text.w";
wasm=namespace orbital "browser_wasm.w";

# SOURCE: Event registration for the canonical opening selector. The caller
# SOURCE: supplies its actual WOSY handler for each declaration group.
# OWNERSHIP: The listener, its exact options and its source are kept together.
i32 memory=0;
i32 decoder=0;
i32 consumer=0;
bool rejected=false;
u64 used=0;
i32[96] targets=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[96] names=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[96] callbacks=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[96] options_by_lane=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[96] handlers=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[96] slots=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[96] operations=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32(i32) attach=fn(selector){
 if(selector<=1||memory>1){0}else{
  i32 view=io.get(selector,"memory");i32 codec=text.decoder();
  if(view<=1||codec<=1){io.release(codec);io.release(view);0}
  else{memory=view;decoder=codec;1}
 }
};
i32(i32) select_consumer=fn(current){
 if(current<=1||consumer>1){0}else{
  i32 handler=io.get(current,"opening_event");
  if(handler<=1){io.release(handler);0}else{io.release(handler);consumer=io.retain(current);rejected=false;1}
 }
};
i32() end_group=fn{
 if(consumer<=1){0}else{
  io.release(consumer);consumer=0;
  if(rejected){0}else{1}
 }
};
i32(i32,i32) read=fn(address,count){
 if(count<1||count>256){0}else{text.read(decoder,memory,address,count)}
};
i32(i32) make_options=fn(flags){
 if(flags==0){0}else{
  i32 facts=wasm.import_object();
  if((flags&1)!=0){io.set(facts,"passive",2);};
  if((flags&2)!=0){io.set(facts,"capture",3);};
  facts
 }
};
unit(i32,i32,i32,i32,i32) enroll=fn(target,name,slot,operation,flags){
 if(target<=1||name<=1||consumer<=1||slot<0||slot>1023||operation<0||operation>1023||flags<0||flags>3||used>=96){rejected=true;}else{
  i32 options=make_options(flags);i32 callback=io.callback(400+core.int_trunc<i32>(used));
  if(callback<=1){io.release(callback);io.release(options);rejected=true;}else{
   if(options>1){
    io.release(io.call3(target,"addEventListener",io.handle(name),io.handle(callback),io.handle(options)));
   }else{
    io.release(io.call2(target,"addEventListener",io.handle(name),io.handle(callback)));
   };
   targets[used]=io.retain(target);names[used]=io.retain(name);callbacks[used]=callback;options_by_lane[used]=options;
   handlers[used]=io.retain(consumer);slots[used]=slot;operations[used]=operation;
   used=used+1;
  };
 };
};
unit(i32,i32,i32,i32,i32,i32,i32) listen_options=fn(slot,operation,address,count,event_at,event_size,flags){
 i32 key=read(address,count);i32 name=read(event_at,event_size);
 i32 doc=io.root(0);
 i32 target=if(key>1){io.call1(doc,"getElementById",io.handle(key))}else{0};
 enroll(target,name,slot,operation,flags);
 io.release(target);io.release(doc);io.release(name);io.release(key);
};
unit(i32,i32,i32,i32,i32,i32) listen=fn(slot,operation,address,count,event_at,event_size){
 listen_options(slot,operation,address,count,event_at,event_size,0);
};
unit(i32,i32,i32,i32,i32,i32) listen_global_options=fn(scope,slot,operation,event_at,event_size,flags){
 i32 target=if(scope==0){io.root(1)}else{if(scope==1){io.root(0)}else{0}};
 i32 name=read(event_at,event_size);enroll(target,name,slot,operation,flags);
 io.release(name);io.release(target);
};
unit(i32,i32,i32,i32,i32) listen_media=fn(handle_id,slot,operation,query_at,query_size){
 if(handle_id<0||handle_id>2){rejected=true;}else{
  i32 query=read(query_at,query_size);i32 win=io.root(1);
  i32 method=io.get(win,"matchMedia");
  i32 target=if(query>1&&method>1){io.call1(win,"matchMedia",io.handle(query))}else{0};
  i32 change=io.string("change");enroll(target,change,slot,operation,0);
  io.release(change);io.release(target);io.release(method);io.release(win);io.release(query);
 };
};
unit(i32,i32) event=fn(tag,value){
 if(tag>=400&&tag<496){
  u64 lane=core.int_extend<u64>(tag-400);
  if(lane<used){
   io.release(io.call3(handlers[lane],"opening_event",io.scalar(core.sint_to_float<f64>(slots[lane])),
    io.scalar(core.sint_to_float<f64>(operations[lane])),io.scalar(core.sint_to_float<f64>(value))));
  };
 };
};
unit(u64) clear_lane=fn(lane){
 if(lane<used){
  if(options_by_lane[lane]>1){
   io.release(io.call3(targets[lane],"removeEventListener",io.handle(names[lane]),io.handle(callbacks[lane]),io.handle(options_by_lane[lane])));
  }else{
   io.release(io.call2(targets[lane],"removeEventListener",io.handle(names[lane]),io.handle(callbacks[lane])));
  };
  io.release(handlers[lane]);io.release(options_by_lane[lane]);io.release(callbacks[lane]);io.release(names[lane]);io.release(targets[lane]);
  clear_lane(lane+1);
 };
};
unit() clear=fn{
 clear_lane(0);used=0;
 io.release(consumer);consumer=0;rejected=false;
};
%%end

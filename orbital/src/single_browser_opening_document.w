%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
text=namespace orbital "browser_cross_memory_text.w";
wasm=namespace orbital "browser_wasm.w";

# SOURCE: Plain document effects from the canonical opening selector.
# OWNERSHIP: This port reads from the retained selector memory only; it
# OWNERSHIP: never receives browser memory addresses or evaluates HTML.
i32 memory=0;
i32 decoder=0;
i32[3] media=[0,0,0];
i32[1024] staged=[
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
];
i32(i32) attach=fn(owner){
 if(owner<=1||memory>1){0}else{
  i32 view=io.get(owner,"memory");
  if(view<=1){io.release(view);0}else{
   i32 codec=text.decoder();
   if(codec<=1){io.release(codec);io.release(view);0}else{memory=view;decoder=codec;1}
  }
 }
};
i32(i32,i32,i32) read=fn(address,count,bound){
 if(count<0||count>bound){0}else{text.read(decoder,memory,address,count)}
};
i32(i32,i32) element=fn(address,count){
 i32 key=read(address,count,256);
 i32 node=if(key>1){
  i32 document=io.root(0);
  i32 found=io.call1(document,"getElementById",io.handle(key));
  io.release(document);found
 }else{0};
 io.release(key);node
};
unit(i32,i32) title=fn(address,count){
 i32 value=read(address,count,16384);
 if(value>1){i32 doc=io.root(0);io.set(doc,"title",value);io.release(doc);};
 io.release(value);
};
unit(i32,i32,i32,i32) set_text=fn(target,size,address,count){
 i32 node=element(target,size);i32 value=read(address,count,16384);
 if(node>1&&value>1){io.set(node,"textContent",value);};
 io.release(value);io.release(node);
};
i32(i32,i32) has_text=fn(address,count){
 i32 node=element(address,count);
 i32 value=if(node>1){io.get(node,"textContent")}else{0};
 i32 exists=if(value>1&&io.utf8_length(value)>0){1}else{0};
 io.release(value);io.release(node);exists
};
unit(i32,i32,i32) declare_media=fn(slot,address,count){
 if(slot==1||slot==2){
  i32 query=read(address,count,256);
  if(query>1){
   i32 win=io.root(1);i32 method=io.get(win,"matchMedia");
   if(method>1){
    i32 value=io.call1(win,"matchMedia",io.handle(query));
    u64 lane=core.int_extend<u64>(slot);
    io.release(media[lane]);media[lane]=value;
   };
   io.release(method);io.release(win);
  };
  io.release(query);
 };
};
i32(i32) media_matches=fn(slot){
 if(slot!=1&&slot!=2){0}else{
  i32 row=media[core.int_extend<u64>(slot)];
  i32 matches=if(row>1){io.get(row,"matches")}else{0};
  i32 active=if(matches==3){1}else{0};io.release(matches);active
 }
};
i32(i32) box_string=fn(input){
 i32 class=io.root(25);i32 out=if(class>1&&input>1){io.construct1(class,io.handle(input))}else{0};
 io.release(class);out
};
bool(i32,i32,i32,bool) valid_attr=fn(box,lane,extent,aria){
 if(lane==extent){true}else{
  i32 raw=io.call1(box,"charCodeAt",io.scalar(core.sint_to_float<f64>(lane)));
  f64 code=io.numeric(raw);io.release(raw);
  ((code>=97.0&&code<=122.0)||(lane>0&&(code==45.0||(!aria&&code>=48.0&&code<=57.0))))&&valid_attr(box,lane+1,extent,aria)
 }
};
i32(i32,i32,bool) attribute=fn(address,count,aria){
 if(count<1||count>128){0}else{
  i32 key=read(address,count,128);i32 node=box_string(key);
  i32 size=if(node>1){io.get(node,"length")}else{0};
  bool valid=node>1&&io.numeric(size)==core.sint_to_float<f64>(count)&&valid_attr(node,0,count,aria);
  i32 prefix=if(valid){io.string(if(aria){"aria-"}else{"data-"})}else{0};
  i32 box=box_string(prefix);
  i32 joined=if(box>1){io.call1(box,"concat",io.handle(key))}else{0};
  io.release(box);io.release(prefix);io.release(size);io.release(node);io.release(key);joined
 }
};
i32() document_root=fn{
 i32 doc=io.root(0);i32 root=io.get(doc,"documentElement");io.release(doc);root
};
unit(i32,i32,i32,i32) write_data=fn(address,count,data,data_count){
 i32 key=attribute(address,count,false);i32 value=read(data,data_count,16384);
 if(key>1&&value>1){
  i32 root=document_root();
  if(root>1){io.release(io.call2(root,"setAttribute",io.handle(key),io.handle(value)));};io.release(root);
 };
 io.release(value);io.release(key);
};
unit(i32,i32) erase_data=fn(address,count){
 i32 key=attribute(address,count,false);
 if(key>1){
  i32 root=document_root();
  if(root>1){io.release(io.call1(root,"removeAttribute",io.handle(key)));};io.release(root);
 };
 io.release(key);
};
i32(i32,i32,i32,i32) data_equals=fn(address,count,data,data_count){
 i32 key=attribute(address,count,false);i32 value=read(data,data_count,16384);
 i32 root=document_root();
 i32 current=if(key>1&&root>1){io.call1(root,"getAttribute",io.handle(key))}else{0};
 i32 box=box_string(current);
 i32 index=if(box>1&&value>1){io.call1(box,"indexOf",io.handle(value))}else{0};
 bool matches=index>1&&io.numeric(index)==0.0&&current>1&&io.utf8_length(current)==data_count;
 io.release(index);io.release(box);io.release(current);io.release(root);io.release(value);io.release(key);
 if(matches){1}else{0}
};
unit(i32,i32,i32,i32,i32,i32) set_aria=fn(target,size,address,count,data,data_count){
 i32 node=element(target,size);
 i32 key=attribute(address,count,true);i32 value=read(data,data_count,16384);
 if(node>1&&key>1&&value>1){io.release(io.call2(node,"setAttribute",io.handle(key),io.handle(value)));};
 io.release(value);io.release(key);io.release(node);
};
unit(i32,i32,i32,i32) stage_text=fn(channel,op,address,count){
 if(channel>=0&&channel<1024&&(op==0||op==1)){
  u64 lane=core.int_extend<u64>(channel);
  i32 previous=staged[lane];
  i32 value=read(address,count,16384);
  i32 owned=if(value<=1){0}else{if(op==0||previous<=1){io.retain(value)}else{
   if(io.utf8_length(previous)+count>16384){0}else{
    i32 box=box_string(previous);
    i32 joined=if(box>1){io.call1(box,"concat",io.handle(value))}else{0};
    io.release(box);joined
   }
  }};
  io.release(previous);staged[lane]=owned;io.release(value);
 };
};
unit(i32,i32,i32,i32) present_text=fn(channel,op,address,count){
 if(channel>=0&&channel<1024&&(op==0||op==1)){
  i32 value=staged[core.int_extend<u64>(channel)];
  if(value>1){
   i32 node=element(address,count);
   if(node>1){
    if(op==0){io.set(node,"textContent",value);}else{
     i32 key=io.string("aria-label");
     io.release(io.call2(node,"setAttribute",io.handle(key),io.handle(value)));io.release(key);
    };
   };
   io.release(node);
  };
 };
};
bool(i32,i32,i32) install=fn(imports,owner,events){
 if(imports<=1||owner<=1||events<=1){false}else{
  i32 provider=wasm.import_object();
  bool linked=wasm.export_install(provider,"title",owner,"opening_document_title")&&
   wasm.export_install(provider,"text",owner,"opening_document_text")&&
   wasm.export_install(provider,"has_text",owner,"opening_document_has_text")&&
   wasm.export_install(provider,"aria",owner,"opening_set_aria")&&
   wasm.export_install(provider,"write_root_data",owner,"opening_write_data")&&
   wasm.export_install(provider,"erase_root_data",owner,"opening_erase_data")&&
   wasm.export_install(provider,"root_data_equals",owner,"opening_data_equals")&&
   wasm.export_install(provider,"declare_media",owner,"opening_declare_media")&&
   wasm.export_install(provider,"media_matches",owner,"opening_media_matches")&&
   wasm.export_install(provider,"stage_text",owner,"opening_document_stage")&&
   wasm.export_install(provider,"present_text",owner,"opening_document_present")&&
   wasm.export_install(provider,"listen",events,"listen")&&
   wasm.export_install(provider,"listen_media",events,"listen_media")&&
   wasm.export_install(provider,"listen_options",events,"listen_options")&&
   wasm.export_install(provider,"listen_global_options",events,"listen_global_options")&&
   wasm.export_install(provider,"broadcast_pairs",events,"broadcast_pairs")&&
   wasm.namespace_install(imports,"native_document",provider);
  io.release(provider);linked
 }
};
%%end

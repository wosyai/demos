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
# SOURCE: A short local failure is presented by the canonical selector; if the
# SOURCE: selector itself failed, write only the application-owned error node.
bool failure_reported=false;
std.utf8(i32) failure_copy=fn(reason){
 if(reason==1){"The WOSY opening selector could not load. Reload the packaged game."}
 else{if(reason==2){"The Flight Session could not load. Reload the packaged game."}
 else{if(reason==3){"The flight engine could not load. Reload the packaged game."}
 else{if(reason==4){"The flight menu could not load. Reload the packaged game."}
 else{if(reason==5){"The Relay scene could not load. Reload the packaged game."}
 else{if(reason==6){"The flight input component could not load. Reload the packaged game."}
 else{if(reason==7){"WebGL 2 or a required graphics resource could not start. Reload the packaged game."}
 else{if(reason==8){"The original Apollo suit could not be loaded. Reload the packaged game."}
 else{if(reason==9){"Suit audio could not be initialized. Reload the packaged game."}
 else{if(reason==10){"The pinned Relay assets failed their graphics checks. Reload the packaged game."}
 else{if(reason==11){"Cannot register the current native pointer. Reload the packaged game."}
 else{if(reason==13){"The mission display could not load. Reload the packaged game."}
 else{if(reason==14){"The optional frame timing panel could not load. Reload or open without timing."}
 else{"The opening apple could not load. Reload to try again."}}}}}}}}}}}}}
};
unit(i32,i32,i32) fail_opening=fn(selector,route,reason){
 if(!failure_reported){
  failure_reported=true;
  i32 message=io.string(failure_copy(reason));
  if(selector>1){
   i32 previous=staged[0];staged[0]=io.retain(message);
   i32 flags_result=io.call5(selector,"opening_failure",io.scalar(0.0),io.scalar(core.sint_to_float<f64>(route)),
    io.scalar(0.0),io.scalar(1.0),io.scalar(1.0));
   f64 flags=io.numeric(flags_result);io.release(flags_result);
   i32 signal=if(reason==1){1}else{2};
   io.release(io.call2(selector,"opening_failure_apply",io.scalar(flags),io.scalar(core.sint_to_float<f64>(signal))));
   io.release(staged[0]);staged[0]=previous;
  }else{
   i32 doc=io.root(0);i32 key=io.string("error");
   i32 target=io.call1(doc,"getElementById",io.handle(key));
   if(target>1){io.set(target,"textContent",message);};
   io.release(target);io.release(key);io.release(doc);
  };
  io.release(message);
 };
};
i32(i32) staged_at=fn(index){
 if(index<0||index>=1024){0}else{staged[core.int_extend<u64>(index)]}
};
bool(i32,i32) same_key=fn(a,b){
 i32 box=box_string(a);
 i32 index=if(box>1){io.call1(box,"indexOf",io.handle(b))}else{0};
 bool equal=index>1&&io.numeric(index)==0.0&&io.utf8_length(a)==io.utf8_length(b);
 io.release(index);io.release(box);equal
};
bool(i32,i32,i32) duplicate=fn(key,from,index){
 if(from==index){false}else{
  if(same_key(key,staged_at(from))){true}else{duplicate(key,from+2,index)}
 }
};
bool(i32,i32,i32,i32,i32) message_rows=fn(output,json,first,index,last){
 if(index==last){true}else{
  i32 key=staged_at(index);i32 value=staged_at(index+1);
  if(key<=1||value<=1||io.utf8_length(key)==0||duplicate(key,first,index)){false}else{
   i32 quoted_key=io.call1(json,"stringify",io.handle(key));
   i32 quoted_value=io.call1(json,"stringify",io.handle(value));
   i32 colon=io.string(":");i32 comma=io.string(",");
   if(index!=first){io.release(io.call1(output,"push",io.handle(comma)));};
   io.release(io.call3(output,"push",io.handle(quoted_key),io.handle(colon),io.handle(quoted_value)));
   io.release(comma);io.release(colon);io.release(quoted_value);io.release(quoted_key);
   message_rows(output,json,first,index+2,last)
  }
 }
};
i32(i32,i32) message_payload=fn(first,count){
 i32 json=io.root(22);i32 left=io.string("{");i32 out=io.list1(io.handle(left));
 bool complete=json>1&&message_rows(out,json,first,first,first+2*count);
 i32 result=if(complete){
  i32 right=io.string("}");i32 empty=io.string("");
  io.release(io.call1(out,"push",io.handle(right)));
  i32 assembled=io.call1(out,"join",io.handle(empty));
  i32 payload=io.call1(json,"parse",io.handle(assembled));
  io.release(assembled);io.release(empty);io.release(right);payload
 }else{0};
 io.release(out);io.release(left);io.release(json);result
};
unit(i32,i32,i32) post_to_parent=fn(win,payload,origin){
 i32 own=io.get(win,"isTopLevel");
 if(own==2&&origin>1){
  i32 parent=io.get(win,"parent");
  if(parent>1){io.release(io.call2(parent,"postMessage",io.handle(payload),io.handle(origin)));};
  io.release(parent);
 };
 io.release(own);
};
unit(i32,i32,i32,i32) broadcast_pairs=fn(name,detail,first,count){
 if(first>=0&&first<=1024&&count>=0&&count<=32&&first+2*count<=1024){
  i32 signal=staged_at(name);i32 text_detail=staged_at(detail);
  if(signal>1&&io.utf8_length(signal)>0&&text_detail>1){
   i32 payload=message_payload(first,count);
   if(payload>1){
    i32 win=io.root(1);
    i32 doc=io.root(0);i32 address=io.get(doc,"URL");i32 urls=io.root(5);
    i32 url=if(address>1&&urls>1){io.construct1(urls,io.handle(address))}else{0};
    i32 origin=if(url>1){io.get(url,"origin")}else{0};
    post_to_parent(win,payload,origin);
    i32 events=io.root(10);
    if(events>1){
     i32 options=wasm.import_object();io.set(options,"detail",text_detail);
     i32 event=io.construct2(events,io.handle(signal),io.handle(options));
     io.release(io.call1(win,"dispatchEvent",io.handle(event)));
     io.release(event);io.release(options);
    };
    io.release(events);io.release(origin);io.release(url);io.release(urls);io.release(address);io.release(doc);io.release(win);
   };
   io.release(payload);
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

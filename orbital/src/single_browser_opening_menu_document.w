%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
cross=namespace orbital "browser_cross_memory_text.w";
wasm=namespace orbital "browser_wasm.w";
actions=namespace orbital "single_browser_opening_actions.w";
# SOURCE: Presentation-only callbacks from the canonical Menu. Event handlers
# SOURCE: and device input are not installed by this document provider.
i32 memory=0;
i32 decoder=0;
i32 selected=0;
bool failed=false;
i32[18] staged=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
unit(u64) release_stage=fn(lane){
 if(lane<18){io.release(staged[lane]);staged[lane]=0;release_stage(lane+1);};
};
i32(i32) begin=fn(module){
 if(module<=1||memory>1){0}else{
  i32 source=io.get(module,"memory");i32 codec=cross.decoder();
  if(source<=1||codec<=1){io.release(codec);io.release(source);0}
  else{memory=source;decoder=codec;selected=0;failed=false;1}
 }
};
i32() finish=fn{
 if(memory<=1){0}else{
  release_stage(0);clear_style_target();io.release(selected);io.release(decoder);io.release(memory);
  selected=0;decoder=0;memory=0;bool ok=!failed;failed=false;
  if(ok){1}else{0}
 }
};
i32(i32,i32,i32) read=fn(address,count,max){
 if(count<0||count>max){0}else{cross.read(decoder,memory,address,count)}
};
i32(i32,i32) node=fn(address,count){
 i32 name=read(address,count,256);
 i32 document=io.root(0);
 i32 found=if(name>1&&count>0){io.call1(document,"getElementById",io.handle(name))}else{0};
 io.release(document);io.release(name);found
};
i32(i32) box=fn(item){
 i32 factory=io.root(25);
 i32 result=if(factory>1&&item>1){io.construct1(factory,io.handle(item))}else{0};
 io.release(factory);result
};
i32(i32,i32) concat=fn(a,b){
 i32 first=box(a);
 i32 result=if(first>1&&b>1){io.call1(first,"concat",io.handle(b))}else{0};
 io.release(first);result
};
unit(i32,i32,i32) stage_value=fn(channel,append,value){
 if(memory>1&&!failed){
  if(channel<0||channel>=18||(append!=0&&append!=1)||value<=1){failed=true;}else{
   u64 lane=core.int_extend<u64>(channel);
   i32 previous=staged[lane];
   i32 next=if(previous<=1||append==0){io.retain(value)}else{
    if(io.utf8_length(previous)+io.utf8_length(value)>16384){0}else{concat(previous,value)}
   };
   if(next>1){io.release(previous);staged[lane]=next;}else{failed=true;};
  };
 };
};
unit(i32,i32,i32,i32) stage_text=fn(channel,append,address,count){
 i32 value=read(address,count,16384);stage_value(channel,append,value);io.release(value);
};
unit(i32,i32) stage_integer=fn(channel,value){
 i32 factory=io.root(25);
 i32 text=if(factory>1){io.invoke1(factory,io.scalar(core.sint_to_float<f64>(value)))}else{0};
 stage_value(channel,1,text);io.release(text);io.release(factory);
};
unit(i32,i32,i32,i32) present_text=fn(channel,mode,address,count){
 if(memory>1&&!failed){
  if(channel<0||channel>=18||(mode!=0&&mode!=1)){failed=true;}else{
   i32 value=staged[core.int_extend<u64>(channel)];
   if(value>1){
    i32 target=node(address,count);
    if(target<=1){failed=true;}else{if(mode==0){io.set(target,"textContent",value);}
     else{i32 label=io.string("aria-label");io.release(io.call2(target,"setAttribute",io.handle(label),io.handle(value)));io.release(label);};
    };
    io.release(target);
   };
  };
 };
};
unit(i32,i32,i32,i32) direct_text=fn(address,count,string_start,string_count){
 if(memory>1&&!failed){
  i32 target=node(address,count);i32 value=read(string_start,string_count,16384);
  if(target>1&&value>1){io.set(target,"textContent",value);}else{failed=true;};
  io.release(value);io.release(target);
 };
};
unit(i32,i32,i32) hidden=fn(address,count,hide){
 if(memory>1&&!failed){
  i32 target=node(address,count);
  if(target>1){io.set(target,"hidden",if(hide!=0){3}else{2});}else{failed=true;};
  io.release(target);
 };
};
unit(i32,i32,i32) disabled=fn(address,count,disable){
 if(memory>1&&!failed){
  i32 target=node(address,count);
  if(target>1){io.set(target,"disabled",if(disable!=0){3}else{2});}else{failed=true;};
  io.release(target);
 };
};
unit(i32,i32) select_node=fn(address,count){
 if(memory>1&&!failed){
  i32 target=node(address,count);
  if(target>1&&selected<=1){selected=target;}else{io.release(target);failed=true;};
 };
};
i32() take_selection=fn{
 if(failed){0}else{i32 result=selected;selected=0;result}
};
f64(i32,i32) key_code=fn(value,lane){
 i32 code=io.call1(value,"charCodeAt",io.scalar(core.sint_to_float<f64>(lane)));
 f64 number=io.numeric(code);io.release(code);number
};
bool(i32,i32,i32,bool) suffix=fn(value,lane,count,allow_digits){
 if(lane>=count){true}else{
  f64 c=key_code(value,lane);
  ((c>=97.0&&c<=122.0)||c==45.0||(allow_digits&&c>=48.0&&c<=57.0))&&suffix(value,lane+1,count,allow_digits)
 }
};
bool(i32,std.utf8) starts=fn(value,prefix){
 i32 key=io.string(prefix);i32 result=io.call1(value,"indexOf",io.handle(key));
 bool found=result>1&&io.numeric(result)==0.0;
 io.release(result);io.release(key);found
};
i32(i32,i32,bool) attr_key=fn(address,count,aria){
 i32 input=read(address,count,128);i32 boxed=box(input);
 i32 result=if(boxed>1&&count>0&&io.utf8_length(input)==count){
  if(aria){
   f64 code=key_code(boxed,0);
   if(code>=97.0&&code<=122.0&&suffix(boxed,1,count,false)){
    i32 prefix=io.string("aria-");i32 key=concat(prefix,input);io.release(prefix);key
   }else{0}
  }else{
   i32 suffix_start=if(starts(boxed,"data-")||starts(boxed,"aria-")){5}else{-1};
   bool role=count==4&&starts(boxed,"role");
   f64 head=if(suffix_start>=0&&count>suffix_start){key_code(boxed,suffix_start)}else{0.0};
   if(role||(head>=97.0&&head<=122.0&&suffix(boxed,suffix_start+1,count,true))){io.retain(input)}else{0}
  }
 }else{0};
 io.release(boxed);io.release(input);result
};
i32(i32,i32,i32,i32) has_attribute=fn(address,count,key_start,key_count){
 if(memory<=1||failed){0}else{
  i32 target=node(address,count);i32 key=attr_key(key_start,key_count,false);
  i32 receipt=if(target>1&&key>1){io.call1(target,"hasAttribute",io.handle(key))}else{failed=true;0};
  i32 found=if(receipt==3){1}else{0};
  io.release(receipt);io.release(key);io.release(target);found
 }
};
unit(i32,i32,i32,i32) erase_attribute=fn(address,count,key_start,key_count){
 if(memory>1&&!failed){
  i32 target=node(address,count);i32 key=attr_key(key_start,key_count,false);
  if(target>1&&key>1){io.release(io.call1(target,"removeAttribute",io.handle(key)));}else{failed=true;};
  io.release(key);io.release(target);
 };
};
unit(i32,i32,i32,i32,i32,i32,bool) set_attribute=fn(address,count,key_start,key_count,text_start,text_count,aria){
 if(memory>1&&!failed){
  i32 target=node(address,count);i32 key=attr_key(key_start,key_count,aria);i32 value=read(text_start,text_count,16384);
  if(target>1&&key>1&&value>1){io.release(io.call2(target,"setAttribute",io.handle(key),io.handle(value)));}else{failed=true;};
  io.release(value);io.release(key);io.release(target);
 };
};
unit(i32,i32,i32,i32,i32) class_toggle=fn(address,count,key_start,key_count,enabled){
 if(memory>1&&!failed){
  i32 target=node(address,count);i32 key=read(key_start,key_count,128);
  i32 classes=if(target>1){io.get(target,"classList")}else{0};
  if(classes>1&&key>1&&key_count>0){
   io.release(io.call2(classes,"toggle",io.handle(key),io.handle(if(enabled!=0){3}else{2})));
  }else{failed=true;};
  io.release(classes);io.release(key);io.release(target);
 };
};
i32 style_target=0;
i32(i32) select_style_target=fn(element){
 if(style_target>1||memory<=1||failed||element<=1){0}else{style_target=io.retain(element);1}
};
unit() clear_style_target=fn{io.release(style_target);style_target=0;};
bool(i32,std.utf8) equals=fn(value,word){
 i32 raw=box(value);i32 token=io.string(word);
 i32 search=if(raw>1){io.call1(raw,"indexOf",io.handle(token))}else{0};
 bool same=search>1&&io.numeric(search)==0.0&&io.utf8_length(value)==io.utf8_length(token);
 io.release(search);io.release(token);io.release(raw);same
};
i32(i32,i32,bool) property_name=fn(start,count,custom){
 i32 source=read(start,count,64);i32 text=box(source);
 i32 result=if(text>1&&io.utf8_length(source)==count){
  i32 offset=if(custom&&starts(text,"--")){2}else{0};
  f64 first=if(count>offset){key_code(text,offset)}else{0.0};
  if(first>=97.0&&first<=122.0&&suffix(text,offset+1,count,false)){io.retain(source)}else{0}
 }else{0};
 io.release(text);io.release(source);result
};
unit(i32,i32,i32,bool) apply_style=fn(target,key,value,remove){
 i32 style=if(target>1){io.get(target,"style")}else{0};
 if(style<=1||key<=1||(!remove&&value<=1)){failed=true;}else{
  i32 previous=io.call1(style,"getPropertyValue",io.handle(key));
  if(remove){
   if(previous>1&&io.utf8_length(previous)>0){io.release(io.call1(style,"removeProperty",io.handle(key)));};
  }else{
   i32 string=box(previous);
   i32 initial=if(string>1){io.call1(string,"indexOf",io.handle(value))}else{0};
   bool no_change=initial>1&&io.numeric(initial)==0.0&&io.utf8_length(previous)==io.utf8_length(value);
   if(!no_change){io.release(io.call2(style,"setProperty",io.handle(key),io.handle(value)));};
   io.release(initial);io.release(string);
  };
  io.release(previous);
 };
 io.release(style);
};
unit(i32,i32,i32,i32,i32,i32) style_keyword=fn(target,count,property,width,start,length){
 if(memory>1&&!failed){
  i32 element=node(target,count);i32 key=property_name(property,width,true);i32 value=read(start,length,32);
  bool admitted=value>1&&(length==0||equals(value,"auto")||equals(value,"none")||equals(value,"normal")||
   equals(value,"inherit")||equals(value,"initial")||equals(value,"unset"));
  if(admitted){apply_style(element,key,value,length==0);}else{failed=true;};
  io.release(value);io.release(key);io.release(element);
 };
};
unit(i32,i32,i32,i32,f64,i32) style_number=fn(target,count,property,width,value,units){
 if(memory>1&&!failed){
  i32 element=node(target,count);i32 key=property_name(property,width,true);
  if(units<0||units>2||value-value!=0.0){failed=true;}else{
   i32 factory=io.root(25);i32 format=io.invoke1(factory,io.scalar(value));
   i32 ending=io.string(if(units==0){""}else{if(units==1){"%"}else{"px"}});
   i32 css=concat(format,ending);
   apply_style(element,key,css,false);
   io.release(css);io.release(ending);io.release(format);io.release(factory);
  };
  io.release(key);io.release(element);
 };
};
unit(i32,i32,f64,i32) style_pixel=fn(property,width,value,precision){
 if(memory>1&&!failed){
  i32 key=property_name(property,width,false);
  if(style_target<=1||key<=1||precision<0||precision>8||value-value!=0.0){failed=true;}else{
   i32 factory=io.root(26);i32 number=io.construct1(factory,io.scalar(value));
   i32 value_text=io.call1(number,"toFixed",io.scalar(core.sint_to_float<f64>(precision)));
   i32 px=io.string("px");i32 css=concat(value_text,px);
   apply_style(style_target,key,css,false);
   io.release(css);io.release(px);io.release(value_text);io.release(number);io.release(factory);
  };
  io.release(key);
 };
};
# SOURCE: Only visible Menu buttons are admitted, never global/pointer capture.
i32[6] menu_controls=[0,0,0,0,0,0];
i32[6] menu_receivers=[0,0,0,0,0,0];
i32(i32) menu_slot=fn(command){
 if(command==7){0}else{if(command==8){1}else{if(command==17){2}
 else{if(command==18){3}else{if(command==19){4}else{if(command==6){5}else{-1}}}}}}
};
i32(i32) menu_command=fn(lane){
 if(lane==0){7}else{if(lane==1){8}else{if(lane==2){17}
 else{if(lane==3){18}else{if(lane==4){19}else{6}}}}}
};
unit(i32,u64) clear_click_lane=fn(click,lane){
 if(lane<6){
  if(menu_controls[lane]>1&&menu_receivers[lane]>1){
   io.release(io.call2(menu_controls[lane],"removeEventListener",io.handle(click),io.handle(menu_receivers[lane])));
  };
  io.release(menu_receivers[lane]);io.release(menu_controls[lane]);menu_receivers[lane]=0;menu_controls[lane]=0;
  clear_click_lane(click,lane+1);
 };
};
unit() clear_clicks=fn{
 i32 click=io.string("click");clear_click_lane(click,0);io.release(click);
};
i32[2] timing_controls=[0,0];
i32[2] timing_receivers=[0,0];
bool() timing_ready=fn{timing_controls[0]>1&&timing_controls[1]>1&&timing_receivers[0]>1&&timing_receivers[1]>1};
i32(i32,i32,i32,i32) timing_listen=fn(slot,address,count,click){
 if(slot<0||slot>1){0}else{
  u64 index=core.int_extend<u64>(slot);
  if(timing_controls[index]>1){0}else{
   i32 target=node(address,count);i32 handler=if(target>1){io.callback(782+slot)}else{0};
   if(handler<=1){io.release(handler);io.release(target);0}else{
    io.release(io.call2(target,"addEventListener",io.handle(click),io.handle(handler)));
    timing_controls[index]=target;timing_receivers[index]=handler;1
   }
  }
 }
};
bool(i32,i32) timing_click=fn(slot,event){
 if(!timing_ready()||slot<0||slot>1||event<=1){false}else{
  i32 button=timing_controls[core.int_extend<u64>(slot)];
  i32 trusted=io.get(event,"isTrusted");i32 target=io.get(event,"currentTarget");
  i32 disabled_value=io.get(button,"disabled");
  i32 match=if(trusted==3&&target>1&&disabled_value!=3){io.call1(button,"isSameNode",io.handle(target))}else{0};
  bool allowed=match==3;
  io.release(match);io.release(disabled_value);io.release(target);io.release(trusted);allowed
 }
};
i32(i32,i32,i32,i32,i32,i32) listen_click=fn(slot,command,address,count,event_start,event_count){
 if(memory<=1||failed){0}else{
  i32 name=read(event_start,event_count,16);i32 id=read(address,count,256);
  i32 lane=menu_slot(command);
  bool exact=equals(name,"click");
  bool exercise=(slot==0&&equals(id,"start"))||(slot==1&&equals(id,"training"))||(slot==2&&equals(id,"reentry"));
  bool button=if(lane==0){equals(id,"menu")}else{if(lane==1){equals(id,"resume")}else{
   if(lane==2){equals(id,"pause-options")}else{if(lane==3){equals(id,"pause-controls")}
   else{if(lane==4){equals(id,"pause-back")}else{if(lane==5){equals(id,"pause-restart")}else{false}}}}
  }};
  i32 ready=if(exact&&command==0&&((slot==0&&equals(id,"timing-start"))||(slot==1&&equals(id,"timing-save")))){
   timing_listen(slot,address,count,name)
  }else{if(exact&&command==4&&exercise){1}
  else{if(!exact||slot!=0||lane<0||!button){0}else{
   u64 index=core.int_extend<u64>(lane);
   if(menu_controls[index]>1){0}else{
    i32 target=node(address,count);
    i32 method=if(target>1){io.get(target,"addEventListener")}else{0};
    i32 handler=if(method>1){io.callback(560+lane)}else{0};
    i32 result=if(handler>1){
     io.release(io.call2(target,"addEventListener",io.handle(name),io.handle(handler)));
     menu_controls[index]=target;menu_receivers[index]=handler;1
    }else{io.release(handler);io.release(target);0};
    io.release(method);result
   }
  }}};
  io.release(id);io.release(name);ready
 }
};
unit(i32,i32,i32,i32,i32,i32) listen=fn(slot,command,address,count,event_start,event_count){
 if(listen_click(slot,command,address,count,event_start,event_count)!=1){failed=true;};
};
unit(i32,i32,i32,bool) click_event=fn(tag,receipt,session,ready){
 if(tag>=560&&tag<=565&&ready&&session>1&&receipt>1){
  i32 offset=tag-560;u64 lane=core.int_extend<u64>(offset);
  if(menu_controls[lane]>1){
   i32 disabled_value=io.get(menu_controls[lane],"disabled");
   if(disabled_value!=3){actions.deliver(session,receipt,menu_command(offset),0);};
   io.release(disabled_value);
  };
 };
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 port=wasm.import_object();i32 css=wasm.import_object();
  bool linked=wasm.export_install(port,"stage_text",owner,"opening_menu_document_stage_text")&&
   wasm.export_install(port,"stage_integer",owner,"opening_menu_document_stage_integer")&&
   wasm.export_install(port,"present_text",owner,"opening_menu_document_present_text")&&
   wasm.export_install(port,"text",owner,"opening_menu_document_text")&&
   wasm.export_install(port,"hidden",owner,"opening_menu_document_hidden")&&
   wasm.export_install(port,"disabled",owner,"opening_menu_document_disabled")&&
   wasm.export_install(port,"select_node",owner,"opening_menu_document_select")&&
   wasm.export_install(port,"aria",owner,"opening_menu_document_aria")&&
   wasm.export_install(port,"has_attribute",owner,"opening_menu_document_has_attribute")&&
   wasm.export_install(port,"erase_attribute",owner,"opening_menu_document_erase_attribute")&&
   wasm.export_install(port,"set_attribute",owner,"opening_menu_document_set_attribute")&&
   wasm.export_install(port,"class_toggle",owner,"opening_menu_document_class_toggle")&&
   wasm.export_install(port,"listen",owner,"opening_menu_document_listen")&&
   wasm.export_install(port,"style_keyword",owner,"opening_menu_document_style_keyword")&&
   wasm.export_install(port,"style_number",owner,"opening_menu_document_style_number")&&
   wasm.export_install(css,"style_pixel",owner,"opening_menu_document_style_pixel")&&
   wasm.namespace_install(imports,"native_document",port)&&wasm.namespace_install(imports,"native_dom",css);
  io.release(css);io.release(port);linked
 }
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
load=namespace orbital "browser_component_load.w";
wasm=namespace orbital "browser_wasm.w";
contract=namespace orbital "single_browser_module_contract.w";
resources=namespace orbital "single_browser_opening_resources.w";
doc=namespace orbital "single_browser_opening_menu_document.w";
cross=namespace orbital "browser_cross_memory_text.w";
telemetry=namespace orbital "single_browser_opening_telemetry.w";
menu_text=namespace orbital "single_browser_opening_menu_text.w";
ui=namespace orbital "single_browser_lifecycle_document_effects.w";

# OWNERSHIP: The original Flight HUD program calls the real per-flight providers.
# OWNERSHIP: HUD and Menu browser spans are never interpreted using the other's memory.
i32 state=0;
i32 compiled=0;
i32 program=0;
i32 menu=0;
bool reading=false;
bool invalid=false;
bool changed=false;
i32 memory=0;
i32 decoder=0;
i32[5] captions=[0,0,0,0,0];
std.utf8[5] names=["exercise","objective","help","compact-help","equipment-prompt"];
i32() status=fn{state};

i32(i32) fetch_pin=fn(selector){
 if(state!=0||selector<=1){0}else{
  i32 url=resources.url(selector,6);
  if(url<=1){io.release(url);0}else{
   i32 fetch=io.root(16);i32 pending=io.invoke1(fetch,io.handle(url));
   state=1;io.settle(pending,742,746);
   io.release(pending);io.release(fetch);io.release(url);1
  }
 }
};
unit(i32,i32) event=fn(tag,value){
 if(tag==746&&state>=1&&state<6){state=-1;};
 if(tag==742&&state==1){if(load.bytes(value,743,746)==1){state=2;}else{state=-1;};};
 if(tag==743&&state==2){state=3;load.compile(value,744,746);};
 if(tag==744&&state==3){compiled=io.retain(value);state=4;};
 if(tag==745&&state==5){
  i32 candidate=wasm.exports(value);
  i32 entry=if(candidate>1){io.get(candidate,"_start")}else{0};
  i32 body=if(candidate>1){io.get(candidate,"flight_native_refresh")}else{0};
  if(entry<=1||body<=1){io.release(candidate);state=-1;}else{
   io.release(io.call0(candidate,"_start"));program=candidate;state=6;
  };
  io.release(body);io.release(entry);
 };
};
i32(i32,i32,i32,i32) link=fn(engine,menu_policy,mission,session){
 if(state!=4||engine<=1||menu_policy<=1||mission<=1||session<=1){0}else{
  i32 owner=io.root(18);i32 imports=wasm.import_object();
  i32 physical=wasm.import_object();i32 menu_view=wasm.import_object();i32 mission_view=wasm.import_object();i32 flight=wasm.import_object();
  i32 document=wasm.import_object();i32 text_view=wasm.import_object();i32 status_view=wasm.import_object();i32 effects=wasm.import_object();
  bool linked=wasm.export_install(physical,"hud_record_value",engine,"hud_record_value")&&
   wasm.export_install(physical,"flight_record_value",engine,"flight_record_value")&&
   wasm.export_install(physical,"kit_status",engine,"kit_status")&&wasm.export_install(physical,"hud_view",engine,"hud_view")&&
   wasm.export_install(menu_view,"flight_document_observed",owner,"opening_hud_menu_document")&&
   wasm.export_install(menu_view,"secondary_document_packet",owner,"opening_hud_menu_secondary")&&
   wasm.export_install(menu_view,"telemetry_observed",owner,"opening_hud_menu_telemetry")&&
   wasm.export_install(mission_view,"mission_secondary_receipt",mission,"mission_secondary_receipt")&&
   wasm.export_install(mission_view,"mission_hud_capture",mission,"mission_hud_capture")&&
   wasm.export_install(flight,"flight_coast_reconcile",session,"flight_coast_reconcile")&&
   wasm.export_install(document,"text",owner,"opening_hud_document_text")&&
   wasm.export_install(document,"class_toggle",owner,"opening_hud_document_class")&&
   wasm.export_install(document,"style_number",owner,"opening_hud_document_style")&&
   wasm.export_install(document,"style_rotation",owner,"opening_hud_document_rotation")&&
   wasm.export_install(text_view,"text",owner,"opening_hud_caption")&&
   wasm.export_install(status_view,"publish",owner,"opening_hud_status")&&
   wasm.export_install(effects,"receipt",owner,"opening_hud_effect")&&
   wasm.namespace_install(imports,"flight_hud_engine",physical)&&wasm.namespace_install(imports,"flight_hud_menu",menu_view)&&
   wasm.namespace_install(imports,"flight_hud_mission",mission_view)&&wasm.namespace_install(imports,"flight_hud_session",flight)&&
   wasm.namespace_install(imports,"native_document",document)&&wasm.namespace_install(imports,"flight_view",text_view)&&
   wasm.namespace_install(imports,"native_status_receipt",status_view)&&wasm.namespace_install(imports,"native_hud_effects",effects);
  i32 missing=if(linked){contract.missing(compiled,imports)}else{0};
  if(missing>1&&contract.size(missing)==0){
   menu=io.retain(menu_policy);state=5;load.instantiate(compiled,imports,745,746);
  }else{state=-1;};
  io.release(missing);io.release(effects);io.release(status_view);io.release(text_view);io.release(document);
  io.release(flight);io.release(mission_view);io.release(menu_view);io.release(physical);io.release(imports);io.release(owner);
  if(state==5){1}else{0}
 }
};
io.Arg(i32) n=fn(value){io.scalar(core.sint_to_float<f64>(value))};
bool(i32) begin_document=fn(source){reading&&!invalid&&doc.begin(source)==1};
unit() finish_document=fn{if(doc.finish()!=1){invalid=true;};};
i32(i32,i32,i32,i32,i32) menu_document=fn(active,playing,suit,display,flags){
 if(!begin_document(menu)){invalid=true;-1}else{
  i32 receipt=io.call5(menu,"flight_document_observed",n(active),n(playing),n(suit),n(display),n(flags));
  f64 result=io.numeric(receipt);io.release(receipt);finish_document();
  if(result>=0.0&&result<=2147483647.0){core.float_to_sint_trunc<i32>(result)}else{invalid=true;-1}
 }
};
i32(i32,i32,i32) menu_secondary=fn(code,held,active){
 if(!begin_document(menu)){invalid=true;-1}else{
  i32 receipt=io.call3(menu,"secondary_document_packet",n(code),n(held),n(active));
  f64 result=io.numeric(receipt);io.release(receipt);finish_document();
  if(result>=0.0&&result<=6.0){core.float_to_sint_trunc<i32>(result)}else{invalid=true;-1}
 }
};
unit(i32,i32) menu_telemetry=fn(a,b){
 if(!reading||menu_text.begin(menu)!=1){invalid=true;}else{
  i32 good=telemetry.observe(menu,core.sint_to_float<f64>(a),core.sint_to_float<f64>(b));
  i32 text=menu_text.take();i32 target=ui.node("flight-speed");
  if(good!=1||text<=1||target<=1||io.set(target,"textContent",text)!=1){invalid=true;};
  io.release(target);io.release(text);
 };
};
unit(i32,i32,i32,i32) document_text=fn(a,b,c,d){
 if(!begin_document(program)){invalid=true;}else{doc.direct_text(a,b,c,d);finish_document();};
};
unit(i32,i32,i32,i32,i32) document_class=fn(a,b,c,d,e){
 if(!begin_document(program)){invalid=true;}else{doc.class_toggle(a,b,c,d,e);finish_document();};
};
unit(i32,i32,i32,i32,f64,i32) document_style=fn(a,b,c,d,e,k){
 if(!begin_document(program)){invalid=true;}else{doc.style_number(a,b,c,d,e,k);finish_document();};
};
unit(i32,i32,f64,i32) document_rotation=fn(a,b,value,unit_code){
 if(!begin_document(program)){invalid=true;}else{
  i32 target=doc.node(a,b);i32 key=io.string("transform");i32 prefix=io.string("rotate(");
  i32 suffix=io.string(if(unit_code==0){"rad)"}else{"deg)"});
  i32 factory=io.root(25);i32 number=io.invoke1(factory,io.scalar(value));i32 args=doc.concat(prefix,number);i32 rotation=doc.concat(args,suffix);
  if(value-value==0.0&&(unit_code==0||unit_code==1)){doc.apply_style(target,key,rotation,false);}else{invalid=true;};
  io.release(rotation);io.release(args);io.release(number);io.release(factory);io.release(suffix);io.release(prefix);io.release(key);io.release(target);
  finish_document();
 };
};
unit(i32,i32,i32) caption=fn(slot,address,count){
 if(!reading||slot<0||slot>=5||count<0||count>4096){invalid=true;}else{
  u64 at=core.int_extend<u64>(slot);
  i32 word=cross.read(decoder,memory,address,count);
  i32 merged=if(captions[at]>1&&word>1){doc.concat(captions[at],word)}else{io.retain(word)};
  if(merged<=1||io.utf8_length(merged)>16384){invalid=true;io.release(merged);}else{
   io.release(captions[at]);captions[at]=merged;
  };
  io.release(word);
 };
};
unit(u64,bool) reset_captions=fn(lane,publish){
 if(lane<5){
  if(publish){
   i32 target=ui.node(names[lane]);i32 value=if(captions[lane]>1){io.retain(captions[lane])}else{io.string("")};
   if(target<=1||value<=1||io.set(target,"textContent",value)!=1){invalid=true;};
   if(target>1&&lane>=3){io.set(target,"hidden",if(io.utf8_length(value)==0){3}else{2});};
   io.release(value);io.release(target);
  };
  io.release(captions[lane]);captions[lane]=0;reset_captions(lane+1,publish);
 };
};
unit(i32) effect=fn(operation){
 if(!reading){invalid=true;}
 else{if(operation==0){changed=true;}else{if(operation==1){reset_captions(0,!invalid);}else{invalid=true;};};};
};
unit(i32,i32,i32,i32,i32,f64,f64) observation=fn(flags,display,r,burn,far,drift,angle){
 if(!reading||flags<0||display<0||r<0||burn<0||far<0||drift-drift!=0.0||angle-angle!=0.0){invalid=true;};
};
i32(i32,i32,i32,i32,i32) refresh=fn(active,playable,paused,suit,coarse){
 if(state!=6||reading||playable!=1){-1}else{
  memory=io.get(program,"memory");decoder=cross.decoder();
  if(memory<=1||decoder<=1){io.release(decoder);io.release(memory);memory=0;decoder=0;-1}else{
   reading=true;changed=false;invalid=false;
   i32 receipt=io.call5(program,"flight_native_refresh",n(active),n(playable),n(paused),n(suit),n(coarse));
   f64 burn=io.numeric(receipt);io.release(receipt);
   reset_captions(0,false);io.release(decoder);io.release(memory);memory=0;decoder=0;reading=false;
   if(invalid||(burn!=0.0&&burn!=1.0)){-1}else{if(changed){1}else{0}}
  }
 }
};
%%end

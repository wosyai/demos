%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
facts=namespace orbital "browser_event_facts.w";
loader=namespace orbital "browser_component_load.w";
link=namespace orbital "browser_wasm.w";
text=namespace orbital "browser_cross_memory_text.w";
native=namespace orbital "browser_audio_context.w";
bank=namespace orbital "browser_audio_bank.w";
voices=namespace orbital "browser_audio_voices.w";
i32 state=0;
i32 synth=0;
i32 pcm_memory=0;
i32 engine_source=0;
i32 decoder=0;
i32 document=0;
i32 sound_button=0;
i32 pause_sound_button=0;
i32 input_code_count=0;
u8[16] input_code=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32 cue_sent=0;
i32 preference=0;
i32 preference_code=0;
i32 haptic_type=0;
std.utf8[7] scene_facts=["cargo_event","suit_event","power_part","relay_effects","field_event","field_event_strength","network_route"];
i32() running=fn{if(native.running()){1}else{0}};
i32() count=fn{voices.count()};
f64() clock=fn{native.clock()};
unit(i32,i32,i32) pcm=fn(offset,address,count_frames){bank.pcm(offset,address,count_frames);};
unit(i32,i32) caption=fn(address,length){
 i32 value=text.read(decoder,pcm_memory,address,length);i32 key=io.string("audio-caption");
 i32 node=io.call1(document,"getElementById",io.handle(key));
 if(value>1&&node>1){io.set(node,"textContent",value);};
 io.release(node);io.release(key);io.release(value);
};
unit(i32,i32) haptic_kind=fn(address,length){
 io.release(haptic_type);haptic_type=text.read(decoder,pcm_memory,address,length);
};
i32(i32) input_at=fn(index){
 if(index<0||index>=input_code_count){0}else{core.int_extend<i32>(input_code[core.int_extend<u64>(index)])}
};
unit(i32,i32) preference_select=fn(address,length){
 i32 key=text.read(decoder,pcm_memory,address,length);
 i32 store=io.root(14);
 io.release(preference);preference=0;preference_code=0;
 if(store>1&&key>1){
  preference=io.call1(store,"getItem",io.handle(key));
  if(preference>1){
   u8[16] data=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
   if(io.utf8_length(preference)==1&&io.utf8_encode(preference,&!data,1)==1){
    preference_code=core.int_extend<i32>(data[0]);
   };
  };
 };
 io.release(store);io.release(key);
};
i32() preference_length=fn{if(preference_code!=0){1}else{0}};
i32(i32) preference_at=fn(position){if(position==0){preference_code}else{0}};
unit(i32,i32,i32,i32) preference_write=fn(a,b,c,d){
 i32 key=text.read(decoder,pcm_memory,a,b);i32 value=text.read(decoder,pcm_memory,c,d);
 i32 store=io.root(14);
 if(store>1&&key>1&&value>1){io.release(io.call2(store,"setItem",io.handle(key),io.handle(value)));};
 io.release(store);io.release(key);io.release(value);
};
unit(i32,i32) reflect_switch=fn(button,ready){
 if(button>1){
  i32 attribute=io.string("aria-pressed");i32 yes=io.string(if(ready!=0){"true"}else{"false"});
  io.release(io.call2(button,"setAttribute",io.handle(attribute),io.handle(yes)));
  io.release(attribute);io.release(yes);
 };
};
i32(std.utf8) sound_control=fn(name){
 i32 key=io.string(name);i32 button=io.call1(document,"getElementById",io.handle(key));io.release(key);
 if(button>1){io.listen(button,"click",186);};button
};
bool(i32,i32) from_control=fn(receipt,button){
 if(receipt<=1||button<=1){false}else{
  i32 target=io.get(receipt,"currentTarget");
  i32 same=if(target>1){io.call1(button,"isSameNode",io.handle(target))}else{0};
  bool received=same==3;io.release(same);io.release(target);received
 }
};
unit(i32,i32) switch_apply=fn(disabled,ready){
 io.release(io.call5(synth,"audio_output",io.scalar(0.0),io.scalar(core.sint_to_float<f64>(disabled)),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));
 native.level(if(disabled!=0){0.0}else{0.65});
 if(disabled!=0){voices.silence();};
 reflect_switch(sound_button,ready);reflect_switch(pause_sound_button,ready);
};
unit() switch_activate=fn{native.request(184,185);};
unit(i32,i32,f64) loop_effect=fn(operation,kind,volume){
 if(operation==0){voices.stop_loop();}else{
 if(operation==1){bank.prepare(native.context(),synth,pcm_memory,kind,true);}
 else{if(operation==2){voices.start_loop(native.context(),native.master(),bank.cached(6,true));}
 else{if(operation==3){voices.loop_gain(volume);};};};};
};
unit(i32,i32,f64,f64) voice_effect=fn(operation,kind,volume,rate){
 if(operation==0){bank.prepare(native.context(),synth,pcm_memory,kind,false);}else{
 if(operation==1){cue_sent=voices.play(native.context(),native.master(),bank.cached(kind,false),volume,rate);}
 else{
  if(operation==2&&cue_sent==1&&volume>0.0&&haptic_type>1){
   i32 nav=io.root(4);
   if(nav>1){
    i32 method=io.get(nav,"vibrate");
    if(method>1){io.release(io.call1(nav,"vibrate",io.scalar(12.0+38.0*volume)));};
    io.release(method);
   };io.release(nav);
  };
 };
 };
};
i32(i32,f64,f64,f64,i32) cue=fn(kind,contact,strength,serial,haptic){
 cue_sent=0;
 f64 id=core.sint_to_float<f64>(kind);
 f64 cached=if(bank.cached(kind,false)>1){1.0}else{0.0};
 i32 result=if(serial>0.0){io.call6(synth,"audio_voice_plan",io.scalar(core.sint_to_float<f64>(running())),io.scalar(cached),io.scalar(core.sint_to_float<f64>(haptic)),io.scalar(id),io.scalar(contact),io.scalar(strength))}else{0};
 io.release(result);
 cue_sent
};
unit(f64) continuous=fn(gain){
 i32 result=io.call4(synth,"audio_loop_plan",io.scalar(core.sint_to_float<f64>(running())),io.scalar(if(voices.looping()){1.0}else{0.0}),io.scalar(if(bank.cached(6,true)>1){1.0}else{0.0}),io.scalar(gain));
 io.release(result);
};
bool(i32,u64) scene_links=fn(group,lane){
 if(lane>=7){true}else{link.export_install(group,scene_facts[lane],engine_source,scene_facts[lane])&&scene_links(group,lane+1)}
};
bool(i32,i32,std.utf8,std.utf8,std.utf8) single=fn(imports,owner,group,key,callback){
 i32 namespace_object=link.import_object();
 bool configured=link.export_install(namespace_object,key,owner,callback)&&link.namespace_install(imports,group,namespace_object);
 io.release(namespace_object);
 configured
};
unit(i32) bind=fn(module){
 i32 own=io.root(18);i32 imports=link.import_object();i32 source=link.import_object();
 i32 effects=link.import_object();i32 preferences=link.import_object();i32 sounds=link.import_object();
 bool configured=scene_links(source,0)&&link.namespace_install(imports,"scene",source)&&
 link.export_install(sounds,"caption",own,"sound_caption")&&link.export_install(sounds,"haptic_kind",own,"sound_haptic_kind")&&
 link.export_install(sounds,"continuous",own,"sound_continuous")&&link.export_install(sounds,"voices",own,"sound_count")&&
 link.export_install(sounds,"clock",own,"sound_clock")&&link.export_install(sounds,"cue",own,"sound_cue")&&
 link.export_install(sounds,"pcm",own,"sound_pcm")&&link.namespace_install(imports,"sound",sounds)&&
 link.export_install(effects,"apply",own,"sound_switch_apply")&&link.export_install(effects,"activate",own,"sound_switch_activate")&&
 link.namespace_install(imports,"native_audio_switch",effects)&&
 link.export_install(preferences,"select",own,"sound_preference_select")&&link.export_install(preferences,"length",own,"sound_preference_length")&&
 link.export_install(preferences,"unit_at",own,"sound_preference_at")&&link.export_install(preferences,"write",own,"sound_preference_write")&&
 link.namespace_install(imports,"native_string_storage",preferences)&&
 single(imports,own,"native_audio_output","effect","sound_loop_effect")&&
 single(imports,own,"native_audio_voice","effect","sound_voice_effect")&&
 single(imports,own,"audio_event","unit_at","sound_input_at");
 if(configured){loader.instantiate(module,imports,183,189);}else{state=-1;};
 io.release(sounds);io.release(preferences);io.release(effects);io.release(source);io.release(imports);io.release(own);
};
unit(i32) start=fn(engine){
 if(state==0&&engine>1){
  state=1;engine_source=io.retain(engine);decoder=text.decoder();document=io.root(0);
  loader.request("./suit-audio.wasm",180,189);
 };
};
unit(*(u8[16]),u64) replace_code=fn(receipt,index){
 if(index<16){input_code[index]=(*receipt)[index];replace_code(receipt,index+1);};
};
unit(i32) activate=fn(incoming){
 if(state==2&&(!native.running())&&facts.flag(incoming,"isTrusted")){
  u8[16] local_code=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
  input_code_count=facts.utf8_fact(incoming,"type",&!local_code);
  replace_code(&local_code,0);
  i32 navigator=io.root(4);
  i32 activity=if(navigator>1){io.get(navigator,"userActivation")}else{0};
  f64 allowed=if(activity>1){if(facts.flag(activity,"isActive")){1.0}else{0.0}}else{-1.0};
  i32 outcome=io.call4(synth,"audio_unlock",io.scalar(core.sint_to_float<f64>(input_code_count)),io.scalar(1.0),io.scalar(if(facts.flag(incoming,"repeat")){1.0}else{0.0}),io.scalar(allowed));
  f64 selected=io.numeric(outcome);io.release(outcome);io.release(activity);io.release(navigator);
  input_code_count=0;if(selected==1.0){native.request(184,185);};
 };
};
unit(i32,i32) event=fn(callback,value){
 if(callback>=190&&callback<195){voices.ended(callback-190);}
 else{if(callback==184||callback==185){native.settled();}
 else{if(callback==186){
  if(state==2&&facts.flag(value,"isTrusted")&&(from_control(value,sound_button)||from_control(value,pause_sound_button))){
   io.release(io.call1(synth,"audio_toggle_route",io.scalar(1.0)));
  };
 }
 else{if(state==1){
  if(callback==180){if(loader.bytes(value,181,189)==0){state=-1;};}
  else{if(callback==181){loader.compile(value,182,189);}
  else{if(callback==182){bind(value);}
  else{if(callback==183){
   synth=link.exports(value);pcm_memory=io.get(synth,"memory");state=2;
   io.release(io.call0(synth,"__original_main"));
   sound_button=sound_control("sound-toggle");pause_sound_button=sound_control("pause-suit-audio");
   io.release(io.call0(synth,"audio_load_switch"));
   io.release(io.call0(synth,"audio_haptic_kind"));
  }else{if(callback==189){state=-1;};};};};};
 };};};};
};
i32 last_gate=-1;
i32() status=fn{state};
i32(i32) set_active=fn(next){
 if(state!=2||(next!=0&&next!=1)){0}else{
  if(last_gate!=next){
   i32 receipt=io.call5(synth,"audio_output",io.scalar(1.0),io.scalar(core.sint_to_float<f64>(next)),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0));
   bool mute=io.numeric(receipt)!=0.0;io.release(receipt);
   if(mute){voices.silence();};last_gate=next;
  };
  1
 }
};
i32() reset=fn{
 if(state!=2){0}else{io.release(io.call0(synth,"audio_reset"));voices.silence();1}
};
unit() sample=fn{if(state==2){io.release(io.call0(synth,"audio_sample_orbital"));};};
%%end

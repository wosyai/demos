%%start
std=namespace std "bootstrap.w";
synth=namespace suit_audio "synth.w";
world=extern wasm "scene" {
 i32(i32) network_route; i32(i32) cargo_event; i32(i32) field_event; f64(i32) field_event_strength;
 i32(i32) suit_event; f64(i32) power_part; f64(i32) relay_effects;
};
device=extern wasm "sound" {i32(i32,f64,f64,f64,i32) cue; f64() clock; i32() voices; unsafe unit(*?u8,u32) caption; unsafe unit(*?u8,u32) haptic_kind; unit(f64) continuous;};
i32[22] kind=[1,2,2,3,3,1,3,4,4,1,3,1,3,1,2,5,1,2,4,0,4,6];
i32[22] path=[1,2,2,1,2,1,1,3,3,1,1,1,1,2,2,1,1,2,3,1,1,2];
f64[22] weight=[0.72,0.63,0.45,0.78,0.52,0.53,0.39,0.68,0.68,0.57,0.37,0.48,0.62,0.68,0.70,0.64,0.57,0.32,0.52,0.68,0.0,0.0];
f64[22] previous=[-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0];
f64[22] pending=previous;
f64 serial=0.0;
bool muted=false;
bool arc_seen=false;
f64[7] cool=[0.0,0.035,0.085,0.09,0.065,0.11,0.12];
f64[7] last=[-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0];
unit(i32) clear_last=fn(i){if(i<7){last[core.int_extend<u64>(i)]=-1.0;clear_last(i+1);};};
unit(std.utf8) label=fn(text){unsafe{device.caption(text.data,core.int_trunc<u32>(text.length));};};
i32(i32) audio_mute=fn(op){if(op==0||op==1){muted=op==1;};if(op==2){muted=!muted;};if(op>=0&&op<=2){if(muted){label("Enable suit sound");}else{label("Mute suit sound");};};if(muted){1}else{0}};
storage = extern wasm "native_string_storage" {
 unsafe unit(*?u8,u32) select;
 i32() length;
 i32(i32) unit_at;
 unsafe unit(*?u8,u32,*?u8,u32) write;
};
switch_effect = extern wasm "native_audio_switch" {
 unit(i32,i32) apply;
 unit() activate;
};
std.utf8 sound_preference_key="wosy.orbital.soundMuted";
i32() get_sound_preference=fn{
 unsafe{storage.select(sound_preference_key.data,core.int_trunc<u32>(sound_preference_key.length));};
 if(storage.length()==1&&storage.unit_at(0)==49){1}else{0}
};
unit(i32) store_sound_preference=fn(state){
 std.utf8 state_text=if(state!=0){"1"}else{"0"};
 unsafe{storage.write(sound_preference_key.data,core.int_trunc<u32>(sound_preference_key.length),state_text.data,core.int_trunc<u32>(state_text.length));};
};
unit() audio_load_switch=fn{
 i32 state=audio_mute(get_sound_preference());
 switch_effect.apply(state,if(state!=0){0}else{1});
};
i32(i32,i32,i32) audio_preference=fn(op,length,first){
    if(op==0){audio_mute(if(length==1&&first==49){1}else{0})}
    else{if(op==1){if(muted){49}else{48}}else{if(muted){0}else{1}}}
};
unit(i32) clear_lanes=fn(i){if(i<22){u64 k=core.int_extend<u64>(i);previous[k]=-1.0;pending[k]=-1.0;clear_lanes(i+1);};};
unit() audio_reset=fn{clear_lanes(0);clear_last(0);arc_seen=false;device.continuous(0.0);};
f64(i32) stamp=fn(i){
 if(i<8){core.sint_to_float<f64>(world.cargo_event(i+1))}else{if(i<11){core.sint_to_float<f64>(world.field_event(i-7))}else{
 if(i<19){core.sint_to_float<f64>(world.suit_event(i-10))}else{if(i==19){world.power_part(8)}else{if(i==20){world.relay_effects(0)}else{world.relay_effects(2)}}}}}
};
unit(i32,i32) collect=fn(i,end){if(i<end){u64 k=core.int_extend<u64>(i);f64 s=stamp(i);
 if(s>=0.0){if(previous[k]>=0.0&&s>previous[k]){pending[k]=s;};previous[k]=s;};collect(i+1,end);};};
i32(i32,i32,i32) earliest=fn(i,end,best){if(i==end){best}else{u64 k=core.int_extend<u64>(i);i32 next=best;
 if(pending[k]>=0.0){if(best<0){next=i;}else{if(pending[k]<pending[core.int_extend<u64>(best)]){next=i;};};};earliest(i+1,end,next)}};
f64(f64) cap=fn(x){if(x>1.0){1.0}else{x}};
unit(i32) emit=fn(i){u64 k=core.int_extend<u64>(i);i32 type_id=kind[k];i32 contact=path[k];f64 gain=weight[k];
 if(i>=8&&i<11){f64 v=world.field_event_strength(i-7);if(v>0.0){gain=cap(v);};};
 if(i==19){f64 phase=world.power_part(0);type_id=if(phase==1.0||phase==5.0){1}else{if(phase==2.0){3}else{if(phase==3.0){4}else{if(phase==4.0){5}else{0}}}};};
 if(i==20){gain=cap(world.relay_effects(1)*3.0);};
 if(i==21){bool live=world.relay_effects(3)==1.0&&world.relay_effects(4)==1.0;
  gain=cap(world.relay_effects(7)/45.0);
  if(!live||arc_seen||world.relay_effects(5)!=1.0){gain=0.0;};arc_seen=live;
 };
 if(type_id!=0){serial=serial+1.0;if(!muted&&gain>0.0){u64 j=core.int_extend<u64>(type_id);f64 now=device.clock();
 if(now>=0.0&&device.voices()<5&&(last[j]<0.0||now-last[j]>=cool[j])){
 i32 haptic=if(type_id==4&&gain>=0.45&&contact!=2){1}else{0};
 if(device.cue(type_id,if(contact==2){0.48}else{1.0},gain,serial,haptic)!=0){last[j]=now;};};};};
};
unit(i32,i32) flush=fn(start,end){i32 best=earliest(start,end,-1);if(best>=0){pending[core.int_extend<u64>(best)]=-1.0;emit(best);flush(start,end);};};
unit(i32,i32) group=fn(start,end){collect(start,end);flush(start,end);};
unit(i32) audio_sample=fn(continuous_relay){group(0,8);group(8,11);group(11,19);group(19,20);
 group(20,if(continuous_relay==1){21}else{22});
 f64 gain=0.0;if(continuous_relay==1&&!muted&&world.network_route(2)==2&&world.relay_effects(4)==1.0&&world.relay_effects(3)==1.0){gain=cap(world.relay_effects(12));};
 device.continuous(gain);
};
unit() audio_sample_orbital=fn{audio_sample(1);};
i32(i32,f64,i32) audio_buffer_length=fn(k,r,l){synth.length(k,r,l)};
unit(i32,i32,f64) audio_buffer_chunk=fn(k,o,r){synth.generate(k,o,r);};
unit(i32,i32,i32,f64) fill_pcm=fn(cue_kind,offset,end,rate){if(offset<end){synth.generate(cue_kind,offset,rate);fill_pcm(cue_kind,offset+64,end,rate);};};
unit(i32,f64) audio_render=fn(cue_kind,rate){fill_pcm(cue_kind,0,synth.length(cue_kind,rate,0),rate);};
i32(i32,f64,i32) audio_pcm_channels=fn(k,r,l){if(synth.length(k,r,l)>0){1}else{0}};
i32(i32,f64,i32) audio_render_channel=fn(k,r,channel){
 if(channel==0){audio_render(k,r);1}else{0}
};
unit() audio_haptic_kind=fn{
 std.utf8 identity="contact";
 unsafe{device.haptic_kind(identity.data,core.int_trunc<u32>(identity.length));};
};
bool switch_ready=false;
bool switch_pending=false;
i32(i32,i32,i32) audio_switch=fn(op,trusted,repeat){
 if(op==0){if(!muted&&!switch_ready&&!switch_pending&&trusted!=0&&repeat==0){switch_pending=true;1}else{0}}
 else{if(op==1){switch_pending=false;switch_ready=trusted!=0;};
 if(op==2){if(trusted!=0){i32 next_mute=audio_mute(2);if(next_mute!=0){3}else{5}}else{0}}
 else{if(switch_ready){1}else{0}}}
};
unit(i32) audio_toggle_route=fn(trusted){
 i32 outcome=audio_switch(2,trusted,0);
 if((outcome&1)!=0){
  i32 state=if((outcome&2)!=0){1}else{0};
  switch_effect.apply(state,if(state!=0){0}else{1});
  store_sound_preference(state);
  if((outcome&4)!=0){switch_effect.activate();};
 };
};
f64(f64) audio_playback=fn(s){synth.playback(s)};
f64(f64,f64) audio_gain=fn(s,c){synth.gain(s,c)};
f64(f64) audio_arc_gain=fn(l){synth.arc_gain(l)};
f64(i32) audio_master_gain=fn(m){synth.master_gain(m)};
bool output_muted=false;
bool output_active=true;
bool output_disposed=false;
bool() output_open=fn{output_active&&!output_muted&&!output_disposed};
i32(i32,i32,i32,i32,f64) audio_output=fn(op,x,y,z,level){
 if(op==0){output_muted=x!=0;if(output_muted){1}else{0}}
 else{if(op==1){output_active=x!=0;if(output_active){0}else{1}}
 else{if(op==2){if(output_disposed){0}else{output_disposed=true;1}}
 else{if(op==3){if(output_active&&!output_disposed&&x>=1&&x<=5&&y!=0&&z==0&&(level==1.0||level== -1.0)){1}else{0}}
 else{if(op==4){
   if(output_open()&&x!=0&&level>0.0){if(y!=0){1}else{if(z!=0){2}else{3}}}else{0}
 }else{if(op==5){if(output_open()&&x!=0){if(y!=0){2}else{1}}else{0}}
 else{if(op==6){if(x!=0&&!output_disposed){1}else{0}}else{if(op==7&&output_muted){1}else{if(op==8){6}else{if(op==9&&output_open()&&x==0){1}else{0}}}}}}}}}}
};
device_output=extern wasm "native_audio_output" {unit(i32,i32,f64) effect;};
unit(i32,i32,i32,f64) audio_loop_plan=fn(running,live,cached,strength){
 i32 choice=audio_output(4,running,live,cached,strength);
 if(choice==0){device_output.effect(0,0,0.0);}else{
  if(choice==3){device_output.effect(1,audio_output(8,0,0,0,0.0),0.0);};
  if(choice>1){device_output.effect(2,0,0.0);};
  device_output.effect(3,0,audio_arc_gain(strength));
 };
};
voice_output=extern wasm "native_audio_voice" {unit(i32,i32,f64,f64) effect;};
i32(i32,i32,i32,i32,f64,f64) audio_voice_plan=fn(running,cached,haptic,cue_kind,contact,strength){
 i32 choice=audio_output(5,running,haptic,0,0.0);
 if(choice==0){0}else{
  if(audio_output(9,cached,0,0,0.0)!=0){voice_output.effect(0,cue_kind,0.0,0.0);};
  voice_output.effect(1,cue_kind,audio_gain(strength,contact),audio_playback(strength));
  if(choice==2){voice_output.effect(2,cue_kind,strength,0.0);};
  1
 }
};
audio_event=extern wasm "audio_event" {i32(i32) unit_at;};
i32(i32,i32,i32,f64) audio_unlock=fn(length,trusted,repeat,activation){
 i32 event_id=0;
 if(length==11&&audio_event.unit_at(0)==112&&audio_event.unit_at(1)==111&&audio_event.unit_at(2)==105&&audio_event.unit_at(3)==110&&audio_event.unit_at(4)==116&&audio_event.unit_at(5)==101&&audio_event.unit_at(6)==114&&audio_event.unit_at(7)==100&&audio_event.unit_at(8)==111&&audio_event.unit_at(9)==119&&audio_event.unit_at(10)==110){event_id=1;};
 if(length==9&&audio_event.unit_at(0)==112&&audio_event.unit_at(1)==111&&audio_event.unit_at(2)==105&&audio_event.unit_at(3)==110&&audio_event.unit_at(4)==116&&audio_event.unit_at(5)==101&&audio_event.unit_at(6)==114&&audio_event.unit_at(7)==117&&audio_event.unit_at(8)==112){event_id=2;};
 if(length==8&&audio_event.unit_at(0)==116&&audio_event.unit_at(1)==111&&audio_event.unit_at(2)==117&&audio_event.unit_at(3)==99&&audio_event.unit_at(4)==104&&audio_event.unit_at(5)==101&&audio_event.unit_at(6)==110&&audio_event.unit_at(7)==100){event_id=3;};
 if(length==5&&audio_event.unit_at(0)==99&&audio_event.unit_at(1)==108&&audio_event.unit_at(2)==105&&audio_event.unit_at(3)==99&&audio_event.unit_at(4)==107){event_id=4;};
 if(length==7&&audio_event.unit_at(0)==107&&audio_event.unit_at(1)==101&&audio_event.unit_at(2)==121&&audio_event.unit_at(3)==100&&audio_event.unit_at(4)==111&&audio_event.unit_at(5)==119&&audio_event.unit_at(6)==110){event_id=5;};
 audio_output(3,event_id,trusted,repeat,activation)
};
%%end

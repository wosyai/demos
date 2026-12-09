%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
device=namespace orbital "browser_audio_device.w";
device.Sound[5] sounds=[{.source=0;.gain=0;},{.source=0;.gain=0;},{.source=0;.gain=0;},{.source=0;.gain=0;},{.source=0;.gain=0;}];
i32[5] subscriptions=[0,0,0,0,0];
device.Sound sustained={.source=0;.gain=0;};
i32 active=0;
i32() count=fn{active};
i32(i32) find_available=fn(index){
 if(index==5){-1}else{
  if(sounds[core.int_extend<u64>(index)].source<=1){index}else{find_available(index+1)}
 }
};
i32(i32,i32,i32,f64,f64) play=fn(context,master,buffer,volume,rate){
 i32 index=find_available(0);
 if(index<0||buffer<=1){0}else{
  u64 slot=core.int_extend<u64>(index);
  sounds[slot]=device.prepare(context,master,buffer,volume,rate,false);
  if(sounds[slot].source<=1||sounds[slot].gain<=1){
   device.release(&!sounds[slot]);0
  }else{
   subscriptions[slot]=io.listen(sounds[slot].source,"ended",190+index);
   active=active+1;device.play(&sounds[slot]);
   1
  }
 }
};
unit(i32) ended=fn(index){
 if(index>=0&&index<5){
  u64 slot=core.int_extend<u64>(index);
  if(sounds[slot].source>1){
   io.stop_listening(sounds[slot].source,"ended",subscriptions[slot]);
   subscriptions[slot]=0;
   device.release(&!sounds[slot]);
   active=active-1;
  };
 };
};
bool() looping=fn{sustained.source>1};
unit(i32,i32,i32) start_loop=fn(context,master,clip){
 if(!looping()&&clip>1){
  sustained=device.prepare(context,master,clip,0.0,1.0,true);
  if(sustained.source>1&&sustained.gain>1){device.play(&sustained);}
  else{device.release(&!sustained);};
 };
};
unit(f64) loop_gain=fn(volume){
 if(looping()){device.level(sustained.gain,volume);};
};
unit() stop_loop=fn{
 if(looping()){io.release(io.call0(sustained.source,"stop"));device.release(&!sustained);};
};
# OWNERSHIP: An exercise transition retires the real Web Audio sources, not
# OWNERSHIP: merely their WOSY counters. Remove the ended listener first.
unit(u64) retire=fn(slot){
 if(slot<5){
  if(sounds[slot].source>1){
   io.stop_listening(sounds[slot].source,"ended",subscriptions[slot]);
   subscriptions[slot]=0;
   io.release(io.call0(sounds[slot].source,"stop"));
   device.release(&!sounds[slot]);active=active-1;
  };
  retire(slot+1);
 };
};
unit() silence=fn{stop_loop();retire(0);};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
device=namespace orbital "browser_audio_device.w";
i32[8] buffers=[0,0,0,0,0,0,0,0];
i32 receiving=0;
i32 memory=0;
i32 copied=0;
i32 expected_frames=0;
bool rejected=false;
unit(i32,i32,i32) pcm=fn(offset,address,count){
 if(receiving>1&&!rejected&&offset==copied&&count<=expected_frames-copied&&device.samples(receiving,memory,offset,address,count)==1){
  copied=copied+count;
 }else{rejected=true;};
};
u64(i32,bool) slot=fn(kind,loop){
 if(loop){7}else{core.int_extend<u64>(kind-1)}
};
i32(i32,bool) cached=fn(kind,loop){
 if(kind>=1&&kind<=7){buffers[slot(kind,loop)]}else{0}
};
i32(i32,i32,i32,i32,bool) prepare=fn(context,synthesis,source,kind,loop){
 if(context<=1||synthesis<=1||source<=1||kind<1||kind>7||(loop&&kind!=6)){0}else{
  u64 index=slot(kind,loop);
  if(buffers[index]>1){buffers[index]}else{
   i32 rate=io.get(context,"sampleRate");f64 hz=io.numeric(rate);io.release(rate);
   f64 looping=if(loop){1.0}else{0.0};
   i32 layout=io.call3(synthesis,"audio_buffer_length",io.scalar(core.sint_to_float<f64>(kind)),io.scalar(hz),io.scalar(looping));
   f64 frames=io.numeric(layout);io.release(layout);
   i32 buffer=device.clip(context,1.0,frames,hz);
   if(buffer<=1){0}else{
    i32 channel=device.channel(buffer,0.0);
    receiving=channel;memory=source;copied=0;rejected=false;
    expected_frames=core.float_to_sint_trunc<i32>(frames/(looping+1.0));
    io.release(io.call2(synthesis,"audio_render",io.scalar(core.sint_to_float<f64>(kind)),io.scalar(hz)));
    receiving=0;memory=0;io.release(channel);
    if(rejected||copied!=expected_frames){io.release(buffer);0}else{buffers[index]=buffer;buffer}
   }
  }
 }
};
unit(u64) clear_from=fn(index){
 if(index<8){io.release(buffers[index]);buffers[index]=0;clear_from(index+1);};
};
unit() clear=fn{clear_from(0);};
%%end

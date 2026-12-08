%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
views=extern wasm "browser" {i32(i32,i32,i32,i32,i32) buffer;};
struct Sound {
 i32 source;
 i32 gain;
}
i32(i32) room=fn(factory){io.construct0(factory)};
i32(i32) bus=fn(context){io.call0(context,"createGain")};
unit(i32,f64) level=fn(gain,value){
 i32 property=io.get(gain,"gain");i32 amount=io.number(value);
 io.set(property,"value",amount);io.release(amount);io.release(property);
};
unit(i32,i32) connect=fn(node,destination){io.release(io.call1(node,"connect",io.handle(destination)));};
i32(i32,f64,f64,f64) clip=fn(context,channels,frames,rate){
 if(channels<=0.0||frames<=0.0||rate<=0.0){0}else{
  io.call3(context,"createBuffer",io.scalar(channels),io.scalar(frames),io.scalar(rate))
 }
};
i32(i32,f64) channel=fn(buffer,number){io.call1(buffer,"getChannelData",io.scalar(number))};
i32(i32,i32,i32,i32,i32) samples=fn(destination,memory,offset,address,elements){
 if(destination<=1||memory<=1||offset<0||address<0||address%4!=0||elements<=0){0}else{
  i32 available=io.get(destination,"length");f64 frame_slots=io.numeric(available);io.release(available);
  i32 data=io.get(memory,"buffer");i32 extent=io.get(data,"byteLength");
  f64 limit=io.numeric(extent);io.release(extent);io.release(data);
  f64 start=core.sint_to_float<f64>(offset);f64 count=core.sint_to_float<f64>(elements);
  if(start+count>frame_slots||core.sint_to_float<f64>(address)+4.0*count>limit){0}else{
   # OWNERSHIP: Source PCM is borrowed from the synthesizer only until native Web Audio accepts it.
   i32 source=views.buffer(4,address,elements,0,memory);
   io.release(io.call2(destination,"set",io.handle(source),io.scalar(start)));
   io.release(source);
   1
  }
 }
};
Sound(i32,i32,i32,f64,f64,bool) prepare=fn(context,master,ready,gain,rate,loop){
 i32 source=io.call0(context,"createBufferSource");i32 volume=bus(context);
 if(source>1&&volume>1){
  io.set(source,"buffer",ready);
  io.set(source,"loop",if(loop){3}else{2});
  i32 pace=io.get(source,"playbackRate");i32 value=io.number(rate);
  io.set(pace,"value",value);io.release(value);io.release(pace);
  level(volume,gain);
  connect(source,volume);connect(volume,master);
 };
 {.source=source;.gain=volume;}
};
unit(*Sound) play=fn(voice){io.release(io.call0((*voice).source,"start"));};
unit(*!Sound) release=fn(voice){
 if((*voice).source>1){io.release(io.call0((*voice).source,"disconnect"));io.release((*voice).source);(*voice).source=0;};
 if((*voice).gain>1){io.release(io.call0((*voice).gain,"disconnect"));io.release((*voice).gain);(*voice).gain=0;};
};
%%end

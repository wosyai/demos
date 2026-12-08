%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
i32 device=0;
i32 state=0;
i32[2] textures=[0,0];
i32[2] uniform_locations=[0,0];
std.utf8[2] names=["earthMap","moonMap"];
f64[2] units=[1.0,9.0];
unit() fail=fn{
 state=-1;
 if(device>1){
  if(textures[0]>1){io.release(io.call1(device,"deleteTexture",io.handle(textures[0])));io.release(textures[0]);};
  if(textures[1]>1){io.release(io.call1(device,"deleteTexture",io.handle(textures[1])));io.release(textures[1]);};
  textures=[0,0];
 };
};
unit(u64) bind_texture=fn(slot){
 io.release(io.call1(device,"activeTexture",io.scalar(33984.0+units[slot])));
 gpu.bind_texture(device,3553.0,textures[slot]);
};
unit(i32) locate=fn(program){
 uniform_locations=[gpu.locate(device,program,names[0]),gpu.locate(device,program,names[1])];
 if(uniform_locations[0]<=1||uniform_locations[1]<=1){fail();};
};
unit() bind=fn{
 if(state==2&&uniform_locations[0]>1&&uniform_locations[1]>1){
  bind_texture(0);gpu.uniform1i(device,uniform_locations[0],units[0]);
  bind_texture(1);gpu.uniform1i(device,uniform_locations[1],units[1]);
 };
};
unit(u64,i32) upload=fn(slot,bitmap){
 if(textures[slot]!=0){fail();}else{
  textures[slot]=gpu.new_texture(device);
  if(textures[slot]<=1){fail();}else{
   bind_texture(slot);
   f64 layout=if(slot==0){6407.0}else{6408.0};
   io.release(io.call6(device,"texImage2D",io.scalar(3553.0),io.scalar(0.0),io.scalar(layout),io.scalar(layout),io.scalar(5121.0),io.handle(bitmap)));
   gpu.parameter(device,3553.0,10240.0,9729.0);
   gpu.parameter(device,3553.0,10243.0,33071.0);
   if(slot==0){
    io.release(io.call1(device,"generateMipmap",io.scalar(3553.0)));
    gpu.parameter(device,3553.0,10241.0,9987.0);
   }else{
    gpu.parameter(device,3553.0,10242.0,33071.0);
    gpu.parameter(device,3553.0,10241.0,9729.0);
   };
   if(textures[0]>1&&textures[1]>1){state=2;};
  };
 };
 io.release(io.call0(bitmap,"close"));
};
unit(i32,i32) event=fn(callback,value){
 if(state==1){
  if(callback==93){fail();}else{
   u64 slot=if(callback>=60){1}else{0};
   i32 phase=callback%10;
   if(phase==0){
    i32 result=io.get(value,"ok");bool accepted=result==3;io.release(result);
    if(!accepted){fail();}else{
     i32 pending=io.call0(value,"blob");io.settle(pending,callback+1,93);io.release(pending);
    };
   }else{if(phase==1){
    i32 decode=io.root(8);
    i32 pending=io.invoke1(decode,io.handle(value));io.settle(pending,callback+1,93);
    io.release(pending);io.release(decode);
   }else{if(phase==2){upload(slot,value);};};};
  };
 };
};
unit(i32,std.utf8,i32) request=fn(fetch,path,callback){
 i32 address=io.string(path);i32 pending=io.invoke1(fetch,io.handle(address));
 io.settle(pending,callback,93);io.release(pending);io.release(address);
};
unit(i32) start=fn(gl){
 device=gl;
 if(device<=1){fail();}else{
  state=1;
  i32 fetch=io.root(16);
  request(fetch,"./earth.jpg",50);request(fetch,"./moon-relief.webp",60);
  io.release(fetch);
 };
};
i32() ready=fn{state};
%%end

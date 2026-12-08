%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
load=namespace orbital "browser_component_load.w";
i32 device=0;
i32 state=0;
i32[3] textures=[0,0,0];
i32[3] uniforms=[0,0,0];
std.utf8[3] maps=["./pressure-skin.jpg","./cargo-fascia.jpg","./thermal-panel.jpg"];
std.utf8[3] names=["pressureMap","fasciaMap","thermalMap"];
f64[3] units=[5.0,6.0,7.0];
unit(u64) attach=fn(index){
 if(index<3){
  if(textures[index]>1){
   io.release(io.call1(device,"activeTexture",io.scalar(33984.0+units[index])));
   gpu.bind_texture(device,3553.0,textures[index]);
  };
  attach(index+1);
 };
};
unit(u64,i32) locate=fn(index,program){
 if(index<3){uniforms[index]=gpu.locate(device,program,names[index]);locate(index+1,program);};
};
unit(u64) install_uniforms=fn(index){
 if(index<3){if(uniforms[index]>1){gpu.uniform1i(device,uniforms[index],units[index]);};install_uniforms(index+1);};
};
unit() bind=fn{
 if(state==2){attach(0);install_uniforms(0);};
};
unit(i32,u64) upload=fn(image,index){
 if(textures[index]!=0){state=-1;}else{
  textures[index]=gpu.new_texture(device);
  if(textures[index]<=1){state=-1;}else{
   io.release(io.call1(device,"activeTexture",io.scalar(33984.0+units[index])));
   gpu.bind_texture(device,3553.0,textures[index]);
   io.release(io.call6(device,"texImage2D",io.scalar(3553.0),io.scalar(0.0),io.scalar(6407.0),io.scalar(6407.0),io.scalar(5121.0),io.handle(image)));
   gpu.parameter(device,3553.0,10240.0,9729.0);gpu.parameter(device,3553.0,10241.0,9987.0);
   gpu.parameter(device,3553.0,10242.0,10497.0);gpu.parameter(device,3553.0,10243.0,10497.0);
   io.release(io.call1(device,"generateMipmap",io.scalar(3553.0)));
   if(textures[0]>1&&textures[1]>1&&textures[2]>1){state=2;};
  };
 };
 io.release(io.call0(image,"close"));
};
unit(i32,i32) event=fn(callback,sent){
 if(state==1){
  if(callback==239){state=-1;}else{
   i32 position=if(callback<=232){0}else{if(callback<=236){1}else{2}};
   if(callback==230||callback==234||callback==237){
    i32 ok=io.get(sent,"ok");bool accepted=ok==3;io.release(ok);
    if(!accepted){state=-1;}else{
     i32 pending=io.call0(sent,"blob");io.settle(pending,callback+1,239);io.release(pending);
    };
   }else{if(callback==231||callback==235||callback==238){
    i32 decoder=io.root(8);i32 pending=io.invoke1(decoder,io.handle(sent));
    io.settle(pending,if(position==2){240}else{callback+1},239);
    io.release(pending);io.release(decoder);
   }else{if(callback==232||callback==236||callback==240){upload(sent,core.int_extend<u64>(position));};};};
  };
 };
};
unit(i32) start=fn(context){
 if(state==0&&context>1){
  device=io.retain(context);state=1;
  load.request(maps[0],230,239);load.request(maps[1],234,239);load.request(maps[2],237,239);
 };
};
i32() ready=fn{state};
%%end

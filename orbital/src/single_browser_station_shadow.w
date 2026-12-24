%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
shader=namespace orbital "single_browser_shader.w";
load=namespace orbital "browser_component_load.w";
engine=namespace orbital "browser_engine_probe.w";
batches=namespace orbital "single_browser_station_batches.w";
shadow_bias=namespace orbital "station_shadow_bias.w";
i32 device=0;
i32 depth_program=0;
i32 target=0;
i32 depth_texture=0;
i32 state=0;
i32 size=0;
i32 configured=-1;
f64 capability=0.0;
bool rendered=false;
bool detailed=false;
u64 revision=0;
i32[2] texts=[0,0];
i32() status=fn{state};
unit(i32) start=fn(gl){
 if(gl>1&&state==0){
  device=io.retain(gl);state=1;
  load.request("./station-shadow-vertex.glsl",720,724);
  load.request("./station-shadow-fragment.glsl",722,724);
 };
};
unit(i32,i32) receive=fn(tag,value){
 if(state==1){
  if(tag==724){state=-1;}else{if(tag==720||tag==722){
   i32 good=io.get(value,"ok");bool valid=good==3;io.release(good);
   if(!valid){state=-1;}else{
    i32 pending=io.call0(value,"text");io.settle(pending,tag+1,724);io.release(pending);
   };
  }else{if(tag==721||tag==723){
   u64 lane=if(tag==721){0}else{1};
   if(texts[lane]>1){state=-1;}else{
    texts[lane]=io.retain(value);
    if(texts[0]>1&&texts[1]>1){
     depth_program=shader.link_pair(device,texts[0],texts[1]);state=if(depth_program>1){2}else{-1};
    };
   };
  };};};
  if(state!=1){io.release(texts[0]);io.release(texts[1]);texts=[0,0];};
 };
};
i32(f64) parameter=fn(key){io.call1(device,"getParameter",io.scalar(key))};
unit(i32,i32) restore_frames=fn(draw_target,read_target){
 gpu.framebuffer(device,36009.0,draw_target);gpu.framebuffer(device,36008.0,read_target);
};
unit(i32,std.utf8) dispose=fn(handle,action){if(handle>1){io.release(io.call1(device,action,io.handle(handle)));io.release(handle);};};
unit() select_texture=fn{io.release(io.call1(device,"activeTexture",io.scalar(33987.0)));};
bool() healthy=fn{
 i32 lost=io.call0(device,"isContextLost");i32 error=io.call0(device,"getError");
 bool ok=lost==2&&error>1&&io.numeric(error)==0.0;io.release(error);io.release(lost);ok
};
i32(i32) replace=fn(new_size){
 if(state!=2||new_size<1||new_size>4096){0}else{if(new_size==size&&target>1){1}else{
  i32 saved_draw=parameter(36006.0);i32 saved_read=parameter(36010.0);
  i32 fbo=io.call0(device,"createFramebuffer");i32 texture=gpu.new_texture(device);
  bool attached=if(fbo>1&&texture>1){
   f64 dimension=core.sint_to_float<f64>(new_size);
   select_texture();gpu.bind_texture(device,3553.0,texture);
   gpu.texture2d(device,{.target=3553.0;.level=0.0;.internal=33190.0;.width=dimension;.height=dimension;.layout=6402.0;.element=5125.0;},1);
   # SOURCE: The station receiver averages nine comparisons, not nine interpolated depths.
   gpu.parameter(device,3553.0,10240.0,9728.0);gpu.parameter(device,3553.0,10241.0,9728.0);
   gpu.parameter(device,3553.0,10242.0,33071.0);gpu.parameter(device,3553.0,10243.0,33071.0);
   gpu.framebuffer(device,36160.0,fbo);
   io.release(io.call5(device,"framebufferTexture2D",io.scalar(36160.0),io.scalar(36096.0),io.scalar(3553.0),io.handle(texture),io.scalar(0.0)));
   i32 list=io.root(20);i32 none=io.construct1(list,io.scalar(1.0));
   io.release(io.call1(device,"drawBuffers",io.handle(none)));io.release(none);io.release(list);
   io.release(io.call1(device,"readBuffer",io.scalar(0.0)));
   i32 completeness=io.call1(device,"checkFramebufferStatus",io.scalar(36160.0));
   bool complete=io.numeric(completeness)==36053.0;io.release(completeness);complete&&healthy()
  }else{false};
  restore_frames(saved_draw,saved_read);io.release(saved_draw);io.release(saved_read);
  if(attached){
   dispose(target,"deleteFramebuffer");dispose(depth_texture,"deleteTexture");
   target=fbo;depth_texture=texture;size=new_size;rendered=false;1
  }else{dispose(fbo,"deleteFramebuffer");dispose(texture,"deleteTexture");0}
 }}
};
i32(i32,i32,i32) configure=fn(full,hardware,coarse){
 i32 exports=engine.engine_exports();
 i32 mode=full|(hardware<<1)|(coarse<<2);
 if(state!=2||exports<=1){0}else{if(mode==configured&&target>1){1}else{
  if(capability==0.0){
   i32 maximum=parameter(3379.0);f64 limit=io.numeric(maximum);io.release(maximum);
   if(limit>=1.0&&limit<=2147483647.0&&limit-limit==0.0){capability=limit;};
  };
  if(capability==0.0){0}else{
   i32 plan=io.call4(exports,"quality_shadow",io.scalar(core.sint_to_float<f64>(full)),
    io.scalar(core.sint_to_float<f64>(hardware)),io.scalar(core.sint_to_float<f64>(coarse)),io.scalar(capability));
   f64 result=io.numeric(plan);io.release(plan);
   if(result>=2.0&&result<=8193.0){
    i32 packed=core.float_to_sint_trunc<i32>(result);
    if(core.sint_to_float<f64>(packed)!=result||replace(packed/2)!=1){0}else{
     bool next_detail=(packed&1)!=0;
     if(next_detail!=detailed){detailed=next_detail;rendered=false;};
     configured=mode;1
    }
   }else{0}
  }
 }}
};
i32(f64,f64) draw=fn(width,height){
 if(state!=2||target<=1){0}else{
  u64 mesh=batches.revision();
  if(rendered&&mesh==revision){1}else{
   i32 saved_draw=parameter(36006.0);i32 saved_read=parameter(36010.0);
   f64 extent=core.sint_to_float<f64>(size);
   gpu.framebuffer(device,36160.0,target);gpu.viewport(device,0.0,0.0,extent,extent);
   gpu.depth_mask(device,true);gpu.state(device,2929.0,true);
   gpu.clear(device,256.0);gpu.activate(device,depth_program);
   gpu.state(device,32823.0,true);
   shadow_bias.Bias bias=shadow_bias.for_detail(detailed);
   gpu.polygon_offset(device,bias.factor,bias.units);
   engine.draw_stock(false);
   gpu.state(device,32823.0,false);
   restore_frames(saved_draw,saved_read);io.release(saved_draw);io.release(saved_read);
   gpu.viewport(device,0.0,0.0,width,height);
   rendered=healthy();revision=mesh;
   if(rendered){1}else{0}
  }
 }
};
unit() bind=fn{
 select_texture();gpu.bind_texture(device,3553.0,depth_texture);
};
%%end

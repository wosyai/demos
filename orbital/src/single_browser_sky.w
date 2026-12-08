%%start
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
shader=namespace orbital "single_browser_shader.w";
cast=namespace orbital "single_browser_celestial.w";
std=namespace std "bootstrap.w";
i32 document=0;
i32 canvas=0;
i32 gl=0;
i32 program=0;
i32 vao=0;
i32 location=0;
i32 raster=0;
i32[2] shaders=[0,0];
i32 status=0;
bool planets=false;
i32 globe_uniform=0;i32 angle_uniform=0;
f64[5] globe=[-0.57,-0.66,-0.48,0.78,0.0];
unit() enable_planets=fn{if(status==0){planets=true;};};
unit(f64,f64,f64,f64,f64) globe_pose=fn(x,y,z,radius,angle){globe=[x,y,z,radius,angle];};
unit(std.utf8) title=fn(text){
 i32 value=io.string(text);
 io.set(document,"title",value);
 io.release(value);
};
unit() fail=fn{
 if(status>=0){
  status=-1;
  io.release(shaders[0]);io.release(shaders[1]);
  shaders=[0,0];
  if(vao>1){io.release(io.call1(gl,"deleteVertexArray",io.handle(vao)));io.release(vao);vao=0;};
  if(program>1){io.release(io.call1(gl,"deleteProgram",io.handle(program)));io.release(program);program=0;};
  io.release(location);io.release(raster);location=0;raster=0;
  title("Orbital sky unavailable");
 };
};
i32(f64,f64,f64) sky_draw=fn(yaw,pitch,field){
 if(status!=2||!(field>0.0)||(planets&&cast.ready()!=2)){0}else{
  i32 width=io.get(gl,"drawingBufferWidth");i32 height=io.get(gl,"drawingBufferHeight");
  f64 w=io.numeric(width);f64 h=io.numeric(height);
  io.release(width);io.release(height);
  if(!(w>0.0&&h>0.0)){0}else{
   gpu.viewport(gl,0.0,0.0,w,h);
   gpu.activate(gl,program);
   gpu.vertex_array(gl,vao);
   gpu.uniform2f(gl,raster,w,h);
   gpu.uniform3f(gl,location,yaw,pitch,field);
   if(planets){
    gpu.uniform4f(gl,globe_uniform,globe[0],globe[1],globe[2],globe[3]);
    gpu.uniform1f(gl,angle_uniform,globe[4]);cast.bind();
   };
   gpu.draw_arrays(gl,4.0,0.0,3.0);
   1
  }
 }
};
unit() publish=fn{
 program=shader.link_pair(gl,shaders[0],shaders[1]);
 io.release(shaders[0]);io.release(shaders[1]);
 shaders=[0,0];
 if(program<=1){fail();}else{
  location=gpu.locate(gl,program,"camera");
  raster=gpu.locate(gl,program,"rasterSize");
  vao=io.call0(gl,"createVertexArray");
  if(planets){
   globe_uniform=gpu.locate(gl,program,"globe");
   angle_uniform=gpu.locate(gl,program,"earthAngle");
   cast.locate(program);
  };
  if(location<=1||raster<=1||vao<=1||(planets&&(globe_uniform<=1||angle_uniform<=1))){fail();}else{
   status=2;
   title("Orbital procedural sky");
   sky_draw(1.18,0.605,0.82);
  };
 };
};
unit(i32,i32) browser_event=fn(event,value){
 if(status==1){
  if(event==90){fail();}
  else{if(event==10||event==20){
   i32 ok=io.get(value,"ok");bool accepted=io.numeric(ok)!=0.0;io.release(ok);
   if(!accepted){fail();}else{
    i32 body=io.call0(value,"text");
    io.settle(body,event+1,90);
    io.release(body);
   };
  }else{if(event==11||event==21){
   u64 slot=if(event==11){0}else{1};
   if(shaders[slot]!=0){fail();}else{
    shaders[slot]=io.retain(value);
    if(shaders[0]!=0&&shaders[1]!=0){publish();};
   };
  };};};
 };
};
unit(i32,std.utf8,i32) fetch_shader=fn(fetch,path,event){
 i32 url=io.string(path);
 i32 pending=io.invoke1(fetch,io.handle(url));
 io.settle(pending,event,90);
 io.release(pending);io.release(url);
};
unit() browser_start=fn{
 if(status==0){
  document=io.root(0);
  i32 id=io.string("view");
  canvas=io.call1(document,"getElementById",io.handle(id));io.release(id);
  if(canvas<=1){fail();}else{
   i32 api=io.string("webgl2");
   gl=io.call1(canvas,"getContext",io.handle(api));io.release(api);
   if(gl<=1){fail();}else{
    i32 fetch=io.root(16);
    status=1;
    fetch_shader(fetch,"./sky-vertex.glsl",10);
    fetch_shader(fetch,"./sky-fragment.glsl",20);
    io.release(fetch);
   };
  };
 };
};
i32() sky_status=fn{status};
i32() sky_device=fn{gl};
i32() sky_canvas=fn{canvas};
%%end

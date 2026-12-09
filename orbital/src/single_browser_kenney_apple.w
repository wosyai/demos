%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
stats=namespace orbital "single_browser_projection_receipt.w";
gpu=namespace orbital "single_webgl.w";
native=namespace orbital "single_browser_opening_relay_gl.w";
engine=namespace orbital "browser_engine_probe.w";
fetch=namespace orbital "single_browser_pinned_asset_fetch.w";
compiler=namespace orbital "single_browser_shader.w";
textures=namespace orbital "browser_model_textures.w";
i32 stage=0;
i32 device=0;
i32 policy=0;
i32 handles=0;
i32 locations=0;
i32 vao=0;
i32 texture=0;
i32 program=0;
i32[2] text=[0,0];
i32[5] camera=[0,0,0,0,0];
std.utf8[5] camera_keys=["eye","basis","optics","roll","meshRadius"];
std.utf8[4] resources=["assets/art/kenney-apple.vert","assets/art/kenney-apple.frag","assets/art/kenney-apple.mesh","assets/art/kenney-apple.png"];
i32() status=fn{stage};
i32(std.utf8) path=fn(name){
 i32 doc=io.root(0);i32 id=io.string(name);i32 meta=io.call1(doc,"getElementById",io.handle(id));
 i32 attr=io.string("data-wosy-resource");i32 url=if(meta>1){io.call1(meta,"getAttribute",io.handle(attr))}else{0};
 io.release(attr);io.release(meta);io.release(id);io.release(doc);url
};
bool(i32) clean=fn(gl){
 i32 lost=io.call0(gl,"isContextLost");i32 error=io.call0(gl,"getError");
 bool good=lost==2&&error>1&&io.numeric(error)==0.0;
 io.release(lost);io.release(error);good
};
unit(i32) request=fn(lane){
 if(lane<4&&stage==1){
  i32 url=path(resources[core.int_extend<u64>(lane)]);
  i32 limit=io.call2(policy,"apple_asset_policy",io.scalar(0.0),io.scalar(0.0));
  if(fetch.request(url,io.numeric(limit),0,700+lane*2,709)!=1){stage=-1;};
  io.release(limit);io.release(url);request(lane+1);
 };
};
unit(i32,i32) start=fn(gl,model){
 if(stage==0&&gl>1&&model>1){
  stage=1;device=io.retain(gl);policy=io.retain(model);request(0);
 };
};
f64(i32,f64) lane_u32=fn(view,at){
 i32 value=io.call2(view,"getUint32",io.scalar(at),io.handle(3));f64 word=io.numeric(value);io.release(value);word
};
i32(i32) upload=fn(bytes){
 i32 size=io.get(bytes,"byteLength");f64 count=io.numeric(size);io.release(size);
 if(count!=8488.0||vao>1){0}else{
  i32 klass=io.root(19);i32 view=io.construct1(klass,io.handle(bytes));io.release(klass);
  bool correct=lane_u32(view,0.0)==1280328011.0&&lane_u32(view,4.0)==1.0&&
   lane_u32(view,8.0)==252.0&&lane_u32(view,12.0)==408.0;
  io.release(view);
  if(!correct){0}else{
   i32 floats=io.root(23);i32 integers=io.root(20);
   i32 vertices=io.construct3(floats,io.handle(bytes),io.scalar(16.0),io.scalar(2016.0));
   i32 indices=io.construct3(integers,io.handle(bytes),io.scalar(8080.0),io.scalar(408.0));
   io.release(floats);io.release(integers);
   vao=gpu.new_array(device);i32 vbo=gpu.new_buffer(device);i32 ebo=gpu.new_buffer(device);
   bool uploaded=vao>1&&vbo>1&&ebo>1&&vertices>1&&indices>1;
   if(uploaded){
    gpu.vertex_array(device,vao);gpu.bind_buffer(device,34962.0,vbo);
    gpu.buffer_data(device,34962.0,vertices,35044.0);gpu.vertex_attribute(device,0.0,3.0,5126.0,false,32.0,0.0);
    gpu.vertex_attribute(device,1.0,3.0,5126.0,false,32.0,12.0);gpu.vertex_attribute(device,2.0,2.0,5126.0,false,32.0,24.0);
    gpu.bind_buffer(device,34963.0,ebo);gpu.buffer_data(device,34963.0,indices,35044.0);
    gpu.vertex_array(device,1);
   };
   io.release(indices);io.release(vertices);io.release(vbo);io.release(ebo);
   if(uploaded&&clean(device)){1}else{0}
  }
 }
};
bool(u64) camera_locations=fn(i){
 if(i>=5){true}else{
  camera[i]=gpu.locate(device,program,camera_keys[i]);camera[i]>1&&camera_locations(i+1)
 }
};
unit() finish_setup=fn{
 if(stage==1&&vao>1&&texture>1&&text[0]>1&&text[1]>1){
  program=compiler.link_pair(device,text[0],text[1]);io.release(text[0]);io.release(text[1]);text=[0,0];
  handles=io.list1(io.handle(vao));io.release(io.call1(handles,"push",io.handle(texture)));
  locations=io.list1(io.handle(0));
  if(program<=1||!camera_locations(0)||native.begin(policy,device,program,handles,locations)!=1){stage=-1;}else{
   io.release(io.call0(policy,"apple_draw_locations"));
   stage=if(native.finish()==1&&clean(device)){2}else{-1};
  };
 };
};
unit(i32,i32) event=fn(kind,value){
 if(stage==1){
  if(kind==709){stage=-1;};
  if(kind==700||kind==702||kind==704||kind==706){
   i32 response=io.get(value,"ok");bool accepted=response==3;io.release(response);
   if(!accepted){stage=-1;}else{
    i32 result=io.call0(value,if(kind==704){"arrayBuffer"}else{if(kind==706){"blob"}else{"text"}});
    io.settle(result,kind+1,709);io.release(result);
   };
  };
  if(kind==701||kind==703){
   u64 slot=if(kind==701){0}else{1};
   if(text[slot]>1){stage=-1;}else{text[slot]=io.retain(value);};
  };
  if(kind==705&&upload(value)!=1){stage=-1;};
  if(kind==707){
   i32 receipt=textures.decode(value);io.settle(receipt,708,709);io.release(receipt);
  };
  if(kind==708){
   texture=textures.upload(device,value);
   if(texture<=1){stage=-1;};
  };
  finish_setup();
 };
};
i32(f64,f64) draw=fn(age,lens){
 if(stage!=2){0}else{
  i32 world=engine.engine_exports();
  i32 size=io.call2(world,"opening_prop",io.scalar(0.0),io.scalar(7.0));f64 radius=io.numeric(size);io.release(size);
  if(!(radius>0.0&&radius-radius==0.0)){0}else{
   i32 answer=io.call4(policy,"apple_render_observed",io.scalar(1.0),io.scalar(age),io.scalar(radius),io.scalar(lens));
   f64 visible=io.numeric(answer);io.release(answer);
   if(visible==0.0){1}else{if(visible!=1.0||native.begin(policy,device,program,handles,locations)!=1){0}else{
    gpu.activate(device,program);gpu.state(device,2929.0,true);
    gpu.uniform3f(device,camera[0],engine.camera_field(38.0),engine.camera_field(39.0),engine.camera_field(40.0));
    gpu.uniform4f(device,camera[1],engine.camera_field(54.0),engine.camera_field(55.0),engine.camera_field(56.0),engine.camera_field(57.0));
    gpu.uniform2f(device,camera[2],stats.layout.x,stats.layout.y);
    gpu.uniform2f(device,camera[3],engine.camera_field(46.0),engine.camera_field(47.0));gpu.uniform1f(device,camera[4],radius);
    io.release(io.call5(policy,"apple_draw_frame",io.scalar(stats.layout.depth_a),io.scalar(stats.layout.depth_b),io.scalar(0.4817131),io.scalar(0.3512492),io.scalar(0.8028552)));
    io.release(io.call7(policy,"apple_draw_part",io.scalar(1.0),io.scalar(408.0),io.scalar(5121.0),io.scalar(1.0),io.scalar(1.0),io.scalar(1.0),io.scalar(1.0)));
    gpu.vertex_array(device,1);gpu.state(device,2929.0,false);
    if(native.finish()==1&&clean(device)){1}else{0}
   }}
  }
 }
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gl=namespace orbital "single_webgl.w";
loader=namespace orbital "browser_component_load.w";
textures=namespace orbital "browser_model_textures.w";
shaders=namespace orbital "single_browser_shader.w";
engine=namespace orbital "browser_engine_probe.w";
camera_layout=namespace orbital "single_browser_projection_receipt.w";
rig=namespace orbital "single_browser_apollo_rig.w";
pose=namespace orbital "single_browser_apollo_link.w";
i32 device=0;
i32 vao=0;
i32 vbo=0;
i32 ebo=0;
i32 ubo=0;
i32 atlas=0;
i32 program=0;
i32 vsource=0;
i32 fsource=0;
i32 phase=0;
bool mesh_vertices=false;
bool mesh_indices=false;
bool palette_sent=false;
bool last_draw_visible=false;
bool rig_ready=false;
i32[9] uniform=[0,0,0,0,0,0,0,0,0];
std.utf8[9] names=["eye","cameraRight","cameraUp","cameraForward","optics","depthClip","albedo","sunDirection","firstPerson"];
bool(u64) locations=fn(i){
 if(i==9){true}else{uniform[i]=gl.locate(device,program,names[i]);uniform[i]>1&&locations(i+1)}
};
bool() bind_palette=fn{
 i32 name=io.string("ApolloJoints");
 i32 index=io.call2(device,"getUniformBlockIndex",io.handle(program),io.handle(name));
 f64 slot=io.numeric(index);io.release(index);io.release(name);
 if(slot>=0.0&&slot<4294967295.0){
  io.release(io.call3(device,"uniformBlockBinding",io.handle(program),io.scalar(slot),io.scalar(3.0)));
  io.release(io.call3(device,"bindBufferBase",io.scalar(35345.0),io.scalar(3.0),io.handle(ubo)));true
 }else{false}
};
unit() setup=fn{
 vao=gl.new_array(device);vbo=gl.new_buffer(device);ebo=gl.new_buffer(device);ubo=gl.new_buffer(device);
 if(vao<=1||vbo<=1||ebo<=1||ubo<=1){phase=-1;}else{
  gl.vertex_array(device,vao);gl.bind_buffer(device,34962.0,vbo);gl.bind_buffer(device,34963.0,ebo);
  gl.vertex_attribute(device,0.0,3.0,5126.0,false,84.0,0.0);
  gl.vertex_attribute(device,1.0,3.0,5126.0,false,84.0,12.0);
  gl.vertex_attribute(device,2.0,2.0,5126.0,false,84.0,24.0);
  gl.vertex_attribute(device,3.0,4.0,5126.0,false,84.0,32.0);
  gl.vertex_attribute(device,4.0,4.0,5126.0,false,84.0,48.0);
  gl.vertex_attribute(device,5.0,4.0,5126.0,false,84.0,64.0);
  gl.vertex_attribute(device,6.0,1.0,5126.0,false,84.0,80.0);
  gl.vertex_array(device,0);
 };
};
unit(i32) start=fn(surface){
 if(phase==0&&surface>1&&engine.engine_exports()>1){
  phase=1;device=io.retain(surface);setup();pose.start();
  loader.request("./apollo-weighted-vertex.glsl",290,319);
  loader.request("./apollo-weighted-fragment.glsl",292,319);
  loader.request("./apollo-body.vertices",294,319);
  loader.request("./apollo-body.indices",296,319);
  loader.request("./apollo-body-rig.json",298,319);
  loader.request("./apollo-body-atlas.webp",300,319);
 };
};
unit(i32,i32) request_value=fn(response,id){
 i32 accepted=io.get(response,"ok");bool ok=accepted==3;io.release(accepted);
 if(ok){
  i32 result=if(id==290||id==292){io.call0(response,"text")}else{
   if(id==298){io.call0(response,"json")}else{
    if(id==300){io.call0(response,"blob")}else{io.call0(response,"arrayBuffer")}
   }
  };
  io.settle(result,id+1,319);io.release(result);
 }else{phase=-1;};
};
bool(i32,bool) mesh=fn(bytes,vertices){
 i32 length=io.get(bytes,"byteLength");f64 size=io.numeric(length);io.release(length);
 if(size!=(if(vertices){1618848.0}else{163272.0})){false}else{
  i32 kind=io.root(if(vertices){23}else{24});
  i32 data=io.construct1(kind,io.handle(bytes));io.release(kind);
  if(data<=1){false}else{
   f64 target=if(vertices){34962.0}else{34963.0};
   gl.vertex_array(device,vao);gl.bind_buffer(device,target,if(vertices){vbo}else{ebo});
   gl.buffer_data(device,target,data,35044.0);io.release(data);gl.vertex_array(device,0);true
  }
 }
};
unit(i32,i32) event=fn(id,value){
 if(id<290){pose.event(id,value);}else{
  if(phase==1){
   if(id>=290&&id<=300&&id%2==0){request_value(value,id);}else{
    if(id==291){vsource=io.retain(value);}else{if(id==293){fsource=io.retain(value);}else{
     if(id==295){mesh_vertices=mesh(value,true);if(!mesh_vertices){phase=-1;};}else{
      if(id==297){mesh_indices=mesh(value,false);if(!mesh_indices){phase=-1;};}else{
       if(id==299){rig_ready=pose.data(value);if(!rig_ready){phase=-1;};}else{
        if(id==301){i32 decoding=textures.decode(value);io.settle(decoding,302,319);io.release(decoding);}else{
         if(id==302){atlas=textures.upload(device,value);if(atlas<=1){phase=-1;};}else{if(id==319){phase=-1;};};
        };
       };
      };
     };
    };};
   };
   if(phase==1&&vsource>1&&fsource>1&&program==0){
    program=shaders.link_pair(device,vsource,fsource);io.release(vsource);io.release(fsource);vsource=0;fsource=0;
    if(program<=1||!locations(0)||!bind_palette()){phase=-1;};
   };
  };
 };
};
i32() status=fn{
 if(phase<0||pose.status()<0){-1}else{
  if(phase==1&&mesh_vertices&&mesh_indices&&rig_ready&&atlas>1&&program>1&&pose.status()==2){2}else{phase}
 }
};
bool() draw=fn{
 last_draw_visible=false;
 if(status()==2&&pose.solve()&&rig.upload(device,ubo,palette_sent)){
  palette_sent=true;
  f64 cy=engine.camera_field(54.0);f64 sy=engine.camera_field(55.0);
  f64 cp=engine.camera_field(56.0);f64 sp=engine.camera_field(57.0);
  f64 cr=engine.camera_field(46.0);f64 sr=engine.camera_field(47.0);
  gl.state(device,2929.0,true);gl.depth_mask(device,true);
  gl.activate(device,program);gl.vertex_array(device,vao);
  gl.uniform3f(device,uniform[0],engine.camera_field(38.0),engine.camera_field(39.0),engine.camera_field(40.0));
  gl.uniform3f(device,uniform[1],cr*cy-sr*sp*sy,sr*cp,cr*sy+sr*sp*cy);
  gl.uniform3f(device,uniform[2],0.0-sr*cy-cr*sp*sy,cr*cp,0.0-sr*sy+cr*sp*cy);
  gl.uniform3f(device,uniform[3],cp*sy,sp,0.0-cp*cy);
  f64 ox=if(camera_layout.layout.canonical){camera_layout.layout.x}else{engine.camera_field(44.0)};
  f64 oy=if(camera_layout.layout.canonical){camera_layout.layout.y}else{engine.camera_field(45.0)};
  gl.uniform2f(device,uniform[4],ox,oy);
  gl.uniform2f(device,uniform[5],camera_layout.layout.depth_a,camera_layout.layout.depth_b);
  gl.uniform1i(device,uniform[6],0.0);
  gl.uniform3f(device,uniform[7],0.4817131,0.3512492,0.8028552);
  gl.uniform1f(device,uniform[8],if(engine.camera_field(43.0)==0.0){1.0}else{0.0});
  io.release(io.call1(device,"activeTexture",io.scalar(33984.0)));
  gl.bind_texture(device,3553.0,atlas);
  gl.draw_elements(device,4.0,81636.0,5123.0,0.0);
  gl.vertex_array(device,0);gl.state(device,2929.0,false);last_draw_visible=true;true
 }else{false}
};
# OWNERSHIP: Reuse the actual drawn body palette and view uniforms. Do not
# OWNERSHIP: solve posture again between the displayed frame and its sample.
bool() draw_presented_depth=fn{
 if(status()!=2||!last_draw_visible){false}else{
  gl.activate(device,program);gl.vertex_array(device,vao);
  io.release(io.call3(device,"bindBufferBase",io.scalar(35345.0),io.scalar(3.0),io.handle(ubo)));
  io.release(io.call1(device,"activeTexture",io.scalar(33984.0)));
  gl.bind_texture(device,3553.0,atlas);
  gl.draw_elements(device,4.0,81636.0,5123.0,0.0);gl.vertex_array(device,0);true
 }
};
%%end

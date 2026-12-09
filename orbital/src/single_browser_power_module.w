%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
loader=namespace orbital "browser_component_load.w";
shaders=namespace orbital "single_browser_shader.w";
engine=namespace orbital "browser_engine_probe.w";
camera_layout=namespace orbital "single_browser_projection_receipt.w";
view=extern wasm "browser" {i32(i32,i32,i32,i32,i32) buffer;};
i32 state=0;
i32 device=0;
i32 array=0;
i32 vertices=0;
i32 count=0;
i32 program=0;
i32[2] sources=[0,0];
i32[8] locations=[0,0,0,0,0,0,0,0];
std.utf8[8] names=["center","halfExtent","depthClip","eye","viewAngles","optics","sun","reachable"];
unit(i32) start=fn(context){
 if(state==0&&context>1){
  state=1;device=io.retain(context);
  array=gpu.new_array(device);vertices=gpu.new_buffer(device);
  gpu.vertex_array(device,array);gpu.bind_buffer(device,34962.0,vertices);
  gpu.vertex_attribute(device,0.0,3.0,5126.0,false,24.0,0.0);
  gpu.vertex_attribute(device,1.0,3.0,5126.0,false,24.0,12.0);
  loader.request("./power-vertex.glsl",214,218);
  loader.request("./power-fragment.glsl",216,218);
 };
};
unit(u64) locate=fn(i){
 if(i<8){
  locations[i]=gpu.locate(device,program,names[i]);
  if(locations[i]<=1){state=-1;}else{locate(i+1);};
 };
};
unit(i32,i32) event=fn(callback,value){
 if(state==1){
  if(callback==218){state=-1;}
  else{if(callback==214||callback==216){
   i32 receipt=io.get(value,"ok");bool accepted=receipt==3;io.release(receipt);
   if(!accepted){state=-1;}else{
    i32 pending=io.call0(value,"text");io.settle(pending,callback+1,218);io.release(pending);
   };
  }else{
   u64 slot=if(callback==215){0}else{1};
   sources[slot]=io.retain(value);
   if(sources[0]>1&&sources[1]>1){
    program=shaders.link_pair(device,sources[0],sources[1]);
    io.release(sources[0]);io.release(sources[1]);sources=[0,0];
    if(program<=1){state=-1;}else{locate(0);if(state==1){state=2;};};
   };
  };};
 };
};
unit(i32,i32,i32,i32) upload=fn(memory,address,words,points){
 if(state>0&&memory>1&&words==216&&points==36&&address>=0&&address%4==0){
  i32 byte_view=io.get(memory,"buffer");i32 extent=io.get(byte_view,"byteLength");
  bool inside=core.sint_to_float<f64>(address)+864.0<=io.numeric(extent);
  io.release(extent);io.release(byte_view);
  if(inside){
   i32 data=view.buffer(4,address,words,0,memory);
   gpu.vertex_array(device,array);gpu.bind_buffer(device,34962.0,vertices);
   gpu.buffer_data(device,34962.0,data,35044.0);io.release(data);count=points;
  }else{state=-1;};
 }else{state=-1;};
};
f64(i32,f64) pose=fn(model,lane){
 i32 r=io.call1(model,"power_value",io.scalar(lane));f64 value=io.numeric(r);io.release(r);value
};
unit(i32,f64,f64,f64) draw=fn(model,width,height,field){
 if(state==2&&model>1&&count==36&&width>0.0&&height>0.0&&field>0.0){
  i32 shown=io.call1(model,"power_pose",io.scalar(1.0));bool active=io.numeric(shown)==1.0;io.release(shown);
  if(active){
   gpu.state(device,2929.0,true);gpu.activate(device,program);gpu.vertex_array(device,array);
   gpu.uniform3f(device,locations[0],pose(model,0.0),pose(model,1.0),pose(model,2.0));
   gpu.uniform3f(device,locations[1],pose(model,3.0),pose(model,4.0),pose(model,5.0));
   gpu.uniform2f(device,locations[2],camera_layout.layout.depth_a,camera_layout.layout.depth_b);
   gpu.uniform3f(device,locations[3],engine.camera_field(38.0),engine.camera_field(39.0),engine.camera_field(40.0));
   gpu.uniform2f(device,locations[4],engine.engine_state(3.0),engine.engine_state(4.0));
   gpu.uniform2f(device,locations[5],1.0/field,width/height/field);
   gpu.uniform3f(device,locations[6],0.4817131,0.3512492,0.8028552);
   gpu.uniform1i(device,locations[7],pose(model,6.0));
   gpu.draw_arrays(device,4.0,0.0,36.0);gpu.state(device,2929.0,false);
  };
 };
};
%%end

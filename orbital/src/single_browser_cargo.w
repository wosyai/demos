%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
wasm=namespace orbital "browser_wasm.w";
loader=namespace orbital "browser_component_load.w";
shaders=namespace orbital "single_browser_shader.w";
power=namespace orbital "single_browser_power_module.w";
engine=namespace orbital "browser_engine_probe.w";
camera_layout=namespace orbital "single_browser_projection_receipt.w";
view=extern wasm "browser" {i32(i32,i32,i32,i32,i32) buffer;};
i32 stage=0;
i32 provider=0;
i32 model=0;
i32 model_memory=0;
i32 device=0;
i32 array=0;
i32 vertices=0;
i32 size=0;
i32 program=0;
i32[2] sources=[0,0];
i32[10] locations=[0,0,0,0,0,0,0,0,0,0];
std.utf8[10] names=["center","dimensions","turn","depthClip","eye","viewAngles","optics","sun","reachable","fillLevel"];
std.utf8[6] scene_names=["cargo_cycle","cargo_scene","cargo_compartment","spare_descriptor","cargo_guidance","camera_clip"];
bool(i32,i32,u64) install_scene=fn(group,origin,slot){
 if(slot<6){wasm.export_install(group,scene_names[slot],origin,scene_names[slot])&&install_scene(group,origin,slot+1)}else{true}
};
unit(i32) link_policy=fn(module){
 i32 imports=wasm.import_object();i32 scene=wasm.import_object();i32 origin=engine.engine_exports();
 bool linked=install_scene(scene,origin,0)&&wasm.namespace_install(imports,"relay_parts_scene",scene);
 if(linked){loader.instantiate(module,imports,203,219);}else{stage=-1;};
 io.release(scene);io.release(imports);
};
unit(i32) link_model=fn(module){
 i32 imports=wasm.import_object();i32 origin=engine.engine_exports();i32 own=io.root(18);
 i32 scene=wasm.import_object();i32 receipt=wasm.import_object();i32 exits=wasm.import_object();
 bool linked=wasm.export_install(scene,"power_part",origin,"power_part")&&wasm.namespace_install(imports,"scene",scene)&&
  wasm.export_install(receipt,"buffer",own,"cargo_mesh_receipt")&&wasm.namespace_install(imports,"mesh",receipt)&&
  wasm.export_install(exits,"proc_exit",own,"probe_exit")&&wasm.namespace_install(imports,"wasi_snapshot_preview1",exits);
 if(linked){loader.instantiate(module,imports,207,219);}else{stage=-1;};
 io.release(exits);io.release(receipt);io.release(scene);io.release(imports);io.release(own);
};
unit(i32,i32,i32) upload=fn(address,words,count){
 if(count==36&&words==216){power.upload(model_memory,address,words,count);}
 else{if(stage>=0&&model_memory>1&&count==5580&&words==55800&&address>=0&&address%4==0){
  i32 bytes=io.get(model_memory,"buffer");i32 limit=io.get(bytes,"byteLength");
  f64 span=io.numeric(limit);io.release(limit);io.release(bytes);
  if(core.sint_to_float<f64>(address)+223200.0<=span){
   i32 data=view.buffer(4,address,words,0,model_memory);
   gpu.vertex_array(device,array);gpu.bind_buffer(device,34962.0,vertices);
   gpu.buffer_data(device,34962.0,data,35044.0);io.release(data);size=count;
  }else{stage=-1;};
 }else{stage=-1;};};
};
unit() gpu_setup=fn{
 array=gpu.new_array(device);vertices=gpu.new_buffer(device);
 gpu.vertex_array(device,array);gpu.bind_buffer(device,34962.0,vertices);
 gpu.vertex_attribute(device,0.0,3.0,5126.0,false,40.0,0.0);
 gpu.vertex_attribute(device,1.0,3.0,5126.0,false,40.0,12.0);
 gpu.vertex_attribute(device,2.0,3.0,5126.0,false,40.0,24.0);
 gpu.vertex_attribute(device,3.0,1.0,5126.0,false,40.0,36.0);
};
unit(u64) locate=fn(index){
 if(index<10){locations[index]=gpu.locate(device,program,names[index]);if(locations[index]<=1){stage=-1;}else{locate(index+1);};};
};
unit(i32,i32) shader_event=fn(callback,value){
 if(callback==210||callback==212){
  i32 receipt=io.get(value,"ok");bool accepted=receipt==3;io.release(receipt);
  if(!accepted){stage=-1;}else{
   i32 pending=io.call0(value,"text");io.settle(pending,callback+1,219);io.release(pending);
  };
 }else{
  u64 slot=if(callback==211){0}else{1};
  sources[slot]=io.retain(value);
  if(sources[0]>1&&sources[1]>1){
   program=shaders.link_pair(device,sources[0],sources[1]);
   io.release(sources[0]);io.release(sources[1]);sources=[0,0];
   if(program>1){locate(0);}else{stage=-1;};
  };
 };
};
unit(i32,i32) event=fn(callback,value){
 if(stage>=0){
  if(callback==219){stage=-1;}
  else{if(callback==200||callback==204){if(loader.bytes(value,callback+1,219)==0){stage=-1;};}
  else{if(callback==201||callback==205){loader.compile(value,callback+1,219);}
  else{if(callback==202){link_policy(value);}
  else{if(callback==206){link_model(value);}
  else{if(callback==203){provider=wasm.exports(value);io.release(io.call0(provider,"main"));}
  else{if(callback==207){
   model=wasm.exports(value);model_memory=io.get(model,"memory");
   io.release(io.call0(model,"__original_main"));
   io.release(io.call1(model,"mesh_model",io.scalar(1.0)));
   io.release(io.call1(model,"mesh_model",io.scalar(2.0)));
   if(size!=5580){stage=-1;};
  }else{if(callback>=210&&callback<=213){shader_event(callback,value);}else{if(callback>=214&&callback<=218){power.event(callback,value);};};};};};};};};};
  if(stage==1&&provider>1&&model>1&&program>1&&size>0){stage=2;};
 };
};
unit(i32) start=fn(context){
 if(stage==0&&engine.engine_exports()>1){
  stage=1;device=io.retain(context);gpu_setup();power.start(context);
  loader.request("./cargo-policy.wasm",200,219);
  loader.request("./turned-mesh.wasm",204,219);
  loader.request("./cartridge-vertex.glsl",210,219);
  loader.request("./cartridge-fragment.glsl",212,219);
 };
};
i32() status=fn{stage};
f64(f64) metric=fn(lane){
 if(stage!=2){0.0}else{
  i32 receipt=io.call1(provider,"observed_value",io.scalar(lane));
  f64 result=io.numeric(receipt);io.release(receipt);
  result
 }
};
f64(f64,f64) spin=fn(yaw,index){
 i32 receipt=io.call2(model,"cartridge_turn_value",io.scalar(yaw),io.scalar(index));
 f64 result=io.numeric(receipt);io.release(receipt);result
};
unit(f64,f64,f64) draw=fn(width,height,field){
 if(stage==2){
  power.draw(model,width,height,field);
  f64 x=engine.camera_field(38.0);f64 y=engine.camera_field(39.0);f64 z=engine.camera_field(40.0);
  io.release(io.call6(provider,"prepare",io.scalar(1.0),io.scalar(1.0),io.scalar(1.0),io.scalar(x),io.scalar(y),io.scalar(z)));
  if(metric(9.0)==1.0&&width>0.0&&height>0.0&&field>0.0){
   gpu.state(device,2929.0,true);gpu.activate(device,program);gpu.vertex_array(device,array);
   gpu.uniform3f(device,locations[0],metric(0.0),metric(1.0),metric(2.0));
   gpu.uniform3f(device,locations[1],metric(3.0),metric(4.0),metric(5.0));
   f64 turn=metric(6.0);
   gpu.uniform2f(device,locations[2],spin(turn,0.0),spin(turn,1.0));
   gpu.uniform2f(device,locations[3],camera_layout.layout.depth_a,camera_layout.layout.depth_b);
   gpu.uniform3f(device,locations[4],x,y,z);
   gpu.uniform2f(device,locations[5],engine.engine_state(3.0),engine.engine_state(4.0));
   gpu.uniform2f(device,locations[6],1.0/field,width/height/field);
   gpu.uniform3f(device,locations[7],0.4817131,0.3512492,0.8028552);
   gpu.uniform1f(device,locations[8],metric(7.0));
   gpu.uniform1f(device,locations[9],metric(8.0));
   gpu.draw_arrays(device,4.0,0.0,core.sint_to_float<f64>(size));
   gpu.state(device,2929.0,false);
  };
 };
};
%%end

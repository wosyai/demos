%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
wasm=namespace orbital "browser_wasm.w";
load=namespace orbital "browser_component_load.w";
shader=namespace orbital "single_browser_shader.w";
mesh=namespace orbital "single_browser_debris_meshes.w";
engine=namespace orbital "browser_engine_probe.w";
view=extern wasm "browser" {unsafe i32(i32,*?u8,i32,i32,i32) buffer;};
i32 device=0;
i32 stage=0;
i32 assets=0;
i32 decoder=0;
i32 sources_ready=0;
i32 program=0;
i32[2] source=[0,0];
i32[9] uniform=[0,0,0,0,0,0,0,0,0];
std.utf8[9] keys=["center","bodyAxes","radius","depthClip","eye","viewAngles","optics","sun","reachable"];
i32() status=fn{stage};
unit(u64) bind_uniforms=fn(slot){
 if(slot<9){
  uniform[slot]=gpu.locate(device,program,keys[slot]);
  if(uniform[slot]<=1){stage=-1;}
  else{bind_uniforms(slot+1);};
 };
};
unit(i32,i32) shader_event=fn(callback,sent){
 if(callback==260||callback==262){
  i32 ok=io.get(sent,"ok");bool accepted=ok==3;io.release(ok);
  if(!accepted){stage=-1;}else{
   i32 pending=io.call0(sent,"text");io.settle(pending,callback+1,269);io.release(pending);
  };
 }else{
  u64 id=if(callback==261){0}else{1};source[id]=io.retain(sent);
  if(source[0]>1&&source[1]>1){
   program=shader.link_pair(device,source[0],source[1]);
   io.release(source[0]);io.release(source[1]);source=[0,0];
   if(program<=1){stage=-1;}else{bind_uniforms(0);};
  };
 };
};
unit(i32) link_decoder=fn(module){
 i32 own=io.root(18);i32 imports=wasm.import_object();i32 port=wasm.import_object();
 bool all=wasm.export_install(port,"word",own,"debris_word")&&wasm.export_install(port,"coordinate",own,"debris_coordinate")&&
  wasm.export_install(port,"index",own,"debris_index")&&wasm.export_install(port,"mesh",own,"debris_mesh_receipt")&&
  wasm.namespace_install(imports,"debris_asset_buffer",port);
 if(all){load.instantiate(module,imports,253,269);}else{stage=-1;};
 io.release(port);io.release(imports);io.release(own);
};
unit() validate=fn{
 if(assets>1&&decoder>1&&sources_ready==0){
  mesh.begin(device,assets);
  io.release(io.call0(decoder,"main"));
  i32 outcome=io.call1(decoder,"decode",io.scalar(mesh.extent()));
  bool accepted=io.numeric(outcome)==1.0&&mesh.ready();
  io.release(outcome);mesh.finish();io.release(assets);assets=0;
  if(accepted){sources_ready=1;}else{stage=-1;};
 };
};
unit(i32,i32) event=fn(callback,sent){
 if(stage==1){
  if(callback==269){stage=-1;}
  else{if(callback==250||callback==254){if(load.bytes(sent,callback+1,269)==0){stage=-1;};}
  else{if(callback==251){load.compile(sent,252,269);}
  else{if(callback==252){link_decoder(sent);}
  else{if(callback==253){decoder=wasm.exports(sent);validate();}
  else{if(callback==255){assets=io.retain(sent);validate();}
  else{if(callback>=260&&callback<=263){shader_event(callback,sent);};};};};};};};
  if(stage==1&&sources_ready==1&&program>1){stage=2;engine.relay_renderer_live();};
 };
};
unit(i32) start=fn(context){
 if(stage==0&&context>1&&engine.engine_exports()>1){
  device=io.retain(context);stage=1;
  load.request("./debris-policy.wasm",250,269);load.request("./relay-debris.mesh",254,269);
  load.request("./debris-vertex.glsl",260,269);load.request("./debris-fragment.glsl",262,269);
 };
};
f32(f64) narrow=fn(value){core.float_trunc<f32>(value)};
struct copy Body {
 f64 id;f64 x;f64 y;f64 z;
 f64 ax;f64 ay;f64 az;f64 bx;f64 by;f64 bz;
 f64 radius;bool reachable;
}
f64(i32,i32,i32) field=fn(exports,index,lane){
 i32 response=io.call2(exports,"field_prop",io.scalar(core.sint_to_float<f64>(index)),io.scalar(core.sint_to_float<f64>(lane)));
 f64 value=io.numeric(response);io.release(response);value
};
unit(Body,f64,f64,f64) render=fn(body,width,height,projection){
 f32[9] orientation=[narrow(body.ax),narrow(body.ay),narrow(body.az),narrow(body.bx),narrow(body.by),narrow(body.bz),
  narrow(body.ay*body.bz-body.az*body.by),narrow(body.az*body.bx-body.ax*body.bz),narrow(body.ax*body.by-body.ay*body.bx)];
 gpu.uniform3f(device,uniform[0],body.x,body.y,body.z);
 # OWNERSHIP: WebGL reads the pose from this typed row in one synchronous call.
 i32 axes=unsafe{view.buffer(4,core.pointer_cast<*?u8>(&?orientation[0]),9,0,0)};
 io.release(io.call3(device,"uniformMatrix3fv",io.handle(uniform[1]),io.handle(2),io.handle(axes)));
 io.release(axes);
 gpu.uniform1f(device,uniform[2],body.radius);
 gpu.uniform2f(device,uniform[3],1.0000200002,0.050000500005);
 gpu.uniform3f(device,uniform[4],engine.camera_field(38.0),engine.camera_field(39.0),engine.camera_field(40.0));
 gpu.uniform2f(device,uniform[5],engine.engine_state(3.0),engine.engine_state(4.0));
 gpu.uniform2f(device,uniform[6],1.0/projection,width/height/projection);
 gpu.uniform3f(device,uniform[7],0.4817131,0.3512492,0.8028552);
 gpu.uniform1i(device,uniform[8],if(body.reachable){1.0}else{0.0});
 mesh.draw(core.float_to_sint_trunc<i32>(body.id));
};
unit(i32,i32,f64,f64,f64,f64) render_field=fn(exports,index,focused,width,height,projection){
 if(index<12){
  f64 id=field(exports,index,0);
  if(id>=1.0&&id<=7.0){
   Body body={.id=id;.x=field(exports,index,1);.y=field(exports,index,2);.z=field(exports,index,3);
    .ax=field(exports,index,4);.ay=field(exports,index,5);.az=field(exports,index,6);
    .bx=field(exports,index,7);.by=field(exports,index,8);.bz=field(exports,index,9);
    .radius=field(exports,index,10);.reachable=focused==8001.0+core.sint_to_float<f64>(index);};
   if(body.radius>0.0){render(body,width,height,projection);};
  };
  render_field(exports,index+1,focused,width,height,projection);
 };
};
unit(f64,f64,f64) draw=fn(width,height,projection){
 if(stage==2&&width>0.0&&height>0.0&&projection>0.0){
  i32 exports=engine.engine_exports();
  f64 id=engine.relay_debris(0.0);
  bool incoming=id>=1.0&&id<=7.0;
  bool field_live=field(exports,0,0)>0.0;
  if(incoming||field_live){
   gpu.state(device,2929.0,true);gpu.activate(device,program);
  };
  if(incoming){
   Body body={.id=id;.x=engine.relay_debris(1.0);.y=engine.relay_debris(2.0);.z=engine.relay_debris(3.0);
    .ax=engine.relay_debris(4.0);.ay=engine.relay_debris(5.0);.az=engine.relay_debris(6.0);
    .bx=engine.relay_debris(7.0);.by=engine.relay_debris(8.0);.bz=engine.relay_debris(9.0);
    .radius=engine.relay_debris(10.0);.reachable=engine.relay_interact();};
   render(body,width,height,projection);
  };
  if(field_live){
   i32 receipt=io.call0(exports,"field_focus");f64 focused=io.numeric(receipt);io.release(receipt);
   render_field(exports,0,focused,width,height,projection);
  };
  if(incoming||field_live){gpu.state(device,2929.0,false);};
 };
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
device=namespace orbital "single_browser_opening_relay_gl.w";
# OWNERSHIP: A stage operates only on an active caller-owned Relay tile submission.
i32 scene=0;
i32 gl=0;
i32 held=0;
i32 candidate=0;
i32 previous=0;
i32 resources=0;
i32 levels=0;
i32 inputs=0;
i32 phase=0;
bool prepared=false;
i32(i32,i32,i32,i32,i32) begin=fn(relay,context,current,images,table){
 if(scene>1||relay<=1||context<=1||current<=1||!rows.contains(table,2)||!device.active()){0}else{
  i32 result=io.call2(relay,"earth_tile_raster",io.scalar(1.0),io.scalar(2.0));
  f64 extent=io.numeric(result);io.release(result);
  if(!(extent>=1.0&&extent<=31.0)){0}else{
   i32 count=core.float_to_sint_trunc<i32>(extent);
   if(core.sint_to_float<f64>(count)!=extent||!rows.contains(images,count-1)||rows.contains(images,count)){0}else{
    scene=io.retain(relay);gl=io.retain(context);held=io.retain(current);inputs=io.retain(images);resources=io.retain(table);
    levels=count;phase=0;prepared=false;1
   }
  }
 }
};
bool() lost=fn{
 i32 value=io.call0(gl,"isContextLost");bool yes=value==3;io.release(value);yes
};
i32(i32,bool) errors=fn(limit,seen){
 if(lost()){-3}else{if(limit<=0){-1}else{
  i32 receipt=io.call0(gl,"getError");f64 status=io.numeric(receipt);io.release(receipt);
  if(status==0.0){if(seen){-1}else{0}}else{errors(limit-1,true)}
 }}
};
i32() checked=fn{if(!device.active()){-1}else{errors(32,false)}};
unit(i32,i32) set_resource=fn(slot,value){
 io.release(io.call3(resources,"splice",io.scalar(core.sint_to_float<f64>(slot)),io.scalar(1.0),io.handle(value)));
};
unit(i32) discard=fn(texture){
 if(texture>1){io.release(io.call1(gl,"deleteTexture",io.handle(texture)));};
};
unit(i32,i32) upload_levels=fn(layer,index){
 if(index<levels&&device.active()){
  i32 source=rows.item(inputs,index);
  set_resource(2,source);
  io.release(io.call2(scene,"earth_tile_texels",io.scalar(core.sint_to_float<f64>(layer)),io.scalar(core.sint_to_float<f64>(index))));
  io.release(source);upload_levels(layer,index+1);
 };
};
i32(i32,i32) stage=fn(op,lane){
 if(scene<=1||gl<=1){-1}else{
  if(op==0&&phase==0){phase=1;checked()}
  else{if(op==1&&phase==1){
   candidate=io.call0(gl,"createTexture");
   phase=2;if(candidate>1){0}else{if(lost()){-3}else{-1}}
  }else{if(op==2&&phase==2&&candidate>1){
   set_resource(0,candidate);io.release(io.call1(scene,"earth_tile_allocate",io.scalar(1.0)));
   phase=3;checked()
  }else{if(op==3&&(phase==1||phase==3)){
   set_resource(0,if(candidate>1){candidate}else{held});
   io.release(io.call1(scene,"earth_tile_bind",io.scalar(0.0)));phase=4;checked()
  }else{if(op==4&&phase==4&&lane>=0&&lane<9){
   upload_levels(lane,0);set_resource(2,1);
   i32 result=checked();prepared=result==0;phase=5;result
  }else{if(op==5&&phase==5&&prepared&&candidate>1){
   previous=held;held=candidate;candidate=0;phase=6;0
  }else{if(op==6&&phase==6&&previous>1){discard(previous);io.release(previous);previous=0;phase=7;0}
  else{-1}}}}}}}
 }
};
i32() finish=fn{
 if(scene<=1){0}else{
  i32 result=io.retain(held);set_resource(0,held);set_resource(2,1);
  discard(candidate);discard(previous);
  io.release(previous);io.release(candidate);io.release(inputs);io.release(resources);io.release(held);io.release(gl);io.release(scene);
  previous=0;candidate=0;inputs=0;resources=0;held=0;gl=0;scene=0;levels=0;phase=0;prepared=false;result
 }
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 view=wasm.import_object();
  bool ok=wasm.export_install(view,"stage",owner,"opening_relay_texture_stage")&&
   wasm.namespace_install(imports,"native_texture_transaction",view);
  io.release(view);ok
 }
};
%%end

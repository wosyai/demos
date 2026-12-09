%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
load=namespace orbital "browser_component_load.w";
resources=namespace orbital "single_browser_opening_resources.w";
shader=namespace orbital "single_browser_shader.w";
contract=namespace orbital "single_browser_module_contract.w";
gpu=namespace orbital "single_webgl.w";
gl_port=namespace orbital "single_browser_opening_relay_gl.w";
trig=namespace orbital "presentation.w";
io_port=extern wasm "browser" {unsafe i32(*?u8,i32) list;};
# OWNERSHIP: The authored Drift WASM owns caching, sample horizon, and geometry.
# OWNERSHIP: Bridge only binds the actual WOSY engine and the game canvas WebGL.
i32 state=0;
i32 device=0;
i32 engine=0;
i32 module=0;
i32 program=0;
i32 vao=0;
i32 items=0;
i32 uniforms=0;
i32 policy=0;
i32 eye=0;
i32 basis=0;
i32 optics=0;
i32 roll=0;
bool drawing=false;
i32[2] texts=[0,0];
i32() status=fn{state};
unit(i32,i32) get_pin=fn(url,callback){
 i32 fetch=io.root(16);i32 pending=io.invoke1(fetch,io.handle(url));
 io.settle(pending,callback,760);io.release(pending);io.release(fetch);
};
i32(i32,i32,i32) start=fn(selector,context,physical){
 if(state!=0){0}else{if(selector<=1||context<=1||physical<=1){state=-1;0}else{
  i32 binary=resources.url(selector,13);i32 v=resources.url(selector,60);i32 f=resources.url(selector,61);
  if(binary>1&&v>1&&f>1){
   state=1;device=io.retain(context);engine=io.retain(physical);
   get_pin(binary,748);get_pin(v,752);get_pin(f,754);
  }else{state=-1;};
  io.release(f);io.release(v);io.release(binary);
  if(state==1){1}else{0}
 }}
};
unit() link=fn{
 if(state==1&&module>1&&texts[0]>1&&texts[1]>1){
  program=shader.link_pair(device,texts[0],texts[1]);vao=gpu.new_array(device);
  io.release(texts[0]);io.release(texts[1]);texts=[0,0];
  if(program<=1||vao<=1){state=-1;}else{
   eye=gpu.locate(device,program,"eye");basis=gpu.locate(device,program,"basis");
   optics=gpu.locate(device,program,"optics");roll=gpu.locate(device,program,"roll");
   i32 owner=io.root(18);i32 imports=wasm.import_object();i32 scene=wasm.import_object();i32 number=wasm.import_object();i32 view=wasm.import_object();i32 webgl=wasm.import_object();
   bool linked=eye>1&&basis>1&&optics>1&&roll>1&&
    wasm.export_install(scene,"drift_horizon",engine,"drift_horizon")&&wasm.export_install(scene,"scan_value",engine,"scan_value")&&
    wasm.export_install(scene,"flight_record_value",engine,"flight_record_value")&&wasm.export_install(scene,"visual_record_value",engine,"visual_record_value")&&
    wasm.export_install(number,"drift_sqrt",owner,"opening_drift_sqrt")&&wasm.export_install(view,"bind_camera",owner,"opening_drift_camera")&&
    wasm.export_install(webgl,"define_uniform",owner,"opening_relay_gl_define")&&wasm.export_install(webgl,"execute",owner,"opening_relay_gl_execute")&&
    wasm.namespace_install(imports,"drift_scene",scene)&&wasm.namespace_install(imports,"drift_numeric",number)&&
    wasm.namespace_install(imports,"drift_view",view)&&wasm.namespace_install(imports,"native_webgl",webgl);
   i32 missing=if(linked){contract.missing(module,imports)}else{0};
   if(missing>1&&contract.size(missing)==0){state=2;load.instantiate(module,imports,756,760);}else{state=-1;};
   io.release(missing);io.release(webgl);io.release(view);io.release(number);io.release(scene);io.release(imports);io.release(owner);
  };
 };
};
unit(i32,i32) event=fn(tag,value){
 if(tag==760&&(state==1||state==2)){state=-1;};
 if(state==1&&tag==748){if(load.bytes(value,749,760)!=1){state=-1;};};
 if(state==1&&tag==749){load.compile(value,750,760);};
 if(state==1&&tag==750){module=io.retain(value);};
 if(state==1&&(tag==752||tag==754)){
  i32 good=io.get(value,"ok");bool accepted=good==3;io.release(good);
  if(!accepted){state=-1;}else{i32 body=io.call0(value,"text");io.settle(body,tag+1,760);io.release(body);};
 };
 if(state==1&&(tag==753||tag==755)){
  u64 slot=if(tag==753){0}else{1};texts[slot]=io.retain(value);
 };
 link();
 if(state==2&&tag==756){
  policy=wasm.exports(value);
  if(policy<=1){state=-1;}else{
   items=unsafe{io_port.list(null,0)};uniforms=unsafe{io_port.list(null,0)};
   io.release(io.call2(items,"push",io.handle(vao),io.handle(1)));
   if(gl_port.begin(policy,device,program,items,uniforms)!=1){state=-1;}else{
    io.release(io.call0(policy,"_start"));io.release(io.call0(policy,"drift_locations"));
    state=if(gl_port.finish()==1){3}else{-1};
   };
  };
 };
};
f64(f64) visual=fn(lane){
 i32 record=io.call1(engine,"visual_record_value",io.scalar(lane));f64 value=io.numeric(record);io.release(record);value
};
# OWNERSHIP: WebGL state is borrowed only on the first actual draw. Clocks
# OWNERSHIP: with no Drift geometry never synchronize on render state queries.
struct copy SavedDraw {
 i32 vao;
 i32 program;
 i32 depth_mask;
 i32 blend;
 i32 rgb_source;
 i32 rgb_destination;
 i32 alpha_source;
 i32 alpha_destination;
}
SavedDraw empty_state={.vao=0;.program=0;.depth_mask=0;.blend=0;.rgb_source=0;.rgb_destination=0;.alpha_source=0;.alpha_destination=0;};
SavedDraw previous=empty_state;
bool saved=false;
i32(f64) parameter=fn(key){io.call1(device,"getParameter",io.scalar(key))};
unit() borrow_state=fn{
 if(!saved){
  previous={.vao=parameter(34229.0);.program=parameter(35725.0);.depth_mask=parameter(2930.0);
   .blend=io.call1(device,"isEnabled",io.scalar(3042.0));.rgb_source=parameter(32969.0);.rgb_destination=parameter(32968.0);
   .alpha_source=parameter(32971.0);.alpha_destination=parameter(32970.0);};
  saved=true;
 };
};
unit() restore_state=fn{
 if(saved){
  gpu.vertex_array(device,previous.vao);gpu.activate(device,previous.program);
  gpu.depth_mask(device,previous.depth_mask==3);gpu.state(device,3042.0,previous.blend==3);
  io.release(io.call4(device,"blendFuncSeparate",io.handle(previous.rgb_source),io.handle(previous.rgb_destination),io.handle(previous.alpha_source),io.handle(previous.alpha_destination)));
  io.release(previous.alpha_destination);io.release(previous.alpha_source);io.release(previous.rgb_destination);io.release(previous.rgb_source);
  io.release(previous.blend);io.release(previous.depth_mask);io.release(previous.program);io.release(previous.vao);
  previous=empty_state;saved=false;
 };
};
f64 drawing_lens=1.0;
unit() camera=fn{
 if(drawing){
  borrow_state();
  gpu.activate(device,program);
  gpu.uniform3f(device,eye,visual(38.0),visual(39.0),visual(40.0));
  gpu.uniform4f(device,basis,visual(54.0),visual(55.0),visual(56.0),visual(57.0));
  gpu.uniform2f(device,optics,visual(44.0)*drawing_lens,visual(45.0)*drawing_lens);
  gpu.uniform2f(device,roll,visual(46.0),visual(47.0));
 };
};
f64(f64) sqrt=fn(value){if(value>=0.0&&value-value==0.0){trig.root_scaled(value,1.0)}else{0.0}};
i32() clear=fn{
 if(state!=3||drawing){0}else{io.release(io.call0(policy,"drift_clear"));1}
};
i32(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) draw=fn(active,playing,station,hidden,tracked,time,a,b,raster,lens){
 if(state!=3||drawing||gl_port.begin(policy,device,program,items,uniforms)!=1){0}else{
  drawing_lens=lens;drawing=true;
  io.release(io.call9(policy,"drift_observed",io.scalar(active),io.scalar(playing),io.scalar(station),io.scalar(hidden),io.scalar(tracked),
   io.scalar(time),io.scalar(a),io.scalar(b),io.scalar(raster)));
  drawing=false;
  i32 complete=gl_port.finish();
  restore_state();
  complete
 }
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
load=namespace orbital "browser_component_load.w";
wasm=namespace orbital "browser_wasm.w";
contract=namespace orbital "single_browser_module_contract.w";
resources=namespace orbital "single_browser_opening_resources.w";
document=namespace orbital "single_browser_opening_menu_document.w";
presented=namespace orbital "single_browser_presented_view.w";

# OWNERSHIP: The original warning WASM owns messages, projection and visibility.
# OWNERSHIP: Input is the real presented camera, Mission and engine, not a synthetic receipt.
i32 state=0;
i32 compiled=0;
i32 active=0;
bool valid_ink=false;
bool warning_invalid=false;
f64[3] ink_pose=[0.0,0.0,0.0];
i32() status=fn{state};
i32(i32) fetch_pin=fn(selector){
 if(state!=0||selector<=1){0}else{
  i32 url=resources.url(selector,8);
  if(url<=1){io.release(url);0}else{
   i32 fetch=io.root(16);i32 request=io.invoke1(fetch,io.handle(url));
   state=1;io.settle(request,730,734);
   io.release(request);io.release(fetch);io.release(url);1
  }
 }
};
bool() declared=fn{state!=0};
unit(i32,i32) event=fn(tag,value){
 if(tag==734&&state>=1&&state<6){state=-1;};
 if(tag==730&&state==1){
  if(load.bytes(value,731,734)==1){state=2;}else{state=-1;};
 };
 if(tag==731&&state==2){state=3;load.compile(value,732,734);};
 if(tag==732&&state==3){compiled=io.retain(value);state=4;};
 if(tag==733&&state==5){
  i32 exports=wasm.exports(value);
  i32 init=if(exports>1){io.get(exports,"_start")}else{0};
  i32 method=if(exports>1){io.get(exports,"warning_observe_view")}else{0};
  if(init<=1||method<=1){io.release(exports);state=-1;}else{
   io.release(io.call0(exports,"_start"));active=exports;state=6;
  };
  io.release(method);io.release(init);
 };
};
i32(i32,i32) link=fn(engine,mission){
 if(state!=4||engine<=1||mission<=1){0}else{
  i32 owner=io.root(18);
  i32 imports=wasm.import_object();i32 scene=wasm.import_object();i32 role=wasm.import_object();i32 view=wasm.import_object();
  bool basic=document.bind(imports,owner);
  i32 dom=io.get(imports,"native_document");
  bool linked=basic&&dom>1&&wasm.export_install(dom,"style_rotation",owner,"opening_warning_rotation")&&
   wasm.export_install(scene,"visor_alert",engine,"visor_alert")&&wasm.export_install(scene,"visor_alert_value",engine,"visor_alert_value")&&
   wasm.export_install(role,"mission_display_value",mission,"mission_display_value")&&wasm.export_install(view,"ink",owner,"opening_warning_ink")&&
   wasm.namespace_install(imports,"warning_scene",scene)&&wasm.namespace_install(imports,"warning_mission",role)&&wasm.namespace_install(imports,"warning_view",view);
  i32 missing=if(linked){contract.missing(compiled,imports)}else{0};
  if(missing>1&&contract.size(missing)==0){state=5;load.instantiate(compiled,imports,733,734);}else{state=-1;};
  io.release(missing);io.release(dom);io.release(view);io.release(role);io.release(scene);io.release(imports);io.release(owner);
  if(state==5){1}else{0}
 }
};
unit(i32,i32,f64,i32) rotation=fn(address,count,degrees,units){
 if(document.memory>1&&!document.failed&&units==1&&degrees-degrees==0.0){
  i32 target=document.node(address,count);i32 key=io.string("transform");i32 prefix=io.string("rotate(");i32 suffix=io.string("deg)");
  i32 factory=io.root(25);i32 numeric=io.invoke1(factory,io.scalar(degrees));
  i32 first=document.concat(prefix,numeric);i32 value=document.concat(first,suffix);
  document.apply_style(target,key,value,false);
  io.release(value);io.release(first);io.release(numeric);io.release(factory);
  io.release(suffix);io.release(prefix);io.release(key);io.release(target);
 }else{warning_invalid=true;};
};
unit(i32,f64,f64,f64) ink=fn(channel,x,y,angle){
 if(document.memory>1&&!document.failed&&channel==0&&x-x==0.0&&y-y==0.0&&angle-angle==0.0){
  ink_pose=[x,y,angle];valid_ink=true;
 }else{warning_invalid=true;};
};
f64(i32) ink_field=fn(lane){
 if(lane==3){if(valid_ink){1.0}else{0.0}}
 else{if(valid_ink&&lane>=0&&lane<3){ink_pose[core.int_extend<u64>(lane)]}else{0.0}}
};
i32(f64,f64,bool) render=fn(is_active,playing,visible){
 if(state!=6||document.begin(active)!=1){0}else{
  valid_ink=false;warning_invalid=false;
  presented.Rect rect=presented.bounds;
  i32 result=io.call10(active,"warning_observe_view",io.scalar(is_active),io.scalar(playing),
   io.scalar(if(visible){1.0}else{0.0}),io.scalar(if(presented.same_mesh()){1.0}else{0.0}),
   io.scalar(presented.depth_a),io.scalar(presented.depth_b),io.scalar(rect.height),io.scalar(rect.left),io.scalar(rect.top),io.scalar(rect.width));
  f64 warning=io.numeric(result);io.release(result);
  i32 receipt=document.finish();
  if(receipt==1&&!warning_invalid&&(!valid_ink&&warning==0.0||valid_ink&&warning>=1.0&&warning<=4.0)){1}else{valid_ink=false;0}
 }
};
%%end

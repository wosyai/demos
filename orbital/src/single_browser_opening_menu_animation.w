%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
doc=namespace orbital "single_browser_opening_menu_document.w";
types=extern wasm "browser" { i32(i32) kind; };
port=extern wasm "browser" { unsafe i32(*?u8,i32) list; };
wasi=extern wasm "wasi_snapshot_preview1" { unit(i32) proc_exit; };
# SOURCE: The canonical Menu chooses node, keyframes and duration. Host remains generic.
i32 target=0;
i32 frames=0;
i32 length=0;
bool(f64) finite=fn(value){value-value==0.0};
bool(i32) callable=fn(node){i32 fn_handle=io.get(node,"animate");bool supported=types.kind(fn_handle)==9;io.release(fn_handle);supported};
i32(i32,i32) available=fn(address,count){
 i32 node=doc.node(address,count);i32 supported=if(node>1&&callable(node)){1}else{0};io.release(node);supported
};
unit(i32,i32) cancel_previous=fn(animations,index){
 i32 item=io.call1(animations,"at",io.scalar(core.sint_to_float<f64>(index)));
 if(item>1){io.release(io.call0(item,"cancel"));io.release(item);cancel_previous(animations,index+1);};
};
unit(i32,i32) begin=fn(address,count){
 if(target>1){wasi.proc_exit(87);}else{
  i32 node=doc.node(address,count);
  if(node<=1||!callable(node)){io.release(node);wasi.proc_exit(87);}else{
   i32 running=io.call0(node,"getAnimations");
   if(running>1){cancel_previous(running,0);};io.release(running);
   target=node;frames=unsafe{port.list(null,0)};length=0;
  };
 };
};
unit(f64,f64) opacity=fn(offset,value){
 if(target<=1||length>=1024||!(offset>=0.0&&offset<=1.0&&value>=0.0&&value<=1.0)){wasi.proc_exit(87);}else{
  i32 frame=wasm.import_object();i32 a=io.number(offset);i32 b=io.number(value);
  io.set(frame,"offset",a);io.set(frame,"opacity",b);
  io.release(io.call1(frames,"push",io.handle(frame)));
  io.release(b);io.release(a);io.release(frame);length=length+1;
 };
};
unit(f64) play=fn(duration){
 if(target<=1){wasi.proc_exit(87);}else{
  i32 node=target;i32 packet=frames;i32 count=length;
  target=0;frames=0;length=0;
  bool valid=finite(duration)&&duration>=0.0&&count>0;
  if(valid){io.release(io.call2(node,"animate",io.handle(packet),io.scalar(duration)));};
  io.release(packet);io.release(node);
  if(!valid){wasi.proc_exit(87);};
 };
};
bool(i32,i32) install=fn(target_port,owner){
 wasm.export_install(target_port,"animation_available",owner,"opening_menu_animation_available")&&
 wasm.export_install(target_port,"animation_begin",owner,"opening_menu_animation_begin")&&
 wasm.export_install(target_port,"animation_opacity",owner,"opening_menu_animation_opacity")&&
 wasm.export_install(target_port,"animation_play",owner,"opening_menu_animation_play")
};
%%end

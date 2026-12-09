%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
doc=namespace orbital "single_browser_opening_menu_document.w";
# SOURCE: A real browser timer, with WOSY ownership and no additional browser bridge.
i32 pending=0;
i32 generation=0;
i32 active=0;
i32 consumer=0;
i32(i32) attach=fn(menu){
 if(consumer>1||menu<=1){0}else{
  i32 callback=io.get(menu,"zoom_document_timer");
  if(callback<=1){0}else{io.release(callback);consumer=io.retain(menu);1}
 }
};
unit(i32) cancel=fn(slot){
 if(slot==0&&pending>1){
  i32 window=io.root(1);
  io.release(io.call1(window,"clearTimeout",io.handle(pending)));
  io.release(window);io.release(pending);pending=0;active=0;
 };
};
unit(i32,i32) start=fn(slot,delay){
 if(slot==0&&delay>=0&&consumer>1&&generation<2147483647){
  cancel(slot);
  generation=generation+1;
  i32 window=io.root(1);
  i32 callback=io.callback(555);
  pending=io.call3(window,"setTimeout",io.handle(callback),io.scalar(core.sint_to_float<f64>(delay)),io.scalar(core.sint_to_float<f64>(generation)));
  if(pending>1){active=generation;};
  io.release(callback);io.release(window);
 };
};
unit(i32) event=fn(value){
 if(pending>1&&consumer>1&&active>0&&io.numeric(value)==core.sint_to_float<f64>(active)){
  io.release(pending);pending=0;active=0;
  if(doc.begin(consumer)==1){
   io.release(io.call1(consumer,"zoom_document_timer",io.scalar(0.0)));
   doc.finish();
  };
 };
};
bool(i32,i32) install=fn(target,owner){
 wasm.export_install(target,"timer_start",owner,"opening_menu_timer_start")&&
 wasm.export_install(target,"timer_cancel",owner,"opening_menu_timer_cancel")
};
%%end

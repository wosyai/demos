%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
cross=namespace orbital "browser_cross_memory_text.w";
doc=namespace orbital "single_browser_opening_menu_document.w";
port=extern wasm "browser" {unsafe i32(*?u8,i32) list;};
# SOURCE: Menu computes the layout and labels. WOSY owns the typed receipts.
# SOURCE: No desktop movement or visor callback is installed here.
motion_types=extern wasm "browser" {i32(i32) kind;};
motion_fail=extern wasm "wasi_snapshot_preview1" {unit(i32) proc_exit;};
i32 motion_provider=0;
i32(i32) attach_motion=fn(candidate){
 if(candidate<=1||motion_provider>1){0}else{
  i32 fn_handle=io.get(candidate,"thumb_display");
  bool callable=motion_types.kind(fn_handle)==9;io.release(fn_handle);
  if(callable){motion_provider=io.retain(candidate);1}else{0}
 }
};
bool() has_motion=fn{motion_provider>1};
f64(i32,i32) motion_field=fn(stick,lane){
 if(motion_provider<=1||stick<0||stick>1||lane<0||lane>1){motion_fail.proc_exit(87);0.0}else{
  i32 value=io.call2(motion_provider,"thumb_display",io.scalar(core.sint_to_float<f64>(stick)),io.scalar(core.sint_to_float<f64>(lane)));
  bool valid=motion_types.kind(value)==2;
  f64 result=if(valid){io.numeric(value)}else{0.0};io.release(value);
  if(!valid){motion_fail.proc_exit(87);};
  result
 }
};
i32 rects=0;
i32(i32) exact_slot=fn(slot){if(slot>=0&&slot<128){slot}else{-1}};
i32() list=fn{unsafe{port.list(null,0)}};
i32() begin_layout=fn{if(rects>1){0}else{rects=list();1}};
i32() end_layout=fn{i32 layout_packet=rects;rects=0;layout_packet};
bool(f64) finite=fn(value){value-value==0.0};
unit(i32,f64,f64,f64,f64) rect=fn(slot,x,y,w,h){
 if(rects>1&&exact_slot(slot)>=0&&finite(x)&&finite(y)&&finite(w)&&finite(h)){
  i32 rect_entry=list();
  io.release(io.call5(rect_entry,"push",io.scalar(core.sint_to_float<f64>(slot)),io.scalar(x),io.scalar(y),io.scalar(w),io.scalar(h)));
  io.release(io.call1(rects,"push",io.handle(rect_entry)));io.release(rect_entry);
 };
};
i32 menu=0;
i32 memory=0;
i32 decoder=0;
i32 selected=0;
i32 measured=0;
i32 output=0;
i32 panel_row=0;
i32[3] caption=[0,0,0];
f64 box_left=0.0;
f64 box_top=0.0;
bool failed=false;
unit() reset_row=fn{
 io.release(measured);io.release(selected);
 io.release(caption[0]);io.release(caption[1]);io.release(caption[2]);
 selected=0;measured=0;caption=[0,0,0];
};
i32(i32,f64,f64) begin=fn(module,left,top){
 if(menu>1||module<=1||!finite(left)||!finite(top)){0}else{
  i32 source=io.get(module,"memory");i32 codec=cross.decoder();
  if(source<=1||codec<=1||doc.begin(module)!=1){io.release(codec);io.release(source);0}else{
   menu=io.retain(module);memory=source;decoder=codec;
   box_left=left;box_top=top;failed=false;output=list();1
  }
 }
};
i32() finish=fn{
 if(menu<=1){0}else{
  i32 document_ok=doc.finish();
  i32 result=if(failed||document_ok!=1){0}else{
   i32 packet=list();io.release(io.call2(packet,"push",io.handle(panel_row),io.handle(output)));packet
  };
  reset_row();io.release(panel_row);io.release(output);io.release(decoder);io.release(memory);io.release(menu);
  panel_row=0;output=0;decoder=0;memory=0;menu=0;failed=false;result
 }
};
i32(i32) select_row=fn(slot){
 if(menu<=1||failed||slot<0||slot>=18){-1}else{
  reset_row();
  io.release(io.call1(menu,"interface_document_node",io.scalar(core.sint_to_float<f64>(slot))));
  selected=doc.take_selection();
  if(selected<=1){-1}else{
   i32 hidden=io.get(selected,"hidden");i32 state=if(hidden==3){0}else{1};
   io.release(hidden);state
  }
 }
};
f64(std.utf8) dimension=fn(key){
 if(measured<=1&&selected>1){measured=io.call0(selected,"getBoundingClientRect");};
 i32 value=if(measured>1){io.get(measured,key)}else{0};
 f64 result=io.numeric(value);io.release(value);result
};
f64(i32) node_field=fn(lane){
 if(selected<=1||failed){-1.0}else{
  if(lane==0){dimension("left")}
  else{if(lane==1){dimension("top")}
  else{if(lane==2){dimension("width")}
  else{if(lane==3){dimension("height")}
  else{if(lane==5){
   i32 query=io.string(":hover");i32 raw=io.call1(selected,"matches",io.handle(query));
   f64 result=if(raw==3){1.0}else{0.0};io.release(raw);io.release(query);result
  }else{if(lane==4){
   # SOURCE: The existing document owns focus; reading it changes no focus or input.
   i32 document=io.root(0);i32 active=io.get(document,"activeElement");
   i32 held=if(active>1){io.call1(active,"isSameNode",io.handle(selected))}else{0};
   f64 result=if(held==3){1.0}else{0.0};
   io.release(held);io.release(active);io.release(document);result
  }else{-1.0}}}}}}
 }
};
unit(i32,i32,i32) text=fn(part,address,count){
 if(menu>1&&!failed){
  if(part<0||part>=3||count<0||count>16384){failed=true;}else{
   u64 lane=core.int_extend<u64>(part);
   i32 source=cross.read(decoder,memory,address,count);
   if(source<=1){failed=true;}else{io.release(caption[lane]);caption[lane]=source;};
  };
 };
};
unit(f64,f64,f64,f64) position=fn(x,y,w,h){
 if(selected>1&&!failed){
  if(doc.select_style_target(selected)==1){
   io.release(io.call6(menu,"menu_position",io.scalar(box_left),io.scalar(box_top),io.scalar(x),io.scalar(y),io.scalar(w),io.scalar(h)));
   doc.clear_style_target();io.release(measured);measured=0;
  }else{failed=true;};
 };
};
i32(f64,f64,f64,f64) packet_rect=fn(x,y,w,h){
 i32 packet=list();io.release(io.call4(packet,"push",io.scalar(x),io.scalar(y),io.scalar(w),io.scalar(h)));packet
};
i32() labels=fn{
 i32 packet=list();io.release(io.call3(packet,"push",io.handle(caption[0]),io.handle(caption[1]),io.handle(caption[2])));packet
};
i32(i32) row_labels=fn(slot){
 if(caption[0]>1||caption[1]>1||caption[2]>1){labels()}else{
  io.release(io.call1(menu,"interface_shortcut_text_node",io.scalar(core.sint_to_float<f64>(slot))));
  i32 shortcut=doc.take_selection();i32 value=io.get(if(shortcut>1){shortcut}else{selected},"textContent");
  i32 string=if(value>1){io.retain(value)}else{io.string("")};
  i32 packet=io.list1(io.handle(string));
  io.release(string);io.release(value);io.release(shortcut);packet
 }
};
unit(f64,f64,f64,f64) panel=fn(x,y,w,h){
 if(menu>1&&!failed){
  if(finite(x)&&finite(y)&&finite(w)&&finite(h)){
   i32 location=packet_rect(x,y,w,h);i32 copy=labels();
   io.release(panel_row);panel_row=list();io.release(io.call2(panel_row,"push",io.handle(location),io.handle(copy)));
   io.release(copy);io.release(location);
  }else{failed=true;};
 };
};
unit(i32,i32,f64,f64,f64,f64,i32,i32,i32,f64,f64) row=fn(slot,kind,x,y,w,h,focus,hover,style,dx,dy){
 if(menu>1&&!failed){
  if(selected>1&&slot>=0&&slot<18&&kind>=0&&finite(x)&&finite(y)&&finite(w)&&finite(h)&&finite(dx)&&finite(dy)){
   i32 location=packet_rect(x,y,w,h);i32 copy=row_labels(slot);
   i32 data=list();
   io.release(io.call5(data,"push",io.scalar(core.sint_to_float<f64>(slot)),io.scalar(core.sint_to_float<f64>(kind)),
    io.scalar(core.sint_to_float<f64>(focus)),io.scalar(core.sint_to_float<f64>(hover)),io.scalar(core.sint_to_float<f64>(style))));
   io.release(io.call2(data,"push",io.scalar(dx),io.scalar(dy)));
   i32 record=list();io.release(io.call3(record,"push",io.handle(location),io.handle(copy),io.handle(data)));
   io.release(io.call1(output,"push",io.handle(record)));
   io.release(record);io.release(data);io.release(copy);io.release(location);
  }else{failed=true;};
 };
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 layout=wasm.import_object();i32 frame=wasm.import_object();
  bool ok=wasm.export_install(layout,"rect",owner,"opening_menu_layout_rect")&&
   wasm.export_install(frame,"select_row",owner,"opening_menu_surface_select")&&
   wasm.export_install(frame,"node_field",owner,"opening_menu_surface_node_field")&&
   wasm.export_install(frame,"motion_field",owner,"opening_menu_surface_motion_field")&&
   wasm.export_install(frame,"position",owner,"opening_menu_surface_position")&&
   wasm.export_install(frame,"panel",owner,"opening_menu_surface_panel")&&
   wasm.export_install(frame,"text",owner,"opening_menu_surface_text")&&
   wasm.export_install(frame,"row",owner,"opening_menu_surface_row")&&
   wasm.namespace_install(imports,"menu_layout_view",layout)&&wasm.namespace_install(imports,"menu_surface_view",frame);
  io.release(frame);io.release(layout);ok
 }
};
%%end

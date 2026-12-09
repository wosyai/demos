%%start
observe=namespace menu_presentation "observation.w";
ink=namespace menu_presentation "control_ink.w";
unit(i32,f64,f64,f64,f64,i32,i32,i32,i32,i32,i32) ink_item=fn(kind,x,y,w,h,focus,hover,caption,danger,value,mark){ink.item(kind,x,y,w,h,focus,hover,caption,danger,value,mark);};
unit(i32,f64,f64,f64,f64,f64,f64) ink_thumb=fn(i,x,y,w,h,dx,dy){ink.knob(i,x,y,w,h,dx,dy);};
f64(f64,f64,f64,i32) ink_density=fn(w,h,pixels,paused){ink.density(w,h,pixels,paused)};
f64(i32) ink_veil=fn(paused){ink.veil(paused)};
i32(i32,i32,i32,i32,i32,i32,i32) menu_ink_recipe=fn(state,address,held,touch,network,relay,retry){
 if(state==0){0}else{if(state==2){if(address>=18){0}else{5|(if(address==4){8}else{0})}}else{
  bool stick=touch!=0&&(address==15||address==16);
  i32 obstruction=if(address==15){2}else{4};
  bool flight=address==18||address==19||(network!=0&&(address==20||address==21))||(address==23&&relay!=0&&retry!=0);
  bool message=address==22&&relay!=0&&retry==0;
  (if(address==14){1}else{0})+(if(stick){2|(if((held&obstruction)==0){16}else{0})}else{0})+
   (if(flight){3}else{0})+(if(message){4}else{0})
 }}
};
i32 current_flight_buttons=0;
i32 current_relay_controls=0;
i32 current_secondary_action=0;
i32 current_network_controls=0;
unit(i32) interface_network_controls=fn(visible){current_network_controls=visible;};
i32() interface_secondary_receipt=fn{current_secondary_action};
i32() interface_relay_visible=fn{current_relay_controls&1};
i32(i32,i32,i32) interface_live_ink=fn(state,address,held){
 menu_ink_recipe(state,address,held,(current_flight_buttons>>1)&1,current_network_controls,
  current_relay_controls&1,(current_relay_controls>>1)&1)
};
i32(i32,i32) interface_shortcut_visible=fn(address,native_visible){
 if(address==18){if(current_secondary_action!=0){1}else{0}}
 else{if(address==19){(current_flight_buttons>>6)&1}
 else{if(address==22){current_relay_controls&1}
 else{if(address==23){(current_relay_controls>>1)&1}else{native_visible}}}}
};
i32(i32,i32,i32,i32) interface_ink_route=fn(state,address,held,native_visible){
 i32 style=interface_live_ink(state,address,held);
 i32 kind=style&7;
 if(address>=18){
  if(kind!=0&&interface_shortcut_visible(address,native_visible)!=0){style}else{0}
 }else{
  i32 position=if(kind==5){1}else{if(kind==1){2}else{0}};
  i32 motion=if(kind==2){address-14}else{0};
  style|(position<<5)|(motion<<7)
 }
};
f64[4][10] hud_ink=[
 [14.0,16.0,12.0,690.0],[19.0,15.0,12.0,690.0],[10.0,32.0,14.0,740.0],
 [10.0,48.0,13.0,700.0],[19.0,15.0,12.0,700.0],[0.0,28.0,12.0,670.0],
 [0.0,0.0,0.0,745.0],[10.0,37.0,12.0,650.0],[10.0,23.0,13.4,710.0],
 [14.0,39.0,13.0,630.0]
];
f64(i32,i32) hud_ink_token=fn(row,lane){hud_ink[core.int_extend<u64>(row)][core.int_extend<u64>(lane)]};
i32(i32,i32,i32,i32,i32) hud_metric=fn(order,speed,fuel,oxygen,altitude){
 if(order==0){speed+fuel+oxygen+altitude}else{
 if(order==1&&speed!=0){1}else{if(order==2&&fuel!=0){2}else{
 if(order==3&&oxygen!=0){3}else{if(order==4&&altitude!=0){4}else{0}}}}}
};
f64[7] hud_margin=[24.0,25.0,20.0,15.0,0.54,16.0,17.0];
f64(i32,f64) hud_text_width=fn(lane,width){
 f64 margin=hud_margin[core.int_extend<u64>(lane)];if(lane==4){width*margin}else{width-margin}
};
i32(i32) hud_observer_mask=fn(field){
 if(field==2){3}else{if(field==9){5}else{
 if(field<10){1}else{if(field<15){2}else{if(field<18){4}else{if(field<23){8}else{0}}}}
 }}
};
i32(i32,i32,i32,i32) hud_dirty_layers=fn(route,status,alert,other){route+status*2+alert*4+other*8};
i32(i32,f64,f64) hud_prompt_fits=fn(eligible,y,height){if(eligible!=0&&y<=height-6.0){1}else{0}};
i32(i32,i32,i32,i32) hud_telemetry_rows=fn(fuel,capacity,speed,oxygen){
 if(fuel!=0&&capacity!=0){1+2*speed+4*oxygen}else{0}
};
f64(i32,i32,f64) hud_layout=fn(id,flag,width){
 if(id==0){if(flag!=0){11.0}else{15.0}}
 else{if(id==1){if(flag!=0){26.0}else{32.0}}
 else{if(id==2){if(flag!=0){40.0}else{48.0}}
 else{if(id==3){if(flag!=0){16.25}else{13.4}}
 else{if(id==4){if(flag!=0){800.0}else{710.0}}
 else{if(id==5){if(width<58.0){width}else{58.0}}
 else{width-6.0}}}}}}
};
i32(i32,i32,i32,i32,i32) hud_choice=fn(op,a,b,c,d){
 if(op==0){if(a==2&&b<2){1}else{0}}
 else{if(op==1){if(a!=0&&b!=0){if(c!=0){1}else{0}}else{2}}
 else{if(op==2){if(a!=0){a}else{if((b!=0&&c!=0)||d==0){4}else{3}}}
 else{if(op==3){if(a==0&&b!=0&&c!=0){1}else{0}}
 else{if(op==4){if(a!=0){1}else{if(b!=0){2}else{0}}}
 else{if(op==5){if(a==1||a==2){a}else{0}}else{if(a!=0){1}else{0}}}}}}}
};
i32(i32,i32,i32,i32,i32) hud_blocks=fn(section,other,alert,metric,ratio){
 (if(section!=0){1}else{0})+(if(other!=0){2}else{0})+(if(alert!=0){4}else{0})+
 (if(metric==2&&ratio!=0){8}else{0})
};
bool(i32) hud_space=fn(c){
 (c>=9&&c<=13)||c==32||c==160||c==5760||(c>=8192&&c<=8202)||c==8232||
 c==8233||c==8239||c==8287||c==12288||c==65279
};
i32 copy_from=0;
i32 copy_until=0;
bool copy_seen=false;
bool copy_equal=false;
i32(i32,i32,i32) hud_copy=fn(op,a,b){
 if(op==0){copy_from=0;copy_until=0;copy_seen=false;0}
 else{if(op==1){
  if(!hud_space(a)){if(!copy_seen){copy_from=b;copy_seen=true;};copy_until=b+1;};0
 }else{if(op==2){copy_from}
 else{if(op==3){copy_until}
 else{if(op==4){copy_equal=a==b;0}
 else{if(op==5){copy_equal=copy_equal&&a==b;0}
 else{if(copy_equal){1}else{0}}}}}}}
};
i32(i32,f64,f64) menu_ink_visible=fn(enabled,w,h){if(enabled!=0&&w>=1.0&&h>=1.0){1}else{0}};
bool menu_ink_uploaded=false;
i32 menu_ink_next_knob=0;
i32(i32,i32,i32,f64,f64) menu_ink_receipt=fn(op,a,b,w,h){
 if(op==0){
  menu_ink_next_knob=0;
  if(menu_ink_visible(a,w,h)!=0){2}else{
   bool was=menu_ink_uploaded;menu_ink_uploaded=false;observe.clear_menu();
   if(was){1}else{0}
  }
 }else{if(op==1){
  if(hud_choice(0,a,menu_ink_next_knob,0,0)!=0){
   i32 assigned_knob=menu_ink_next_knob;menu_ink_next_knob=assigned_knob+1;assigned_knob
  }else{-1}
 }else{if(op==2){hud_choice(1,if(menu_ink_uploaded){1}else{0},a,b,0)}
 else{if(op==3){menu_ink_uploaded=true;0}
 else{if(menu_ink_uploaded){1}else{0}}}}}
};
i32() menu_observe=fn{
 i32 difference=observe.prepare_menu();
 if(difference<0){-1}else{menu_ink_receipt(2,if((difference&1)==0){1}else{0},difference>>1,0.0,0.0)}
};
unit() menu_observed=fn{observe.publish_menu();menu_ink_receipt(3,0,0,0.0,0.0);};
i32(f64,f64) menu_ink_pixels=fn(dimension,scale){
 f64 fraction=dimension*scale;
 i32 base=core.float_to_sint_trunc<i32>(fraction);
 if(fraction>core.sint_to_float<f64>(base)){base+1}else{base}
};
f64(i32,f64,f64,f64,i32) menu_ink_canvas=fn(lane,width,height,density,paused){
 f64 scale=ink.density(width,height,density,paused);
 f64 backing_width=core.sint_to_float<f64>(menu_ink_pixels(width,scale));
 f64 backing_height=core.sint_to_float<f64>(menu_ink_pixels(height,scale));
 if(lane==0){backing_width}else{if(lane==1){backing_height}else{
  if(lane==2){backing_width/width}else{backing_height/height}
 }}
};
layout=namespace menu_presentation "layout.w";
unit(f64,f64,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) waypoint_zone=fn(w,h,edge,u,v,ax,ay,aw,ah,bx,by,bw,bh){
 layout.direction_cue(w,h,edge,u,v,ax,ay,aw,ah,bx,by,bw,bh)
};

i32(f64,f64,i32,f64,f64,f64,f64,i32,i32) visor_zones=fn(w,h,coarse,l,r,t,b,leave,placement){layout.visor(w,h,coarse,l,r,t,b,leave,placement)};
unit(f64,f64,f64,f64,f64,f64,i32) menu_zones=fn(w,h,l,r,t,b,count){layout.interface(w,h,l,r,t,b,count)};
std = namespace std "bootstrap.w";
view = extern wasm "menu_view" { unsafe unit(i32,i32,*?u8,u32) text; unit(i32) integer; };
i32 slot=0;
i32 part=0;
bool record_interface_rows=false;
# OWNERSHIP: Interface text below comes only from authored static literals.
# OWNERSHIP: The browser consumes the lengths and spans synchronously.
struct copy SurfaceText { *?u8 data; u32 length; }
SurfaceText empty_surface_text={.data=null;.length=0;};
SurfaceText[54] retained_surface_text=[empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text,empty_surface_text];
bool capture_surface_text=false;
unit(i32) reset_surface_text=fn(lane){
 if(lane<54){retained_surface_text[core.int_extend<u64>(lane)]=empty_surface_text;reset_surface_text(lane+1);};
};
unit(i32) interface_capture_text=fn(enabled){
 if(enabled!=0){reset_surface_text(0);};
 capture_surface_text=enabled!=0;
};
bool interface_document_copy=false;
bool zoom_document_copy=false;
i32 interface_rows=0;
unit(std.utf8) emit=fn(s){
 if(record_interface_rows&&slot>0){interface_rows=interface_rows|(1<<slot);};
 if(capture_surface_text){
  if(slot>=0&&slot<18&&part>=0&&part<3){
   retained_surface_text[core.int_extend<u64>(slot*3+part)]={.data=s.data;.length=core.int_trunc<u32>(s.length);};
  };
 }else{unsafe{view.text(slot,part,s.data,core.int_trunc<u32>(s.length));};};
 if(zoom_document_copy){unsafe{flight_document.stage_text(0,1,s.data,core.int_trunc<u32>(s.length));};};
 if(interface_document_copy){interface_stage(slot,part,s);};

};
std.utf8(i32,i32) timing_document_copy=fn(line,flag){
 if(line==0){"Local timing diagnostics"}else{if(line==1){if(flag==1){"Stop trace"}else{"Record trace"}}else{"Save trace"}}
};
unit(i32,i32) timing_copy=fn(line,flag){
 slot=0;part=0;
 if(line>=0&&line<=2){emit(timing_document_copy(line,flag));};
 if(line==3){if(flag==0){emit("renderer not reported");}else{if(flag==1){emit("software rasterizer");}else{emit("renderer not identified as software");};};};
 if(line==4){emit(" backing · rAF P90 ");};
 if(line==5){emit(" ms");};
};
i32(f64) timing_readout=fn(p90){
 slot=0;part=0;
 if(p90<0.0){emit("—");-1}else{1}
};
unit(i32,i32) opening_copy=fn(branded,field){
 if(branded!=0){
  slot=0;part=0;
  if(field==4){emit("Helmet systems starting.");};
  if(field==5){emit("Flight systems online.");};
 };
};
unit(i32) flight_document_phase=fn(phase){
 if(phase==0){flight_attribute("wosy-application","data-wosy-session","ready");}
 else{if(phase==1){flight_attribute("wosy-application","data-wosy-session","starting");}
 else{if(phase==2){flight_attribute("wosy-application","data-wosy-session","playing");}
 else{flight_attribute("wosy-application","data-wosy-session","");};};};
};
i32() menu_dom_precision=fn{1};
f64(i32,f64,f64) menu_dom_coordinate=fn(to_page,origin,point){
 if(to_page!=0){point+origin}else{point-origin}
};
native_dom=extern wasm "native_dom" {unsafe unit(*?u8,i32,f64,i32) style_pixel;};
u8[18] menu_dimensions=[108,101,102,116,116,111,112,119,105,100,116,104,104,101,105,103,104,116];
unit(f64,f64,f64,f64,f64,f64) menu_position=fn(ox,oy,x,y,w,h){
 i32 precision=menu_dom_precision();
 f64 page_x=menu_dom_coordinate(1,ox,x);
 f64 page_y=menu_dom_coordinate(1,oy,y);
 unsafe{
  native_dom.style_pixel(&?menu_dimensions[0],4,page_x,precision);
  native_dom.style_pixel(&?menu_dimensions[4],3,page_y,precision);
  native_dom.style_pixel(&?menu_dimensions[7],5,w,precision);
  native_dom.style_pixel(&?menu_dimensions[12],6,h,precision);
 };
};
unit() coast_copy=fn{timing_label("coast","Coast ×120");};
i32(i32,i32) hud_color=fn(layer,mode){art.color(layer,mode)};
i32 bounds_w=0;i32 bounds_h=0;
i32(i32,i32,i32) visor_bounds=fn(commit,width,height){
 if(commit!=0){bounds_w=width;bounds_h=height;0}else{
  if(width!=bounds_w||height!=bounds_h){1}else{0}
 }
};
i32(i32,i32) interface_copy=fn(value_length,long_length){
 if(long_length!=0){2}else{if(value_length!=0){emit(": ");1}else{0}}
};
i32(i32) interface_panel=fn(state){
 if(state==0){0}else{if(state==2){3}else{1}}
};
i32(f64,f64) interface_item_admission=fn(item_width,item_height){
 if(item_width<1.0||item_height<1.0){0}else{1}
};
i32(i32,i32,i32,i32,i32,i32,i32,i32) describe_interface=fn(phase,foreground,playing,coarse,camera,quality,audio,active){
 if(foreground==0||playing==0||(phase==0&&active==0)){0}else{
 if(phase==0){
  slot=14;part=0;if(coarse==1){emit("SYSTEM");}else{emit("SYSTEM / ESC");};
  if(coarse==1){
   slot=15;part=0;emit("FORWARD / BACK");slot=16;part=0;emit("SIDE / UP-DOWN");
  };
  1
 }else{
  slot=0;part=0;emit("EVA  /  SUIT LINK");slot=0;part=2;emit("POSITION AND MOMENTUM HELD");
  if(phase==1){
   slot=0;part=1;emit("Mission paused");
   slot=1;part=0;emit("Resume mission");part=2;emit("›");slot=2;part=0;emit("Suit options");part=2;emit("›");slot=3;part=0;emit("Flight controls");part=2;emit("›");
   slot=4;part=0;emit("Restart mission");slot=5;part=0;emit("Read Wosy source");part=2;emit("↗");
   2
  }else{if(phase==2){
   slot=0;part=1;emit("Suit options");slot=6;part=0;emit("Back to pause");part=2;emit("‹");
   slot=7;part=0;emit("Camera");part=1;if(camera==1){emit("THIRD PERSON");}else{emit("FIRST PERSON");};
   slot=8;part=0;emit("Render detail");part=1;if(quality==1){emit("FULL");}else{emit("AUTO");};
   slot=9;part=0;emit("Suit audio");part=1;if(audio==1){emit("ON");}else{emit("MUTED");};
   2
  }else{if(phase==3){
   slot=0;part=1;emit("Flight controls");slot=6;part=0;emit("Back to pause");part=2;emit("‹");
   if(coarse==1){
    slot=10;part=0;emit("Left stick");part=1;emit("FORWARD / BACK");slot=11;part=0;emit("Right stick");part=1;emit("STRAFE / VERTICAL");
    slot=12;part=0;emit("Drag view");part=1;emit("LOOK");slot=13;part=0;emit("Tap equipment");part=1;emit("USE");
    slot=17;part=0;emit("Pinch past 1× / spread");part=1;emit("3RD / 1ST PERSON");
    slot=17;part=3;emit("Spread two fingers to zoom in. Pinch inward past 1× for third person. Spread in third person to return.");
   }else{
    slot=10;part=0;emit("← / →, ↑ / ↓");part=1;emit("STRAFE / VERTICAL");slot=11;part=0;emit("W / S");part=1;emit("FORWARD / BACK");
    slot=12;part=0;emit("Mouse, A / D");part=1;emit("LOOK");slot=13;part=0;emit("Space");part=1;emit("USE NEARBY");slot=17;part=0;emit("Esc");part=1;emit("PAUSE");
   };
   2
  }else{0}}}
 }}
};
i32(i32,i32,i32,i32,i32,i32,i32,i32) interface_packet=fn(phase,foreground,playing,coarse,camera,quality,audio,active){
 interface_rows=0;record_interface_rows=true;
 i32 mode=describe_interface(phase,foreground,playing,coarse,camera,quality,audio,active);
 record_interface_rows=false;mode
};
unit(i32,i32,std.utf8) interface_stage=fn(address,piece,value){
 if((address==0&&piece==1)||(address>=14&&address<=16&&piece==0)){
  unsafe{flight_document.stage_text(address,0,value.data,core.int_trunc<u32>(value.length));};
 }else{if(address>0&&(address<14||address==17)){
  if(piece==0||piece==3){
   unsafe{flight_document.stage_text(address,0,value.data,core.int_trunc<u32>(value.length));};
  };
  if(piece==1&&value.length>0){
   std.utf8 separator=": ";
   unsafe{
    flight_document.stage_text(address,1,separator.data,core.int_trunc<u32>(separator.length));
    flight_document.stage_text(address,1,value.data,core.int_trunc<u32>(value.length));
   };
  };
 };};
};
unit(i32,i32,std.utf8) document_copy_field=fn(address,aria,id){
 unsafe{flight_document.present_text(address,aria,id.data,core.int_trunc<u32>(id.length));};
};
unit(i32,std.utf8) interface_apply=fn(address,id){
 if(address>0&&(address<14||address==17)){
  i32 hide=if((interface_rows&(1<<address))==0){1}else{0};
  unsafe{flight_document.hidden(id.data,core.int_trunc<u32>(id.length),hide);};
 };
 i32 aria=if(address==15||address==16){1}else{0};
 document_copy_field(address,aria,id);
};
unit(i32,i32,std.utf8) interface_target=fn(request,address,id){
 if(request<0){interface_apply(address,id);}else{if(request==address){
  unsafe{flight_document.select_node(id.data,core.int_trunc<u32>(id.length));};
 };};
};
unit(i32) interface_targets=fn(request){
 interface_target(request,0,"pause-heading");
 interface_target(request,1,"resume");
 interface_target(request,2,"pause-options");
 interface_target(request,3,"pause-controls");
 interface_target(request,4,"pause-restart");
 interface_target(request,5,"pause-source");
 interface_target(request,6,"pause-back");
 interface_target(request,7,"camera");
 interface_target(request,8,"quality-toggle");
 interface_target(request,9,"pause-suit-audio");
 interface_target(request,10,"flight-guide-0");
 interface_target(request,11,"flight-guide-1");
 interface_target(request,12,"flight-guide-2");
 interface_target(request,13,"flight-guide-3");
 interface_target(request,14,"menu");
 interface_target(request,15,"move-stick");
 interface_target(request,16,"elevation-stick");
 interface_target(request,17,"flight-guide-4");
};
i32(i32) interface_shortcut_slot=fn(index){if(index>=0&&index<6){index+18}else{-1}};
unit(i32) interface_shortcut_text_node=fn(address){
 if(address==22){interface_target(address,22,"relay-asset-message");};
};
unit(i32) interface_document_node=fn(address){
 if(address>=0&&address<18){interface_targets(address);}
 else{if(address>=18){
  interface_target(address,18,"push-off");
  interface_target(address,19,"coast");
  interface_target(address,20,"network-touch-primary");
  interface_target(address,21,"network-touch-secondary");
  interface_target(address,22,"relay-asset-panel");
  interface_target(address,23,"relay-asset-retry");
 };};
};
i32(i32,i32,i32,i32,i32,i32,i32,i32) interface_document_packet=fn(phase,foreground,playing,coarse,camera,quality,audio,active){
 interface_document_copy=true;
 i32 state=interface_packet(phase,foreground,playing,coarse,camera,quality,audio,active);
 interface_document_copy=false;
 interface_targets(-1);
 state
};
i32(i32) timing_save_disabled=fn(state){if(state==2){0}else{1}};
i32(i32,i32,i32) interface_address=fn(wanted,at,position){
 if(at>=18){if(wanted<0){position}else{0}}else{
   if((interface_rows&(1<<at))!=0){
     if(wanted==position){at}else{interface_address(wanted,at+1,position+1)}
   }else{interface_address(wanted,at+1,position)}
 }
};
i32(i32) interface_row=fn(ordinal){interface_address(ordinal,1,0)};
surface=extern wasm "menu_surface_view" {
 i32(i32) select_row;
 f64(i32) node_field;
 f64(i32,i32) motion_field;
 unit(f64,f64,f64,f64) position;
 unit(f64,f64,f64,f64) panel;
 unsafe unit(i32,*?u8,u32) text;
 unit(i32,i32,f64,f64,f64,f64,i32,i32,i32,f64,f64) row;
};
unit(i32,i32) surface_text=fn(address,lane){
 if(address>=0&&address<18&&lane<3){
  SurfaceText span=retained_surface_text[core.int_extend<u64>(address*3+lane)];
  if(span.length!=0){unsafe{surface.text(lane,span.data,span.length);};};
  surface_text(address,lane+1);
 };
};
unit(i32,i32,f64,f64) surface_row=fn(address,style,origin_x,origin_y){
 i32 kind=style&7;
 f64 w=surface.node_field(2);
 f64 h=surface.node_field(3);
 if(kind!=0&&interface_item_admission(w,h)!=0){
  f64 x=menu_dom_coordinate(0,origin_x,surface.node_field(0));
  f64 y=menu_dom_coordinate(0,origin_y,surface.node_field(1));
  i32 focus=core.float_to_sint_trunc<i32>(surface.node_field(4));
  i32 hover=core.float_to_sint_trunc<i32>(surface.node_field(5));
  i32 motion=style>>7;
  f64 dx=if(motion==0){0.0}else{surface.motion_field(motion-1,0)};
  f64 dy=if(motion==0){0.0}else{surface.motion_field(motion-1,1)};
  surface_text(address,0);
  surface.row(address,kind,x,y,w,h,focus,hover,style,dx,dy);
 };
};
unit(i32,i32,i32,i32,layout.InterfaceGeometry,f64,f64) surface_regular=fn(index,count,state,held,geometry,ox,oy){
 if(index<count){
  i32 address=interface_row(index);
  i32 style=interface_ink_route(state,address,held,1);
  if((style&7)!=0){
   i32 node=surface.select_row(address);
   if(node>=0){
    i32 placement=(style>>5)&3;
    if(placement!=0){
     layout.R rect=if(placement==1){layout.interface_row_rect(geometry,index)}else{geometry.menu};
     surface.position(rect.x,rect.y,rect.w,rect.h);
    };
    surface_row(address,style,ox,oy);
   };
  };
  surface_regular(index+1,count,state,held,geometry,ox,oy);
 };
};
unit(i32,i32,i32,f64,f64) surface_shortcuts=fn(index,state,held,ox,oy){
 i32 address=interface_shortcut_slot(index);
 if(address>=0){
  i32 node=surface.select_row(address);
  if(node>=0){
   i32 style=interface_ink_route(state,address,held,node);
   if((style&7)!=0){surface_row(address,style,ox,oy);};
  };
  surface_shortcuts(index+1,state,held,ox,oy);
 };
};
i32(i32,i32,f64,f64,f64,f64,f64,f64,f64,f64) interface_surface_plan=fn(state,held,w,h,l,r,t,b,ox,oy){
 i32 plan=interface_panel(state);
 if((plan&1)!=0){
  i32 count=interface_row(-1);
  bool panel=(plan&2)!=0;
  layout.InterfaceGeometry geometry=layout.interface_geometry(w,h,l,r,t,b,if(panel){count}else{0});
  if(panel){layout.R rect=geometry.panel;surface_text(0,0);surface.panel(rect.x,rect.y,rect.w,rect.h);};
  surface_regular(0,count,state,held,geometry,ox,oy);
  surface_shortcuts(0,state,held,ox,oy);
 };
 plan
};
i32(i32) decimal_scale=fn(d){if(d==2){100}else{if(d==1){10}else{1}}};
i32(i32,f64) decimal_round=fn(d,value){
 f64 clipped=if(value>21474830.0){21474830.0}else{if(value>0.0){value}else{0.0}};
 core.float_to_sint_trunc<i32>(clipped*core.sint_to_float<f64>(decimal_scale(d))+0.5)
};
i32(f64) oxygen_ceiling=fn(oxygen){
 i32 n=core.float_to_sint_trunc<i32>(oxygen);
 if(oxygen>core.sint_to_float<f64>(n)){n+1}else{n}
};
unit(i32) emit_integer=fn(value){
 view.integer(value);
 if(zoom_document_copy){flight_document.stage_integer(0,value);};
};
unit(i32,f64) fixed=fn(decimals,value){
 i32 scale=decimal_scale(decimals);i32 n=decimal_round(decimals,value);
 slot=0;part=0;emit_integer(n/scale);
 if(decimals!=0){
  slot=0;part=0;emit(".");
  i32 frac=n%scale;
  if(decimals==2&&frac<10){slot=0;part=0;emit("0");};
  slot=0;part=0;emit_integer(frac);
 };
};
i32(i32,f64,i32,i32) zoom_packet=fn(event,zoom,active,first){
 if(event!=1||active==0||first==0){0}else{
  slot=0;part=0;emit("VISOR ");fixed(1,zoom);slot=0;part=0;emit("×");1200
 }
};
i32(i32,f64,i32,i32) zoom_document_packet=fn(event,zoom,active,first){
 zoom_document_copy=true;
 i32 duration=zoom_packet(event,zoom,active,first);
 zoom_document_copy=false;
 if(duration!=0){
  std.utf8 id="visor-zoom";
  unsafe{flight_document.present_text(0,0,id.data,core.int_trunc<u32>(id.length));};
  flight_hide("visor-zoom",0);
 };
 duration
};
unit() zoom_document_hide=fn{
 flight_document.timer_cancel(0);
 flight_hide("visor-zoom",1);
};
unit(i32) zoom_document_timer=fn(timer_id){if(timer_id==0){zoom_document_hide();};};
unit(i32,f64,i32,i32,i32) zoom_document_flash=fn(event,zoom,active,first,reduced){
 i32 duration=zoom_document_packet(event,zoom,active,first);
 if(duration>0){
  std.utf8 id="visor-zoom";
  i32 available=unsafe{flight_document.animation_available(id.data,core.int_trunc<u32>(id.length))};
  if(zoom_motion(available,reduced)!=0){
   unsafe{flight_document.animation_begin(id.data,core.int_trunc<u32>(id.length));};
   flight_document.animation_opacity(0.0,1.0);
   flight_document.animation_opacity(0.60,1.0);
   flight_document.animation_opacity(1.0,0.0);
   flight_document.animation_play(core.sint_to_float<f64>(duration));
  };
  flight_document.timer_start(0,duration);
 };
};
unit() zoom_document_node=fn{
 std.utf8 id="visor-zoom";
 unsafe{flight_document.select_node(id.data,core.int_trunc<u32>(id.length));};
};
std.utf8 state_drift="DRIFT";
std.utf8 state_anchored="ANCHORED";
std.utf8 state_grip="TAKING HOLD";
std.utf8 state_release="RELEASING";
std.utf8 state_burn="THRUST";
std.utf8 state_hit="HULL CONTACT";
std.utf8 state_idle="FREE FLOAT";
std.utf8(i32) telemetry_state=fn(code){
 if(code==1){state_drift}else{if(code==2){state_anchored}else{if(code==3){state_grip}
 else{if(code==4){state_release}else{if(code==5){state_burn}else{if(code==6){state_hit}else{state_idle}}}}}}
};
unit(i32,i32,i32,i32,i32,f64,f64,f64,f64,f64,f64,f64) telemetry_packet=fn(active,entry,eva,far,status,speed,propellant,capacity,oxygen,altitude,rate,warp){
 if(active==1){
  if(warp>1.0){slot=0;part=0;emit("×");slot=0;part=0;fixed(0,warp);slot=0;part=0;emit(" · ");};
  if(entry==1){fixed(1,altitude);slot=0;part=0;emit(" km · ");fixed(2,rate);slot=0;part=0;emit(" km/s");}
  else{
   slot=0;part=0;emit(telemetry_state(status));
   slot=0;part=0;emit(" · ");fixed(1,speed);slot=0;part=0;emit(" m/s");
   if(eva==1){
    slot=0;part=0;emit(" · Propellant ");fixed(1,propellant);slot=0;part=0;emit(" / ");fixed(0,capacity);
    slot=0;part=0;emit(" m/s · O₂ ");slot=0;part=0;view.integer(oxygen_ceiling(oxygen));slot=0;part=0;emit(" s");
   };
   if(far==1){slot=0;part=0;emit(" · ");fixed(0,altitude);slot=0;part=0;emit(" km");};
  };
 };
};
telemetry = extern wasm "telemetry_view" {
 unsafe unit(i32,*?u8,u32) text;
 unit(i32,i32) integer;
 unit(f64) fuel_ratio;
};
unit(i32,std.utf8) datum=fn(destination,txt){
 unsafe{telemetry.text(destination,txt.data,core.int_trunc<u32>(txt.length));};
};
unit(i32,i32,f64) number=fn(destination,decimals,value){
 i32 scale=decimal_scale(decimals);i32 n=decimal_round(decimals,value);
 telemetry.integer(destination,n/scale);
 if(decimals!=0){
  datum(destination,".");i32 frac=n%scale;
  if(decimals==2&&frac<10){datum(destination,"0");};
  telemetry.integer(destination,frac);
 };
};
unit(i32,i32,i32,i32,i32,f64,f64,f64,f64,f64,f64,f64) visor_telemetry=fn(active,entry,eva,far,status,speed,propellant,capacity,oxygen,altitude,rate,warp){
 if(active==1){
  bool coasting=warp>1.0;
  if(coasting){datum(0,"×");number(0,0,warp);};
  if(entry==1){
   if(coasting){
    number(2,1,altitude);number(6,1,altitude);datum(6," km · ");
   }else{number(0,1,altitude);datum(0," km");};
   number(6,2,rate);datum(6," km/s");
  }else{
   if(!coasting){datum(0,telemetry_state(status));};
   number(1,1,speed);
   if(eva==1){
    number(3,1,propellant);number(4,0,capacity);
    i32 air=oxygen_ceiling(oxygen);
    if(air>=0){telemetry.integer(5,air);datum(5," s");};
    i32 cap=decimal_round(0,capacity);
    if(cap>0){
     f64 ratio=core.sint_to_float<f64>(decimal_round(1,propellant))/10.0/core.sint_to_float<f64>(cap);
     telemetry.fuel_ratio(if(ratio>1.0){1.0}else{ratio});
    };
   };
   if(far==1){number(2,0,altitude);};
  };
 };
};
unit(std.utf8,bool) secondary_label=fn(value,document_packet){
 slot=0;part=0;
 std.utf8 button="push-off";
 unsafe{view.text(0,0,value.data,core.int_trunc<u32>(value.length));};
 if(document_packet){
  unsafe{flight_document.text(button.data,core.int_trunc<u32>(button.length),value.data,core.int_trunc<u32>(value.length));};
 };
};
i32(i32,i32,i32,bool) secondary_update=fn(code,held,active,document_packet){
 bool visible=active!=0&&!(code==4&&held==1)&&code>=1&&code<=6;
 if(document_packet){flight_hide("push-off",if(visible){0}else{1});};
 if(!visible){0}else{
  if(code==1){secondary_label("Push off",document_packet);}
  else{if(code==2){secondary_label("Drop object",document_packet);}
  else{if(code==3){secondary_label("Drop part",document_packet);}
  else{if(code==4){secondary_label("Let go",document_packet);}
  else{if(code==5){secondary_label("Drop cartridge",document_packet);}
  else{secondary_label("Drop module",document_packet);}}}}};
  if(document_packet){flight_aria("push-off","keyshortcuts","Q");};
  code
 }
};
i32(i32,i32,i32) secondary_packet=fn(code,held,active){secondary_update(code,held,active,false)};
i32(i32,i32,i32) secondary_document_packet=fn(code,held,active){
 current_secondary_action=secondary_update(code,held,active,true);
 current_secondary_action
};
i32(i32,i32,i32,i32,i32,i32,i32,i32) held_hud_packet=fn(coarse,first,active,held,left,right,width,height){
 if(coarse!=1||first!=1||active!=1||held<8001||held>8013||width>=650||height<550||width>=height){0}
 else{if(left==1&&right==0){3}else{if(right==1&&left==0){5}else{0}}}
};
unit(i32,i32,i32,i32,i32,f64,f64,f64,f64,f64,f64,f64) telemetry_world=fn(active,entry,eva,far,status,speed,propellant,capacity,oxygen,metres,metres_per_sec,warp){
 f64 altitude=metres/1000.0;f64 rate=metres_per_sec/1000.0;
 telemetry_packet(active,entry,eva,far,status,speed,propellant,capacity,oxygen,altitude,rate,warp);
 visor_telemetry(active,entry,eva,far,status,speed,propellant,capacity,oxygen,altitude,rate,warp);
};
menu_flight_engine=extern wasm "menu_flight_engine" {
 f64(i32) flight_record_value;
 f64(i32) hud_record_value;
 f32(i32) network_status;
 f32(i32) entry_flow;
 i32(i32) camera_mode;
 i32() kit_status;
 i32() input_status;
 f64(i32) debris_pose;
 i32(i32) network_route;
};
i32(i32) menu_hud_integer=fn(i){core.float_to_sint_trunc<i32>(menu_flight_engine.hud_record_value(i))};
i32(i32) menu_flight_integer=fn(i){core.float_to_sint_trunc<i32>(menu_flight_engine.flight_record_value(i))};
unit(i32,i32) telemetry_observed=fn(active,far){
 telemetry_world(active,if(menu_hud_integer(3)==1){1}else{0},if(menu_flight_integer(15)==1){1}else{0},far,
  menu_hud_integer(7),menu_flight_engine.hud_record_value(0),menu_flight_engine.flight_record_value(31),
  core.float_extend<f64>(menu_flight_engine.network_status(4)),core.float_extend<f64>(menu_flight_engine.network_status(0)),
  menu_flight_engine.flight_record_value(28),core.float_extend<f64>(menu_flight_engine.entry_flow(5)),menu_flight_engine.flight_record_value(30));
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,f64,f64) held_telemetry_packet=fn(coarse,first,active,held,left,right,width,height,phase,model){
 i32 existing=held_hud_packet(coarse,first,active,held,left,right,width,height);
 if(coarse==1&&first==1&&active==1&&width>=260&&width<650&&height>=550&&width<height&&phase==7.0&&(model==1.0||model==6.0)){
  existing|1
 }else{existing}
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,f64,f64) visor_display=fn(active,playing,show,mission,coarse,camera,held,left,right,w,h,phase,model){
 bool usable=active!=0&&playing!=0;
 i32 placement=held_telemetry_packet(coarse,if(camera==0){1}else{0},if(usable){1}else{0},held,left,right,w,h,phase,model);
 i32 page=mission&255;
 placement|(if(usable&&(page==25||page==26)){8}else{0})|(if(show!=0){16}else{0})
};
f64(f64,f64) visor_canvas_density=fn(pixels,css_width){pixels/(if(css_width<1.0){1.0}else{css_width})};
bool(i32,i32,i32,i32) coast_permitted=fn(active,playing,cues,kit){active==1&&playing==1&&(cues&16)!=0&&kit!=2};
i32(i32,i32,i32,i32,i32,i32,i32) coast_command=fn(request,active,playing,cues,kit,input,repeated){
 bool allowed=coast_permitted(active,playing,cues,kit);
 if(request==1){if(allowed&&repeated==0){1}else{0}}
 else{if(request==0&&active==1&&playing==1&&!allowed&&(input&2)!=0){2}else{0}}
};
flight_document=extern wasm "native_document" {
 unit(i32) timer_cancel;
 unit(i32,i32) timer_start;
 unsafe i32(*?u8,u32) animation_available;
 unsafe unit(*?u8,u32) animation_begin;
 unit(f64,f64) animation_opacity;
 unit(f64) animation_play;
 unsafe unit(i32,i32,*?u8,u32,*?u8,u32) listen;
 unsafe unit(i32,i32,*?u8,u32,*?u8,u32,i32) listen_options;
 unsafe unit(i32,i32,i32,*?u8,u32) listen_global;
 unsafe unit(i32,i32,i32,*?u8,u32,i32) listen_global_options;
 unit(i32) event_effect;
 i32() keyboard_flags;
 i32(i32) keyboard_length;
 i32(i32,i32) keyboard_unit;
 unsafe i32(i32,*?u8,u32) focus_matches;
 unsafe unit(i32,i32,*?u8,u32) stage_text;
 unit(i32,i32) stage_integer;
 unsafe unit(i32,i32,*?u8,u32) present_text;
 unsafe unit(*?u8,u32) select_node;
 unsafe unit(*?u8,u32,i32) hidden;
 unsafe unit(*?u8,u32,*?u8,u32) text;
 unsafe i32(*?u8,u32,*?u8,u32) has_attribute;
 unsafe unit(*?u8,u32,*?u8,u32) erase_attribute;
 unsafe unit(*?u8,u32,*?u8,u32,*?u8,u32) set_attribute;
 unsafe unit(*?u8,u32,i32) disabled;
 unsafe unit(*?u8,u32,*?u8,u32,*?u8,u32) aria;
 unsafe unit(*?u8,u32,*?u8,u32,i32) class_toggle;
 unsafe unit(*?u8,u32,*?u8,u32,*?u8,u32) style_keyword;
 unsafe unit(*?u8,u32,*?u8,u32,f64,i32) style_number;
};
unit(std.utf8,i32,i32) flight_register_click=fn(id,event_slot,operation){
 std.utf8 event="click";
 unsafe{flight_document.listen(event_slot,operation,id.data,core.int_trunc<u32>(id.length),event.data,core.int_trunc<u32>(event.length));};
};
unit() flight_command_document=fn{
 flight_register_click("menu",0,7);
 flight_register_click("resume",0,8);
 flight_register_click("pause-options",0,17);
 flight_register_click("pause-controls",0,18);
 flight_register_click("pause-back",0,19);
 flight_register_click("pause-restart",0,6);
 flight_register_click("start",0,4);
 flight_register_click("training",1,4);
 flight_register_click("reentry",2,4);
};
unit(i32,i32,std.utf8) keyboard_register_global=fn(action,edge,event){
 unsafe{flight_document.listen_global(0,action,edge,event.data,core.int_trunc<u32>(event.length));};
};
unit() keyboard_document_bindings=fn{
 keyboard_register_global(0,1,"keydown");
 keyboard_register_global(0,0,"keyup");
 keyboard_register_global(1,0,"keyup");
 keyboard_register_global(1,1,"keydown");
 keyboard_register_global(2,1,"keydown");
 keyboard_register_global(2,0,"keyup");
};
unit(i32,i32,std.utf8,i32) canvas_input_listener=fn(action,edge,event,options){
 std.utf8 surface_id=if(action==6){"move-stick"}else{if(action==7){"elevation-stick"}else{"view"}};
 unsafe{flight_document.listen_options(action,edge,surface_id.data,core.int_trunc<u32>(surface_id.length),event.data,core.int_trunc<u32>(event.length),options);};
};
unit(std.utf8) canvas_roster_release=fn(event){
 unsafe{flight_document.listen_global_options(0,5,0,event.data,core.int_trunc<u32>(event.length),1);};
};
unit() canvas_roster_bindings=fn{
 std.utf8 container="wosy-application";
 std.utf8 press="pointerdown";
 unsafe{flight_document.listen_options(4,0,container.data,core.int_trunc<u32>(container.length),press.data,core.int_trunc<u32>(press.length),1);};
 canvas_roster_release("pointerup");
 canvas_roster_release("pointercancel");
 canvas_roster_release("lostpointercapture");
};
unit() canvas_local_input_bindings=fn{
 canvas_input_listener(0,0,"wheel",2);
 canvas_input_listener(1,0,"pointerdown",0);
 canvas_input_listener(2,0,"pointermove",0);
 canvas_input_listener(3,1,"pointerup",0);
 canvas_input_listener(3,0,"pointercancel",0);
 canvas_input_listener(3,0,"lostpointercapture",0);
 canvas_input_listener(6,2,"pointerdown",0);
 canvas_input_listener(6,3,"pointermove",0);
 canvas_input_listener(6,4,"pointerup",0);
 canvas_input_listener(6,4,"pointercancel",0);
 canvas_input_listener(6,4,"lostpointercapture",0);
 canvas_input_listener(7,2,"pointerdown",0);
 canvas_input_listener(7,3,"pointermove",0);
 canvas_input_listener(7,4,"pointerup",0);
 canvas_input_listener(7,4,"pointercancel",0);
 canvas_input_listener(7,4,"lostpointercapture",0);
};
unit() canvas_lock_bindings=fn{
 std.utf8 failed="pointerlockerror";
 std.utf8 changed="pointerlockchange";
 std.utf8 moved="mousemove";
 unsafe{
  flight_document.listen_global_options(1,8,1,failed.data,core.int_trunc<u32>(failed.length),0);
  flight_document.listen_global_options(1,8,2,changed.data,core.int_trunc<u32>(changed.length),0);
  flight_document.listen_global_options(0,9,0,moved.data,core.int_trunc<u32>(moved.length),0);
 };
};
unit() canvas_lock_local_bindings=fn{
 std.utf8 failed="pointerlockerror";std.utf8 changed="pointerlockchange";
 unsafe{
  flight_document.listen_global_options(1,8,1,failed.data,core.int_trunc<u32>(failed.length),0);
  flight_document.listen_global_options(1,8,2,changed.data,core.int_trunc<u32>(changed.length),0);
 };
 canvas_input_listener(9,0,"mousemove",0);
};
unit() canvas_input_bindings=fn{
 canvas_roster_bindings();canvas_local_input_bindings();canvas_lock_bindings();
};
unit() lifecycle_document_bindings=fn{
 std.utf8 event_blur="blur";
 std.utf8 event_visibility="visibilitychange";
 std.utf8 event_cancel="cancel";
 std.utf8 dialog="pause";
 unsafe{
  flight_document.listen_global(0,0,14,event_blur.data,core.int_trunc<u32>(event_blur.length));
  flight_document.listen_global(1,1,13,event_visibility.data,core.int_trunc<u32>(event_visibility.length));
  flight_document.listen_global(0,2,2,event_blur.data,core.int_trunc<u32>(event_blur.length));
  flight_document.listen(2,4,dialog.data,core.int_trunc<u32>(dialog.length),event_cancel.data,core.int_trunc<u32>(event_cancel.length));
 };
};
unit(std.utf8,i32) flight_hide=fn(id,hidden){
 unsafe{flight_document.hidden(id.data,core.int_trunc<u32>(id.length),hidden);};
};
unit(std.utf8,std.utf8,std.utf8) flight_aria=fn(id,key,value){
 unsafe{flight_document.aria(id.data,core.int_trunc<u32>(id.length),key.data,core.int_trunc<u32>(key.length),value.data,core.int_trunc<u32>(value.length));};
};
i32(std.utf8,std.utf8) flight_has_attribute=fn(id,key){
 unsafe{flight_document.has_attribute(id.data,core.int_trunc<u32>(id.length),key.data,core.int_trunc<u32>(key.length))}
};
unit(std.utf8,std.utf8) flight_remove_attribute=fn(id,key){
 unsafe{flight_document.erase_attribute(id.data,core.int_trunc<u32>(id.length),key.data,core.int_trunc<u32>(key.length));};
};
unit(std.utf8,std.utf8,std.utf8) flight_attribute=fn(id,key,value){
 unsafe{flight_document.set_attribute(id.data,core.int_trunc<u32>(id.length),key.data,core.int_trunc<u32>(key.length),value.data,core.int_trunc<u32>(value.length));};
};
unit() flight_instrument_accessibility=fn{
 if(flight_has_attribute("flight-instrument","role")==0){
  flight_remove_attribute("flight-instrument","aria-hidden");
  flight_attribute("flight-instrument","role","region");
  flight_aria("flight-instrument","label","Flight telemetry");
  flight_aria("flight-instrument","live","off");
 };
};
unit(std.utf8,f64) telemetry_style_pixel=fn(property,value){
 std.utf8 id="flight-instrument";
 unsafe{flight_document.style_number(id.data,core.int_trunc<u32>(id.length),property.data,core.int_trunc<u32>(property.length),value,2);};
};
unit(std.utf8,std.utf8) telemetry_style_keyword=fn(property,value){
 std.utf8 id="flight-instrument";
 unsafe{flight_document.style_keyword(id.data,core.int_trunc<u32>(id.length),property.data,core.int_trunc<u32>(property.length),value.data,core.int_trunc<u32>(value.length));};
};
unit(i32,std.utf8,i32,f64) thumb_style=fn(zone,property,enabled,value){
 std.utf8 id=if(zone==0){"move-stick"}else{"elevation-stick"};
 if(enabled!=0){
  unsafe{flight_document.style_number(id.data,core.int_trunc<u32>(id.length),property.data,core.int_trunc<u32>(property.length),value,2);};
 }else{
  std.utf8 empty="";
  unsafe{flight_document.style_keyword(id.data,core.int_trunc<u32>(id.length),property.data,core.int_trunc<u32>(property.length),empty.data,0);};
 };
};
unit(i32,i32,f64,f64) flight_thumb_style=fn(zone,enabled,x,y){
 if(zone<0&&enabled==0){flight_thumb_style(0,0,0.0,0.0);flight_thumb_style(1,0,0.0,0.0);}
 else{if(zone==0||zone==1){
  thumb_style(zone,"--stick-x",enabled,x);thumb_style(zone,"--stick-y",enabled,y);
 };};
};
unit(i32,f64,f64,f64) flight_telemetry_position=fn(enabled,x,y,w){
 if(enabled!=0){
  telemetry_style_pixel("left",x);telemetry_style_pixel("top",y);telemetry_style_pixel("width",w);
  telemetry_style_keyword("right","auto");telemetry_style_keyword("bottom","auto");telemetry_style_keyword("max-width","none");
 }else{
  telemetry_style_keyword("left","");telemetry_style_keyword("top","");telemetry_style_keyword("width","");
  telemetry_style_keyword("right","");telemetry_style_keyword("bottom","");telemetry_style_keyword("max-width","");
 };
};
std.utf8(i32) flight_boolean=fn(flag){if(flag!=0){"true"}else{"false"}};
std.utf8(i32) flight_camera_copy=fn(camera){
 if(camera==1){"Switch to first-person camera"}else{"Switch to third-person camera"}
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) flight_control_flags=fn(active,playing,entry,entry_lock,eva,has_suit,camera,cues,kit,input){
 bool shown=active==1&&playing==1;
 bool allowed=coast_permitted(active,playing,cues,kit);
 (if(shown){1}else{0})|(if(shown&&entry_lock!=1){2}else{0})|(if(shown&&entry==1){4}else{0})|
 (if(shown&&entry!=1){8}else{0})|(if(eva!=1||has_suit!=1){16}else{0})|(if(camera==1){32}else{0})|
 (if(allowed){64}else{0})|(if(allowed&&(input&2)!=0){128}else{0})
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) flight_controls_packet=fn(active,playing,entry,entry_lock,eva,has_suit,camera,cues,kit,input){
 slot=0;part=0;emit(flight_camera_copy(camera));
 flight_control_flags(active,playing,entry,entry_lock,eva,has_suit,camera,cues,kit,input)
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) flight_document_update=fn(active,playing,entry,entry_lock,eva,has_suit,camera,cues,kit,input,display,flags){
 i32 buttons=flight_control_flags(active,playing,entry,entry_lock,eva,has_suit,camera,cues,kit,input);
 current_flight_buttons=buttons;
 flight_hide("touch-controls",1-(buttons>>1&1));
 flight_hide("coast",1-(buttons>>6&1));
 flight_aria("coast","pressed",flight_boolean(buttons&128));
 std.utf8 camera_node="camera";
 std.utf8 instrument="flight-instrument";
 std.utf8 burn="burn";std.utf8 contact="contact";
 unsafe{
  flight_document.disabled(camera_node.data,core.int_trunc<u32>(camera_node.length),buttons&16);
  flight_document.class_toggle(instrument.data,core.int_trunc<u32>(instrument.length),burn.data,core.int_trunc<u32>(burn.length),flags&64);
  flight_document.class_toggle(instrument.data,core.int_trunc<u32>(instrument.length),contact.data,core.int_trunc<u32>(contact.length),display&2);
 };
 flight_aria("camera","label",flight_camera_copy(camera));
 flight_aria("camera","pressed",flight_boolean(buttons&32));
 flight_hide("visor-instructions",1-(buttons&1));
 flight_hide("controls",1-(buttons&1));
 flight_hide(instrument,1-(buttons&1));
 flight_instrument_accessibility();
 flight_hide("entry-keys",1-(buttons>>2&1));
 flight_hide("flight-keys",1-(buttons>>3&1));
 buttons
};
i32(i32,i32,i32,i32,i32) flight_document_observed=fn(active,playing,has_suit,display,flags){
 flight_document_update(active,playing,menu_hud_integer(3),menu_flight_integer(29),
  if(menu_flight_integer(15)==1){1}else{0},has_suit,menu_flight_engine.camera_mode(0),menu_hud_integer(22),
  menu_flight_engine.kit_status(),menu_flight_engine.input_status(),display,flags)
};
i32 relay_load_state=0;
i32(bool) relay_load_begin=fn(retry){
 if(relay_load_state==0||(relay_load_state==3&&retry)){
  relay_load_state=1;
  if(retry){3}else{1}
 }else{0}
};
i32(i32,i32) relay_asset=fn(event,fact){
 if(event==0){relay_load_state}
 else{if(event==1){relay_load_begin(fact!=0)}
 else{if(event==2){if(fact==0){0}else{if(relay_load_state==2){4}else{relay_load_begin(relay_load_state==3)}}}
 else{if(event==3){if(relay_load_state==1){relay_load_state=2;};relay_load_state}
 else{if(event==4){if(relay_load_state==1){relay_load_state=3;};relay_load_state}
 else{if(event==5&&fact!=0&&relay_load_state==3){relay_load_begin(true)}else{if(event==6){relay_load_begin(relay_load_state==3)}else{0}}}}}}}
};
i32(i32,i32) relay_asset_request=fn(event,fact){
 i32 admission=relay_asset(event,fact);
 if((admission&1)!=0){1+(admission>>1&1)}else{0}
};
i32(i32) relay_asset_native=fn(lane){
 if(lane==0){32}else{if(lane==1){12000}else{if(lane==2){2}else{3}}}
};
i32(i32) relay_asset_native_receipt=fn(ready){
 relay_asset(if(ready!=0){3}else{4},0);
 relay_asset_ready()
};
i32() relay_asset_ready=fn{if(relay_load_state==2){1}else{0}};
i32(i32,f64,i32) relay_local=fn(active,deck,contact){
 if(active!=0&&deck==1.0&&contact==1){1}else{0}
};
unit(std.utf8,std.utf8) timing_label=fn(id,label){
 unsafe{flight_document.text(id.data,core.int_trunc<u32>(id.length),label.data,core.int_trunc<u32>(label.length));};
};
unit(i32) timing_document_state=fn(state){
 timing_label("timing-start",timing_document_copy(1,state));
 std.utf8 save_id="timing-save";
 unsafe{flight_document.disabled(save_id.data,core.int_trunc<u32>(save_id.length),timing_save_disabled(state));};
};
unit() timing_document_mount=fn{
 flight_aria("timing-panel","label",timing_document_copy(0,0));
 timing_label("timing-save",timing_document_copy(2,0));
 timing_document_state(0);
 flight_register_click("timing-start",0,0);
 flight_register_click("timing-save",1,0);
 flight_hide("timing-panel",0);
};
unit() timing_document_start=fn{
 std.utf8 start_id="timing-start";
 unsafe{flight_document.select_node(start_id.data,core.int_trunc<u32>(start_id.length));};
};
unit() timing_document_readout=fn{
 std.utf8 readout_id="timing-readout";
 unsafe{flight_document.present_text(0,0,readout_id.data,core.int_trunc<u32>(readout_id.length));};
};
unit(std.utf8,std.utf8,bool) relay_label=fn(id,value,document_packet){
 slot=0;part=0;
 unsafe{view.text(0,0,value.data,core.int_trunc<u32>(value.length));};
 if(document_packet){
  unsafe{flight_document.text(id.data,core.int_trunc<u32>(id.length),value.data,core.int_trunc<u32>(value.length));};
 };
};
i32(i32,i32,f64,i32,i32,i32,bool) relay_asset_presentation=fn(command,active,deck,contact,kit,route,document_packet){
 i32 local=relay_local(active,deck,contact);
 bool cooling=active!=0&&deck==1.0&&kit==2&&route==1;
 if(command==1){relay_label("relay-asset-retry","Retry debris load",document_packet);0}else{
  if(relay_load_state==3){relay_label("relay-asset-message","Debris unavailable. You can keep flying.",document_packet);}
  else{relay_label("relay-asset-message","Loading debris…",document_packet);};
  i32 visible=if((relay_load_state==1||relay_load_state==3)&&(local!=0||cooling)){1}else{0};
  i32 retry=if(relay_load_state==3){1}else{0};
  if(document_packet){
   flight_hide("relay-asset-panel",1-visible);
   flight_hide("relay-asset-retry",1-retry);
  };
  visible+2*retry
 }
};
i32(i32,i32,f64,i32,i32,i32) relay_asset_display=fn(command,active,deck,contact,kit,route){
 relay_asset_presentation(command,active,deck,contact,kit,route,false)
};
i32(i32,i32,f64,i32,i32,i32) relay_asset_document=fn(command,active,deck,contact,kit,route){
 i32 bits=relay_asset_presentation(command,active,deck,contact,kit,route,true);
 if(command!=1){current_relay_controls=bits;};
 bits
};

i32(i32) relay_asset_observed=fn(active){
 relay_asset_document(0,active,menu_flight_engine.flight_record_value(15),
  core.float_to_sint_trunc<i32>(menu_flight_engine.debris_pose(22)),
  menu_flight_engine.kit_status(),menu_flight_engine.network_route(2))
};
keyboard=namespace menu_presentation "keyboard_policy.w";
f64(f64) key_distance=fn(x){x*x};
i32(i32,f64,f64,f64,f64) keyboard_code=fn(n,a,b,c,d){
 i32 result=0;
 f64 size=core.sint_to_float<f64>(n);
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-65.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=1;};
 if(key_distance(size-9.0)+key_distance(a-489633742913.0)+key_distance(b-326425313391.0)+key_distance(c-498222891109.0)+key_distance(d-0.0)==0.0){result=2;};
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-68.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=3;};
 if(key_distance(size-10.0)+key_distance(a-489633742913.0)+key_distance(b-352195117167.0)+key_distance(c-446683349097.0)+key_distance(d-116.0)==0.0){result=4;};
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-87.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=5;};
 if(key_distance(size-7.0)+key_distance(a-489633742913.0)+key_distance(b-365080019055.0)+key_distance(c-112.0)+key_distance(d-0.0)==0.0){result=6;};
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-83.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=7;};
 if(key_distance(size-9.0)+key_distance(a-489633742913.0)+key_distance(b-292065575023.0)+key_distance(c-472454201455.0)+key_distance(d-0.0)==0.0){result=8;};
 if(key_distance(size-9.0)+key_distance(a-450978381907.0)+key_distance(b-326425116774.0)+key_distance(c-498222891109.0)+key_distance(d-0.0)==0.0){result=9;};
 if(key_distance(size-10.0)+key_distance(a-450978381907.0)+key_distance(b-352194920550.0)+key_distance(c-446683349097.0)+key_distance(d-116.0)==0.0){result=10;};
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-88.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=11;};
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-69.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=12;};
 if(key_distance(size-5.0)+key_distance(a-416619167827.0)+key_distance(b-6619235.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=13;};
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-71.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=14;};
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-75.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=15;};
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-66.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=16;};
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-82.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=17;};
 if(key_distance(size-4.0)+key_distance(a-519697662027.0)+key_distance(b-81.0)+key_distance(c-0.0)+key_distance(d-0.0)==0.0){result=18;};
 result
};
i32(i32,i32,i32) keyboard_modifiers=fn(alt,control,meta){if(alt!=0||control!=0||meta!=0){1}else{0}};
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) keyboard_focus=
fn(mode,select_target,input_target,text_target,editable_target,plaque_link,plaque_start,plaque_controls,
   button_ancestor,select_ancestor,input_ancestor,dialog_ancestor,text_ancestor,editable_ancestor,anchor_ancestor,shift){
 if(mode==0){
  (if(select_target!=0||input_target!=0||text_target!=0||editable_target!=0||plaque_link!=0||plaque_start!=0||plaque_controls!=0){1}else{0})+
  (if(button_ancestor!=0||select_ancestor!=0||input_ancestor!=0||dialog_ancestor!=0||editable_ancestor!=0){2}else{0})+
  (if(anchor_ancestor!=0){4}else{0})+(if(shift!=0){8}else{0})
 }else{
  (if(button_ancestor!=0||input_ancestor!=0||dialog_ancestor!=0||text_ancestor!=0||editable_ancestor!=0){1}else{0})+
  (if(select_ancestor!=0){2}else{0})
 }
};
i32(i32,std.utf8) keyboard_focus_fact=fn(source,selector){
 unsafe{flight_document.focus_matches(source,selector.data,core.int_trunc<u32>(selector.length))}
};
i32() touch_event_group=fn{
 keyboard_focus_fact(2,"view")+(keyboard_focus_fact(1,".thumb-zone")<<1)
};
i32(i32,i32) keyboard_document_focus=fn(mode,shift){
 keyboard_focus(mode,
  keyboard_focus_fact(0,"select"),keyboard_focus_fact(0,"input"),
  keyboard_focus_fact(0,"textarea"),keyboard_focus_fact(0,"[contenteditable]"),
  keyboard_focus_fact(2,"wosy-plaque-link"),keyboard_focus_fact(2,"wosy-start-action"),
  keyboard_focus_fact(2,"wosy-controls-action"),
  keyboard_focus_fact(1,"button"),keyboard_focus_fact(1,"select"),
  keyboard_focus_fact(1,"input"),keyboard_focus_fact(1,"dialog"),
  keyboard_focus_fact(1,"textarea"),keyboard_focus_fact(1,"[contenteditable]"),
  keyboard_focus_fact(1,"a"),shift)
};
i32(i32,i32,i32,i32,i32,i32,i32,i32) keyboard_flight=fn(code,down,active,playing,modified,blocked,repeat,kit){
 keyboard.flight(code,down,active,playing,modified,blocked,repeat,kit)
};
i32(i32,i32,i32,i32,i32,i32) keyboard_mission=fn(code,down,modified,blocked,repeat,active){
 keyboard.mission(code,down,modified,blocked,repeat,active)
};
i32(i32,f64,f64) keyboard_escape_key=fn(count,first,second){
 if(count==6&&first==425209299013.0&&second==433799037025.0){1}else{0}
};
f64(i32,i32) keyboard_native_word=fn(field,index){
 f64 first=core.sint_to_float<f64>(flight_document.keyboard_unit(field,index));
 f64 second=core.sint_to_float<f64>(flight_document.keyboard_unit(field,index+1));
 f64 third=core.sint_to_float<f64>(flight_document.keyboard_unit(field,index+2));
 first+second*65536.0+third*4294967296.0
};
i32() keyboard_native_code=fn{
 keyboard_code(flight_document.keyboard_length(0),keyboard_native_word(0,0),keyboard_native_word(0,3),keyboard_native_word(0,6),keyboard_native_word(0,9))
};
i32() keyboard_native_escape=fn{
 keyboard_escape_key(flight_document.keyboard_length(1),keyboard_native_word(1,0),keyboard_native_word(1,3))
};
i32(i32) keyboard_flag=fn(value){if(value!=0){1}else{0}};
i32(i32,i32,i32,i32) keyboard_observe_flight=fn(down,active,playing,kit){
 i32 flags=flight_document.keyboard_flags();
 keyboard_flight(keyboard_native_code(),down,active,playing,keyboard_flag(flags&14),keyboard_document_focus(0,flags&1),keyboard_flag(flags&16),kit)
};
i32(i32,i32) keyboard_observe_mission=fn(down,live){
 i32 flags=flight_document.keyboard_flags();
 keyboard_mission(keyboard_native_code(),down,keyboard_flag(flags&14),keyboard_document_focus(1,flags&1),keyboard_flag(flags&16),live)
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,f64) keyboard_escape=fn(event,modified,repeat,playing,phase,active,dialog,panel,now){
 keyboard.escape(event,modified,repeat,playing,phase,active,dialog,panel,now)
};
i32(i32,i32,i32,i32,i32,i32,i32,i32,f64) keyboard_escape_lifecycle=fn(event,modified,repeat,playing,phase,active,dialog,panel,now){
 i32 packet=keyboard_escape(event,modified,repeat,playing,phase,active,dialog,panel,now);
 if((packet&256)!=0){flight_document.event_effect(1);};
 i32 action=packet&255;
 if(action==1){11}else{if(action==2){7}else{if(action==3){8}else{if(action==4){16}else{0}}}}
};
i32(i32,i32,i32,i32,i32,i32,f64) keyboard_observe_escape=fn(kind,playing,phase,active,dialog,panel,now){
 if(kind<2&&keyboard_native_escape()==0){0}else{
  i32 flags=flight_document.keyboard_flags();
  keyboard_escape_lifecycle(kind,keyboard_flag(flags&14),keyboard_flag(flags&16),playing,phase,active,dialog,panel,now)
 }
};
art=namespace menu_presentation "visor_art.w";
i32(f64,f64,f64,f64,f64,f64,i32,f64,f64,f64,f64,f64,f64,f64,f64) visor_boot_mesh=fn(w,h,a,b,c,d,count,x1,y1,w1,h1,x2,y2,w2,h2){art.boot(w,h,a,b,c,d,count,x1,y1,w1,h1,x2,y2,w2,h2)};
i32() visor_boot_observe=fn{observe.prepare_boot()};
unit() visor_boot_observed=fn{observe.publish_boot();};
i32(i32,i32) visor_boot_reuse=fn(same_geometry,has_mesh){if(same_geometry!=0&&has_mesh!=0){1}else{0}};
f64(f64) visor_boot_progress=fn(t){art.unit_phase(t)};
i32(f64,f64) visor_atlas_density=fn(d,m){art.density(d,m)};
i64(i32,i32) observed_capacity=fn(group,id){
 if(id>=23){0}else{
  (if((hud_observer_mask(id)&(1<<group))!=0){observe.requested_capacity(id)}else{0})
  +observed_capacity(group,id+1)
 }
};
unit(i32,i32) observe_fields=fn(group,id){
 if(id<23){
  if((hud_observer_mask(id)&(1<<group))!=0){observe.record_field(id);};
  observe_fields(group,id+1);
 };
};
i32(i32) observe_layers=fn(group){
 if(group>=3){0}else{
  if(observe.begin_observation(observed_capacity(group,0))==0){-1}else{
   observe_fields(group,0);
   observe.Observation snapshot=observe.take_observation();i32 delta=observe.changed(group,&snapshot);
   observe.write_memo(group,snapshot);
   i32 rest=observe_layers(group+1);if(rest<0){-1}else{(delta<<group)|rest}
  }
 }
};
unit() visor_observation_paths=fn{
 art.say("layout.route.2,layout.route.3,layout.low,layout.portrait,report.section,report.objective,report.help,report.compact,report.prompt,report.contact,layout.status.2,layout.status.3,report.telemetry,report.zoom,report.burn,layout.alertW,layout.alertH,report.alert,layout,report.target,report.marker,report.warning,detached");
};
i32(f64,f64,i32) visor_observe=fn(density,hardware,alert){
 i32 changed=observe_layers(0);
 if(changed<0||observe.begin_observation(observed_capacity(3,0))==0){-1}else{
  observe_fields(3,0);observe.Observation motion=observe.take_observation();
  i32 plan=visor_cache(0,1,density,hardware,changed,observe.changed(3,&motion),alert);
  if((plan&8)!=0){observe.write_memo(3,motion);};
  plan
 }
};
i32(i32,i32,f64,f64,i32,i32,i32) visor_cache=fn(o,v,d,h,c,m,w){art.cache(o,v,d,h,c,m,w)};
unit(i32,i32) visor_atlas_raster=fn(i,raster){art.atlas_raster(i,raster);};
unit(i32,f64,f64,f64,f64,f64,f64,i32) visor_paint_tile=fn(i,rw,rh,sw,sh,aw,ah,shape){art.paint_tile(i,rw,rh,sw,sh,aw,ah,shape);};
unit() visor_gpu_spans=fn{art.gpu_spans();};
unit(f64,f64,f64,f64,i32,i32,i32,i32,f64,f64) visor_paint_bar=fn(x,y,w,r,base,b0,active,a0,blur,reset){art.paint_bar(x,y,w,r,base,b0,active,a0,blur,reset);};
unit(i32) visor_atlas_size=fn(i){art.atlas(i);};
unit(i32) visor_atlas_uv=fn(i){art.atlas_uv(i);};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,i32,f64,f64,i32,i32,f64,f64,i32,i32,f64,f64,f64) visor_art_compose=
fn(w,h,aw,ah,ax,ay,awidth,aheight,bx,by,bwidth,bheight,marker,mx,my,aim,target,tx,ty,edge,warning,wx,wy,angle){
 art.compose(w,h,aw,ah,ax,ay,awidth,aheight,bx,by,bwidth,bheight,marker,mx,my,aim,target,tx,ty,edge,warning,wx,wy,angle);
};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,i32,f64,f64,i32,i32,f64,f64,i32,i32,f64,f64,f64) visor_packed_compose=
fn(w,h,aw,ah,ax,ay,awidth,aheight,bx,by,bwidth,bheight,marker,mx,my,aim,target,tx,ty,edge,warning,wx,wy,angle){
 art.packed_compose(w,h,aw,ah,ax,ay,awidth,aheight,bx,by,bwidth,bheight,marker,mx,my,aim,target,tx,ty,edge,warning,wx,wy,angle);
};
unit(f64,f64,f64,f64) visor_segment_bar=fn(x,y,w,r){art.bar(x,y,w,r);};
unit(i32,f64,f64,f64,f64,f64,f64,f64,f64,i32) visor_art_projection=fn(k,x,y,w,h,a,b,r,t,e){art.projection(k,x,y,w,h,a,b,r,t,e);};
unit(i32,f64,f64) visor_art_path=fn(k,w,h){art.path(k,w,h);};
unit(i32) visor_art_chapter=fn(k){art.chapter(k);};
unit(i32,f64,f64,f64,i32) visor_art_typography=fn(k,w,n,i,l){art.typography(k,w,n,i,l);};
i32(i32,i32) hud_copy_visible=fn(compact_count,prompt_count){
 (if(compact_count>0){1}else{0})+(if(prompt_count>0){2}else{0})
};
# OWNERSHIP: The browser carries text values; native document identities and visibility stay here.
unit() flight_readout_document=fn{document_copy_field(0,0,"flight-speed");};
unit(i32,i32) hud_copy_document=fn(compact_count,prompt_count){
 document_copy_field(1,0,"objective");
 document_copy_field(2,0,"help");
 document_copy_field(3,0,"compact-help");
 i32 visible=hud_copy_visible(compact_count,prompt_count);
 flight_hide("compact-help",if((visible&1)==0){1}else{0});
 flight_hide("equipment-prompt",if((visible&2)==0){1}else{0});
 document_copy_field(4,0,"equipment-prompt");
 document_copy_field(0,0,"exercise");
};
i32(i32,i32) zoom_motion=fn(native_animation,reduced_motion){
 if(native_animation!=0&&reduced_motion==0){1}else{0}
};
%%end

%%start
std=namespace std "bootstrap.w";
view=extern wasm "flight_trace_view" {unsafe unit(*?u8,i32) bytes; i32(i32) frame_present; f64(i32) frame_lane;};
unit() trace_open_emit=fn{send_text("{\"format\":\"orbital-raf-v1\",\"rendererClass\":\"");};
unit() trace_samples_open_emit=fn{send_text("\",\"samples\":[");};
unit() trace_cols_emit=fn{send_text("],\"columns\":[\"elapsedMs\",\"rafDeltaMs\",\"backingWidth\",\"backingHeight\",\"deck\",\"leg\",\"phase\",\"locked\"]}");};
unit() trace_software_emit=fn{send_text("software rasterizer");};
unit() trace_native_emit=fn{send_text("renderer not identified as software");};
unit() trace_none_emit=fn{send_text("renderer not reported");};
unit() trace_separator_emit=fn{send_text(" backing · rAF P90 ");};
unit() trace_dash_emit=fn{send_text("—");};
unit() trace_suffix_emit=fn{send_text(" ms");};
unit() trace_filename_emit=fn{send_text("orbital-frame-trace.json");};
f64[9] trace_empty=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[9][20] trace_x=[trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty];
f64[9][20][30] trace_y=[trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x];
f64[9][20][30][30] trace_rows=[trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y];
i32 trace_count=0;
u8[1024] spool=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32 spool_len=0;
unit() flush=fn{
 if(spool_len>0){unsafe{view.bytes(core.pointer_cast<*?u8>(&?spool[0]),spool_len);};spool_len=0;};
};
unit(u8) emit=fn(value){
 if(spool_len>=1024){flush();};
 spool[core.int_extend<u64>(spool_len)]=value;spool_len=spool_len+1;
};
unit(*?u8,i32) send=fn(p,n){flush();unsafe{view.bytes(p,n);};};
unit(std.utf8) send_text=fn(value){send(value.data,core.int_trunc<i32>(value.length));};
i32() size=fn{trace_count};
unit() clear=fn{trace_count=0;};
unit(f64,f64,f64,f64,f64,f64,f64,f64,i32) record=fn(a,b,c,d,e,f,g,h,frame_mask){
 if(trace_count<18000){
  u64 outer=core.int_extend<u64>(trace_count/600);
  u64 middle=core.int_extend<u64>((trace_count/20)%30);
  u64 inner=core.int_extend<u64>(trace_count%20);
  trace_rows[outer][middle][inner][0]=a;trace_rows[outer][middle][inner][1]=b;
  trace_rows[outer][middle][inner][2]=c;trace_rows[outer][middle][inner][3]=d;
  trace_rows[outer][middle][inner][4]=e;trace_rows[outer][middle][inner][5]=f;
  trace_rows[outer][middle][inner][6]=g;trace_rows[outer][middle][inner][7]=h;
  trace_rows[outer][middle][inner][8]=core.sint_to_float<f64>(frame_mask);
  trace_count=trace_count+1;
 };
};
unit(f64,f64,f64,f64) frame=fn(elapsed,delta,w,h){
 i32 mask=view.frame_present(15)|(view.frame_present(16)<<1)|(view.frame_present(9)<<2)|(view.frame_present(17)<<3);
 record(elapsed,delta,w,h,view.frame_lane(15),view.frame_lane(16),view.frame_lane(9),view.frame_lane(17),mask);
};
f64(i32,i32) lane=fn(row,col){
 trace_rows[core.int_extend<u64>(row/600)][core.int_extend<u64>((row/20)%30)][core.int_extend<u64>(row%20)][core.int_extend<u64>(col)]
};
unit(i64) digits=fn(n){
 i64 ten=10;
 if(n>=ten){digits(n/ten);};
 i64 remainder_digit=n%ten;
 i64 ascii_digit=48+remainder_digit;
 emit(core.int_trunc<u8>(ascii_digit));
};
unit() null_number=fn{emit(110);emit(117);emit(108);emit(108);};
i64(f64) exact_tenth=fn(x){
 f64 split=134217729.0*x;
 f64 top=split-(split-x);
 f64 tail=x-top;
 f64 product=x*10.0;
 f64 error=(top*10.0-product)+tail*10.0;
 i64 base=core.float_to_sint_trunc<i64>(product);
 f64 partial=product-core.sint_to_float<f64>(base);
 base+(if(partial>0.5||(partial==0.5&&error>=0.0)){1}else{0})
};
unit(f64,bool,bool) number=fn(value,tenth,display){
 u64 exponent=9218868437227405312;
 if((core.bitcast<u64>(value)&exponent)==exponent){null_number();}else{
  f64 magnitude=if(value<0.0){-value}else{value};
  if(value<0.0){emit(45);};
  if(tenth){
   i64 t=exact_tenth(magnitude);
   i64 display_ten=10;
   i64 fraction_digit=t%display_ten;
   digits(t/display_ten);
   if(display||fraction_digit!=0){emit(46);digits(fraction_digit);};
  }else{digits(core.float_to_sint_trunc<i64>(magnitude));};
 };
};
unit(i32,i32) cells=fn(row,col){
 if(col<8){
  if(col>0){emit(44);};
  if(col<4){number(lane(row,col),col<2,false);}else{
   i32 mask=core.float_to_sint_trunc<i32>(lane(row,8));
   if((mask&(1<<(col-4)))!=0){number(lane(row,col),false,false);}else{null_number();};
  };
  cells(row,col+1);
 };
};
unit(i32) rows=fn(row){
 if(row<trace_count){
  if(row>0){emit(44);};emit(91);cells(row,0);emit(93);
  rows(row+1);
 };
};
unit(i32) report=fn(renderer){
 trace_open_emit();
 if(renderer==0){trace_none_emit();}else{if(renderer==1){trace_software_emit();}else{trace_native_emit();};};
 trace_samples_open_emit();rows(0);trace_cols_emit();flush();
};
unit(f64,f64,f64) readout=fn(w,h,p90){
 number(w,false,false);emit(195);emit(151);number(h,false,false);
 trace_separator_emit();
 if(p90<0.0){trace_dash_emit();}else{number(p90,true,true);};
 trace_suffix_emit();flush();
};
unit(i32) download_label=fn(field){
 if(field==0){trace_filename_emit();};
 if(field==1){send_text("application/json");};
};
unit() asset_emit_0=fn{send_text("The indexed station mesh");};
unit() asset_emit_1=fn{send_text("The orbit backdrop");};
unit() asset_emit_2=fn{send_text("Input contact storage");};
unit() asset_emit_3=fn{send_text("The Relay renderer");};
unit() asset_emit_4=fn{send_text("The station view");};
unit() asset_emit_5=fn{send_text("The Apollo material");};
unit() asset_emit_6=fn{send_text("The thermal panel");};
unit() asset_emit_7=fn{send_text("The pressure skin");};
unit() asset_emit_8=fn{send_text("The cargo fascia");};
unit() asset_emit_9=fn{send_text("The hull coating");};
unit() asset_emit_10=fn{send_text("The station surface atlas");};
unit() asset_emit_11=fn{send_text("The Earth texture");};
unit() asset_emit_12=fn{send_text("The starfield");};
unit() asset_emit_13=fn{send_text("The Moon texture");};
unit() asset_emit_14=fn{send_text(" could not load. Reload to try again.");};
i32(i32) material_asset=fn(id){if(id==0){10}else{if(id>0&&id<=5){4+id}else{-1}}};
unit() engine_contract=fn{
 send_text("The station engine is missing ");
 send_text("\ncamera_advance\ncamera_scrub\ncamera_pause_toggle\ncamera_gesture_effects");
 send_text("\ninterface_command\ninterface_actions\ncontext_action\ninterface_lens");
 send_text("\nmission_message\nmission_target\nmission_bearing\nvisor_alert");
 send_text("\nvisor_alert_value\nrelay_part_descriptor\nrelay_part_focus\nrelay_part_take");
 send_text("\ncooling_latch_action\ncooling_fixture_ready\ncargo_cycle\ncargo_scene");
 send_text("\ncargo_guidance\ncargo_shell\ncargo_cycle_action\ncargo_compartment");
 send_text("\ncargo_event\nopening_prop\nscan_contacts\nscan_value");
 send_text("\nspare_descriptor\nworld_use_ray\nworld_pick_blocked\nworld_pick_target");
 send_text("\nfield_debris_count\nfield_debris\nfield_prop\nfield_focus");
 send_text("\nfield_ready\nfield_grip\nfield_begin\nfield_event");
 send_text("\nfield_event_strength\nsecondary_input\ninterception_guidance\npower_part");
 send_text("\npower_reseat\npower_action\navatar_object_pose\navatar_object_motion");
};
unit(i32) startup_diagnostic=fn(kind){
 if(kind==0){send_text("The EVA suit did not finish loading.");};
 if(kind==1){send_text("The Wosy spacewalk requires HTML-in-Canvas (Chrome 157 or another browser exposing the feature).");};
 if(kind==2){send_text("Relay debris asset unavailable");};
 if(kind==3){send_text("Scene render policy could not be downloaded.");};
 if(kind==4){send_text("Mission HUD could not be downloaded.");};
 if(kind==5){send_text("The station engine could not be downloaded.");};
 if(kind==6){send_text("Relay parts presentation could not be downloaded.");};
 if(kind==7){send_text("Spacecraft art could not be downloaded.");};
 if(kind==8){send_text("Suit audio could not be downloaded.");};
 if(kind==9){send_text("Network warning policy could not be downloaded.");};
 if(kind==10){send_text("Menu presentation could not be downloaded.");};
 if(kind==11){send_text("Flight marker policy could not be downloaded.");};
 if(kind==12){send_text("Flight HUD could not be downloaded.");};
 if(kind==13){send_text("Pointer intent could not be downloaded.");};
 if(kind==14){send_text("Apollo hand presentation could not be downloaded.");};
 if(kind==15){send_text("Drift presentation could not be downloaded.");};
 if(kind==16){send_text("Contact presentation could not be downloaded.");};
 if(kind==17){send_text("Turned mesh could not be downloaded.");};
 if(kind==18){send_text("Visor text presentation could not be downloaded.");};
 if(kind==19){send_text("Plaque policy could not be downloaded.");};
};
unit(i32) required_asset=fn(id){
 if(id==0){asset_emit_0();asset_emit_14();};
 if(id==1){asset_emit_1();asset_emit_14();};
 if(id==2){asset_emit_2();asset_emit_14();};
 if(id==3){asset_emit_3();asset_emit_14();};
 if(id==4){asset_emit_4();asset_emit_14();};
 if(id==5){asset_emit_5();asset_emit_14();};
 if(id==6){asset_emit_6();asset_emit_14();};
 if(id==7){asset_emit_7();asset_emit_14();};
 if(id==8){asset_emit_8();asset_emit_14();};
 if(id==9){asset_emit_9();asset_emit_14();};
 if(id==10){asset_emit_10();asset_emit_14();};
 if(id==11){asset_emit_11();asset_emit_14();};
 if(id==12){asset_emit_12();asset_emit_14();};
 if(id==13){asset_emit_13();asset_emit_14();};
};
%%end

%%start
view=extern wasm "flight_trace_view" {unsafe unit(*?u8,i32) bytes; f64(i32) frame_lane;};
u8[44] trace_open=[123,34,102,111,114,109,97,116,34,58,34,111,114,98,105,116,97,108,45,114,97,102,45,118,49,34,44,34,114,101,110,100,101,114,101,114,67,108,97,115,115,34,58,34];
unit() trace_open_emit=fn{unsafe{send(core.pointer_cast<*?u8>(&?trace_open[0]),44);};};
u8[13] trace_samples_open=[34,44,34,115,97,109,112,108,101,115,34,58,91];
unit() trace_samples_open_emit=fn{unsafe{send(core.pointer_cast<*?u8>(&?trace_samples_open[0]),13);};};
u8[100] trace_cols=[93,44,34,99,111,108,117,109,110,115,34,58,91,34,101,108,97,112,115,101,100,77,115,34,44,34,114,97,102,68,101,108,116,97,77,115,34,44,34,98,97,99,107,105,110,103,87,105,100,116,104,34,44,34,98,97,99,107,105,110,103,72,101,105,103,104,116,34,44,34,100,101,99,107,34,44,34,108,101,103,34,44,34,112,104,97,115,101,34,44,34,108,111,99,107,101,100,34,93,125];
unit() trace_cols_emit=fn{unsafe{send(core.pointer_cast<*?u8>(&?trace_cols[0]),100);};};
u8[19] trace_software=[115,111,102,116,119,97,114,101,32,114,97,115,116,101,114,105,122,101,114];
unit() trace_software_emit=fn{unsafe{send(core.pointer_cast<*?u8>(&?trace_software[0]),19);};};
u8[35] trace_native=[114,101,110,100,101,114,101,114,32,110,111,116,32,105,100,101,110,116,105,102,105,101,100,32,97,115,32,115,111,102,116,119,97,114,101];
unit() trace_native_emit=fn{unsafe{send(core.pointer_cast<*?u8>(&?trace_native[0]),35);};};
u8[21] trace_none=[114,101,110,100,101,114,101,114,32,110,111,116,32,114,101,112,111,114,116,101,100];
unit() trace_none_emit=fn{unsafe{send(core.pointer_cast<*?u8>(&?trace_none[0]),21);};};
u8[20] trace_separator=[32,98,97,99,107,105,110,103,32,194,183,32,114,65,70,32,80,57,48,32];
unit() trace_separator_emit=fn{unsafe{send(core.pointer_cast<*?u8>(&?trace_separator[0]),20);};};
u8[3] trace_dash=[226,128,148];
unit() trace_dash_emit=fn{unsafe{send(core.pointer_cast<*?u8>(&?trace_dash[0]),3);};};
u8[3] trace_suffix=[32,109,115];
unit() trace_suffix_emit=fn{unsafe{send(core.pointer_cast<*?u8>(&?trace_suffix[0]),3);};};
u8[24] trace_filename=[111,114,98,105,116,97,108,45,102,114,97,109,101,45,116,114,97,99,101,46,106,115,111,110];
unit() trace_filename_emit=fn{unsafe{send(core.pointer_cast<*?u8>(&?trace_filename[0]),24);};};
f64[8] trace_empty=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[8][20] trace_x=[trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty,trace_empty];
f64[8][20][30] trace_y=[trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x,trace_x];
f64[8][20][30][30] trace_rows=[trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y,trace_y];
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
i32() size=fn{trace_count};
unit() clear=fn{trace_count=0;};
unit(f64,f64,f64,f64,f64,f64,f64,f64) record=fn(a,b,c,d,e,f,g,h){
 if(trace_count<18000){
  u64 outer=core.int_extend<u64>(trace_count/600);
  u64 middle=core.int_extend<u64>((trace_count/20)%30);
  u64 inner=core.int_extend<u64>(trace_count%20);
  trace_rows[outer][middle][inner][0]=a;trace_rows[outer][middle][inner][1]=b;
  trace_rows[outer][middle][inner][2]=c;trace_rows[outer][middle][inner][3]=d;
  trace_rows[outer][middle][inner][4]=e;trace_rows[outer][middle][inner][5]=f;
  trace_rows[outer][middle][inner][6]=g;trace_rows[outer][middle][inner][7]=h;
  trace_count=trace_count+1;
 };
};
unit(f64,f64,f64,f64) frame=fn(elapsed,delta,w,h){
 record(elapsed,delta,w,h,view.frame_lane(15),view.frame_lane(16),view.frame_lane(9),view.frame_lane(17));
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
 if(value-value!=0.0){null_number();}else{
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
  number(lane(row,col),col<2,false);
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
unit() filename=fn{trace_filename_emit();};
u8[24] asset_copy_0=[84,104,101,32,105,110,100,101,120,101,100,32,115,116,97,116,105,111,110,32,109,101,115,104];
unit() asset_emit_0=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_0[0]),24);};};
u8[18] asset_copy_1=[84,104,101,32,111,114,98,105,116,32,98,97,99,107,100,114,111,112];
unit() asset_emit_1=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_1[0]),18);};};
u8[21] asset_copy_2=[73,110,112,117,116,32,99,111,110,116,97,99,116,32,115,116,111,114,97,103,101];
unit() asset_emit_2=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_2[0]),21);};};
u8[18] asset_copy_3=[84,104,101,32,82,101,108,97,121,32,114,101,110,100,101,114,101,114];
unit() asset_emit_3=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_3[0]),18);};};
u8[16] asset_copy_4=[84,104,101,32,115,116,97,116,105,111,110,32,118,105,101,119];
unit() asset_emit_4=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_4[0]),16);};};
u8[19] asset_copy_5=[84,104,101,32,65,112,111,108,108,111,32,109,97,116,101,114,105,97,108];
unit() asset_emit_5=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_5[0]),19);};};
u8[17] asset_copy_6=[84,104,101,32,116,104,101,114,109,97,108,32,112,97,110,101,108];
unit() asset_emit_6=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_6[0]),17);};};
u8[17] asset_copy_7=[84,104,101,32,112,114,101,115,115,117,114,101,32,115,107,105,110];
unit() asset_emit_7=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_7[0]),17);};};
u8[16] asset_copy_8=[84,104,101,32,99,97,114,103,111,32,102,97,115,99,105,97];
unit() asset_emit_8=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_8[0]),16);};};
u8[16] asset_copy_9=[84,104,101,32,104,117,108,108,32,99,111,97,116,105,110,103];
unit() asset_emit_9=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_9[0]),16);};};
u8[25] asset_copy_10=[84,104,101,32,115,116,97,116,105,111,110,32,115,117,114,102,97,99,101,32,97,116,108,97,115];
unit() asset_emit_10=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_10[0]),25);};};
u8[17] asset_copy_11=[84,104,101,32,69,97,114,116,104,32,116,101,120,116,117,114,101];
unit() asset_emit_11=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_11[0]),17);};};
u8[13] asset_copy_12=[84,104,101,32,115,116,97,114,102,105,101,108,100];
unit() asset_emit_12=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_12[0]),13);};};
u8[16] asset_copy_13=[84,104,101,32,77,111,111,110,32,116,101,120,116,117,114,101];
unit() asset_emit_13=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_13[0]),16);};};
u8[37] asset_copy_14=[32,99,111,117,108,100,32,110,111,116,32,108,111,97,100,46,32,82,101,108,111,97,100,32,116,111,32,116,114,121,32,97,103,97,105,110,46];
unit() asset_emit_14=fn{unsafe{send(core.pointer_cast<*?u8>(&?asset_copy_14[0]),37);};};
i32(i32) material_asset=fn(slot){if(slot>=0&&slot<5){5+slot}else{-1}};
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

%%start
i32(i32,i32) opening_shell=fn(orbital,procedural){
 if(orbital!=0||procedural!=0){0}else{1}
};
i32(i32,i32,f64,f64,f64,f64) opening_value=fn(option,n,a,b,c,d){
 i32 matched=0;
 if((option==0)&&n==7&&a==420914266223.0&&b==416619429993.0&&c==108.0&&d==0.0){matched=1;};
 if((option==1)&&n==10&&a==476748841072.0&&b==429503348835.0&&c==416619298933.0&&d==108.0){matched=1;};
 if((option==2)&&n==1&&a==49.0&&b==0.0&&c==0.0&&d==0.0){matched=1;};
 if((option==3)&&n==4&&a==463864135782.0&&b==108.0&&c==0.0&&d==0.0){matched=1;};
 if((option==4||option==5||option==6)&&n==6&&a==442388250732.0&&b==519697530977.0&&c==0.0&&d==0.0){matched=1;};
 if((option==7)&&n==6&&a==468158316660.0&&b==442388840553.0&&c==0.0&&d==0.0){matched=1;};
 matched
};
i32(i32,f64,f64,f64,f64,i32,f64,f64,f64,f64) opening_request=fn(en,ea,eb,ec,ed,sn,sa,sb,sc,sd){
 opening_shell(opening_value(0,en,ea,eb,ec,ed),opening_value(1,sn,sa,sb,sc,sd))
};
native_query=extern wasm "native_url_query" {
 unsafe i32(*?u8,i32) value_length;
 unsafe i32(*?u8,i32,i32) value_unit;
};
u8[5] entry_query_key=[101,110,116,114,121];
u8[4] suit_query_key=[115,117,105,116];
i32(i32) opening_value_length=fn(field){
 if(field==0){unsafe{native_query.value_length(&?entry_query_key[0],5)}}else{unsafe{native_query.value_length(&?suit_query_key[0],4)}}
};
i32(i32,i32) opening_value_unit=fn(field,index){
 if(field==0){unsafe{native_query.value_unit(&?entry_query_key[0],5,index)}}else{unsafe{native_query.value_unit(&?suit_query_key[0],4,index)}}
};
f64(i32,i32) opening_word=fn(field,index){
 core.sint_to_float<f64>(opening_value_unit(field,index))+
  65536.0*core.sint_to_float<f64>(opening_value_unit(field,index+1))+
  4294967296.0*core.sint_to_float<f64>(opening_value_unit(field,index+2))
};
i32() opening_native_request=fn{
 opening_request(opening_value_length(0),opening_word(0,0),opening_word(0,3),opening_word(0,6),opening_word(0,9),
  opening_value_length(1),opening_word(1,0),opening_word(1,3),opening_word(1,6),opening_word(1,9))
};
i32(i32) opening_resource=fn(route){if(route==1){1}else{if(route==0){0}else{-1}}};
# OWNERSHIP: Slot order is engine, mission, session, menu, audio, marker, HUD, pointer, warning, spacecraft program and art, parts, contact, drift, hand, turned mesh, visor and render.
i32(i32) opening_asset_mask=fn(route){
 if(route==1){262143}else{if(route==0){262143-8192}else{-1}}
};
i32(i32,i32,i32,i32,i32) opening_failure=fn(operation,branded,selector_error,installed,reported){
 if(operation==0){
  if(selector_error!=0){7}else{if(installed==0){11}else{
   1+(if(branded!=0){2}else{0})+(if(reported!=0){16}else{0})
  }}
 }else{if(operation==1){
  if(installed!=0){if(reported!=0){16}else{0}}else{if(branded!=0){16}else{0}}
 }else{
  if(operation==2&&branded!=0){2}else{if(operation==3){if(branded!=0){2}else{1}}else{0}}
 }}
};
%%end

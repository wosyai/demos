%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
browser=extern wasm "browser" {i32(i32) keys;i32(i32) kind;i32(i32,i32) own;unsafe i32(*?u8,i32) list;};
# SOURCE: Exact Menu observation wire tags, not input or rendering decisions.
# OWNERSHIP: Each encoded record is scoped to one synchronous Menu observation.
i32 fields=0;
bool failed=false;
i32 lanes=0;
i32() list=fn{unsafe{browser.list(null,0)}};
i32(i32) extent=fn(record){
 i32 handle=if(record>1){io.get(record,"length")}else{0};
 f64 value=if(handle>1){io.numeric(handle)}else{-1.0};io.release(handle);
 if(value>=0.0&&value<=131072.0){core.float_to_sint_trunc<i32>(value)}else{-1}
};
unit(i32,f64) emit=fn(wire,value){
 if(!failed&&lanes<131072){io.release(io.call1(wire,"push",io.scalar(value)));lanes=lanes+1;}
 else{failed=true;};
};
unit(i32,i32,i32,i32) utf16=fn(wire,text,start,stop){
 if(start<stop&&!failed){
  if(stop-start>1){i32 mid=start+(stop-start)/2;utf16(wire,text,start,mid);utf16(wire,text,mid,stop);}
  else{
   i32 unit_value=io.call1(text,"charCodeAt",io.scalar(core.sint_to_float<f64>(start)));
   emit(wire,io.numeric(unit_value));io.release(unit_value);
  };
 };
};
unit(i32,i32) encode_text=fn(wire,value){
 i32 factory=io.root(25);i32 text=io.construct1(factory,io.handle(value));
 i32 count=extent(text);
 if(count<0){failed=true;}else{
  emit(wire,5.0);emit(wire,core.sint_to_float<f64>(count));utf16(wire,text,0,count);
 };
 io.release(text);io.release(factory);
};
unit(i32,i32,i32,i32,i32) elements=fn(wire,array,start,stop,depth){
 if(start<stop&&!failed){
  if(stop-start>1){i32 mid=start+(stop-start)/2;elements(wire,array,start,mid,depth);elements(wire,array,mid,stop,depth);}
  else{
   i32 item=rows.item(array,start);encode(wire,item,depth);io.release(item);
  };
 };
};
unit(i32,i32,i32,i32,i32,i32) object_pairs=fn(wire,source,keys,start,stop,depth){
 if(start<stop&&!failed){
  if(stop-start>1){
   i32 mid=start+(stop-start)/2;object_pairs(wire,source,keys,start,mid,depth);object_pairs(wire,source,keys,mid,stop,depth);
  }else{
   i32 key=rows.item(keys,start);i32 value=if(key>1){browser.own(source,key)}else{0};
   encode_text(wire,key);encode(wire,value,depth);
   io.release(value);io.release(key);
  };
 };
};
unit(i32,i32,i32) encode=fn(wire,value,depth){
 if(!failed){
  if(depth>64){failed=true;}else{
   i32 kind=browser.kind(value);
   if(kind==0||kind==8||kind==9){emit(wire,0.0);}
   else{if(kind==1){emit(wire,1.0);}
   else{if(kind==5||kind==6){emit(wire,if(kind==5){3.0}else{2.0});}
   else{if(kind==2||kind==10){emit(wire,4.0);emit(wire,io.numeric(value));}
   else{if(kind==3){encode_text(wire,value);}
   else{if(kind==4){
    i32 count=extent(value);
    if(count<0){failed=true;}else{emit(wire,6.0);emit(wire,core.sint_to_float<f64>(count));elements(wire,value,0,count,depth+1);};
   }else{if(kind==7){
    i32 keys=browser.keys(value);i32 count=extent(keys);
    if(count<0){failed=true;}else{emit(wire,7.0);emit(wire,core.sint_to_float<f64>(count));object_pairs(wire,value,keys,0,count,depth+1);};
    io.release(keys);
   }else{failed=true;};};};};};};};
  };
 };
};
unit(i32,i32,i32) records=fn(inputs,index,limit){
 if(!failed&&index<limit){
  i32 item=rows.item(inputs,index);i32 wire=list();lanes=0;encode(wire,item,0);
  if(!failed){io.release(io.call1(fields,"push",io.handle(wire)));};
  io.release(wire);io.release(item);records(inputs,index+1,limit);
 };
};
i32(i32) begin=fn(inputs){
 i32 count=extent(inputs);
 if(fields>1||count<0||count>128){0}else{
  fields=list();failed=false;records(inputs,0,count);
  if(failed){io.release(fields);fields=0;0}else{1}
 }
};
unit() end=fn{io.release(fields);fields=0;failed=false;lanes=0;};
i32(i32) length=fn(field){
 i32 wire=rows.item(fields,field);i32 count=extent(wire);
 io.release(wire);count
};
f64(i32,i32) lane=fn(field,index){
 i32 wire=rows.item(fields,field);i32 value=rows.item(wire,index);
 f64 result=io.numeric(value);io.release(value);io.release(wire);result
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 port=wasm.import_object();
  bool ok=wasm.export_install(port,"length",owner,"opening_menu_observation_length")&&
   wasm.export_install(port,"lane",owner,"opening_menu_observation_lane")&&wasm.namespace_install(imports,"menu_observation_view",port);
  io.release(port);ok
 }
};
%%end

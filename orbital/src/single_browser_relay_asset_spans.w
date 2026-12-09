%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
json=namespace orbital "single_browser_relay_asset_json.w";
views=extern wasm "browser" {i32(i32,i32,i32,i32,i32) buffer;unsafe i32(*?u8,i32) list;};
# SOURCE: Binary slices and copies for the original browser-native Apollo/Apple
# SOURCE: buffers. The canonical GLB parser chooses the spans, never the bridge.
i32 binary=0;
i32 memory=0;
i32 receipt=0;
bool failed=false;
i32(i32,i32) begin=fn(asset,relay){
 if(memory>1||relay<=1){0}else{
  i32 view=io.get(relay,"memory");i32 maker=io.root(20);
  i32 owner=if(view>1&&maker>1&&asset>1){io.construct1(maker,io.handle(asset))}else{0};
  io.release(maker);
  if(view<=1||(asset>1&&owner<=1)){io.release(owner);io.release(view);0}else{
   memory=view;binary=owner;receipt=0;failed=false;1
  }
 }
};
i32() finish=fn{
 if(memory<=1){0}else{
  i32 output=if(failed){io.release(receipt);0}else{receipt};
  io.release(binary);io.release(memory);binary=0;memory=0;receipt=0;failed=false;output
 }
};
i32(f64) exact=fn(value){
 if(value>=0.0&&value<=2147483647.0){
  i32 signed=core.float_to_sint_trunc<i32>(value);
  if(core.sint_to_float<f64>(signed)==value){signed}else{-1}
 }else{-1}
};
i32(i32) element_type=fn(kind){
 if(kind==5121){0}else{if(kind==5123){1}else{if(kind==5125){2}else{if(kind==5126){4}else{-1}}}}
};
i32(i32,i32,i32,i32,i32) span=fn(owner,kind,address,count,copy){
 i32 width=if(kind==0){1}else{if(kind==1){2}else{4}};
 if(owner<=1||kind<0||address<0||count<0||address%width!=0){0}else{
  i32 bytes=io.get(owner,"buffer");i32 extent=io.get(bytes,"byteLength");
  bool accepted=core.sint_to_float<f64>(address)+core.sint_to_float<f64>(count)*core.sint_to_float<f64>(width)<=io.numeric(extent);
  io.release(extent);io.release(bytes);
  if(accepted){views.buffer(kind,address,count,copy,owner)}else{0}
 }
};
unit(i32) result=fn(value){
 io.release(receipt);receipt=0;
 if(value<=1){failed=true;io.release(value);}else{receipt=value;};
};
unit(i32,f64,f64) typed_view=fn(kind,position,length){
 if(memory>1&&!failed){result(span(binary,element_type(kind),exact(position),exact(length),0));};
};
unit(f64,f64,i32) blob_view=fn(position,length,units){
 if(memory>1&&!failed){
  i32 data=span(binary,0,exact(position),exact(length),0);
  i32 mime=json.selected_text(units);i32 maker=io.root(11);
  i32 value=if(data>1&&mime>1&&maker>1){
   i32 list=io.list1(io.handle(data));i32 opts=wasm.import_object();
   io.set(opts,"type",mime);
   i32 output=io.construct2(maker,io.handle(list),io.handle(opts));
   io.release(opts);io.release(list);output
  }else{0};
  io.release(maker);io.release(mime);io.release(data);result(value);
 };
};
unit(i32,i32,i32) packed_input=fn(address,start,count){
 if(memory>1&&!failed){
  i32 source=span(binary,0,start,count,0);i32 target=span(memory,0,address,count,0);
  if(source>1&&target>1){io.release(io.call1(target,"set",io.handle(source)));}
  else{failed=true;};
  io.release(target);io.release(source);
 };
};
unit(i32,i32,i32) packed_output=fn(address,count,kind){
 if(memory>1&&!failed){result(span(memory,element_type(kind),address,count,1));};
};
unit(i32,i32) white_pixel=fn(address,count){
 if(memory>1&&!failed){
  if(count!=4){failed=true;}else{result(span(memory,0,address,4,1));};
 };
};
i32[3] integer_rows=[0,0,0];
i32[3] integer_counts=[0,0,0];
bool collecting=false;
bool integer_failed=false;
i32() integer_begin=fn{
 if(collecting){0}else{collecting=true;integer_failed=false;1}
};
unit(i32,i32) integer_lane=fn(group,value){
 if(collecting&&!integer_failed){
  if(group<0||group>2||value<0){integer_failed=true;}else{
   u64 lane=core.int_extend<u64>(group);
   if(integer_counts[lane]>=1024){integer_failed=true;}else{
    if(integer_rows[lane]<=1){integer_rows[lane]=unsafe{views.list(null,0)};};
    io.release(io.call1(integer_rows[lane],"push",io.scalar(core.sint_to_float<f64>(value))));
    integer_counts[lane]=integer_counts[lane]+1;
   };
  };
 };
};
i32(i32) integer_take=fn(group){
 if(!collecting||integer_failed||group<0||group>2){0}else{
  u64 lane=core.int_extend<u64>(group);
  if(integer_rows[lane]>1){io.retain(integer_rows[lane])}else{0}
 }
};
unit() integer_end=fn{
 io.release(integer_rows[0]);io.release(integer_rows[1]);io.release(integer_rows[2]);
 integer_rows=[0,0,0];integer_counts=[0,0,0];collecting=false;integer_failed=false;
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 asset=wasm.import_object();i32 packed=wasm.import_object();i32 texel=wasm.import_object();
  bool complete=wasm.export_install(asset,"typed_view",owner,"opening_asset_typed_view")&&
   wasm.export_install(asset,"blob_view",owner,"opening_asset_blob_view")&&
   wasm.export_install(asset,"integer_lane",owner,"opening_asset_integer_lane")&&
   wasm.export_install(packed,"input",owner,"opening_asset_packed_input")&&
   wasm.export_install(packed,"output",owner,"opening_asset_packed_output")&&
   wasm.export_install(texel,"white_pixel",owner,"opening_asset_white_pixel")&&
   wasm.namespace_install(imports,"native_asset_spans",asset)&&wasm.namespace_install(imports,"apple_packed_browser",packed)&&
   wasm.namespace_install(imports,"glb_material_browser",texel);
  io.release(texel);io.release(packed);io.release(asset);complete
 }
};
%%end

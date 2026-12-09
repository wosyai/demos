%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
json=namespace orbital "single_browser_relay_asset_json.w";
facts=extern wasm "browser" {i32(i32) kind;};
# SOURCE: The original Apollo asset parser and sleeve decision remain canonical.
# OWNERSHIP: The renderer supplies one scoped set of typed asset records.
i32 source=0;
i32 bytes=0;
i32 byte_count=0;
i32 named=0;
i32 kept=0;
bool failed=false;
i32(i32) begin=fn(context){
 if(source>1||context<=1){0}else{
  i32 binary=io.get(context,"binary");i32 view_class=io.root(19);
  bytes=if(binary>1){io.construct1(view_class,io.handle(binary))}else{0};
  i32 size=if(bytes>1){io.get(bytes,"byteLength")}else{0};
  f64 length=if(size>1){io.numeric(size)}else{0.0};
  byte_count=if(length>=0.0&&length<=2147483647.0){core.float_to_sint_trunc<i32>(length)}else{0};
  i32 label=io.get(context,"label");i32 factory=io.root(25);
  named=if(facts.kind(label)==3){io.construct1(factory,io.handle(label))}else{0};
  io.release(factory);io.release(label);io.release(size);io.release(view_class);io.release(binary);
  source=io.retain(context);kept=0;failed=false;1
 }
};
i32() end=fn{
 i32 result=if(source>1&&!failed){kept}else{-1};
 io.release(named);io.release(bytes);io.release(source);
 source=0;bytes=0;named=0;byte_count=0;kept=0;failed=false;result
};
i32(i32) word=fn(offset){
 if(bytes<=1||offset<0||offset>byte_count-4){failed=true;-1}else{
  i32 value=io.call2(bytes,"getInt32",io.scalar(core.sint_to_float<f64>(offset)),io.handle(3));
  i32 result=core.float_to_sint_trunc<i32>(io.numeric(value));io.release(value);result
 }
};
i32(i32) latin=fn(lane){
 if(lane<0){0}else{if(named<=1){json.selected_unit(lane)}else{
  i32 unit_value=io.call1(named,"charCodeAt",io.scalar(core.sint_to_float<f64>(lane)));
  f64 value=io.numeric(unit_value);io.release(unit_value);
  if(value>=0.0&&value<=65535.0){core.float_to_sint_trunc<i32>(value)}else{0}
 }}
};
i32(f64) exact=fn(value){
 if(value>=0.0&&value<=2147483647.0){
  i32 signed=core.float_to_sint_trunc<i32>(value);
  if(core.sint_to_float<f64>(signed)==value){signed}else{-1}
 }else{-1}
};
f64(std.utf8,i32) number=fn(key,lane){
 i32 data=if(source>1){io.get(source,key)}else{0};i32 entry=rows.item(data,lane);
 f64 result=if(facts.kind(entry)==2){io.numeric(entry)}else{-1.0};
 io.release(entry);io.release(data);result
};
i32(i32) hash_byte=fn(lane){
 i32 value=exact(number("hash",lane));
 if(value>=0&&value<=255){value}else{-1}
};
i32(i32) joint=fn(lane){
 i32 joint_index=exact(number("joints",lane));i32 result=exact(number("armClasses",joint_index));
 if(result>0){result}else{0}
};
f32(i32) weight=fn(lane){core.float_trunc<f32>(number("weights",lane))};
i32(i32) triangle_index=fn(lane){exact(number("triangles",lane))};
i32(i32) covered=fn(lane){
 if(number("coverage",lane)==1.0){1}else{0}
};
unit(i32,i32) vertex=fn(lane,yes){
 i32 coverage=if(source>1){io.get(source,"coverage")}else{0};
 if(rows.contains(coverage,lane)&&(yes==0||yes==1)){
  i32 value=io.list1(io.scalar(core.sint_to_float<f64>(yes)));
  io.release(io.call2(coverage,"set",io.handle(value),io.scalar(core.sint_to_float<f64>(lane))));
  io.release(value);
 }else{failed=true;};
 io.release(coverage);
};
unit(i32,i32,i32) keep=fn(a,b,c){
 i32 output=if(source>1){io.get(source,"kept")}else{0};
 if(a>=0&&b>=0&&c>=0&&kept<2147483645&&rows.contains(output,kept+2)){
  i32 packet=io.list1(io.scalar(core.sint_to_float<f64>(a)));
  io.release(io.call2(packet,"push",io.scalar(core.sint_to_float<f64>(b)),io.scalar(core.sint_to_float<f64>(c))));
  io.release(io.call2(output,"set",io.handle(packet),io.scalar(core.sint_to_float<f64>(kept))));
  io.release(packet);kept=kept+3;
 }else{failed=true;};
 io.release(output);
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 port=wasm.import_object();
  bool ok=wasm.export_install(port,"word",owner,"opening_stock_word")&&wasm.export_install(port,"latin",owner,"opening_stock_latin")&&
   wasm.export_install(port,"hash_byte",owner,"opening_stock_hash_byte")&&wasm.export_install(port,"joint",owner,"opening_stock_joint")&&
   wasm.export_install(port,"weight",owner,"opening_stock_weight")&&wasm.export_install(port,"triangle_index",owner,"opening_stock_triangle")&&
   wasm.export_install(port,"covered",owner,"opening_stock_covered")&&wasm.export_install(port,"vertex",owner,"opening_stock_vertex")&&
   wasm.export_install(port,"keep",owner,"opening_stock_keep")&&wasm.namespace_install(imports,"apollo_asset_buffer",port);
  io.release(port);ok
 }
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
facts=extern wasm "browser" {i32(i32) kind;};
# SOURCE: Typed Apple mesh inputs are scoped to the canonical mesh normalizer.
# OWNERSHIP: Only original position rows are mutable, and indices remain borrowed.
i32 positions=0;
i32 indices=0;
bool failed=false;
i32(i32,i32) begin=fn(parts,triangles){
 if(positions>1||indices>1||parts<0||triangles<0||(parts<=1&&triangles<=1)){0}else{
  positions=io.retain(parts);indices=io.retain(triangles);failed=false;1
 }
};
i32() end=fn{
 i32 clean=if((positions>1||indices>1)&&!failed){1}else{0};
 io.release(positions);io.release(indices);positions=0;indices=0;failed=false;clean
};
f64(i32) triangle_index=fn(lane){
 i32 value=rows.item(indices,lane);
 f64 index=if(facts.kind(value)==2){io.numeric(value)}else{-1.0};
 io.release(value);
 if(index>=0.0&&index<=4294967295.0){index}else{failed=true;-1.0}
};
i32(i32) row=fn(part){
 i32 object=rows.item(positions,part);
 i32 pos=if(object>1){io.get(object,"pos")}else{0};
 io.release(object);pos
};
i32(i32) position_words=fn(part){
 i32 pos=row(part);i32 length=if(pos>1){io.get(pos,"length")}else{0};
 f64 extent=if(facts.kind(length)==2){io.numeric(length)}else{-1.0};
 io.release(length);io.release(pos);
 if(extent>0.0&&extent<=6000000.0){
  i32 count=core.float_to_sint_trunc<i32>(extent);
  if(count%3==0&&core.sint_to_float<f64>(count)==extent){count}else{failed=true;0}
 }else{failed=true;0}
};
i32(i32,i32) coordinate=fn(index,axis){
 if(index<0||index>=2000000||axis<0||axis>2){-1}else{index*3+axis}
};
f64(i32,i32,i32) coordinate_read=fn(part,index,axis){
 i32 pos=row(part);i32 addr=coordinate(index,axis);i32 value=rows.item(pos,addr);
 f64 result=if(facts.kind(value)==2){io.numeric(value)}else{failed=true;io.numeric(0)};
 io.release(value);io.release(pos);result
};
unit(i32,i32,f64,f64,f64) coordinate_write=fn(part,index,x,y,z){
 i32 pos=row(part);i32 address=coordinate(index,0);
 if(address<0||!rows.contains(pos,address+2)||x-x!=0.0||y-y!=0.0||z-z!=0.0){failed=true;}else{
  i32 packet=io.list1(io.scalar(x));io.release(io.call2(packet,"push",io.scalar(y),io.scalar(z)));
  io.release(io.call2(pos,"set",io.handle(packet),io.scalar(core.sint_to_float<f64>(address))));
  io.release(packet);
 };
 io.release(pos);
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 port=wasm.import_object();
  bool linked=wasm.export_install(port,"triangle_index",owner,"opening_apple_triangle_index")&&
   wasm.export_install(port,"position_words",owner,"opening_apple_position_words")&&
   wasm.export_install(port,"read",owner,"opening_apple_coordinate_read")&&
   wasm.export_install(port,"write",owner,"opening_apple_coordinate_write")&&
   wasm.namespace_install(imports,"apple_asset_buffer",port);
  io.release(port);linked
 }
};
%%end

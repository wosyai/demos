%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
facts=extern wasm "browser" {i32(i32) kind;};
# SOURCE: canonical apple_draw_batch chooses each draw; this scope carries
# SOURCE: the original mesh, texture and numeric material record for that draw.
i32 handles=0;
i32 material=0;
i32 selected=-1;
i32 mesh=0;
i32 texture=0;
bool failed=false;
i32(i32,i32) begin=fn(resources,numbers){
 if(handles>1||resources<=1||numbers<=1){0}else{
  i32 left=io.get(resources,"length");i32 right=io.get(numbers,"length");
  f64 extent=io.numeric(left);
  bool valid=extent==io.numeric(right)&&extent>=1.0&&extent<=256.0;
  io.release(right);io.release(left);
  if(!valid){0}else{handles=io.retain(resources);material=io.retain(numbers);failed=false;1}
 }
};
unit() reset=fn{
 io.release(mesh);io.release(texture);mesh=0;texture=0;selected=-1;
};
i32() end=fn{
 if(handles<=1){0}else{
  reset();io.release(handles);io.release(material);
  handles=0;material=0;
  i32 res=if(failed){0}else{1};failed=false;res
 }
};
bool(i32,i32) all_finite=fn(record,lane){
 if(lane==7){true}else{
  i32 item=rows.item(record,lane);bool valid=facts.kind(item)==2;io.release(item);
  valid&&all_finite(record,lane+1)
 }
};
i32(i32) select=fn(row){
 reset();
 if(failed||!rows.contains(handles,row)){0}else{
  i32 fields=rows.item(handles,row);i32 data=rows.item(material,row);
  i32 object=rows.item(fields,0);i32 tex=rows.item(fields,1);
  bool valid=object>1&&tex>1&&rows.contains(data,6)&&!rows.contains(data,7)&&all_finite(data,0);
  io.release(data);io.release(fields);
  if(valid){selected=row;mesh=object;texture=tex;1}
  else{io.release(tex);io.release(object);failed=true;0}
 }
};
i32(i32) resource=fn(slot){if(slot==0){mesh}else{if(slot==1){texture}else{0}}};
f64(i32,i32) value=fn(row,lane){
 if(failed||selected<0||row!=selected||lane<0||lane>6){failed=true;0.0}else{
  i32 item=rows.item(material,row);i32 packet=rows.item(item,lane);
  f64 result=if(facts.kind(packet)==2){io.numeric(packet)}else{failed=true;0.0};
  io.release(packet);io.release(item);result
 }
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 port=wasm.import_object();
  bool ok=wasm.export_install(port,"bind",owner,"opening_apple_batch_select")&&
   wasm.export_install(port,"value",owner,"opening_apple_batch_value")&&
   wasm.namespace_install(imports,"native_draw_batch",port);
  io.release(port);ok
 }
};
%%end

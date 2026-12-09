%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
views=extern wasm "browser" {i32(i32,i32,i32,i32,i32) buffer;};

# SOURCE: The canonical Apollo hierarchy owns traversal and matrix calculations.
# OWNERSHIP: This scoped provider lends typed rows between the renderer and Relay.
i32 memory=0;
i32 columns=0;
i32 banks=0;
bool failed=false;
i32(i32,i32,i32) begin=fn(relay,table,transforms){
 if(memory>1||relay<=1||table<=1||transforms<=1){0}else{
  i32 view=io.get(relay,"memory");
  if(view<=1){io.release(view);0}else{
   memory=view;columns=io.retain(table);banks=io.retain(transforms);failed=false;1
  }
 }
};
i32() end=fn{
 if(memory<=1){0}else{
  io.release(banks);io.release(columns);io.release(memory);
  memory=0;banks=0;columns=0;
  i32 result=if(failed){0}else{1};failed=false;result
 }
};
bool(i32,i32) contains=fn(group,index){
 if(group<=1||index<0){false}else{
  i32 extent=io.get(group,"length");
  bool valid=extent>1&&core.sint_to_float<f64>(index)<io.numeric(extent);
  io.release(extent);valid
 }
};
i32(i32,i32) item=fn(group,index){
 if(contains(group,index)){io.call1(group,"at",io.scalar(core.sint_to_float<f64>(index)))}else{0}
};
i32(i32,i32) column_read=fn(column,row){
 i32 group=item(columns,column);i32 value=item(group,row);
 i32 result=if(value>1){
  f64 number=io.numeric(value);
  if(number>= -2147483648.0&&number<=2147483647.0){core.float_to_sint_trunc<i32>(number)}
  else{failed=true;-1}
 }else{failed=true;-1};
 io.release(value);io.release(group);result
};
unit(i32,i32,i32) column_write=fn(column,row,value){
 i32 group=item(columns,column);
 if(contains(group,row)){
  # SOURCE: Use typed array set for an existing lane; do not create string keys.
  i32 packet=io.list1(io.scalar(core.sint_to_float<f64>(value)));
  io.release(io.call2(group,"set",io.handle(packet),io.scalar(core.sint_to_float<f64>(row))));
  io.release(packet);
 }else{failed=true;};
 io.release(group);
};
i32(i32,i32) matrix_row=fn(kind,row){
 i32 group=item(banks,kind);i32 value=item(group,row);io.release(group);
 if(value>1&&contains(value,15)&&!contains(value,16)){value}else{io.release(value);0}
};
i32(i32,i32,i32,i32,i32) borrowed_view=fn(owner,address,count,kind,width){
 if(owner<=1||count<0||count>32768||address<0||width<=0||address%width!=0){0}else{
  i32 bytes=io.get(owner,"buffer");i32 extent=io.get(bytes,"byteLength");
  bool fits=core.sint_to_float<f64>(address)+core.sint_to_float<f64>(count)*core.sint_to_float<f64>(width)<=io.numeric(extent);
  io.release(extent);io.release(bytes);
  if(fits){views.buffer(kind,address,count,0,owner)}else{0}
 }
};
unit(i32,i32,i32,bool) transfer=fn(kind,row,address,publish){
 i32 source=matrix_row(kind,row);i32 target=borrowed_view(memory,address,16,5,8);
 if(source>1&&target>1){
  if(publish){io.release(io.call1(source,"set",io.handle(target)));}
  else{io.release(io.call1(target,"set",io.handle(source)));};
 }else{failed=true;};
 io.release(target);io.release(source);
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 table=wasm.import_object();
  bool complete=wasm.export_install(table,"read",owner,"opening_hierarchy_read")&&
   wasm.export_install(table,"write",owner,"opening_hierarchy_write")&&
   wasm.export_install(table,"matrix",owner,"opening_hierarchy_matrix")&&
   wasm.export_install(table,"publish",owner,"opening_hierarchy_publish")&&
   wasm.namespace_install(imports,"apollo_hierarchy_input",table);
  io.release(table);complete
 }
};
%%end

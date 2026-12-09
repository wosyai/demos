%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
empty=extern wasm "browser" {unsafe i32(*?u8,i32) list;};
# SOURCE: The canonical asset program owns the upload plan; the WOSY renderer
# SOURCE: retains the images and typed primitive/vertex records in authored order.
i32 images=0;
i32 primitives=0;
i32 attributes=0;
i32 image_count=0;
i32 primitive_count=0;
i32 vertex_count=0;
bool failed=false;
i32() list=fn{unsafe{empty.list(null,0)}};
i32() begin=fn{
 if(primitives>1){0}else{
  images=list();primitives=list();attributes=0;
  image_count=0;primitive_count=0;vertex_count=0;failed=false;1
 }
};
unit() release_attributes=fn{
 if(attributes>1&&vertex_count!=5){failed=true;};
 io.release(attributes);attributes=0;vertex_count=0;
};
i32() finish=fn{
 if(primitives<=1){0}else{
  release_attributes();
  i32 result=if(failed||primitive_count==0){0}else{
   i32 plan=list();io.release(io.call2(plan,"push",io.handle(images),io.handle(primitives)));plan
  };
  io.release(images);io.release(primitives);images=0;primitives=0;failed=false;
  image_count=0;primitive_count=0;result
 }
};
io.Arg(i32) integer=fn(value){io.scalar(core.sint_to_float<f64>(value))};
bool(f64) numeric=fn(value){value-value==0.0};
bool(i32) index_format=fn(format){format==5121||format==5123||format==5125};
unit(i32) image=fn(index){
 if(images>1&&!failed){
  if(index<0||image_count>=1024){failed=true;}else{
   io.release(io.call1(images,"push",integer(index)));image_count=image_count+1;
  };
 };
};
unit(i32,i32,i32,i32,i32,i32,f64,f64,f64,f64) part=fn(flags,source,accessor,format,sleeve_joints,sleeve_weights,r,g,b,a){
 if(primitives>1&&!failed){
  release_attributes();
  bool valid=flags>=0&&source>= -1&&accessor>=0&&index_format(format)&&sleeve_joints>= -1&&sleeve_weights>= -1&&
   primitive_count<2048&&numeric(r)&&numeric(g)&&numeric(b)&&numeric(a);
  if(!valid||failed){failed=true;}else{
   i32 header=list();io.release(io.call6(header,"push",integer(flags),integer(source),integer(accessor),integer(format),integer(sleeve_joints),integer(sleeve_weights)));
   i32 color=list();io.release(io.call4(color,"push",io.scalar(r),io.scalar(g),io.scalar(b),io.scalar(a)));
   attributes=list();i32 record=list();io.release(io.call3(record,"push",io.handle(header),io.handle(color),io.handle(attributes)));
   io.release(io.call1(primitives,"push",io.handle(record)));primitive_count=primitive_count+1;
   io.release(record);io.release(color);io.release(header);
  };
 };
};
unit(i32,i32,i32,i32,i32) vertex=fn(slot,accessor,width,format,integer_data){
 if(primitives>1&&!failed){
  bool valid=attributes>1&&slot==vertex_count&&slot<5&&accessor>=0&&
   width==(if(slot<2){3}else{if(slot==2){2}else{4}})&&
   (if(slot==3){integer_data==1&&(format==5121||format==5123)}else{integer_data==0&&format==5126});
  if(!valid){failed=true;}else{
   i32 record=list();io.release(io.call5(record,"push",integer(slot),integer(accessor),integer(width),integer(format),integer(integer_data)));
   io.release(io.call1(attributes,"push",io.handle(record)));io.release(record);vertex_count=vertex_count+1;
  };
 };
};
unit(i32,i32,i32,i32,i32,i32,i32,f64,f64,f64,f64) apple=fn(position,normals,uv,accessor,format,texture,painted,r,g,b,a){
 if(primitives>1&&!failed){
  release_attributes();
  bool valid=position>=0&&normals>= -1&&uv>= -1&&accessor>=0&&index_format(format)&&texture>= -1&&
   painted==(if(texture>=0){1}else{0})&&primitive_count<2048&&numeric(r)&&numeric(g)&&numeric(b)&&numeric(a);
  if(!valid||failed){failed=true;}else{
   i32 header=list();io.release(io.call6(header,"push",integer(position),integer(normals),integer(uv),integer(accessor),integer(format),integer(texture)));
   io.release(io.call1(header,"push",integer(painted)));
   i32 color=list();io.release(io.call4(color,"push",io.scalar(r),io.scalar(g),io.scalar(b),io.scalar(a)));
   i32 record=list();io.release(io.call2(record,"push",io.handle(header),io.handle(color)));
   io.release(io.call1(primitives,"push",io.handle(record)));primitive_count=primitive_count+1;
   io.release(record);io.release(color);io.release(header);
  };
 };
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 port=wasm.import_object();
  bool ready=wasm.export_install(port,"image",owner,"opening_upload_image")&&
   wasm.export_install(port,"part",owner,"opening_upload_part")&&
   wasm.export_install(port,"vertex",owner,"opening_upload_vertex")&&
   wasm.export_install(port,"apple_part",owner,"opening_upload_apple_part")&&
   wasm.namespace_install(imports,"apollo_upload_graph",port);
  io.release(port);ready
 }
};
%%end

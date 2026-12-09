%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
cross=namespace orbital "browser_cross_memory_text.w";
gpu=namespace orbital "single_webgl.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
apple=namespace orbital "single_browser_relay_apple_batch.w";
# SOURCE: Ordinary GL commands used by canonical Apple and Relay geometry.
# SOURCE: Both 2D and 2D-array submissions borrow a live checked graphics scope.
i32 context=0;
i32 program=0;
i32 memory=0;
i32 decoder=0;
i32 handles=0;
i32 uniforms=0;
bool failed=false;
i32(i32,i32,i32,i32,i32) begin=fn(module,gl,p,table,locations){
 if(context>1||module<=1||gl<=1||p<=1||table<=1||locations<=1){0}else{
  i32 view=io.get(module,"memory");i32 codec=cross.decoder();
  if(view<=1||codec<=1){io.release(codec);io.release(view);0}else{
   context=io.retain(gl);program=io.retain(p);memory=view;decoder=codec;
   handles=io.retain(table);uniforms=io.retain(locations);failed=false;1
  }
 }
};
i32() finish=fn{
 if(context<=1){0}else{
  io.release(uniforms);io.release(handles);io.release(decoder);io.release(memory);io.release(program);io.release(context);
  uniforms=0;handles=0;decoder=0;memory=0;program=0;context=0;
  i32 result=if(failed){0}else{1};failed=false;result
 }
};
bool() active=fn{context>1&&!failed};
bool(f64) finite=fn(value){value-value==0.0};
i32(i32) uniform=fn(slot){rows.item(uniforms,slot)};
i32(i32) resource=fn(slot){
 i32 from_apple=apple.resource(slot);
 if(from_apple>1){io.retain(from_apple)}else{rows.item(handles,slot)}
};
io.Arg(i32) integer=fn(value){io.scalar(core.sint_to_float<f64>(value))};
unit(i32) fill_to=fn(slot){
 if(!rows.contains(uniforms,slot)){
  io.release(io.call1(uniforms,"push",io.handle(0)));fill_to(slot);
 };
};
unit(i32,i32,i32) define=fn(address,count,slot){
 if(active()){
  i32 existing=uniform(slot);
  if(slot<0||slot>=256||count<1||count>128||existing>0){failed=true;}else{
   i32 name=cross.read(decoder,memory,address,count);
   if(name<=1){failed=true;}else{
    i32 loc=io.call2(context,"getUniformLocation",io.handle(program),io.handle(name));
    if(loc<=0){failed=true;}else{
     fill_to(slot);
     io.release(io.call3(uniforms,"splice",integer(slot),io.scalar(1.0),io.handle(loc)));
    };
    io.release(loc);
   };
   io.release(name);
  };
  io.release(existing);
 };
};
unit(i32,i32,i32,i32) float_span=fn(slot,address,count,width){
 if(active()){
  i32 loc=uniform(slot);
  i32 values=rows.borrowed_view(memory,address,count,4,4);
  if(loc<=0||values<=1||count<=0||!(width==1||width==2||width==3||width==4||width==9)||count%width!=0){failed=true;}
  else{
   if(width==9){io.release(io.call3(context,"uniformMatrix3fv",io.handle(loc),io.handle(2),io.handle(values)));}
   else{
    std.utf8 method=if(width==1){"uniform1fv"}else{if(width==2){"uniform2fv"}else{if(width==3){"uniform3fv"}else{"uniform4fv"}}};
    io.release(io.call2(context,method,io.handle(loc),io.handle(values)));
   };
  };
  io.release(values);io.release(loc);
 };
};
unit(i32,i32,i32,i32,i32,i32,bool) attribute=fn(index,count,format,normalized,stride,offset,signed){
 if(active()){
  if(index<0||count<1||count>4||stride<0||offset<0){failed=true;}else{
   f64 i=core.sint_to_float<f64>(index);f64 n=core.sint_to_float<f64>(count);f64 f=core.sint_to_float<f64>(format);
   f64 s=core.sint_to_float<f64>(stride);f64 o=core.sint_to_float<f64>(offset);
   if(signed){gpu.integer_attribute(context,i,n,f,s,o);}
   else{gpu.vertex_attribute(context,i,n,f,normalized!=0,s,o);};
  };
 };
};
i32(f64,f64,f64,f64,i32) list=fn(x,y,z,w,count){
 i32 packet=io.list1(io.scalar(x));
 if(count==2){io.release(io.call1(packet,"push",io.scalar(y)));}
 else{if(count==3){io.release(io.call2(packet,"push",io.scalar(y),io.scalar(z)));}
 else{io.release(io.call3(packet,"push",io.scalar(y),io.scalar(z),io.scalar(w)));};};
 packet
};
unit(i32,i32,f64,f64,f64,f64) execute_uniform=fn(op,slot,x,y,z,w){
 i32 loc=uniform(slot);
 if(loc<=0){failed=true;}else{
  if(op==1){gpu.uniform1i(context,loc,x);}
  else{if(op==6){gpu.uniform1f(context,loc,x);}
  else{if(op==3){gpu.uniform3f(context,loc,x,y,z);}
  else{
   i32 values=list(x,y,z,w,if(op==2){2}else{if(op==8){3}else{4}});
   std.utf8 method=if(op==2){"uniform2fv"}else{if(op==8){"uniform3fv"}else{"uniform4fv"}};
   io.release(io.call2(context,method,io.handle(loc),io.handle(values)));io.release(values);
  };};};
 };
 io.release(loc);
};
unit(i32,i32,f64,f64,f64,f64) execute_resource=fn(op,slot,x,y,z,w){
 # OWNERSHIP: The VAO always belongs to the active module, not any selected asset.
 i32 value=if(op==9){rows.item(handles,slot)}else{resource(slot)};
 if(value<=0||((op==41||op==48||op==50)&&value<=1)){failed=true;}else{
  if(op==5){io.release(io.call1(context,"activeTexture",io.scalar(33984.0+x)));gpu.bind_texture(context,3553.0,value);}
  else{if(op==9){gpu.vertex_array(context,value);}
  else{if(op==24){gpu.bind_buffer(context,x,value);}
  else{if(op==30){gpu.bind_texture(context,3553.0,value);}
  else{if(op==41){gpu.buffer_data(context,x,value,y);}
  else{if(op==48){
   io.release(io.call6(context,"texImage2D",io.scalar(3553.0),io.scalar(0.0),io.scalar(x),io.scalar(y),io.scalar(z),io.handle(value)));
  }else{
   gpu.Texture2D spec={.target=3553.0;.level=0.0;.internal=x;.width=z;.height=w;.layout=y;.element=5121.0;};
   gpu.texture2d(context,spec,value);
  };};};};};};
 };
 io.release(value);
};
unit(i32,i32,f64,f64,f64,f64) execute=fn(op,slot,x,y,z,w){
 if(active()){
  if(!finite(x)||!finite(y)||!finite(z)||!finite(w)){failed=true;}
  else{if(op==0){gpu.activate(context,program);}
  else{if(op==10){gpu.depth_mask(context,x!=0.0);}
  else{if(op==11&&(x==2929.0||x==3042.0)){gpu.state(context,x,y!=0.0);}
  else{if(op==12){gpu.blend(context,x,y);}
  else{if(op==13&&(x==0.0||x==4.0)&&y>=0.0&&z>=0.0){gpu.draw_arrays(context,x,y,z);}
  else{if(op==1||op==2||op==3||op==6||op==7||op==8){execute_uniform(op,slot,x,y,z,w);}
  else{if(op==5||op==9||op==24||op==30||op==41||op==48||op==50){execute_resource(op,slot,x,y,z,w);}
  else{if(op==14){gpu.draw_elements(context,x,y,z,w);}
  else{if(op==26){gpu.parameter(context,3553.0,x,y);}
  else{if(op==44){io.release(io.call1(context,"activeTexture",io.scalar(33984.0+x)));}
  else{if(op==49){io.release(io.call1(context,"generateMipmap",io.scalar(3553.0)));}
  else{if(op==15){
   i32 binding=resource(slot);
   if(binding<=1){failed=true;}else{
    io.release(io.call1(context,"activeTexture",io.scalar(33984.0+x)));gpu.bind_texture(context,35866.0,binding);
   };
   io.release(binding);
  }else{if(op==51){
   i32 location=uniform(slot);i32 data=resource(core.float_to_sint_trunc<i32>(x));
   if(location<=0||data<=1){failed=true;}else{io.release(io.call2(context,"uniform1iv",io.handle(location),io.handle(data)));};
   io.release(data);io.release(location);
  }else{if(op==52&&slot==35866){gpu.parameter(context,35866.0,x,y);}
  else{failed=true;};};};};};};};};};};};};};};};
 };
};
unit(i32,i32,i32,i32,i32,i32) volume_storage=fn(target,levels,format,width,height,depth){
 if(active()){
  if(target!=35866||format!=33321||levels<=0||width<=0||height<=0||depth<=0){failed=true;}else{
   io.release(io.call6(context,"texStorage3D",integer(target),integer(levels),integer(format),integer(width),integer(height),integer(depth)));
  };
 };
};
bool(i32,i32,i32,i32,f64) volume_payload=fn(payload,width,height,depth,required){
 if(payload<=1){false}else{
  i32 bytes=io.get(payload,"byteLength");
  bool available=if(bytes>1){io.numeric(bytes)>=required}else{
   i32 w=io.get(payload,"width");i32 h=io.get(payload,"height");
   bool image=depth==1&&w>1&&h>1&&io.numeric(w)==core.sint_to_float<f64>(width)&&io.numeric(h)==core.sint_to_float<f64>(height);
   io.release(h);io.release(w);image
  };
  io.release(bytes);available
 }
};
unit(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) volume_upload=fn(slot,target,level,x,y,z,width,height,depth,format,element){
 if(active()){
  i32 payload=resource(slot);
  f64 required=core.sint_to_float<f64>(width)*core.sint_to_float<f64>(height)*core.sint_to_float<f64>(depth);
  if(target!=35866||format!=6403||element!=5121||x<0||y<0||z<0||level<0||width<=0||height<=0||depth<=0||
      !volume_payload(payload,width,height,depth,required)){failed=true;}else{
   gpu.Region3D span={.target=core.sint_to_float<f64>(target);.level=core.sint_to_float<f64>(level);
    .x=core.sint_to_float<f64>(x);.y=core.sint_to_float<f64>(y);.z=core.sint_to_float<f64>(z);
    .width=core.sint_to_float<f64>(width);.height=core.sint_to_float<f64>(height);.depth=core.sint_to_float<f64>(depth);
    .layout=core.sint_to_float<f64>(format);.element=core.sint_to_float<f64>(element);};
   gpu.subtexture3d(context,span,payload);
  };
  io.release(payload);
 };
};
unit(i32,i32,i32,i32) buffer_span=fn(target,address,count,usage){
 if(active()){
  i32 source=rows.borrowed_view(memory,address,count,4,4);
  if(target!=34962||source<=1||count<=0||usage!=35044){failed=true;}else{
   gpu.buffer_data(context,core.sint_to_float<f64>(target),source,core.sint_to_float<f64>(usage));
  };
  io.release(source);
 };
};
bool(i32,i32) bind_menu=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 gl=wasm.import_object();
  bool ok=wasm.export_install(gl,"execute",owner,"opening_relay_gl_execute")&&
   wasm.export_install(gl,"uniform_float_span",owner,"opening_relay_gl_float_span")&&
   wasm.export_install(gl,"buffer_f32_span",owner,"opening_menu_gl_buffer_span")&&
   wasm.namespace_install(imports,"native_webgl",gl);
  io.release(gl);ok
 }
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 gl=wasm.import_object();
  bool ok=wasm.export_install(gl,"define_uniform",owner,"opening_relay_gl_define")&&
   wasm.export_install(gl,"execute",owner,"opening_relay_gl_execute")&&
   wasm.export_install(gl,"uniform_float_span",owner,"opening_relay_gl_float_span")&&
   wasm.export_install(gl,"attribute",owner,"opening_relay_gl_attribute")&&
   wasm.export_install(gl,"integer_attribute",owner,"opening_relay_gl_integer_attribute")&&
   wasm.export_install(gl,"volume_storage",owner,"opening_relay_gl_volume_storage")&&
   wasm.export_install(gl,"volume_upload",owner,"opening_relay_gl_volume_upload")&&
   wasm.namespace_install(imports,"native_webgl",gl);
  io.release(gl);ok
 }
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
shader=namespace orbital "single_browser_shader.w";
resources=namespace orbital "single_browser_opening_resources.w";
surface=namespace orbital "single_browser_opening_menu_surface.w";
relay_gl=namespace orbital "single_browser_opening_relay_gl.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
port=extern wasm "browser" {unsafe i32(*?u8,i32) list;};
# OWNERSHIP: This is the authored lidar boot projection: exact shaders and Menu
# OWNERSHIP: mesh. No normal-flight frame is accepted merely by creating it.
i32 state=0;
i32 device=0;
i32 program=0;
i32 verts=0;
i32 array=0;
i32 viewport=0;
i32 progress=0;
i32[2] sources=[0,0];
i32() status=fn{state};
unit(i32,i32,i32) fetch_source=fn(url,tag,failure){
 i32 fetch=io.root(16);i32 pending=io.invoke1(fetch,io.handle(url));
 io.settle(pending,tag,failure);io.release(pending);io.release(fetch);
};
i32(i32,i32) start=fn(selector,gl){
 if(state!=0){0}else{if(gl<=1||selector<=1){state=-1;0}else{
  i32 v=resources.url(selector,66);i32 f=resources.url(selector,67);
  if(v>1&&f>1){
   device=io.retain(gl);state=1;
   fetch_source(v,736,740);fetch_source(f,738,740);
  }else{state=-1;};
  io.release(f);io.release(v);if(state==1){1}else{0}
 }}
};
i32(f64) parameter=fn(key){io.call1(device,"getParameter",io.scalar(key))};
unit() initialize=fn{
 program=shader.link_pair(device,sources[0],sources[1]);
 if(program<=1){state=-1;}else{
  viewport=gpu.locate(device,program,"viewport");progress=gpu.locate(device,program,"progress");
  verts=gpu.new_buffer(device);array=gpu.new_array(device);
  if(viewport<=1||progress<=1||verts<=1||array<=1){state=-1;}else{
   i32 old_array=parameter(34229.0);i32 old_buffer=parameter(34964.0);
   gpu.vertex_array(device,array);gpu.bind_buffer(device,34962.0,verts);
   gpu.vertex_attribute(device,0.0,2.0,5126.0,false,28.0,0.0);
   gpu.vertex_attribute(device,1.0,2.0,5126.0,false,28.0,8.0);
   gpu.vertex_attribute(device,2.0,3.0,5126.0,false,28.0,16.0);
   gpu.vertex_array(device,old_array);gpu.bind_buffer(device,34962.0,old_buffer);
   io.release(old_buffer);io.release(old_array);state=2;
  };
 };
};
unit(i32,i32) event=fn(tag,value){
 if(state==1){
  if(tag==740){state=-1;};
  if(tag==736||tag==738){
   i32 accepted=io.get(value,"ok");bool good=accepted==3;io.release(accepted);
   if(!good){state=-1;}else{
    i32 body=io.call0(value,"text");io.settle(body,tag+1,740);io.release(body);
   };
  };
  if(tag==737||tag==739){
   u64 slot=if(tag==737){0}else{1};
   if(sources[slot]>1){state=-1;}else{
    sources[slot]=io.retain(value);
    if(sources[0]>1&&sources[1]>1){initialize();};
   };
  };
  if(state!=1){io.release(sources[0]);io.release(sources[1]);sources=[0,0];};
 };
};
i32(i32,std.utf8) style=fn(canvas,name){
 i32 app=io.get(canvas,"parentElement");i32 window=io.root(1);
 i32 css=if(app>1){io.call1(window,"getComputedStyle",io.handle(app))}else{0};
 i32 property=io.string(name);
 i32 value=if(css>1){io.call1(css,"getPropertyValue",io.handle(property))}else{0};
 io.release(property);io.release(css);io.release(window);io.release(app);value
};
f64(i32,std.utf8) inset=fn(canvas,name){
 i32 value=style(canvas,name);i32 factory=io.root(25);
 i32 text=if(value>1){io.construct1(factory,io.handle(value))}else{0};
 i32 trimmed=if(text>1){io.call0(text,"trim")}else{0};
 # SOURCE: The generic ABI calls methods on objects; trim returns a string primitive.
 i32 trimmed_text=if(trimmed>1){io.construct1(factory,io.handle(trimmed))}else{0};
 i32 suffix=io.string("px");i32 pixels=if(trimmed_text>1){io.call1(trimmed_text,"endsWith",io.handle(suffix))}else{0};
 i32 number=if(pixels==3){io.call2(trimmed_text,"slice",io.scalar(0.0),io.scalar(-2.0))}else{0};
 f64 raw=if(number>1){io.numeric(number)}else{0.0};
 io.release(number);io.release(pixels);io.release(suffix);io.release(trimmed_text);io.release(trimmed);io.release(text);io.release(factory);io.release(value);
 if(raw>=0.0&&raw<1000.0){raw}else{0.0}
};
f64(i32,i32) coordinate=fn(row,lane){
 i32 field=rows.item(row,lane);f64 value=io.numeric(field);io.release(field);value
};
i32(i32,i32,f64,f64,i32) mesh=fn(menu,canvas,w,h,coarse){
 f64 l=inset(canvas,"--ink-left");f64 r=inset(canvas,"--ink-right");
 f64 t=inset(canvas,"--ink-top");f64 b=inset(canvas,"--ink-bottom");
 if(surface.begin_layout()!=1){-1}else{
  i32 layout=io.call9(menu,"visor_zones",io.scalar(w),io.scalar(h),io.scalar(core.sint_to_float<f64>(coarse)),
   io.scalar(l),io.scalar(r),io.scalar(t),io.scalar(b),io.scalar(0.0),io.scalar(0.0));
  f64 found=io.numeric(layout);io.release(layout);
  i32 packet=surface.end_layout();
  i32 route=if(found==1.0){rows.item(packet,0)}else{0};
  i32 status_row=if(found==1.0){rows.item(packet,1)}else{0};
  bool pair=route>1&&status_row>1&&coordinate(route,0)==0.0&&coordinate(status_row,0)==1.0;
  i32 tables=unsafe{port.list(null,0)};i32 uniforms=unsafe{port.list(null,0)};
  io.release(io.call2(tables,"push",io.handle(array),io.handle(verts)));
  i32 count=-1;
  if((found==0.0||pair)&&relay_gl.begin(menu,device,program,tables,uniforms)==1){
   f64[15] data=[w,h,l,r,t,b,if(pair){2.0}else{0.0},
    if(pair){coordinate(route,1)}else{0.0},if(pair){coordinate(route,2)}else{0.0},
    if(pair){coordinate(route,3)}else{0.0},if(pair){coordinate(route,4)}else{0.0},
    if(pair){coordinate(status_row,1)}else{0.0},if(pair){coordinate(status_row,2)}else{0.0},
    if(pair){coordinate(status_row,3)}else{0.0},if(pair){coordinate(status_row,4)}else{0.0}];
   i32 receipt=io.call_numeric_row(menu,"visor_boot_mesh",&data);f64 vertices=io.numeric(receipt);io.release(receipt);
   if(relay_gl.finish()==1&&vertices>=0.0&&vertices<=432.0){count=core.float_to_sint_trunc<i32>(vertices);};
  };
  io.release(uniforms);io.release(tables);io.release(status_row);io.release(route);io.release(packet);count
 }
};
bool(f64) enabled=fn(key){
 i32 value=io.call1(device,"isEnabled",io.scalar(key));bool yes=value==3;io.release(value);yes
};
unit(f64,f64,f64,f64) blend=fn(a,b,c,d){
 io.release(io.call4(device,"blendFuncSeparate",io.scalar(a),io.scalar(b),io.scalar(c),io.scalar(d)));
};
i32(i32,i32,f64,i32) draw=fn(menu,canvas,phase,coarse){
 if(state!=2||menu<=1||canvas<=1||!(phase>=0.0&&phase<=1.0)){0}else{
  i32 horizontal=io.get(canvas,"clientWidth");i32 vertical=io.get(canvas,"clientHeight");
  f64 w=io.numeric(horizontal);f64 h=io.numeric(vertical);io.release(horizontal);io.release(vertical);
  if(!(w>0.0&&h>0.0)){0}else{
   i32 old_buffer=parameter(34964.0);
   i32 count=mesh(menu,canvas,w,h,coarse);
   gpu.bind_buffer(device,34962.0,old_buffer);io.release(old_buffer);
   if(count<0){0}else{if(count==0){
    # SOURCE: Small real surfaces can have no authored line geometry.
    if(w<240.0||h<250.0){1}else{0}
   }else{
    i32 old=parameter(35725.0);i32 vao=parameter(34229.0);i32 mask=parameter(2930.0);
    i32 a=parameter(32969.0);i32 b=parameter(32968.0);i32 c=parameter(32971.0);i32 d=parameter(32970.0);
    bool depth=enabled(2929.0);bool blend_was=enabled(3042.0);
    gpu.activate(device,program);gpu.uniform2f(device,viewport,w,h);gpu.uniform1f(device,progress,phase);
    gpu.state(device,2929.0,false);gpu.depth_mask(device,false);gpu.state(device,3042.0,true);
    blend(770.0,771.0,1.0,771.0);gpu.vertex_array(device,array);
    gpu.draw_arrays(device,4.0,0.0,core.sint_to_float<f64>(count));
    gpu.vertex_array(device,vao);blend(io.numeric(a),io.numeric(b),io.numeric(c),io.numeric(d));
    gpu.state(device,3042.0,blend_was);gpu.depth_mask(device,mask==3);gpu.state(device,2929.0,depth);gpu.activate(device,old);
    io.release(d);io.release(c);io.release(b);io.release(a);io.release(mask);io.release(vao);io.release(old);
    i32 error=io.call0(device,"getError");i32 lost=io.call0(device,"isContextLost");
    bool clean=lost==2&&io.numeric(error)==0.0;io.release(lost);io.release(error);
    if(clean){1}else{0}
   }}
  }
 }
};
%%end

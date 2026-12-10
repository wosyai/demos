%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
shader=namespace orbital "single_browser_shader.w";
resources=namespace orbital "single_browser_opening_resources.w";
layout=namespace orbital "single_browser_opening_menu_surface.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
transport=namespace orbital "single_browser_opening_relay_gl.w";
insets=namespace orbital "single_browser_boot_visor.w";
port=extern wasm "browser" {
 unsafe i32(*?u8,i32) list;
 unsafe i32(i32,*?u8,i32,*?u8,i32) call;
 i32(i32) kind;
};
# OWNERSHIP: WOSY owns flight ink, source observations and exact native Menu
# OWNERSHIP: geometry. The generic browser ABI only carries DOM/GL calls.
i32 state=0;
i32 device=0;
i32 program=0;
i32 vao=0;
i32 texture=0;
i32 canvas=0;
i32 paint=0;
i32 viewport=0;
i32 reveal=0;
i32 detached=0;
i32 sampler=0;
i32 uniforms=0;
i32 handles=0;
i32[2] sources=[0,0];
f64 atlas_time=-1.0;
bool atlas_warning=false;
i32 frames=0;
i32() status=fn{state};
i32() drawn=fn{frames};
i32 required_cache=-1;
bool shown=false;
bool() required=fn{
 if(required_cache<0){
  i32 marker=node("wosy-one-bridge-flight-visor");required_cache=if(marker>1){1}else{0};io.release(marker);
 };
 required_cache==1
};
unit(bool) visible=fn(value){
 if(value!=shown){
  i32 app=node("wosy-application");i32 attr=io.string("data-wosy-flight-ink");
  if(app>1){
   if(value){i32 ink=io.string("curved");io.release(io.call2(app,"setAttribute",io.handle(attr),io.handle(ink)));io.release(ink);}
   else{io.release(io.call1(app,"removeAttribute",io.handle(attr)));};
   shown=value;
  };
  io.release(attr);io.release(app);
 };
};
i32(std.utf8) node=fn(name){
 i32 doc=io.root(0);i32 key=io.string(name);
 i32 result=io.call1(doc,"getElementById",io.handle(key));
 io.release(key);io.release(doc);result
};
unit(i32,std.utf8,std.utf8) property=fn(target,key,value){
 i32 handle=io.string(value);io.set(target,key,handle);io.release(handle);
};
unit(i32,std.utf8,f64) number_property=fn(target,key,value){
 i32 handle=io.number(value);io.set(target,key,handle);io.release(handle);
};
i32(std.utf8) element=fn(tag){
 i32 doc=io.root(0);i32 key=io.string(tag);
 i32 result=io.call1(doc,"createElement",io.handle(key));io.release(doc);io.release(key);result
};
i32(std.utf8) loc=fn(name){gpu.locate(device,program,name)};
unit() initialize=fn{
 program=shader.link_pair(device,sources[0],sources[1]);
 if(program<=1){state=-1;}else{
  canvas=element("canvas");
  if(canvas<=1){state=-1;}else{
   number_property(canvas,"width",512.0);number_property(canvas,"height",448.0);
   i32 kind=io.string("2d");paint=io.call1(canvas,"getContext",io.handle(kind));io.release(kind);
   vao=gpu.new_array(device);texture=io.call0(device,"createTexture");
   viewport=loc("viewport");reveal=loc("inkReveal");detached=loc("detached");sampler=loc("visorInk");
   i32 zone=loc("zones[0]");i32 uv=loc("texCoords[0]");i32 motion=loc("motion[0]");
   if(paint<=1||vao<=1||texture<=1||viewport<=1||reveal<=1||detached<=1||sampler<=1||zone<=1||uv<=1||motion<=1){state=-1;}
   else{
    # SOURCE: Menu visor_gpu_spans reserves slot 0 and emits uniforms in slots 1-3.
    uniforms=io.list1(io.handle(0));handles=unsafe{port.list(null,0)};
    io.release(io.call3(uniforms,"push",io.handle(zone),io.handle(uv),io.handle(motion)));
    state=2;
   };
   io.release(motion);io.release(uv);io.release(zone);
  };
 };
};
unit(i32,i32) fetch_source=fn(url,tag){
 i32 fetch=io.root(16);i32 pending=io.invoke1(fetch,io.handle(url));
 io.settle(pending,tag,765);io.release(pending);io.release(fetch);
};
i32(i32,i32) start=fn(selector,gl){
 if(state!=0){0}else{if(gl<=1||selector<=1){state=-1;0}else{
  i32 vertex=resources.url(selector,68);i32 fragment=resources.url(selector,69);
  if(vertex>1&&fragment>1){
   device=io.retain(gl);state=1;fetch_source(vertex,761);fetch_source(fragment,763);
  }else{state=-1;};
  io.release(fragment);io.release(vertex);if(state==1){1}else{0}
 }}
};
unit(i32,i32) event=fn(tag,value){
 if(state==1){
  if(tag==765){state=-1;};
  if(tag==761||tag==763){
   i32 accepted=io.get(value,"ok");bool good=accepted==3;io.release(accepted);
   if(!good){state=-1;}else{i32 body=io.call0(value,"text");io.settle(body,tag+1,765);io.release(body);};
  };
  if(tag==762||tag==764){
   u64 slot=if(tag==762){0}else{1};
   if(sources[slot]>1){state=-1;}else{
    sources[slot]=io.retain(value);if(sources[0]>1&&sources[1]>1){initialize();};
   };
  };
  if(state!=1){io.release(sources[0]);io.release(sources[1]);sources=[0,0];};
 };
};
i32(std.utf8) spelling=fn(id){
 i32 target=node(id);i32 contents=if(target>1){io.get(target,"textContent")}else{0};
 io.release(target);contents
};
bool() warning_visible=fn{
 i32 target=node("network-visor");i32 hidden=if(target>1){io.get(target,"hidden")}else{3};
 bool shown_warning=target>1&&hidden==2;io.release(hidden);io.release(target);shown_warning
};
unit(f64,f64,f64,f64,std.utf8) fill=fn(x,y,w,h,color){
 property(paint,"fillStyle",color);
 io.release(io.call4(paint,"fillRect",io.scalar(x),io.scalar(y),io.scalar(w),io.scalar(h)));
};
unit(std.utf8,f64,f64,std.utf8,std.utf8) text=fn(id,x,y,font,color){
 i32 label=spelling(id);
 if(port.kind(label)==3&&io.utf8_length(label)>0){
  property(paint,"font",font);property(paint,"fillStyle",color);
  io.release(io.call4(paint,"fillText",io.handle(label),io.scalar(x),io.scalar(y),io.scalar(464.0)));
 };
 io.release(label);
};
unit(std.utf8,f64,f64) caption=fn(label,x,y){
 i32 word=io.string(label);property(paint,"font","600 26px monospace");property(paint,"fillStyle","#a8eeeb");
 io.release(io.call4(paint,"fillText",io.handle(word),io.scalar(x),io.scalar(y),io.scalar(464.0)));io.release(word);
};
unit(f64,f64) panel=fn(y,h){
 fill(2.0,y+2.0,508.0,h-4.0,"rgba(2,20,26,0.89)");
 fill(2.0,y+2.0,3.0,h-4.0,"#9aece7");
 fill(8.0,y+2.0,84.0,3.0,"#9aece7");
 fill(418.0,y+h-5.0,90.0,3.0,"#60b9b6");
};
unit(f64,f64) parameter_texture=fn(key,value){
 io.release(io.call3(device,"texParameteri",io.scalar(3553.0),io.scalar(key),io.scalar(value)));
};
unit(f64,bool) paint_atlas=fn(now,warning){
 io.release(io.call4(paint,"clearRect",io.scalar(0.0),io.scalar(0.0),io.scalar(512.0),io.scalar(448.0)));
 panel(0.0,224.0);panel(224.0,124.0);
 text("exercise",24.0,43.0,"600 25px monospace","#a8eeeb");
 text("objective",24.0,92.0,"700 33px sans-serif","#e2fff9");
 text("help",24.0,140.0,"600 27px sans-serif","#c7f4f0");
 text("equipment-prompt",24.0,185.0,"600 24px sans-serif","#c7f4f0");
 text("flight-status",24.0,263.0,"600 25px monospace","#a8eeeb");
 text("flight-speed-numeric",302.0,263.0,"700 26px sans-serif","#e2fff9");caption("m/s",398.0,263.0);
 caption("PROP",24.0,302.0);text("flight-fuel",108.0,302.0,"700 28px sans-serif","#e2fff9");
 caption("/",180.0,302.0);text("flight-fuel-capacity",204.0,302.0,"700 28px sans-serif","#e2fff9");
 caption("O2",324.0,302.0);text("flight-oxygen",376.0,302.0,"700 28px sans-serif","#e2fff9");
 if(warning){
  panel(352.0,90.0);text("network-visor-label",24.0,403.0,"700 29px sans-serif","#ffd0a1");
 };
 io.release(io.call6(device,"texImage2D",io.scalar(3553.0),io.scalar(0.0),io.scalar(6408.0),io.scalar(6408.0),io.scalar(5121.0),io.handle(canvas)));
 parameter_texture(10241.0,9729.0);parameter_texture(10240.0,9729.0);
 parameter_texture(10242.0,33071.0);parameter_texture(10243.0,33071.0);
 atlas_time=now;atlas_warning=warning;
};
f64(i32,i32) coord=fn(row,lane){i32 value=rows.item(row,lane);f64 result=io.numeric(value);io.release(value);result};
unit(i32,*(f64[24])) compose=fn(menu,values){
 f64[48] lanes=[0.0,(*values)[0],0.0,(*values)[1],0.0,(*values)[2],0.0,(*values)[3],0.0,(*values)[4],0.0,(*values)[5],0.0,(*values)[6],0.0,(*values)[7],0.0,(*values)[8],0.0,(*values)[9],0.0,(*values)[10],0.0,(*values)[11],0.0,(*values)[12],0.0,(*values)[13],0.0,(*values)[14],0.0,(*values)[15],0.0,(*values)[16],0.0,(*values)[17],0.0,(*values)[18],0.0,(*values)[19],0.0,(*values)[20],0.0,(*values)[21],0.0,(*values)[22],0.0,(*values)[23]];
 std.utf8 key="visor_packed_compose";
 i32 result=unsafe{port.call(menu,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?lanes[0]),24)};
 io.release(result);
};
bool(i32,i32,f64,f64,i32,bool) mesh=fn(menu,view,w,h,coarse,warning){
 if(layout.begin_layout()!=1){false}else{
  f64 left=insets.inset(view,"--ink-left");f64 right=insets.inset(view,"--ink-right");
  f64 top=insets.inset(view,"--ink-top");f64 bottom=insets.inset(view,"--ink-bottom");
  i32 result=io.call9(menu,"visor_zones",io.scalar(w),io.scalar(h),io.scalar(core.sint_to_float<f64>(coarse)),
   io.scalar(left),io.scalar(right),io.scalar(top),io.scalar(bottom),io.scalar(0.0),io.scalar(0.0));
  f64 found=io.numeric(result);io.release(result);
  i32 packet=layout.end_layout();
  i32 route=if(found==1.0){rows.item(packet,0)}else{0};
  i32 stats=if(found==1.0){rows.item(packet,1)}else{0};
  bool accepted=route>1&&stats>1&&coord(route,0)==0.0&&coord(stats,0)==1.0;
  if(accepted&&transport.begin(menu,device,program,handles,uniforms)==1){
   f64[24] params=[w,h,256.0,56.0,coord(route,1),coord(route,2),coord(route,3),coord(route,4),
    coord(stats,1),coord(stats,2),coord(stats,3),coord(stats,4),0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,
    if(warning){1.0}else{0.0},0.0,0.0,0.0];
   compose(menu,&params);io.release(io.call0(menu,"visor_gpu_spans"));accepted=transport.finish()==1;
  }else{accepted=false;};
  io.release(stats);io.release(route);io.release(packet);accepted
 }
};
i32(f64) parameter=fn(key){io.call1(device,"getParameter",io.scalar(key))};
bool(f64) enabled=fn(key){i32 value=io.call1(device,"isEnabled",io.scalar(key));bool yes=value==3;io.release(value);yes};
unit(f64) texture_unit=fn(value){io.release(io.call1(device,"activeTexture",io.scalar(value)));};
unit(i32) bind_texture=fn(value){io.release(io.call2(device,"bindTexture",io.scalar(3553.0),io.handle(value)));};
unit(f64,f64,f64,f64) blend=fn(a,b,c,d){
 io.release(io.call4(device,"blendFuncSeparate",io.scalar(a),io.scalar(b),io.scalar(c),io.scalar(d)));
};
i32(i32,i32,f64,i32) draw=fn(menu,view,now,coarse){
 if(state!=2||menu<=1||view<=1){0}else{
  i32 x=io.get(view,"clientWidth");i32 y=io.get(view,"clientHeight");
  f64 w=io.numeric(x);f64 h=io.numeric(y);io.release(y);io.release(x);
  if(!(w>0.0&&h>0.0)){0}else{if(w<240.0||h<250.0){2}else{
   i32 old=parameter(35725.0);i32 array=parameter(34229.0);i32 write=parameter(2930.0);
   i32 unit_before=parameter(34016.0);texture_unit(33984.0);
   i32 texture_before=parameter(32873.0);
   i32 a=parameter(32969.0);i32 b=parameter(32968.0);i32 c=parameter(32971.0);i32 d=parameter(32970.0);
   bool depth=enabled(2929.0);bool blend_before=enabled(3042.0);
   bool warning=warning_visible();bind_texture(texture);
   if(atlas_time<0.0||now<atlas_time||now-atlas_time>=90.0||warning!=atlas_warning){paint_atlas(now,warning);};
   gpu.activate(device,program);gpu.uniform2f(device,viewport,w,h);
   gpu.uniform1f(device,reveal,1.0);gpu.uniform1i(device,detached,0.0);gpu.uniform1i(device,sampler,0.0);
   bool ready=mesh(menu,view,w,h,coarse,warning);
   if(ready){
    gpu.state(device,2929.0,false);gpu.depth_mask(device,false);gpu.state(device,3042.0,true);
    blend(770.0,771.0,1.0,771.0);gpu.vertex_array(device,vao);gpu.draw_arrays(device,4.0,0.0,216.0);
   };
   gpu.vertex_array(device,array);blend(io.numeric(a),io.numeric(b),io.numeric(c),io.numeric(d));
   gpu.state(device,3042.0,blend_before);gpu.depth_mask(device,write==3);gpu.state(device,2929.0,depth);
   bind_texture(texture_before);texture_unit(io.numeric(unit_before));gpu.activate(device,old);
   io.release(d);io.release(c);io.release(b);io.release(a);io.release(texture_before);io.release(unit_before);
   io.release(write);io.release(array);io.release(old);
   i32 error=io.call0(device,"getError");i32 lost=io.call0(device,"isContextLost");
   bool clean=ready&&lost==2&&io.numeric(error)==0.0;io.release(lost);io.release(error);
   if(clean){if(frames<2147483646){frames=frames+1;};1}else{0}
  }}
 }
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";

# OWNERSHIP: A 1x1 ordinary WebGL target is separate from the visible canvas.
# OWNERSHIP: Caller supplies the station render commands from a real presented
# OWNERSHIP: frame; this resource does not dispatch browser or gameplay input.
i32 owner=0;
i32 framebuffer=0;
i32 color=0;
i32 depth=0;
i32 pixels=0;
bool ready=false;
bool measuring=false;
bool measuring_color=false;
i32 prev_draw=0;
i32 prev_read=0;
i32 prev_viewport=0;
i32 prev_mask=0;
i32 prev_depth_mask=0;
i32 prev_depth_func=0;
i32 prev_clear_color=0;
i32 prev_clear_depth=0;
bool prev_blend=false;
bool prev_dither=false;
bool prev_depth=false;
bool prev_scissor=false;

i32(i32,f64) param=fn(ctx,key){io.call1(ctx,"getParameter",io.scalar(key))};
bool(i32,f64) enabled=fn(ctx,key){
 i32 receipt=io.call1(ctx,"isEnabled",io.scalar(key));bool yes=receipt==3;io.release(receipt);yes
};
f64(i32,f64) word=fn(array,lane){
 i32 item=io.call1(array,"at",io.scalar(lane));f64 value=io.numeric(item);io.release(item);value
};
bool(i32,f64) bit=fn(array,lane){
 i32 value=io.call1(array,"at",io.scalar(lane));bool yes=value==3;io.release(value);yes
};
bool(i32) clean=fn(ctx){
 i32 lost=io.call0(ctx,"isContextLost");i32 error=io.call0(ctx,"getError");
 bool good=lost==2&&error>1&&io.numeric(error)==0.0;
 io.release(lost);io.release(error);good
};
unit(i32,i32,f64,f64) attach=fn(ctx,rb,format,slot){
 io.release(io.call2(ctx,"bindRenderbuffer",io.scalar(36161.0),io.handle(rb)));
 io.release(io.call4(ctx,"renderbufferStorage",io.scalar(36161.0),io.scalar(format),io.scalar(1.0),io.scalar(1.0)));
 io.release(io.call4(ctx,"framebufferRenderbuffer",io.scalar(36009.0),io.scalar(slot),io.scalar(36161.0),io.handle(rb)));
};
unit(i32,i32,std.utf8) discard=fn(ctx,handle,name){
 if(handle>1){io.release(io.call1(ctx,name,io.handle(handle)));io.release(handle);};
};
unit() retire=fn{
 if(owner>1&&!measuring){
  discard(owner,color,"deleteRenderbuffer");discard(owner,depth,"deleteRenderbuffer");
  discard(owner,framebuffer,"deleteFramebuffer");io.release(pixels);io.release(owner);
  color=0;depth=0;framebuffer=0;pixels=0;owner=0;ready=false;
 };
};
i32(i32) setup=fn(ctx){
 if(owner>1||ctx<=1||!clean(ctx)){0}else{
  owner=io.retain(ctx);
  framebuffer=io.call0(ctx,"createFramebuffer");
  color=io.call0(ctx,"createRenderbuffer");depth=io.call0(ctx,"createRenderbuffer");
  i32 kind=io.root(20);pixels=io.construct1(kind,io.scalar(4.0));io.release(kind);
  if(framebuffer>1&&color>1&&depth>1&&pixels>1){
   i32 current_draw=param(ctx,36006.0);i32 current_rb=param(ctx,36007.0);
   gpu.framebuffer(ctx,36009.0,framebuffer);
   attach(ctx,color,32856.0,36064.0);attach(ctx,depth,33190.0,36096.0);
   i32 status=io.call1(ctx,"checkFramebufferStatus",io.scalar(36009.0));
   bool complete=io.numeric(status)==36053.0;io.release(status);
   io.release(io.call2(ctx,"bindRenderbuffer",io.scalar(36161.0),io.handle(current_rb)));
   gpu.framebuffer(ctx,36009.0,current_draw);io.release(current_rb);io.release(current_draw);
   ready=complete&&clean(ctx);
  };
  if(ready){1}else{retire();0}
 }
};
unit(i32,bool,bool,bool,bool) color_mask=fn(ctx,a,b,c,d){
 io.release(io.call4(ctx,"colorMask",io.handle(if(a){3}else{2}),io.handle(if(b){3}else{2}),
  io.handle(if(c){3}else{2}),io.handle(if(d){3}else{2})));
};
unit() restore=fn{
 if(measuring){
  gpu.framebuffer(owner,36009.0,prev_draw);gpu.framebuffer(owner,36008.0,prev_read);
  gpu.viewport(owner,word(prev_viewport,0.0),word(prev_viewport,1.0),word(prev_viewport,2.0),word(prev_viewport,3.0));
  color_mask(owner,bit(prev_mask,0.0),bit(prev_mask,1.0),bit(prev_mask,2.0),bit(prev_mask,3.0));
  gpu.depth_mask(owner,prev_depth_mask==3);
  io.release(io.call1(owner,"depthFunc",io.scalar(io.numeric(prev_depth_func))));
  io.release(io.call4(owner,"clearColor",io.scalar(word(prev_clear_color,0.0)),io.scalar(word(prev_clear_color,1.0)),
   io.scalar(word(prev_clear_color,2.0)),io.scalar(word(prev_clear_color,3.0))));
  io.release(io.call1(owner,"clearDepth",io.scalar(io.numeric(prev_clear_depth))));
  gpu.state(owner,3042.0,prev_blend);gpu.state(owner,3024.0,prev_dither);
  gpu.state(owner,2929.0,prev_depth);gpu.state(owner,3089.0,prev_scissor);
  io.release(prev_draw);io.release(prev_read);io.release(prev_viewport);
  io.release(prev_mask);io.release(prev_depth_mask);io.release(prev_depth_func);io.release(prev_clear_color);io.release(prev_clear_depth);
  prev_draw=0;prev_read=0;prev_viewport=0;prev_mask=0;prev_depth_mask=0;prev_clear_color=0;prev_clear_depth=0;prev_depth_func=0;measuring=false;measuring_color=false;
 };
};
i32(f64,f64,f64,f64) begin=fn(x,y,w,h){
 if(!ready||measuring||!(x>=0.0&&y>=0.0&&x<w&&y<h&&w>=1.0&&h>=1.0)||!clean(owner)){0}else{
  prev_draw=param(owner,36006.0);prev_read=param(owner,36010.0);
  prev_viewport=param(owner,2978.0);prev_mask=param(owner,3107.0);prev_depth_mask=param(owner,2930.0);prev_depth_func=param(owner,2932.0);
  prev_clear_color=param(owner,3106.0);prev_clear_depth=param(owner,2931.0);
  prev_blend=enabled(owner,3042.0);prev_dither=enabled(owner,3024.0);
  prev_depth=enabled(owner,2929.0);prev_scissor=enabled(owner,3089.0);
  measuring=true;
  gpu.framebuffer(owner,36160.0,framebuffer);gpu.viewport(owner,0.0-x,0.0-y,w,h);
  gpu.state(owner,3042.0,false);gpu.state(owner,3024.0,false);
  gpu.state(owner,2929.0,true);gpu.state(owner,3089.0,false);gpu.depth_mask(owner,true);
  io.release(io.call1(owner,"depthFunc",io.scalar(513.0)));
  color_mask(owner,true,true,true,true);
  io.release(io.call4(owner,"clearColor",io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));
  io.release(io.call1(owner,"clearDepth",io.scalar(1.0)));
  gpu.clear(owner,16640.0);
  if(clean(owner)){color_mask(owner,false,false,false,false);1}else{restore();0}
 }
};
unit() cancel=fn{restore();};

i32() color_pass=fn{
 if(!measuring||measuring_color||!clean(owner)){restore();0}else{
  color_mask(owner,true,true,true,true);gpu.depth_mask(owner,false);
  io.release(io.call1(owner,"depthFunc",io.scalar(515.0)));measuring_color=true;
  if(clean(owner)){1}else{restore();0}
 }
};
i32() finish=fn{
 if(!measuring||!measuring_color){restore();-1}else{
  io.release(io.call7(owner,"readPixels",io.scalar(0.0),io.scalar(0.0),io.scalar(1.0),io.scalar(1.0),
   io.scalar(6408.0),io.scalar(5121.0),io.handle(pixels)));
  f64 sample=word(pixels,0.0);bool drawn=clean(owner);restore();
  if(drawn&&clean(owner)&&sample>=0.0&&sample<=255.0){core.float_to_sint_trunc<i32>(sample)}else{-1}
 }
};
%%end

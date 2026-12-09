%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
document=namespace orbital "single_browser_lifecycle_document_effects.w";
i32 raster_class=0;
bool sampled=false;
std.utf8[6] software_label=["swiftshader","llvmpipe","swrast","software","warp","basic render driver"];

bool(i32,u64) has_software_label=fn(text,i){
 if(i>=6){false}else{
  i32 spelling=io.string(software_label[i]);
  i32 result=io.call1(text,"includes",io.handle(spelling));bool includes_word=result==3;
  io.release(result);io.release(spelling);includes_word||has_software_label(text,i+1)
 }
};
unit(i32) sample_device=fn(context){
 if(!sampled&&context>1){
  i32 id=io.string("WEBGL_debug_renderer_info");
  i32 extension=io.call1(context,"getExtension",io.handle(id));io.release(id);
  if(extension>1){
   i32 lane=io.get(extension,"UNMASKED_RENDERER_WEBGL");f64 parameter=io.numeric(lane);io.release(lane);
   if(parameter>0.0&&parameter-parameter==0.0){
    i32 raw=io.call1(context,"getParameter",io.scalar(parameter));
    if(raw>1){
     i32 kind=io.root(25);i32 wrapped=io.construct1(kind,io.handle(raw));io.release(kind);
     i32 text=io.call0(wrapped,"toLowerCase");io.release(wrapped);
     if(io.utf8_length(text)>0){raster_class=if(has_software_label(text,0)){1}else{2};};
     io.release(text);
    };
    io.release(raw);
   };
  };
  io.release(extension);sampled=true;
 };
};
i32() quality=fn{
 i32 selector=document.node("render-quality");
 if(selector<=1){-1}else{
  i32 selected=io.get(selector,"selectedIndex");f64 index=io.numeric(selected);
  io.release(selected);io.release(selector);
  if(index==0.0){0}else{if(index==1.0){1}else{-1}}
 }
};
%%end

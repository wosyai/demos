%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
engine=namespace orbital "browser_engine_probe.w";
i32 canvas=0;
i32 window=0;
f64[4] limits=[0.0,0.0,0.0,0.0];
f64[3] prior=[0.0,0.0,0.0];
f64[2] pinned_raster=[0.0,0.0];
bool(f64) positive_size=fn(value){value>0.0&&value-value==0.0};
f64(i32,std.utf8) fact=fn(node,name){
 i32 observed=io.get(node,name);f64 value=io.numeric(observed);io.release(observed);value
};
f64(i32,f64) limit_at=fn(data,lane){
 i32 value=io.call1(data,"at",io.scalar(lane));f64 size=io.numeric(value);io.release(value);size
};
f64(i32,f64) parameter=fn(context,key){
 i32 result=io.call1(context,"getParameter",io.scalar(key));f64 size=io.numeric(result);io.release(result);size
};
unit(i32,i32,i32,bool) start=fn(context,paper,host,pinned){
 canvas=paper;window=host;
 prior=[0.0,0.0,0.0];limits=[0.0,0.0,0.0,0.0];pinned_raster=[0.0,0.0];
 if(context>1&&canvas>1&&window>1){
  i32 extents=io.call1(context,"getParameter",io.scalar(3386.0));
  # SOURCE: MAX_VIEWPORT_DIMS, MAX_TEXTURE_SIZE and MAX_RENDERBUFFER_SIZE on this context.
  limits=[limit_at(extents,0.0),limit_at(extents,1.0),
   if(pinned){parameter(context,3379.0)}else{0.0},if(pinned){parameter(context,34024.0)}else{0.0}];
  io.release(extents);
 };
};
bool(i32) apply_pinned=fn(pointer){
 if(pointer<=1||canvas<=1||window<=1||!(positive_size(limits[0])&&positive_size(limits[1])&&positive_size(limits[2])&&positive_size(limits[3]))){false}else{
  f64 w=fact(canvas,"clientWidth");f64 h=fact(canvas,"clientHeight");f64 ratio=fact(window,"devicePixelRatio");
  if(!(positive_size(w)&&positive_size(h))){false}else{
   bool cached=w==prior[0]&&h==prior[1]&&(ratio==prior[2]||(ratio!=ratio&&prior[2]!=prior[2]));
   bool planned=if(cached){true}else{
    i32 answer=io.call7(pointer,"viewport_density",io.scalar(w),io.scalar(h),io.scalar(ratio),io.scalar(limits[0]),io.scalar(limits[1]),io.scalar(limits[2]),io.scalar(limits[3]));
    f64 scale=io.numeric(answer);io.release(answer);
    if(!positive_size(scale)){false}else{
     engine.raster_plan(w,h,scale);
     f64 x=engine.raster_value(0.0);f64 y=engine.raster_value(1.0);
     if(!(positive_size(x)&&positive_size(y))){false}else{pinned_raster=[x,y];prior=[w,h,ratio];true}
    }
   };
   if(planned){resize(0,pinned_raster[0]);resize(1,pinned_raster[1]);};planned
  }
 }
};
f64(f64,f64) min=fn(a,b){if(a<b){a}else{b}};
# SOURCE: A square depth texture can only receive a complete shadow raster within both viewport axes.
f64() square_texture_limit=fn{
 if(positive_size(limits[0])&&positive_size(limits[1])&&positive_size(limits[2])){
  min(min(limits[0],limits[1]),limits[2])
 }else{0.0}
};
std.utf8(i32) dimension=fn(lane){if(lane==0){"width"}else{"height"}};
unit(i32,f64) resize=fn(lane,want){
 if(fact(canvas,dimension(lane))!=want){
  i32 width=io.number(want);io.set(canvas,dimension(lane),width);io.release(width);
 };
};
unit() apply=fn{
 if(canvas>1&&window>1&&limits[0]>0.0&&limits[1]>0.0){
  f64 w=fact(canvas,"clientWidth");f64 h=fact(canvas,"clientHeight");f64 ratio=fact(window,"devicePixelRatio");
  if(w>0.0&&h>0.0&&ratio>0.0&&ratio-ratio==0.0&&(w!=prior[0]||h!=prior[1]||ratio!=prior[2])){
   f64 scale=min(ratio,min(limits[0]/w,limits[1]/h));
   if(scale>0.0){
    engine.raster_plan(w,h,scale);
    resize(0,engine.raster_value(0.0));resize(1,engine.raster_value(1.0));
    prior=[w,h,ratio];
   };
  };
 };
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";

# OWNERSHIP: The canonical Pointer supplies the exact optics and clip record
# OWNERSHIP: inside its one synchronous observation call. Legacy standalone
# OWNERSHIP: visuals keep their own geometric defaults, never the last row.
struct copy Projection {
 bool canonical;
 f64 x;f64 y;f64 depth_a;f64 depth_b;
}
Projection layout={.canonical=false;.x=1.0;.y=1.0;.depth_a=1.0000200002;.depth_b=0.050000500005;};
Projection staged=layout;
bool reading=false;
bool received=false;
bool invalid=false;
f64 aspect=0.0;
i32 native_flags=0;
bool(f64) finite=fn(value){value-value==0.0};
f64(f64) magnitude=fn(value){if(value<0.0){0.0-value}else{value}};
unit(f64,f64,f64,f64) supply=fn(x,y,a,b){
 if(reading){
  if(received||!finite(x)||!finite(y)||!finite(a)||!finite(b)||x<=0.0||y<=0.0||a<1.0||a>2.0||b<=0.0||b>1.0||
   magnitude(y-x*aspect)>0.000001*magnitude(y)){invalid=true;}else{
   staged={.canonical=true;.x=x;.y=y;.depth_a=a;.depth_b=b;};received=true;
  };
 };
};
unit(f64,f64,f64) legacy=fn(w,h,view_field){
 layout={.canonical=false;.x=1.0/view_field;.y=w/h/view_field;.depth_a=1.0000200002;.depth_b=0.050000500005;};
};
i32(i32,f64,f64,f64,i32,i32) collect=fn(pointer,w,h,lens,has_apollo,stock_eye){
 native_flags=0;
 if(reading||pointer<=1||!(w>0.0&&h>0.0&&lens>0.0&&finite(w)&&finite(h)&&finite(lens))){0}else{
  reading=true;received=false;invalid=false;aspect=w/h;
  i32 answer=io.call3(pointer,"render_view_observed",io.scalar(lens),
   io.scalar(core.sint_to_float<f64>(has_apollo)),io.scalar(core.sint_to_float<f64>(stock_eye)));
  f64 flags=io.numeric(answer);io.release(answer);reading=false;
  bool credible=received&&!invalid&&finite(flags)&&flags>=0.0&&flags<64.0&&
   core.sint_to_float<f64>(core.float_to_sint_trunc<i32>(flags))==flags;
  if(!credible){0}else{layout=staged;native_flags=core.float_to_sint_trunc<i32>(flags);1}
 }
};
f64() field=fn{1.0/layout.x};
%%end

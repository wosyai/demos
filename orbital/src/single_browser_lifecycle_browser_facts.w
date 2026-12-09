%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";

# SOURCE: Browser-owned facts for Flight Session. Untested or application-owned
# SOURCE: facts are not inferred by this port and are routed elsewhere.
i32() hidden=fn{
 i32 doc=io.root(0);i32 raw=io.get(doc,"hidden");
 i32 value=if(raw==3){1}else{0};
 io.release(raw);io.release(doc);value
};
f64() now=fn{
 i32 clock=io.root(2);i32 raw=io.call0(clock,"now");
 f64 value=io.numeric(raw);io.release(raw);io.release(clock);value
};
i32() reduced_camera_motion=fn{
 i32 window=io.root(1);i32 media_method=io.get(window,"matchMedia");
 i32 query=io.string("(prefers-reduced-motion: reduce)");
 i32 media=if(media_method>1){io.call1(window,"matchMedia",io.handle(query))}else{0};
 i32 raw=if(media>1){io.get(media,"matches")}else{0};
 i32 value=if(raw==3){1}else{0};
 io.release(raw);io.release(media);io.release(query);io.release(media_method);io.release(window);value
};
f64(i32,std.utf8) extent=fn(canvas,name){
 if(canvas<=1){0.0}else{
  i32 raw=io.get(canvas,name);f64 value=io.numeric(raw);io.release(raw);
  if(value>=0.0&&value<=2147483647.0){value}else{0.0}
 }
};
f64(i32,i32) lifecycle=fn(canvas,lane){
 if(lane==6){extent(canvas,"clientWidth")}
 else{if(lane==7){extent(canvas,"clientHeight")}
 else{if(lane==9){core.sint_to_float<f64>(reduced_camera_motion())}
 else{if(lane==10){core.sint_to_float<f64>(hidden())}
 else{if(lane==18){now()}else{-1.0}}}}}
};
i32(i32) frame=fn(lane){
 if(lane==1){hidden()}else{if(lane==6){reduced_camera_motion()}else{-1}}
};
%%end

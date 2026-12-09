%%start
pick=namespace orbital "single_browser_pick_pixel.w";
i32(i32) setup=fn(gpu){pick.setup(gpu)};
i32(f64,f64,f64,f64) begin=fn(x,y,w,h){pick.begin(x,y,w,h)};
i32() color_pass=fn{pick.color_pass()};
i32() finish=fn{pick.finish()};
unit() retire=fn{pick.retire();};
i32(i32,i32) browser_event=fn(event,payload){if(event==0&&payload==0){0}else{-1}};
%%end

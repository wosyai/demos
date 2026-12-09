%%start
pick=namespace orbital "single_browser_pick_pixel.w";
view=namespace orbital "single_browser_projection_receipt.w";
i32(i32) setup=fn(gpu){pick.setup(gpu)};
i32(f64,f64,f64,f64) begin=fn(x,y,w,h){pick.begin(x,y,w,h)};
i32() color_pass=fn{pick.color_pass()};
i32() finish=fn{pick.finish()};
unit() retire=fn{pick.retire();};
i32(i32,i32) browser_event=fn(event,payload){if(event==0&&payload==0){0}else{-1}};
unit(f64,f64,f64,f64) view_supply=fn(x,y,a,b){view.supply(x,y,a,b);};
i32(i32,f64,f64,f64) view_collect=fn(p,w,h,lens){view.collect(p,w,h,lens,1,1)};
f64() view_field=fn{view.field()};
f64() view_clip=fn{view.layout.depth_b};
%%end

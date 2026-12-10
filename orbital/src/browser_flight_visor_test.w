%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
visor=namespace orbital "single_browser_flight_visor.w";
resources=namespace orbital "single_browser_opening_resources.w";
layout=namespace orbital "single_browser_opening_menu_surface.w";
gl=namespace orbital "single_browser_opening_relay_gl.w";
i32() begin=fn{
 i32 doc=io.root(0);
 i32 selector=io.get(doc,"fixtureSelector");i32 device=io.get(doc,"fixtureDevice");
 i32 result=if(visor.required()&&resources.attach(selector)==1){visor.start(selector,device)}else{0};
 io.release(device);io.release(selector);io.release(doc);result
};
i32(f64,i32) frame=fn(now,coarse){
 i32 doc=io.root(0);i32 menu=io.get(doc,"fixtureMenu");i32 view=io.get(doc,"fixtureView");
 i32 result=visor.draw(menu,view,now,coarse);
 visor.visible(result==1);
 io.release(view);io.release(menu);io.release(doc);result
};
i32() state=fn{visor.status()};
i32() draws=fn{visor.drawn()};
unit(i32,i32) browser_event=fn(tag,value){visor.event(tag,value);};
unit(i32,i32) resource_name=fn(address,count){resources.resource_name(address,count);};
unit(i32,f64,f64,f64,f64) layout_rect=fn(i,x,y,w,h){layout.rect(i,x,y,w,h);};
unit(i32,i32,i32,i32) uniform_span=fn(i,address,count,width){gl.float_span(i,address,count,width);};
%%end

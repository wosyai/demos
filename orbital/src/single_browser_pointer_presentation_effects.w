%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
menu=namespace orbital "single_browser_opening_menu_document.w";
browser=namespace orbital "single_browser_lifecycle_browser_facts.w";
presented=namespace orbital "single_browser_presented_view.w";
router=namespace orbital "single_browser_opening_input_router.w";
events=namespace orbital "single_browser_opening_menu_events.w";

# SOURCE: scoped ordinary effects from the canonical Pointer producer;
# SOURCE: its desktop capture, lock, release and hint paths are not installed here.
bool(f64) finite=fn(value){value-value==0.0};
f64(i32) integer=fn(value){core.sint_to_float<f64>(value)};
i32(i32,i32,f64,f64) gesture=fn(session,command,value,at){
 if(session<=1||!finite(value)||!finite(at)||at<0.0){0}else{
  i32 reply=io.call3(session,"flight_gesture",io.scalar(integer(command)),io.scalar(value),io.scalar(at));
  f64 result=io.numeric(reply);io.release(reply);
  if(finite(result)&&result>= -2147483648.0&&result<=2147483647.0){core.float_to_sint_trunc<i32>(result)}else{0}
 }
};
i32(router.FlightInput,i32,f64,f64) coast=fn(state,command,repeated,at){
 if(state.session<=1||state.flight_engine<=1||state.menu<=1||(repeated!=0.0&&repeated!=1.0)||!finite(at)||at<0.0){0}else{
  io.release(io.call5(state.session,"flight_coast_dispatch",io.scalar(integer(command)),io.scalar(state.active),
   io.scalar(if(state.playing!=0.0&&state.paused==0.0){1.0}else{0.0}),io.scalar(repeated),io.scalar(at)));
  1
 }
};
i32(router.FlightInput,i32,f64,i32) lens=fn(state,operation,delta,notify){
 if(state.flight_engine<=1||state.menu<=1||!finite(delta)||(notify!=0&&notify!=1)){0}else{
  i32 before=io.call2(state.flight_engine,"interface_lens",io.scalar(0.0),io.scalar(0.0));
  i32 result=io.call2(state.flight_engine,"interface_lens",io.scalar(integer(operation)),io.scalar(delta));
  f64 new_lens=io.numeric(result);f64 old_lens=io.numeric(before);io.release(result);io.release(before);
  if(!finite(new_lens)||new_lens<=0.0){0}else{
   if(new_lens==old_lens){1}else{
    presented.retire();
    if(menu.begin(state.menu)!=1){0}else{
     f64 mode=router.query_one(state.flight_engine,"camera_mode",0.0);
     io.release(io.call5(state.menu,"zoom_document_flash",io.scalar(integer(notify)),io.scalar(new_lens),io.scalar(state.live),
      io.scalar(if(mode==0.0){1.0}else{0.0}),io.scalar(integer(browser.reduced_camera_motion()))));
     menu.finish()
    }
   }
  }
 }
};
i32(router.FlightInput,i32) release_thumb=fn(state,zone){
 if(state.menu<=1||(zone!=0&&zone!=1)){0}else{
  io.release(io.call4(state.menu,"flight_thumb_style",io.scalar(integer(zone)),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0)));1
 }
};
# SOURCE: Only touch routing is enrolled here. A mouse receipt cannot take this path.
i32(i32,i32,i32) hold_canvas_touch=fn(event,canvas,pointer_id){
 if(!events.owns_receipt(event)||canvas<=1||events.event_pointer_type(0)!=1){0}else{
  i32 target=io.get(event,"currentTarget");
  i32 trusted=io.get(event,"isTrusted");
  i32 correct=if(target>1){io.call1(target,"isSameNode",io.handle(canvas))}else{0};
  bool owns=trusted==3&&correct==3&&events.event_number(0)==integer(pointer_id);
  io.release(correct);io.release(trusted);io.release(target);
  if(owns){events.effect(2);1}else{0}
 }
};
i32(i32,i32,i32) hold_canvas_contact=fn(event,canvas,id){
 if(!events.owns_receipt(event)||canvas<=1||id<0){0}else{
  i32 target=io.get(event,"currentTarget");i32 trusted=io.get(event,"isTrusted");i32 pointer=io.get(event,"pointerId");
  i32 same=if(target>1){io.call1(target,"isSameNode",io.handle(canvas))}else{0};
  bool correct=same==3&&trusted==3&&io.numeric(pointer)==integer(id);
  if(correct){io.release(io.call1(canvas,"setPointerCapture",io.handle(pointer)));};
  io.release(same);io.release(pointer);io.release(trusted);io.release(target);
  if(correct){1}else{0}
 }
};
i32(i32,i32,f64) capture_thumb=fn(event,zone,requested_pointer){
 if(!events.owns_receipt(event)||(zone!=0&&zone!=1)||!finite(requested_pointer)){0}else{
  i32 doc=io.root(0);i32 id=io.string(if(zone==0){"move-stick"}else{"elevation-stick"});
  i32 widget=io.call1(doc,"getElementById",io.handle(id));i32 target=io.get(event,"currentTarget");
  i32 primary=if(target>1){io.call1(target,"isSameNode",io.handle(widget))}else{0};
  i32 kind=io.get(event,"isTrusted");i32 pointer=io.get(event,"pointerId");
  bool correct=widget>1&&primary==3&&kind==3&&events.event_pointer_type(0)!=0&&io.numeric(pointer)==requested_pointer;
  io.release(primary);io.release(pointer);io.release(kind);io.release(target);io.release(widget);io.release(id);io.release(doc);
  if(correct){events.effect(2);1}else{0}
 }
};
%%end

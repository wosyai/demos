%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
link=namespace orbital "single_browser_opening_link.w";

# SOURCE: The canonical selector owns the route decision. A missing selector or
# SOURCE: an inconsistent Flight Session response leaves the handoff unqualified.
struct copy Choice { i32 route; i32 options; }
Choice() rejected=fn{{.route=-1;.options=-1;}};
i32(i32) select=fn(selector){
 if(link.accept_selector(selector)==0){-1}else{
  i32 init=io.get(selector,"main");
  i32 receipt=if(init>1){io.call0(selector,"main")}else{0};
  bool initialized=receipt>3&&io.numeric(receipt)==0.0;
  io.release(init);io.release(receipt);
  if(!initialized){-1}else{
   i32 result=io.call0(selector,"opening_native_request");
   f64 route=io.numeric(result);io.release(result);
   if(route==0.0){0}else{if(route==1.0){1}else{-1}}
  }
 }
};
Choice(i32,i32) qualify=fn(session,route){
 if(session<=1||route<0||route>1||link.accept_session(session)==0){rejected()}else{
  i32 init=io.get(session,"main");
  i32 receipt=if(init>1){io.call0(session,"main")}else{0};
  bool initialized=receipt>3&&io.numeric(receipt)==0.0;
  io.release(init);io.release(receipt);
  i32 options=if(initialized){io.call0(session,"opening_native_options")}else{0};
  i32 reason=io.get(session,"session_opening_failure");
  f64 number=io.numeric(options);
  i32 flags=if(number>=0.0&&number<=255.0){core.float_to_sint_trunc<i32>(number)}else{-1};
  i32 accepted=if(initialized&&flags>=0&&core.sint_to_float<f64>(flags)==number&&reason>1){
    io.call3(session,"opening_native_field",io.scalar(number),io.scalar(core.sint_to_float<f64>(route)),io.scalar(0.0))
   }else{0};
  bool confirmed=accepted>1&&io.numeric(accepted)==1.0;
  io.release(accepted);io.release(reason);io.release(options);
  if(confirmed){{.route=route;.options=flags;}}else{rejected()}
 }
};
%%end

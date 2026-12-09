%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
resources=namespace orbital "single_browser_opening_resources.w";
# SOURCE: Exercise buttons use the canonical document roles and Flight Session event 4.
# OWNERSHIP: Before readiness a click cannot call the session, regardless of DOM state.
i32[3] listeners=[0,0,0];
i32[3] nodes=[0,0,0];
i32 count=0;
i32() registered=fn{count};
unit(i32,u64) release_lane=fn(name,lane){
 if(lane<3){
  if(nodes[lane]>1&&listeners[lane]>1){
   io.release(io.call2(nodes[lane],"removeEventListener",io.handle(name),io.handle(listeners[lane])));
  };
  io.release(listeners[lane]);io.release(nodes[lane]);listeners[lane]=0;nodes[lane]=0;
  release_lane(name,lane+1);
 };
};
unit(i32,i32,u64) start_lane=fn(selector,click,lane){
 if(lane<3){
  i32 slot=core.int_trunc<i32>(lane);
  i32 node=resources.document_role(selector,25+slot);
  i32 method=if(node>1){io.get(node,"addEventListener")}else{0};
  if(method>1){
   i32 on_click=io.callback(540+slot);
   if(on_click>1){
    io.release(io.call2(node,"addEventListener",io.handle(click),io.handle(on_click)));
    nodes[lane]=node;listeners[lane]=on_click;count=count+1;
   }else{io.release(on_click);io.release(node);};
  }else{io.release(node);};
  io.release(method);
  start_lane(selector,click,lane+1);
 };
};
i32(i32) start=fn(selector){
 if(count==3){1}else{if(selector<=1){0}else{
  i32 click=io.string("click");
  start_lane(selector,click,0);
  i32 ok=if(count==3){1}else{release_lane(click,0);count=0;0};
  io.release(click);ok
 }}
};
i32(i32) flag=fn(value){if(value==3){1}else{0}};
i32(i32) is_touch=fn(input_event){
 i32 kind=io.get(input_event,"pointerType");i32 factory=io.root(25);
 i32 text=if(kind>1&&io.utf8_length(kind)==5){io.construct1(factory,io.handle(kind))}else{0};
 i32 key=io.string("touch");i32 match=if(text>1){io.call1(text,"indexOf",io.handle(key))}else{0};
 i32 yes=if(match>1&&io.numeric(match)==0.0){1}else{0};
 io.release(match);io.release(key);io.release(text);io.release(factory);io.release(kind);yes
};
i32() fine_pointer=fn{
 i32 window=io.root(1);i32 query=io.string("(any-pointer: fine) and (any-hover: hover)");
 i32 supported=io.get(window,"matchMedia");
 i32 media=if(supported>1){io.call1(window,"matchMedia",io.handle(query))}else{0};
 i32 found=if(media>1){io.get(media,"matches")}else{0};
 i32 value=flag(found);io.release(found);io.release(media);io.release(supported);io.release(query);io.release(window);value
};
unit(i32,i32,i32,i32) deliver=fn(session,receipt,operation,slot){
 if(session>1&&receipt>1){
  i32 trusted=io.get(receipt,"isTrusted");
  io.release(io.call5(session,"flight_lifecycle",io.scalar(core.sint_to_float<f64>(operation)),io.scalar(core.sint_to_float<f64>(slot)),
    io.scalar(core.sint_to_float<f64>(flag(trusted))),io.scalar(core.sint_to_float<f64>(is_touch(receipt))),
    io.scalar(core.sint_to_float<f64>(fine_pointer()))));
  io.release(trusted);
 };
};
unit(i32,i32,i32,bool) event=fn(callback,receipt,session,ready){
 if(callback>=540&&callback<=542&&receipt>1&&session>1&&ready&&count==3){
  i32 slot=callback-540;
  i32 node=nodes[core.int_extend<u64>(slot)];
  i32 enabled=io.get(node,"disabled");
  if(enabled==2){
   deliver(session,receipt,4,slot);
  };
  io.release(enabled);
 };
};
%%end

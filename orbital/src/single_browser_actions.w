%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
facts=namespace orbital "browser_event_facts.w";
engine=namespace orbital "browser_engine_probe.w";
i32[3] controls=[0,0,0];
i32[3] subscriptions=[0,0,0];
std.utf8[3] identifiers=["flight-context","flight-push","flight-undock"];
i32 last=-1;
i32 prior_docked=-1;
unit(u64,i32) bind=fn(index,document){
 if(index<3){
  i32 key=io.string(identifiers[index]);
  controls[index]=io.call1(document,"getElementById",io.handle(key));io.release(key);
  if(controls[index]>1){subscriptions[index]=io.listen(controls[index],"click",160+core.int_trunc<i32>(index));};
  bind(index+1,document);
 };
};
unit() start=fn{
 i32 doc=io.root(0);if(doc>1){bind(0,doc);};io.release(doc);
};
bool() shows_push=fn{
 i32 observation=core.float_to_sint_trunc<i32>(engine.flight_metric(22.0));
 (observation&128)!=0
};
unit() paint=fn{
 i32 active=if(shows_push()){1}else{0};
 if(active!=last&&controls[1]>1){io.set(controls[1],"hidden",if(active==1){2}else{3});last=active;};
 i32 current_dock=if(engine.docked()){1}else{0};
 if(current_dock!=prior_docked&&controls[2]>1){
  io.set(controls[2],"hidden",if(current_dock==1){2}else{3});prior_docked=current_dock;
 };
};
unit(i32,i32) event=fn(callback,message){
 if(facts.flag(message,"isTrusted")){
  if(callback==160){engine.normal_context();}
  else{if(callback==161&&shows_push()){engine.action(3.0);}else{if(callback==162){engine.undock();};};};
 };
};
%%end

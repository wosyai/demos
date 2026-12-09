%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
engine=namespace orbital "browser_engine_probe.w";
i32[5] nodes=[0,0,0,0,0];
f64[5] previous=[-1.0,-1.0,-1.0,-1.0,-1.0];
std.utf8[5] names=["flight-status","flight-speed","flight-fuel","flight-oxygen","flight-fuel-capacity"];
std.utf8[7] states=["FREE FLOAT","DRIFT","ANCHORED","TAKING HOLD","RELEASING","THRUST","HULL CONTACT"];
unit(i32,u64) bind=fn(document,slot){
 if(slot<5){
  i32 name=io.string(if(slot==1){"flight-speed-numeric"}else{names[slot]});
  nodes[slot]=io.call1(document,"getElementById",io.handle(name));
  if(slot==1&&nodes[slot]<=1){
   io.release(nodes[slot]);i32 original=io.string("flight-speed");
   nodes[slot]=io.call1(document,"getElementById",io.handle(original));io.release(original);
  };
  io.release(name);bind(document,slot+1);
 };
};
unit() start=fn{
 i32 document=io.root(0);bind(document,0);io.release(document);
};
f64(f64) bound=fn(value){if(value>=0.0&&value<=10000000.0){value}else{0.0}};
f64(f64) tenth=fn(value){core.sint_to_float<f64>(core.float_to_sint_trunc<i32>(10.0*bound(value)+0.5))/10.0};
f64(f64) ceil_unit=fn(quantity){
 f64 value=bound(quantity);
 f64 whole=core.sint_to_float<f64>(core.float_to_sint_trunc<i32>(value));
 if(whole<value){whole+1.0}else{whole}
};
unit(u64,f64) publish_number=fn(slot,reading){
 if(nodes[slot]>1&&previous[slot]!=reading){
  i32 value=io.number(reading);io.set(nodes[slot],"textContent",value);io.release(value);
  previous[slot]=reading;
 };
};
unit() update=fn{
 if(engine.engine_status()==2){
  engine.observe_hud();
  f64 state=engine.flight_metric(7.0);
  if(nodes[0]>1&&state>=0.0&&state<7.0&&state!=previous[0]){
   u64 lane=core.int_extend<u64>(core.float_to_sint_trunc<i32>(state));
   i32 label=io.string(states[lane]);io.set(nodes[0],"textContent",label);io.release(label);
   previous[0]=state;
  };
  publish_number(1,tenth(engine.flight_metric(0.0)));
  publish_number(2,tenth(engine.engine_state(31.0)));
  publish_number(3,ceil_unit(engine.network_metric(0.0)));
  publish_number(4,engine.network_metric(4.0));
 };
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
loader=namespace orbital "browser_component_load.w";
wasm=namespace orbital "browser_wasm.w";
text=namespace orbital "browser_cross_memory_text.w";
engine=namespace orbital "browser_engine_probe.w";
typed=extern wasm "browser" {i32(i32,i32,i32,i32,i32) buffer;};
i32 state=0;
i32 provider=0;
i32 memory=0;
i32 decoder=0;
i32 document=0;
i32 early_panel=0;
i32 mission_panel=0;
i32 slot=-1;
bool showing=false;
i32[5] fields=[0,0,0,0,0];
std.utf8[5] ids=["mission-section","mission-objective","mission-help","mission-compact","mission-action"];
std.utf8[12] facts=["mission_message","power_part","network_route","power_reseat","interception_guidance","cooling_fixture_ready",
 "mission_bearing","spare_descriptor","camera_clip","cooling_latch_action","cargo_guidance","mission_target"];
i32(i32,std.utf8) node=fn(doc,id){
 i32 key=io.string(id);i32 element=io.call1(doc,"getElementById",io.handle(key));
 io.release(key);element
};
unit(u64) configure=fn(index){
 if(index<5){fields[index]=node(document,ids[index]);configure(index+1);};
};
unit(i32) begin_line=fn(row){
 slot=row;
 if(slot>=0&&slot<5){
  i32 field=fields[core.int_extend<u64>(slot)];
  if(field>1){i32 empty=io.string("");io.set(field,"textContent",empty);io.release(empty);};
 };
};
unit(i32,i32,i32) chunk=fn(address,length,offset){
 if(slot>=0&&slot<5&&address>=0&&offset>=0&&length>0){
  i64 position=core.int_extend<i64>(address)+core.int_extend<i64>(offset);
  i32 field=fields[core.int_extend<u64>(slot)];
  if(position<=2147483647&&field>1){
   i32 decoded=text.read(decoder,memory,core.int_trunc<i32>(position),length);
   if(decoded>1){
    i32 fragment=io.call1(document,"createTextNode",io.handle(decoded));
    io.release(io.call1(field,"appendChild",io.handle(fragment)));io.release(fragment);
   };io.release(decoded);
  };
 };
};
f64(i32,i32) atom=fn(view,index){
 i32 item=io.call1(view,"at",io.scalar(core.sint_to_float<f64>(index)));
 f64 number=io.numeric(item);io.release(item);number
};
unit(i32,i32) prompt=fn(address,count){
 if(memory>1&&provider>1&&address>=0&&(address&7)==0&&count==9){
  i32 storage=io.get(memory,"buffer");i32 extent=io.get(storage,"byteLength");
  bool inside=core.sint_to_float<f64>(address)+72.0<=io.numeric(extent);
  io.release(extent);io.release(storage);
  if(inside){
   i32 row=typed.buffer(5,address,count,0,memory);
   if(row>1&&atom(row,0)==1.0){
    f64 direction=atom(row,5);f64 n0=atom(row,7);f64 n1=atom(row,8);
    begin_line(0);io.release(io.call5(provider,"mission_hud_line",io.scalar(0.0),io.scalar(1.0),io.scalar(direction),io.scalar(n0),io.scalar(n1)));
    begin_line(1);io.release(io.call5(provider,"mission_hud_line",io.scalar(1.0),io.scalar(atom(row,1)),io.scalar(direction),io.scalar(n0),io.scalar(n1)));
    begin_line(2);io.release(io.call5(provider,"mission_hud_line",io.scalar(2.0),io.scalar(atom(row,2)),io.scalar(direction),io.scalar(n0),io.scalar(n1)));
    begin_line(3);io.release(io.call5(provider,"mission_hud_line",io.scalar(3.0),io.scalar(atom(row,3)),io.scalar(direction),io.scalar(n0),io.scalar(n1)));
    begin_line(4);io.release(io.call5(provider,"mission_hud_line",io.scalar(4.0),io.scalar(atom(row,4)),io.scalar(direction),io.scalar(n0),io.scalar(n1)));
   };io.release(row);
  };
 };
};
bool(i32,i32,u64) link_facts=fn(imports,world,index){
 if(index==12){true}else{
  wasm.export_install(imports,facts[index],world,facts[index])&&link_facts(imports,world,index+1)
 }
};
unit(i32) bind=fn(module){
 i32 own=io.root(18);i32 scope=wasm.import_object();i32 view=wasm.import_object();i32 scene=wasm.import_object();
 bool linked=link_facts(scene,engine.engine_exports(),0)&&
  wasm.export_install(view,"mission_text_slot",own,"mission_begin_line")&&
  wasm.export_install(view,"mission_metric_text",own,"mission_chunk")&&
  wasm.export_install(view,"mission_prompt",own,"mission_packet")&&
  wasm.namespace_install(scope,"mission_view",view)&&wasm.namespace_install(scope,"mission_scene",scene);
 if(linked){loader.instantiate(module,scope,273,279);}else{state=-1;};
 io.release(scene);io.release(view);io.release(scope);io.release(own);
};
unit() start=fn{
 if(state==0&&engine.engine_exports()>1){
  state=1;document=io.root(0);decoder=text.decoder();configure(0);
  early_panel=node(document,"early-flight");mission_panel=node(document,"mission-flight");
  loader.request("./mission-copy.wasm",270,279);
 };
};
unit(i32,i32) event=fn(callback,value){
 if(state==1){
  if(callback==279){state=-1;}
  else{if(callback==270){if(loader.bytes(value,271,279)==0){state=-1;};}
  else{if(callback==271){loader.compile(value,272,279);}
  else{if(callback==272){bind(value);}
  else{if(callback==273){provider=wasm.exports(value);memory=io.get(provider,"memory");io.release(io.call0(provider,"main"));state=2;};};};};};
 };
};
i32() status=fn{state};
unit(f64,bool) paint=fn(now,cargo_ready){
 if(state==2){
  i32 reports=io.call9(provider,"mission_hud_present",io.scalar(1.0),io.scalar(0.0),io.scalar(0.0),
   io.scalar(1.0),io.scalar(if(cargo_ready){1.0}else{0.0}),
   io.scalar(engine.camera_field(38.0)),io.scalar(engine.camera_field(39.0)),io.scalar(engine.camera_field(40.0)),io.scalar(now));
  bool written=io.numeric(reports)!=0.0;io.release(reports);
  if(written!=showing){
   if(early_panel>1){io.set(early_panel,"hidden",if(written){3}else{2});};
   if(mission_panel>1){io.set(mission_panel,"hidden",if(written){2}else{3});};
   showing=written;
  };
 };
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
graph=namespace orbital "browser_wasm.w";
loader=namespace orbital "browser_component_load.w";
text=namespace orbital "browser_cross_memory_text.w";
engine=namespace orbital "browser_engine_probe.w";
i32 state=0;
i32 provider=0;
i32 memory=0;
i32 decoder=0;
i32 document=0;
i32[8] nodes=[0,0,0,0,0,0,0,0];
f64[15] previous=[-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0,-1.0];
std.utf8[8] names=["objective","tip","action","short","section","marker","instruction","systems"];
unit(u64) configure=fn(slot){
 if(slot<8){
  i32 key=io.string(names[slot]);nodes[slot]=io.call1(document,"getElementById",io.handle(key));
  io.release(key);configure(slot+1);
 };
};
unit(u64,i32) clear=fn(slot,empty){
 if(slot<8){
  if(nodes[slot]>1){io.set(nodes[slot],"textContent",empty);};
  clear(slot+1,empty);
 };
};
unit(i32,i32,i32) write_label=fn(slot,address,count){
 if(slot>=0&&slot<8&&count>0){
  i32 content=text.read(decoder,memory,address,count);
  i32 element=nodes[core.int_extend<u64>(slot)];
  if(content>1&&element>1){
   i32 part=io.call1(document,"createTextNode",io.handle(content));
   io.release(io.call1(element,"appendChild",io.handle(part)));
   io.release(part);
  };
  io.release(content);
 };
};
unit(i32,i32,i32,i32) document_label=fn(name_address,name_count,address,count){
 i32 id=text.read(decoder,memory,name_address,name_count);
 i32 content=text.read(decoder,memory,address,count);
 if(id>1&&content>1){
  i32 element=io.call1(document,"getElementById",io.handle(id));
  if(element>1){io.set(element,"textContent",content);};
  io.release(element);
 };
 io.release(content);io.release(id);
};
unit(i32) link_provider=fn(module){
 i32 owner=io.root(18);
 i32 links=graph.import_object();i32 slots=graph.import_object();i32 live=graph.import_object();
 bool linked=graph.export_install(slots,"text",owner,"write_label")&&graph.export_install(live,"text",owner,"document_label")&&
 graph.namespace_install(links,"flight_view",slots)&&graph.namespace_install(links,"native_document",live);
 if(linked){loader.instantiate(module,links,113,94);}else{state=-1;};
 io.release(live);io.release(slots);io.release(links);io.release(owner);
};
unit() start=fn{
 state=1;document=io.root(0);decoder=text.decoder();configure(0);
 loader.request("./flight-labels.wasm",110,94);
};
unit(i32,i32) event=fn(callback,value){
 if(callback==110){if(loader.bytes(value,111,94)==0){state=-1;};}
 else{if(callback==111){loader.compile(value,112,94);}
 else{if(callback==112){link_provider(value);}
 else{if(callback==113){provider=graph.exports(value);memory=io.get(provider,"memory");state=2;}
 else{if(callback==94){state=-1;};};};};};
};
i32() ready=fn{state};
bool(*(f64[15]),u64) changed=fn(row,slot){
 if(slot==15){false}else{(*row)[slot]!=previous[slot]||changed(row,slot+1)}
};
unit(*(f64[15]),u64) remember=fn(row,slot){
 if(slot<15){previous[slot]=(*row)[slot];remember(row,slot+1);};
};
unit() paint=fn{
 if(state==2){
  f64[15] row=[engine.flight_metric(15.0),engine.engine_state(16.0),engine.flight_metric(16.0),
   engine.flight_metric(17.0),engine.flight_metric(18.0),engine.flight_metric(19.0),
   engine.flight_metric(20.0),engine.flight_metric(21.0),engine.flight_metric(22.0),
   engine.flight_metric(6.0),engine.flight_metric(5.0),0.0,engine.flight_metric(8.0),engine.kit(),engine.flight_metric(4.0)];
  if(changed(&row,0)){
   i32 empty=io.string("");clear(0,empty);io.release(empty);
   io.release(io.call_numeric_row(provider,"flight_packet",&row));
   remember(&row,0);
  };
 };
};
%%end

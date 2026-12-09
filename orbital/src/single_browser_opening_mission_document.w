%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
memory_text=namespace orbital "browser_cross_memory_text.w";
wasm=namespace orbital "browser_wasm.w";
typed=extern wasm "browser" {i32(i32,i32,i32,i32,i32) buffer;};

# OWNERSHIP: Mission publishes text from its own retained memory. A mission row
# OWNERSHIP: is visible only after the complete set of authored fields exists.
std.utf8[5] row_ids=["mission-section","mission-objective","mission-help","mission-compact","mission-action"];
i32[5] entries=[0,0,0,0,0];
i32 memory=0;i32 decoder=0;i32 producer=0;i32 selected=-1;i32 seen=0;
bool bad=false;bool resolving_prompt=false;
bool touch=false;i32 touch_seen=0;i32 touch_hidden=0;
i32[2] touch_labels=[0,0];
i32 touch_start=-1;i32 touch_count=0;i32 touch_offset=0;
std.utf8[3] touch_ids=["network-touch-primary","network-touch-secondary","network-touch"];
i32(i32) begin_touch=fn(module){
 if(begin(module)!=1){0}else{touch=true;touch_seen=0;touch_hidden=0;touch_start=-1;1}
};
i32(i32) begin=fn(module){
 if(memory>1||module<=1){0}else{
  i32 clock=io.get(module,"memory");i32 codec=memory_text.decoder();
  if(clock<=1||codec<=1){io.release(clock);io.release(codec);0}else{
   memory=clock;decoder=codec;producer=io.retain(module);selected=-1;seen=0;bad=false;1
  }
 }
};
i32(i32,i32,i32) read=fn(start,count,offset){
 i64 at=core.int_extend<i64>(start)+core.int_extend<i64>(offset);
 if(memory<=1||start<0||offset<0||count<0||count>16384||at>2147483647){0}
 else{memory_text.read(decoder,memory,core.int_trunc<i32>(at),count)}
};
i32(i32) node=fn(id){
 i32 doc=io.root(0);i32 v=io.call1(doc,"getElementById",io.handle(id));io.release(doc);v
};
i32(std.utf8) named=fn(id){i32 key=io.string(id);i32 out=node(key);io.release(key);out};
i32(i32,i32) touch_node=fn(start,count){
 i32 id=read(start,count,0);
 i32 result=if(id>1){node(id)}else{0};
 io.release(id);result
};
unit(i32) choose=fn(line){
 if(memory>1&&!bad){
  if(touch||line<0||line>=5||(seen&(1<<line))!=0){bad=true;}
  else{selected=line;seen=seen|(1<<line);entries[core.int_extend<u64>(line)]=io.string("");};
 };
};
unit(i32,i32,i32) chunk=fn(start,count,offset){
 if(memory>1&&!bad){
  if(touch){
   if(touch_start>=0||start<0||count<=0||offset<0){bad=true;}
   else{touch_start=start;touch_count=count;touch_offset=offset;};
  }else{if(selected<0||selected>=5){bad=true;}else{
   u64 lane=core.int_extend<u64>(selected);
   i32 v=read(start,count,offset);i32 maker=io.root(25);
   i32 box=if(v>1&&maker>1&&io.utf8_length(entries[lane])+io.utf8_length(v)<=16384){io.construct1(maker,io.handle(entries[lane]))}else{0};
   i32 joined=if(box>1){io.call1(box,"concat",io.handle(v))}else{0};
   if(joined<=1){bad=true;}else{io.release(entries[lane]);entries[lane]=joined;};
   io.release(box);io.release(maker);io.release(v);
  };};
 };
};
unit(i32,i32) copy=fn(start,count){chunk(start,count,0);};
i32(i32,i32) touch_lane=fn(element,lane){
 if(element<=1||lane>=3){-1}else{
  i32 expected=named(touch_ids[core.int_extend<u64>(lane)]);
  i32 same=if(expected>1){io.call1(element,"isSameNode",io.handle(expected))}else{0};
  bool match_node=same==3;
  io.release(same);io.release(expected);
  if(match_node){lane}else{touch_lane(element,lane+1)}
 }
};
unit(i32,i32,i32) hidden=fn(target,bytes,value){
 if(memory>1){
  i32 element=touch_node(target,bytes);i32 lane=touch_lane(element,0);
  if(!touch||lane<0||value<0||value>1||(touch_seen&(1<<lane))!=0){bad=true;}else{
   touch_seen=touch_seen|(1<<lane);
   if(value==1){touch_hidden=touch_hidden|(1<<lane);};
  };
  io.release(element);
 };
};
unit(i32,i32,i32,i32,i32) text_slice=fn(target,bytes,start,count,offset){
 if(memory>1){
  i32 element=touch_node(target,bytes);i32 lane=touch_lane(element,0);
  if(!touch||lane<0||lane>=2||start!=touch_start||count!=touch_count||offset!=touch_offset){bad=true;}else{
   u64 index=core.int_extend<u64>(lane);
   if((touch_seen&(1<<lane))==0||(touch_hidden&(1<<lane))!=0||touch_labels[index]>1){bad=true;}
   else{touch_labels[index]=read(start,count,offset);if(touch_labels[index]<=1){bad=true;};};
  };
  touch_start=-1;io.release(element);
 };
};
bool(i32) write_touch=fn(lane){
 if(lane>=3){true}else{
  u64 index=core.int_extend<u64>(lane);i32 target=named(touch_ids[index]);
  bool hidden_here=(touch_hidden&(1<<lane))!=0;
  bool ok=target>1&&(lane==2||hidden_here||io.set(target,"textContent",touch_labels[index])==1)&&
   io.set(target,"hidden",if(hidden_here){3}else{2})==1;
  io.release(target);ok&&write_touch(lane+1)
 }
};
i32(i32) finish_touch=fn(menu_visibility){
 if(!touch){0}else{
  bool hidden_group=(touch_hidden&4)!=0;
  bool coherent=touch_seen==7&&touch_start<0&&hidden_group==((touch_hidden&3)==3)&&
   hidden_group==(menu_visibility==0)&&menu_visibility>=0&&menu_visibility<=1&&
   ((touch_hidden&1)!=0||touch_labels[0]>1)&&((touch_hidden&2)!=0||touch_labels[1]>1);
  bool applied=!bad&&coherent&&write_touch(0);
  io.release(touch_labels[0]);io.release(touch_labels[1]);touch_labels=[0,0];touch=false;
  finish(0);if(applied){1}else{0}
 }
};
f64(i32,f64) word=fn(row,lane){
 i32 item=io.call1(row,"at",io.scalar(lane));f64 v=io.numeric(item);io.release(item);v
};
unit(i32,i32) prompt=fn(address,count){
 if(memory>1&&!bad){
  i32 book=io.get(memory,"buffer");i32 length=io.get(book,"byteLength");
  bool safe=!touch&&address>=0&&(address&7)==0&&count==9&&!resolving_prompt&&core.sint_to_float<f64>(address)+72.0<=io.numeric(length);
  io.release(length);io.release(book);
  if(!safe){bad=true;}else{
   i32 row=typed.buffer(5,address,count,0,memory);
   f64 mode=word(row,0.0);
   f64[5] text=[1.0,word(row,1.0),word(row,2.0),word(row,3.0),word(row,4.0)];
   f64 direction=word(row,5.0);f64 a=word(row,7.0);f64 b=word(row,8.0);
   io.release(row);
   if(mode!=1.0){bad=true;}else{
    resolving_prompt=true;expand(text,direction,a,b,0);resolving_prompt=false;
   };
  };
 };
};
unit(f64[5],f64,f64,f64,u64) expand=fn(lines,direction,a,b,lane){
 if(lane<5&&!bad){
  choose(core.int_trunc<i32>(lane));
  io.release(io.call5(producer,"mission_hud_line",io.scalar(core.uint_to_float<f64>(lane)),io.scalar(lines[lane]),io.scalar(direction),io.scalar(a),io.scalar(b)));
  expand(lines,direction,a,b,lane+1);
 };
};
bool(*(i32[5]),u64) write_all=fn(targets,lane){
 if(lane>=5){true}else{io.set((*targets)[lane],"textContent",entries[lane])==1&&write_all(targets,lane+1)}
};
unit(*(i32[5]),u64) release_all=fn(array,lane){
 if(lane<5){io.release((*array)[lane]);release_all(array,lane+1);};
};
i32(i32) finish=fn(publish){
 if(memory<=1){0}else{
  bool complete=!bad;
  if(publish!=0){
   i32[5] dest=[named(row_ids[0]),named(row_ids[1]),named(row_ids[2]),named(row_ids[3]),named(row_ids[4])];
   complete=complete&&seen==31&&dest[0]>1&&dest[1]>1&&dest[2]>1&&dest[3]>1&&dest[4]>1&&write_all(&dest,0);
   release_all(&dest,0);
  };
  release_all(&entries,0);entries=[0,0,0,0,0];
  io.release(producer);io.release(memory);io.release(decoder);
  producer=0;memory=0;decoder=0;seen=0;selected=-1;bad=false;
  if(complete){1}else{0}
 }
};
bool(i32,i32) install=fn(imports,owner){
 i32 view=wasm.import_object();i32 document=wasm.import_object();
 bool ok=wasm.export_install(view,"mission_copy",owner,"opening_mission_copy")&&wasm.export_install(view,"mission_touch_copy",owner,"opening_mission_copy")&&
  wasm.export_install(view,"mission_metric_text",owner,"opening_mission_chunk")&&wasm.export_install(view,"mission_text_slot",owner,"opening_mission_choose")&&
  wasm.export_install(view,"mission_prompt",owner,"opening_mission_prompt")&&wasm.namespace_install(imports,"mission_view",view)&&
  wasm.export_install(document,"hidden",owner,"opening_mission_hidden")&&wasm.export_install(document,"text_slice",owner,"opening_mission_text_slice")&&wasm.namespace_install(imports,"native_document",document);
 io.release(document);io.release(view);ok
};
%%end

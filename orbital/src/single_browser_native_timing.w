%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
dom=namespace orbital "single_browser_opening_menu_document.w";
lookup=namespace orbital "single_browser_lifecycle_document_effects.w";
trace=namespace orbital "single_browser_session_trace.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";

# OWNERSHIP: Optional game diagnostics data comes only from the active game's frame.
# OWNERSHIP: A report is produced only for a user click on the local Save button.
i32 session=0;
i32 menu=0;
i32 state=0;
i32 pending_url=0;
bool recording=false;
i32() status=fn{state};
io.Arg(i32) n=fn(value){io.scalar(core.sint_to_float<f64>(value))};
i32(std.utf8) number_call=fn(name){
 i32 result=io.call0(session,name);
 f64 value=io.numeric(result);io.release(result);
 if(value>=0.0&&value<=65535.0&&core.sint_to_float<f64>(core.float_to_sint_trunc<i32>(value))==value){
  core.float_to_sint_trunc<i32>(value)
 }else{-1}
};
bool(i32) document_state=fn(selected){
 if(selected<0||selected>2||dom.begin(menu)!=1){false}else{
  io.release(io.call1(menu,"timing_document_state",n(selected)));
  dom.finish()==1
 }
};
bool(i32,i32) start=fn(physical,presentation){
 if(state!=0){state==1}else{if(physical<=1||presentation<=1){false}else{
  session=io.retain(physical);menu=io.retain(presentation);
  if(dom.begin(menu)!=1){state=-1;}else{
   io.release(io.call0(menu,"timing_document_mount"));
   state=if(dom.finish()==1&&dom.timing_ready()){1}else{-1};
  };
  state==1
 }}
};
bool() toggle=fn{
 i32 selected=number_call("timing_trace_toggle");recording=selected==1;
 document_state(selected)
};
i32() combine=fn{
 i32 parts=trace.take_bytes();i32 C=io.root(21);i32 decoder=io.construct0(C);io.release(C);
 i32 text=io.string("");i32 length_ref=if(parts>1){io.get(parts,"length")}else{0};f64 length=io.numeric(length_ref);io.release(length_ref);
 if(parts<=1||decoder<=1||length!=1.0){io.release(text);text=0;}else{
  i32 chunk=rows.item(parts,0);i32 decoded=io.call1(decoder,"decode",io.handle(chunk));
  io.release(text);io.release(chunk);text=decoded;
 };
 io.release(decoder);io.release(parts);text
};
i32(i32) filename=fn(lane){
 if(trace.begin()!=1){0}else{
  io.release(io.call1(session,"timing_trace_filename",n(lane)));combine()
 }
};
bool(f64,f64) readout=fn(w,h){
 if(trace.begin()!=1){false}else{
  io.release(io.call2(session,"timing_trace_readout",io.scalar(w),io.scalar(h)));
  i32 parts=trace.take_bytes();i32 C=io.root(11);i32 blob=if(parts>1&&C>1){io.construct1(C,io.handle(parts))}else{0};
  i32 async_text=if(blob>1){io.call0(blob,"text")}else{0};
  io.release(blob);io.release(C);io.release(parts);
  if(async_text<=1){io.release(async_text);false}else{
   io.settle(async_text,784,785);io.release(async_text);true
  }
 }
};
unit(i32) present_readout=fn(value){
 i32 target=lookup.node("timing-readout");
 if(value<=1||target<=1||io.set(target,"textContent",value)!=1){state=-1;};
 io.release(target);
};
unit() revoke=fn{
 if(pending_url>1){
  i32 C=io.root(5);io.release(io.call1(C,"revokeObjectURL",io.handle(pending_url)));
  io.release(C);io.release(pending_url);pending_url=0;
 };
};
bool(i32) save=fn(renderer){
 if(pending_url>1){true}else{if(recording||trace.begin()!=1){false}else{
  io.release(io.call1(session,"timing_trace_report",n(renderer)));
  i32 data=trace.take_bytes();
  i32 leaf=filename(0);i32 mime=filename(1);
   # OWNERSHIP: Blob input consists only of the copied UTF-8 emitted by Flight Session.
  i32 object=io.root(22);i32 empty=io.string("{}");
  i32 config=io.call1(object,"parse",io.handle(empty));
  io.release(empty);io.release(object);
  i32 kind=io.root(11);
  bool assembled=data>1&&leaf>1&&mime>1&&config>1&&io.set(config,"type",mime)==1;
  i32 blob=if(assembled){io.construct2(kind,io.handle(data),io.handle(config))}else{0};
  io.release(kind);io.release(config);io.release(mime);io.release(data);
  i32 C=io.root(5);i32 url=if(blob>1){io.call1(C,"createObjectURL",io.handle(blob))}else{0};
  io.release(C);io.release(blob);
  i32 doc=io.root(0);i32 tag=io.string("a");i32 link=io.call1(doc,"createElement",io.handle(tag));io.release(tag);io.release(doc);
  bool available=url>1&&link>1&&io.set(link,"href",url)==1&&io.set(link,"download",leaf)==1;
  if(available){
   revoke();pending_url=io.retain(url);
   io.release(io.call0(link,"click"));
   i32 window=io.root(1);i32 timer=io.callback(786);i32 delay=number_call("timing_trace_revoke");
   if(timer>1&&delay>0){io.release(io.call2(window,"setTimeout",io.handle(timer),n(delay)));}else{revoke();};
   io.release(timer);io.release(window);
  }else{if(url>1){
   i32 R=io.root(5);io.release(io.call1(R,"revokeObjectURL",io.handle(url)));io.release(R);
  };};
  io.release(url);io.release(link);io.release(leaf);available
 }}
};
bool(f64,f64,f64,bool,i32) sample=fn(now,w,h,active,engine){
 if(state!=1||w<=0.0||h<=0.0||engine<=1){false}else{
  bool observing=trace.observe_native_frame(engine)==1;
  i32 code=if(observing){io.call4(session,"timing_trace_frame",io.scalar(now),n(if(active){1}else{0}),io.scalar(w),io.scalar(h))}else{0};
  f64 value=io.numeric(code);io.release(code);
  if(observing){trace.end_observations();};
  if(!observing||!(value>=0.0&&value<=7.0)){false}else{
   i32 out=core.float_to_sint_trunc<i32>(value);
   bool settled=(out&2)==0||toggle();
   settled&&((out&4)==0||readout(w,h))
  }
 }
};
unit(i32,i32,i32) event=fn(tag,value,renderer){
 if(tag==786){revoke();}
 else{if(state==1){
  if(tag==784){present_readout(value);};
  if(tag==785){state=-1;};
  if(tag==782&&dom.timing_click(0,value)){if(!toggle()){state=-1;};};
  if(tag==783&&dom.timing_click(1,value)&&!recording){if(!save(renderer)){state=-1;};};
 };};
};
%%end

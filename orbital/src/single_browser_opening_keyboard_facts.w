%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
facts=namespace orbital "browser_event_facts.w";
cross=namespace orbital "browser_cross_memory_text.w";
types=extern wasm "browser" { i32(i32) kind; };
# SOURCE: Synchronous observations. This adapter neither registers events nor captures the pointer.
i32 memory=0;
i32 decoder=0;
i32 event=0;
i32(i32,i32) begin=fn(menu,value){
 if(memory>1||menu<=1||value<=1){0}else{
  i32 view=io.get(menu,"memory");i32 codec=cross.decoder();
  if(view<=1||codec<=1){io.release(view);io.release(codec);0}else{
   memory=view;decoder=codec;event=io.retain(value);1
  }
 }
};
unit() end=fn{
 io.release(event);io.release(decoder);io.release(memory);memory=0;decoder=0;event=0;
};
i32(i32) key=fn(which){
 if(event<=1||(which!=0&&which!=1)){0}else{
  std.utf8 field=if(which==0){"code"}else{"key"}; i32 value=io.get(event,field);
  i32 factory=if(types.kind(value)==3){io.root(25)}else{0};
  i32 box=if(factory>1){io.construct1(factory,io.handle(value))}else{0};
  io.release(factory);io.release(value);box
 }
};
i32(i32) units=fn(box){i32 property=io.get(box,"length");i32 size=core.float_to_sint_trunc<i32>(io.numeric(property));io.release(property);size};
i32(i32) length=fn(which){
 i32 value=key(which);
 i32 size=if(value>1){units(value)}else{0};
 io.release(value);size
};
i32(i32,i32) read_unit=fn(box,index){i32 property=io.call1(box,"charCodeAt",io.scalar(core.sint_to_float<f64>(index)));i32 result=core.float_to_sint_trunc<i32>(io.numeric(property));io.release(property);result};
i32(i32,i32) unit_at=fn(which,index){
 i32 value=key(which);
 i32 result=if(value>1&&index>=0&&index<units(value)){read_unit(value,index)}else{0};
 io.release(value);result
};
i32() flags=fn{
 if(event<=1){0}else{
  (if(facts.flag(event,"shiftKey")){1}else{0})+
  (if(facts.flag(event,"altKey")){2}else{0})+
  (if(facts.flag(event,"ctrlKey")){4}else{0})+
  (if(facts.flag(event,"metaKey")){8}else{0})+
  (if(facts.flag(event,"repeat")){16}else{0})
 }
};
i32(i32,i32,i32) focus=fn(mode,address,bytes){
 if(event<=1||mode<0||mode>2||bytes<=0||bytes>256){0}else{
  i32 selector=cross.read(decoder,memory,address,bytes);
  i32 node=io.get(event,"target");
  i32 result=if(selector<=1||node<=1){0}else{
   if(mode==2){
    i32 document=io.root(0);
    i32 desired=io.call1(document,"getElementById",io.handle(selector));
    i32 comparison=if(desired>1){io.call1(desired,"isSameNode",io.handle(node))}else{0};
    io.release(desired);io.release(document);if(comparison==3){1}else{0}
   }else{
    i32 callable=if(mode==0){io.get(node,"matches")}else{io.get(node,"closest")};
    i32 reply=if(types.kind(callable)==9){if(mode==0){io.call1(node,"matches",io.handle(selector))}else{io.call1(node,"closest",io.handle(selector))}}else{0};
    i32 found=if(mode==0){if(reply==3){1}else{0}}else{if(reply>1){1}else{0}};
    io.release(reply);io.release(callable);found
   }
  };
  io.release(selector);io.release(node);result
 }
};
bool(i32,i32) install=fn(target,owner){
 wasm.export_install(target,"keyboard_length",owner,"opening_menu_keyboard_length")&&
 wasm.export_install(target,"keyboard_unit",owner,"opening_menu_keyboard_unit")&&
 wasm.export_install(target,"keyboard_flags",owner,"opening_menu_keyboard_flags")&&
 wasm.export_install(target,"focus_matches",owner,"opening_menu_focus_matches")
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";

# SOURCE: DOM-only Flight Session effects. Mouse capture, rendering and audio
# SOURCE: remain separate provider groups and are not acknowledged here.
i32(std.utf8) node=fn(id){
 i32 document=io.root(0);i32 name=io.string(id);
 i32 found=io.call1(document,"getElementById",io.handle(name));
 io.release(name);io.release(document);found
};
i32(std.utf8,bool) hidden=fn(id,value){
 i32 element=node(id);
 i32 ok=if(element>1){io.set(element,"hidden",if(value){3}else{2})}else{0};
 io.release(element);ok
};
i32() clear_announcement=fn{
 i32 element=node("wosy-boot-announcement");i32 value=io.string("");
 i32 ok=if(element>1){io.set(element,"textContent",value)}else{0};
 io.release(value);io.release(element);ok
};
i32(bool) intro=fn(enabled){
 i32 element=node("wosy-application");i32 attribute=io.string("data-wosy-intro");
 i32 ok=if(element>1){
  i32 method=io.get(element,"toggleAttribute");
  if(method>1){io.release(io.call2(element,"toggleAttribute",io.handle(attribute),io.handle(if(enabled){3}else{2})));};
  i32 result=if(method>1){1}else{0};io.release(method);result
 }else{0};
 io.release(attribute);io.release(element);ok
};
i32(bool) dialog=fn(show){
 i32 pause=node("pause");
 i32 method=if(pause>1){if(show){io.get(pause,"showModal")}else{io.get(pause,"close")}}else{0};
 if(method>1){if(show){io.release(io.call0(pause,"showModal"));}else{io.release(io.call0(pause,"close"));};};
 i32 ok=if(method>1){1}else{0};
 io.release(method);io.release(pause);ok
};
i32() focus_view=fn{
 i32 canvas=node("view");
 i32 method=if(canvas>1){io.get(canvas,"focus")}else{0};
 i32 options=wasm.import_object();io.set(options,"preventScroll",3);
 if(method>1){io.release(io.call1(canvas,"focus",io.handle(options)));};
 i32 ok=if(method>1){1}else{0};
 io.release(options);io.release(method);io.release(canvas);ok
};
i32(i32,f64) perform=fn(operation,field){
 if(operation==7){intro(field!=0.0)}
 else{if(operation==13){hidden("intro",field!=0.0)}
 else{if(operation==16){clear_announcement()}
 else{if(operation==19){hidden("wosy-plaque-summary",false)}
 else{if(operation==21||operation==47){dialog(false)}
 else{if(operation==25){focus_view()}
 else{if(operation==30){dialog(true)}
 else{if(operation==49){hidden("intro",false)}else{-1}}}}}}}}
};
%%end

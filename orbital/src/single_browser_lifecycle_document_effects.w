%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
resources=namespace orbital "single_browser_opening_resources.w";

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
# SOURCE: The same quality control moves between the two settings containers. Resolve
# SOURCE: authored document roles through the canonical selector, not JS element IDs.
i32(i32,i32) move_quality_label=fn(selector,destination){
 if(destination!=19&&destination!=20){0}else{
  i32 quality=resources.document_role(selector,17);
  i32 source=if(quality>1){io.get(quality,"parentElement")}else{0};
  i32 target=resources.document_role(selector,destination);
  i32 method=if(target>1){io.get(target,"append")}else{0};
  i32 ok=if(source>1&&method>1){io.release(io.call1(target,"append",io.handle(source)));1}else{0};
  io.release(method);io.release(target);io.release(source);io.release(quality);ok
 }
};
i32(f64) action_role=fn(value){
 if(value==25.0){25}else{if(value==26.0){26}else{if(value==27.0){27}else{-1}}}
};
i32(i32,f64,f64,f64,bool) actions_disabled=fn(selector,a,b,c,disabled){
 i32 first=action_role(a);i32 second=action_role(b);i32 third=action_role(c);
 if(first<0||second<0||third<0||first==second||first==third||second==third){0}else{
  i32 x=resources.document_role(selector,first);
  i32 y=resources.document_role(selector,second);
  i32 z=resources.document_role(selector,third);
  i32 value=if(disabled){3}else{2};
  i32 ok=if(x>1&&y>1&&z>1&&io.set(x,"disabled",value)==1&&io.set(y,"disabled",value)==1&&io.set(z,"disabled",value)==1){1}else{0};
  io.release(z);io.release(y);io.release(x);ok
 }
};
i32(i32,i32,f64,f64,f64) perform_startup_settings=fn(selector,op,a,b,c){
 if(op==22||op==48){
  if(a==19.0){move_quality_label(selector,19)}else{if(a==20.0){move_quality_label(selector,20)}else{0}}
 }else{if(op==36||op==51){actions_disabled(selector,a,b,c,op==51)}else{-1}}
};
%%end

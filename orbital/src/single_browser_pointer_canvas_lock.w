%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
pointer=namespace orbital "single_browser_opening_pointer_facts.w";
types=extern wasm "browser" {
 i32(i32) kind;
 unsafe i32(i32,*?u8,i32) try_call0;
};
# OWNERSHIP: Only this game's canvas can acquire or release its own captured cursor.
bool(i32,i32) same_node=fn(actual,expected){
 if(actual<=1||expected<=1){false}else{
  i32 value=io.call1(actual,"isSameNode",io.handle(expected));
  bool matched=value==3;io.release(value);matched
 }
};
bool(i32) available=fn(canvas){
 if(canvas<=1){false}else{
  i32 method=io.get(canvas,"requestPointerLock");
  bool result=types.kind(method)==9;io.release(method);result
 }
};
bool(i32) locked=fn(canvas){
 i32 document=io.root(0);i32 owner=io.get(document,"pointerLockElement");
 bool result=same_node(owner,canvas);io.release(owner);io.release(document);result
};
bool(i32) user_gesture=fn(event){
 i32 flag=io.get(event,"isTrusted");bool trusted=flag==3;io.release(flag);
 i32 nav=io.root(4);i32 activation=if(nav>1){io.get(nav,"userActivation")}else{0};
 i32 status=if(activation>1){io.get(activation,"isActive")}else{0};
 bool accepted=trusted&&(activation<=1||status==3);
 io.release(status);io.release(activation);io.release(nav);accepted
};
bool pending=false;
bool acquired=false;
i32(i32,i32) request=fn(canvas,event){
 if(canvas<=1||event<=1||!available(canvas)||!user_gesture(event)||pointer.pointer_type(event,1)!=1||pointer.number(event,1)!=0.0){0}else{
  i32 target=io.get(event,"currentTarget");bool is_canvas=same_node(target,canvas);io.release(target);
  if(!is_canvas){0}else{
   std.utf8 name="requestPointerLock";
   i32 result=unsafe{types.try_call0(canvas,name.data,core.int_trunc<i32>(name.length))};
   if(result<0){0}else{
    if(result>3){
     i32 then=io.get(result,"then");
     if(types.kind(then)==9){io.settle(result,728,729);};
     io.release(then);
    };
    pending=true;io.release(result);1
   }
  }
 }
};
i32(i32,i32) observe=fn(canvas,operation){
 bool in_canvas=locked(canvas);
 if(operation==1){
  if(pending){pending=false;1}else{0}
 }else{if(operation==2&&(pending||acquired||in_canvas)){
  pending=false;acquired=in_canvas;1
 }else{0}}
};
i32(i32) release=fn(canvas){
 if(!locked(canvas)){1}else{
  i32 document=io.root(0);std.utf8 name="exitPointerLock";
  i32 result=unsafe{types.try_call0(document,name.data,core.int_trunc<i32>(name.length))};
  io.release(document);io.release(result);if(result<0){0}else{1}
 }
};
%%end

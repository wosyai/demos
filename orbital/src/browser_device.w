%%start
std=namespace std "bootstrap.w";
port=extern wasm "browser" {
 i32(i32) root;
 i32(i32) retain;
 unit(i32) release;
 i32(f64) number;
 i32(i32) length;
 unsafe i32(i32,*?u8,i32) encode;
 f64(i32) numeric;
 i32(i32) callback;
 unit(i32,i32,i32) settle;
 unsafe i32(*?u8,i32) string;
 unsafe i32(i32,*?u8,i32) get;
 unsafe i32(i32,*?u8,i32,i32) set;
 unsafe i32(i32,*?u8,i32,*?u8,i32) call;
 unsafe i32(i32,*?u8,i32) create;
 unsafe i32(*?u8,i32) list;
};
struct copy Arg { f64 tag; f64 value; }
Arg(f64) scalar=fn(value){{.tag=0.0;.value=value;}};
Arg(i32) handle=fn(value){{.tag=1.0;.value=core.sint_to_float<f64>(value);}};
i32(i32) root=fn(slot){port.root(slot)};
i32(i32) retain=fn(id){port.retain(id)};
unit(i32) release=fn(id){port.release(id);};
i32(f64) number=fn(value){port.number(value)};
f64(i32) numeric=fn(id){port.numeric(id)};
i32(i32) callback=fn(id){port.callback(id)};
unit(i32,i32,i32) settle=fn(pending,accept,reject){port.settle(pending,accept,reject);};
i32(std.utf8) string=fn(value){unsafe{port.string(value.data,core.int_trunc<i32>(value.length))}};
i32(i32,std.utf8) get=fn(target,key){unsafe{port.get(target,key.data,core.int_trunc<i32>(key.length))}};
i32(i32,std.utf8,i32) set=fn(target,key,value){unsafe{port.set(target,key.data,core.int_trunc<i32>(key.length),value)}};
# OWNERSHIP: The only raw browser argument pointers borrow typed WOSY records for one synchronous call.
i32(i32,std.utf8) call0=fn(target,key){unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),null,0)}};
i32(i32,std.utf8,Arg) call1=fn(target,key,a){
 f64[2] row=[a.tag,a.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),1)}
};
i32(i32,std.utf8,Arg,Arg) call2=fn(target,key,a,b){
 f64[4] row=[a.tag,a.value,b.tag,b.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),2)}
};
i32(i32,std.utf8,Arg,Arg,Arg) call3=fn(target,key,a,b,c){
 f64[6] row=[a.tag,a.value,b.tag,b.value,c.tag,c.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),3)}
};
i32(i32,std.utf8,Arg,Arg,Arg,Arg) call4=fn(target,key,a,b,c,d){
 f64[8] row=[a.tag,a.value,b.tag,b.value,c.tag,c.value,d.tag,d.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),4)}
};
i32(i32,std.utf8,Arg,Arg,Arg,Arg,Arg) call5=fn(target,key,a0,a1,a2,a3,a4){
 f64[10] row=[a0.tag,a0.value,a1.tag,a1.value,a2.tag,a2.value,a3.tag,a3.value,a4.tag,a4.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),5)}
};
i32(i32,std.utf8,Arg,Arg,Arg,Arg,Arg,Arg) call6=fn(target,key,a0,a1,a2,a3,a4,a5){
 f64[12] row=[a0.tag,a0.value,a1.tag,a1.value,a2.tag,a2.value,a3.tag,a3.value,a4.tag,a4.value,a5.tag,a5.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),6)}
};
i32(i32,std.utf8,Arg,Arg,Arg,Arg,Arg,Arg,Arg) call7=fn(target,key,a0,a1,a2,a3,a4,a5,a6){
 f64[14] row=[a0.tag,a0.value,a1.tag,a1.value,a2.tag,a2.value,a3.tag,a3.value,a4.tag,a4.value,a5.tag,a5.value,a6.tag,a6.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),7)}
};
i32(i32,std.utf8,Arg,Arg,Arg,Arg,Arg,Arg,Arg,Arg) call8=fn(target,key,a0,a1,a2,a3,a4,a5,a6,a7){
 f64[16] row=[a0.tag,a0.value,a1.tag,a1.value,a2.tag,a2.value,a3.tag,a3.value,a4.tag,a4.value,a5.tag,a5.value,a6.tag,a6.value,a7.tag,a7.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),8)}
};
i32(i32,std.utf8,Arg,Arg,Arg,Arg,Arg,Arg,Arg,Arg,Arg) call9=fn(target,key,a0,a1,a2,a3,a4,a5,a6,a7,a8){
 f64[18] row=[a0.tag,a0.value,a1.tag,a1.value,a2.tag,a2.value,a3.tag,a3.value,a4.tag,a4.value,a5.tag,a5.value,a6.tag,a6.value,a7.tag,a7.value,a8.tag,a8.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),9)}
};
i32(i32,std.utf8,Arg,Arg,Arg,Arg,Arg,Arg,Arg,Arg,Arg,Arg) call10=fn(target,key,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9){
 f64[20] row=[a0.tag,a0.value,a1.tag,a1.value,a2.tag,a2.value,a3.tag,a3.value,a4.tag,a4.value,a5.tag,a5.value,a6.tag,a6.value,a7.tag,a7.value,a8.tag,a8.value,a9.tag,a9.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),10)}
};
i32(i32,std.utf8,Arg,Arg,Arg,Arg,Arg,Arg,Arg,Arg,Arg,Arg,Arg) call11=fn(target,key,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10){
 f64[22] row=[a0.tag,a0.value,a1.tag,a1.value,a2.tag,a2.value,a3.tag,a3.value,a4.tag,a4.value,a5.tag,a5.value,a6.tag,a6.value,a7.tag,a7.value,a8.tag,a8.value,a9.tag,a9.value,a10.tag,a10.value];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?row[0]),11)}
};
i32(i32) utf8_length=fn(value){port.length(value)};
# OWNERSHIP: The platform writes only into a caller-owned checked byte view for this call.
i32(i32,*!(u8[16]),i32) utf8_encode=fn(value,destination,count){
 if(count<=0||count>16){0}
 else{unsafe{port.encode(value,&?(*destination)[0],count)}}
};
i32(i32,std.utf8,*(f64[15])) call_numeric_row=fn(target,key,lane){
 f64[30] args=[0.0,(*lane)[0],0.0,(*lane)[1],0.0,(*lane)[2],0.0,(*lane)[3],0.0,(*lane)[4],0.0,(*lane)[5],0.0,(*lane)[6],0.0,(*lane)[7],0.0,(*lane)[8],0.0,(*lane)[9],0.0,(*lane)[10],0.0,(*lane)[11],0.0,(*lane)[12],0.0,(*lane)[13],0.0,(*lane)[14]];
 unsafe{port.call(target,key.data,core.int_trunc<i32>(key.length),core.pointer_cast<*?u8>(&?args[0]),15)}
};
i32(i32,std.utf8,i32) listen=fn(target,event,listener){
 i32 name=string(event);
 i32 owner=callback(listener);
 release(call2(target,"addEventListener",handle(name),handle(owner)));
 release(name);
 owner
};
unit(i32,std.utf8,i32) stop_listening=fn(target,event,owner){
 i32 name=string(event);
 release(call2(target,"removeEventListener",handle(name),handle(owner)));
 release(name);
 release(owner);
};
i32(i32) construct0=fn(target){unsafe{port.create(target,null,0)}};
i32(i32,Arg) construct1=fn(target,a){
 f64[2] row=[a.tag,a.value];
 unsafe{port.create(target,core.pointer_cast<*?u8>(&?row[0]),1)}
};
i32(i32,Arg,Arg) construct2=fn(target,a,b){
 f64[4] row=[a.tag,a.value,b.tag,b.value];
 unsafe{port.create(target,core.pointer_cast<*?u8>(&?row[0]),2)}
};
i32(Arg) list1=fn(a){
 f64[2] row=[a.tag,a.value];
 unsafe{port.list(core.pointer_cast<*?u8>(&?row[0]),1)}
};
i32(i32,Arg,Arg,Arg) construct3=fn(target,a,b,c){
 f64[6] row=[a.tag,a.value,b.tag,b.value,c.tag,c.value];
 unsafe{port.create(target,core.pointer_cast<*?u8>(&?row[0]),3)}
};
i32(i32,Arg,Arg) invoke2=fn(target,a,b){
 f64[4] row=[a.tag,a.value,b.tag,b.value];
 unsafe{port.call(target,null,-1,core.pointer_cast<*?u8>(&?row[0]),2)}
};
i32(i32,Arg) invoke1=fn(target,a){
 f64[2] row=[a.tag,a.value];
 # OWNERSHIP: The negative property position denotes a capability callable, not a byte offset.
 unsafe{port.call(target,null,-1,core.pointer_cast<*?u8>(&?row[0]),1)}
};
# OWNERSHIP: A decoded name is copied into a fixed caller-owned UTF-8 view for this lookup.
i32(i32,i32) property=fn(target,key){
 u8[64] storage=[
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
];
 i32 size=port.length(key);
 if(size<=0||size>64){0}else{
  unsafe{
   i32 count=port.encode(key,&?storage[0],size);
   if(count==size){port.get(target,&?storage[0],count)}else{0}
  }
 }
};
%%end

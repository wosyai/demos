%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
fields=extern wasm "browser" {i32(i32,i32) own; i32(i32) kind; unsafe i32(*?u8,i32) list;};
# SOURCE: Check the entire import closure of the exact pinned WebAssembly.Module.
# OWNERSHIP: Generic own-function observations only; there is no substitute import.
i32(i32) module_imports=fn(module){
 if(module<=1){0}else{
  i32 wasm=io.root(17);i32 class=io.get(wasm,"Module");
  i32 entries=if(class>1){io.call1(class,"imports",io.handle(module))}else{0};
  io.release(class);io.release(wasm);entries
 }
};
i32(i32) size=fn(entries){
 i32 length=if(entries>1){io.get(entries,"length")}else{0};
 f64 number=if(length>1){io.numeric(length)}else{-1.0};io.release(length);
 if(number>=0.0&&number<=4096.0){core.float_to_sint_trunc<i32>(number)}else{-1}
};
bool(i32,std.utf8) same=fn(value,expected){
 if(fields.kind(value)!=3){false}else{
  i32 maker=io.root(25);i32 box=io.construct1(maker,io.handle(value));
  i32 token=io.string(expected);i32 search=io.call1(box,"indexOf",io.handle(token));
  bool equals=search>1&&io.numeric(search)==0.0&&io.utf8_length(value)==io.utf8_length(token);
  io.release(search);io.release(token);io.release(box);io.release(maker);equals
 }
};
unit(i32,i32,i32,i32,i32) check=fn(entries,imports,result,offset,count){
 if(offset<count){
  i32 record=io.call1(entries,"at",io.scalar(core.sint_to_float<f64>(offset)));
  i32 namespace_name=io.get(record,"module");i32 symbol=io.get(record,"name");i32 type=io.get(record,"kind");
  i32 group=if(namespace_name>1){fields.own(imports,namespace_name)}else{0};
  i32 candidate=if(symbol>1&&group>1){fields.own(group,symbol)}else{0};
  if(!same(type,"function")||fields.kind(candidate)!=9){
   i32 pair=unsafe{fields.list(null,0)};
   io.release(io.call3(pair,"push",io.handle(namespace_name),io.handle(symbol),io.handle(type)));
   io.release(io.call1(result,"push",io.handle(pair)));
   io.release(pair);
  };
  io.release(candidate);io.release(group);io.release(type);io.release(symbol);io.release(namespace_name);io.release(record);
  check(entries,imports,result,offset+1,count);
 };
};
i32(i32,i32) missing=fn(module,imports){
 if(module<=1||imports<=1){0}else{
  i32 entries=module_imports(module);i32 count=size(entries);
  i32 result=if(count>=0){
   i32 dependencies=unsafe{fields.list(null,0)};
   check(entries,imports,dependencies,0,count);dependencies
  }else{0};
  io.release(entries);result
 }
};
%%end

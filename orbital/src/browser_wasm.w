%%start
io=namespace orbital "browser_device.w";
std=namespace std "bootstrap.w";
object_port=extern wasm "browser" { i32() object; };
# OWNERSHIP: The application supplies every provider, namespace, and exported function.
i32() import_object=fn{object_port.object()};
bool(i32,std.utf8,i32) namespace_install=fn(imports,name,provider){
 io.set(imports,name,provider)!=0
};
bool(i32,std.utf8,i32,std.utf8) export_install=fn(target,name,provider_exports,symbol){
 i32 function=io.get(provider_exports,symbol);
 if(function<=1){false}else{
  bool linked=io.set(target,name,function)!=0;
  io.release(function);
  linked
 }
};
i32(i32) compile=fn(bytes){
 i32 runtime=io.root(17);
 i32 pending=io.call1(runtime,"compile",io.handle(bytes));
 io.release(runtime);
 pending
};
i32(i32,i32) instantiate=fn(module,imports){
 i32 runtime=io.root(17);
 i32 pending=io.call2(runtime,"instantiate",io.handle(module),io.handle(imports));
 io.release(runtime);
 pending
};
i32(i32) exports=fn(instance){io.get(instance,"exports")};
%%end

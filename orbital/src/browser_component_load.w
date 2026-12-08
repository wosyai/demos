%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
unit(std.utf8,i32,i32) request=fn(name,callback,failure){
 i32 fetch=io.root(16);i32 path=io.string(name);
 i32 pending=io.invoke1(fetch,io.handle(path));
 io.settle(pending,callback,failure);
 io.release(pending);io.release(path);io.release(fetch);
};
i32(i32,i32,i32) bytes=fn(response,callback,failure){
 i32 accepted=io.get(response,"ok");bool ok=accepted==3;io.release(accepted);
 if(!ok){0}else{
  i32 pending=io.call0(response,"arrayBuffer");
  io.settle(pending,callback,failure);io.release(pending);
  1
 }
};
unit(i32,i32,i32) compile=fn(input,callback,failure){
 i32 pending=wasm.compile(input);
 io.settle(pending,callback,failure);io.release(pending);
};
unit(i32,i32,i32,i32) instantiate=fn(input,imports,callback,failure){
 i32 pending=wasm.instantiate(input,imports);
 io.settle(pending,callback,failure);io.release(pending);
};
i32(i32,std.utf8) typed_entry=fn(owner,name){
 io.get(owner,name)
};
i32(i32,std.utf8) test_callback=fn(owner,name){
 i32 handler=typed_entry(owner,name);
 i32 callable=if(handler>1){io.call1(handler,"bind",io.handle(1))}else{0};
 io.release(handler);callable
};
%%end

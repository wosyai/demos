%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";

# OWNERSHIP: An asset request carries the real timeout and retry cache
# OWNERSHIP: policy received from the pinned WOSY producer, within one origin.
i32(i32,f64,i32,i32,i32) request=fn(path,limit,reload,accepted,failed){
 if(path<=1||!(limit>0.0&&limit<=2147483647.0)||(reload!=0&&reload!=1)){0}else{
  i32 factory=io.root(12);i32 method=if(factory>1){io.get(factory,"timeout")}else{0};
  i32 signal=if(method>1){io.call1(factory,"timeout",io.scalar(limit))}else{0};
  io.release(method);io.release(factory);
  if(signal<=1){io.release(signal);0}else{
   i32 settings=wasm.import_object();
   i32 cache=io.string(if(reload==1){"reload"}else{"default"});
   i32 fetch=io.root(16);
   bool valid=fetch>1&&io.set(settings,"signal",signal)==1&&io.set(settings,"cache",cache)==1;
   i32 pending=if(valid){io.invoke2(fetch,io.handle(path),io.handle(settings))}else{0};
   if(pending>1){io.settle(pending,accepted,failed);};
   i32 result=if(pending>1){1}else{0};
   io.release(pending);io.release(fetch);io.release(cache);io.release(settings);io.release(signal);result
  }
 }
};
%%end

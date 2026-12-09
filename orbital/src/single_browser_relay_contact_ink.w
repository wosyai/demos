%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
typed=extern wasm "browser" {unsafe i32(*?u8,i32) list;};
# SOURCE: The Relay's committed snapshot plans the screen marker; this sink retains only its authored packet.
i32 packet=0;
bool failed=false;
i32() begin=fn{
 if(packet>1){0}else{packet=unsafe{typed.list(null,0)};failed=false;1}
};
i32() finish=fn{
 i32 result=if(packet>1&&!failed){io.retain(packet)}else{0};
 io.release(packet);packet=0;failed=false;result
};
bool(f64) finite=fn(value){value-value==0.0};
io.Arg(i32) integer=fn(value){io.scalar(core.sint_to_float<f64>(value))};
unit(i32,f64,f64,f64,i32,i32,i32,i32,i32) ink=fn(id,x,y,distance,kind,style,c,d,far){
 if(packet>1&&!failed){
  if(id<0||!finite(x)||!finite(y)||!finite(distance)||distance<0.0){failed=true;}else{
   i32 row=unsafe{typed.list(null,0)};
   io.release(io.call9(row,"push",integer(id),io.scalar(x),io.scalar(y),io.scalar(distance),
    integer(kind),integer(style),integer(c),integer(d),integer(far)));
   io.release(io.call1(packet,"push",io.handle(row)));io.release(row);
  };
 };
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 view=wasm.import_object();
  bool ok=wasm.export_install(view,"ink",owner,"opening_contact_ink")&&
   wasm.namespace_install(imports,"relay_parts_view",view);
  io.release(view);ok
 }
};
%%end

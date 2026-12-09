%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
types=extern wasm "browser" {i32(i32) kind;};
# SOURCE: These lanes are the numeric observations of the canonical Pointer component.
std.utf8[15] fields=["pointerId","button","clientX","clientY","timeStamp","cancelable","metaKey","altKey","ctrlKey","deltaY","deltaMode","buttons","firesTouchEvents","movementX","movementY"];
i32(i32,std.utf8) optional=fn(target,field){if(target>1){io.get(target,field)}else{0}};
f64(i32,i32) number=fn(event,lane){
 if(event<=1||lane<0||lane>=15){-1.0}else{
  i32 source=if(lane==12){io.get(event,"sourceCapabilities")}else{io.retain(event)};
  i32 value=optional(source,fields[core.int_extend<u64>(lane)]);
  f64 result=if(value<=1||value==2){0.0}else{if(value==3){1.0}else{io.numeric(value)}};
  io.release(value);io.release(source);result
 }
};
i32(i32,i32) pointer_type=fn(event,requested){
 if(event<=1||requested<0||requested>1){-1}else{
  i32 raw=io.get(event,"pointerType");
  i32 klass=io.root(25);i32 text=if(types.kind(raw)==3){io.construct1(klass,io.handle(raw))}else{0};
  i32 expected=io.string(if(requested==0){"touch"}else{"mouse"});
  i32 found=if(text>1){io.call1(text,"indexOf",io.handle(expected))}else{0};
  bool matches=found>1&&io.numeric(found)==0.0&&io.utf8_length(raw)==5;
  io.release(found);io.release(expected);io.release(text);io.release(klass);io.release(raw);
  if(matches){1}else{0}
 }
};
%%end

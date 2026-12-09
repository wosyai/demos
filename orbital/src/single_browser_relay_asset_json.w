%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
cross=namespace orbital "browser_cross_memory_text.w";
wasm=namespace orbital "browser_wasm.w";
facts=extern wasm "browser" {i32(i32,i32) own;i32(i32) kind;};

# SOURCE: Canonical JSON-pointer observations consumed by the Relay/Apollo model.
# OWNERSHIP: No document or browser-global lookup; only data from one bounded asset scope.
i32 source=0;
i32 memory=0;
i32 decoder=0;
i32 selected=0;
i32() strict_decoder=fn{
 i32 factory=io.root(21);i32 encoding=io.string("utf-8");
 i32 options=wasm.import_object();io.set(options,"fatal",3);
 i32 codec=io.construct2(factory,io.handle(encoding),io.handle(options));
 io.release(options);io.release(encoding);io.release(factory);codec
};
i32(i32,i32) begin=fn(asset,relay){
 if(source>1||asset<=1||relay<=1){0}else{
  i32 kind=facts.kind(asset);
  i32 view=io.get(relay,"memory");i32 codec=strict_decoder();
  if((kind!=4&&kind!=7)||view<=1||codec<=1){io.release(view);io.release(codec);0}
  else{source=io.retain(asset);memory=view;decoder=codec;1}
 }
};
unit() end=fn{
 io.release(selected);io.release(source);io.release(memory);io.release(decoder);
 selected=0;source=0;memory=0;decoder=0;
};
i32(i32) box=fn(text){
 i32 factory=io.root(25);
 i32 result=if(facts.kind(text)==3){io.construct1(factory,io.handle(text))}else{0};
 io.release(factory);result
};
f64(i32,i32) code=fn(boxed,index){
 i32 value=io.call1(boxed,"charCodeAt",io.scalar(core.sint_to_float<f64>(index)));
 f64 result=io.numeric(value);io.release(value);result
};
bool(i32,i32,i32) valid_escapes=fn(boxed,at,count){
 if(at>=count){true}else{
  if(code(boxed,at)==126.0){
   at+1<count&&(code(boxed,at+1)==48.0||code(boxed,at+1)==49.0)&&valid_escapes(boxed,at+2,count)
  }else{valid_escapes(boxed,at+1,count)}
 }
};
bool(i32,i32,i32) numeric_key=fn(boxed,at,count){
 if(at==count){true}else{
  f64 unit=code(boxed,at);
  unit>=48.0&&unit<=57.0&&numeric_key(boxed,at+1,count)
 }
};
i32(i32,i32,i32,i32) decode_key=fn(token,first,second,third){
 i32 boxed=box(token);
 i32 size=io.get(boxed,"length");i32 count=core.float_to_sint_trunc<i32>(io.numeric(size));io.release(size);
 f64 a=if(count==2){code(boxed,0)}else{0.0};f64 b=if(count==2){code(boxed,1)}else{0.0};
 i32 result=if(a==36.0&&b>=48.0&&b<=50.0){
  i32 index=if(b==48.0){first}else{if(b==49.0){second}else{third}};
  i32 factory=io.root(25);i32 value=io.invoke1(factory,io.scalar(core.sint_to_float<f64>(index)));
  io.release(factory);value
 }else{
  i32 tilde=io.string("~0");i32 slash=io.string("~1");i32 slash_value=io.string("/");i32 tilde_value=io.string("~");
  i32 partial=io.call2(boxed,"replaceAll",io.handle(slash),io.handle(slash_value));
  i32 partial_box=box(partial);
  i32 value=io.call2(partial_box,"replaceAll",io.handle(tilde),io.handle(tilde_value));
  io.release(partial_box);io.release(partial);io.release(tilde_value);io.release(slash_value);io.release(slash);io.release(tilde);value
 };
 io.release(boxed);result
};
i32(i32,i32,i32,i32,i32,i32,i32) resolve=fn(parts,count,at,base,first,second,third){
 if(at==count){io.retain(base)}else{
  i32 type=facts.kind(base);
  if(type!=4&&type!=7){0}else{
   i32 token=io.call1(parts,"at",io.scalar(core.sint_to_float<f64>(at)));
   i32 key=decode_key(token,first,second,third);
   i32 boxed=box(key);
   i32 size=io.get(boxed,"length");i32 length=core.float_to_sint_trunc<i32>(io.numeric(size));io.release(size);
   bool valid=type==7||(length>0&&(length==1||code(boxed,0)!=48.0)&&numeric_key(boxed,0,length));
   i32 value=if(valid){facts.own(base,key)}else{0};
   i32 result=resolve(parts,count,at+1,value,first,second,third);
   io.release(value);io.release(boxed);io.release(key);io.release(token);
   result
  }
 }
};
i32(i32,i32,i32,i32,i32) get_field=fn(address,count,first,second,third){
 if(source<=1||count<1||count>512){0}else{
  i32 raw=cross.read(decoder,memory,address,count);i32 path=box(raw);
  i32 size=if(path>1){io.get(path,"length")}else{0};
  i32 n=if(size>1){core.float_to_sint_trunc<i32>(io.numeric(size))}else{0};
  i32 result=if(path>1&&n>0&&code(path,0)==47.0&&valid_escapes(path,1,n)){
   i32 sep=io.string("/");i32 parts=io.call1(path,"split",io.handle(sep));
   i32 extent=io.get(parts,"length");i32 rows=core.float_to_sint_trunc<i32>(io.numeric(extent));
   i32 value=resolve(parts,rows,1,source,first,second,third);
   io.release(extent);io.release(parts);io.release(sep);value
  }else{0};
  io.release(size);io.release(path);io.release(raw);result
 }
};
f64(i32,i32) observe=fn(value,op){
 i32 type=facts.kind(value);
 if(op==0){if(type==0){0.0}else{if(type==1){3.0}else{if(type==2){1.0}else{2.0}}}}
 else{if(op==1){if(type==2){io.numeric(value)}else{0.0}}
 else{if(op==2){
  if(type==4){i32 size=io.get(value,"length");f64 result=io.numeric(size);io.release(size);result}
  else{if(type==0){-1.0}else{-2.0}}
 }else{if(op==3){if(type==0){0.0}else{1.0}}
 else{if(op==4){if(type==0||type==1){0.0}else{1.0}}
 else{if(op==5){
  io.release(selected);selected=if(type==3){box(value)}else{0};
  if(selected>1){i32 size=io.get(selected,"length");f64 result=io.numeric(size);io.release(size);result}
  else{if(type==0){0.0}else{-1.0}}
 }else{if(op==6){if(type==5){1.0}else{if(type==6||type==0){0.0}else{-1.0}}}
 else{if(op==7){if(type==0){-1.0}else{if(type==2&&io.numeric(value)>=0.0){io.numeric(value)}else{-2.0}}}else{-3.0}}}}}}}}
};
f64(i32,i32,i32,i32,i32,i32) read=fn(address,count,x,y,z,op){
 if(source<=1){-3.0}else{
  i32 value=get_field(address,count,x,y,z);
  f64 result=observe(value,op);io.release(value);result
 }
};
i32(i32) selected_unit=fn(index){
 if(index<0||selected<=1){0}else{
  f64 value=code(selected,index);
  if(value>=0.0&&value<=65535.0){core.float_to_sint_trunc<i32>(value)}else{0}
 }
};
i32(i32) selected_text=fn(units){
 if(selected<=1||units<=0||units>128){0}else{
  i32 size=io.get(selected,"length");bool exact=io.numeric(size)==core.sint_to_float<f64>(units);io.release(size);
  if(exact){io.call0(selected,"valueOf")}else{0}
 }
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 fields=wasm.import_object();
  bool complete=wasm.export_install(fields,"read",owner,"opening_relay_json_read")&&
   wasm.namespace_install(imports,"native_json_fields",fields);
  io.release(fields);complete
 }
};
%%end

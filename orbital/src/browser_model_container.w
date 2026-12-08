%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
struct Model {
 i32 binary;
 i32 document;
 f64 binary_offset;
 f64 binary_length;
}
Model no_model={.binary=0;.document=0;.binary_offset=0.0;.binary_length=0.0;};
f64(i32,std.utf8) numeric=fn(target,property){
 i32 field=io.get(target,property);f64 value=io.numeric(field);io.release(field);value
};
f64(i32,f64) little32=fn(view,offset){
 i32 field=io.call2(view,"getUint32",io.scalar(offset),io.handle(3));
 f64 value=io.numeric(field);io.release(field);value
};
i32(i32,f64) parse=fn(raw,length){
 i32 arrays=io.root(20);i32 decoding=io.root(21);i32 json=io.root(22);
 i32 payload=io.construct3(arrays,io.handle(raw),io.scalar(20.0),io.scalar(length));
 i32 decoder=io.construct0(decoding);
 i32 text=io.call1(decoder,"decode",io.handle(payload));
 i32 document=io.call1(json,"parse",io.handle(text));
 io.release(text);io.release(decoder);io.release(payload);io.release(json);io.release(decoding);io.release(arrays);
 document
};
Model(i32,i32,f64) chunks=fn(raw,view,size){
 if(little32(view,0.0)!=1179937895.0||little32(view,4.0)!=2.0||little32(view,8.0)!=size){no_model}else{
  f64 json_bytes=little32(view,12.0);
  f64 next=20.0+json_bytes;
  if(json_bytes<2.0||next+8.0>size||little32(view,16.0)!=1313821514.0){no_model}else{
   f64 bytes=little32(view,next);
   if(bytes<0.0||next+8.0+bytes!=size||little32(view,next+4.0)!=5130562.0){no_model}else{
    i32 doc=parse(raw,json_bytes);
    {.binary=io.retain(raw);.document=doc;.binary_offset=next+8.0;.binary_length=bytes;}
   }
  }
 }
};
Model(i32) read=fn(raw){
 f64 size=numeric(raw,"byteLength");
 if(size<28.0||size-size!=0.0){no_model}else{
  i32 views=io.root(19);i32 view=io.construct1(views,io.handle(raw));
  Model model=chunks(raw,view,size);io.release(view);io.release(views);
  model
 }
};
unit(*!Model) close=fn(model){
 io.release((*model).binary);io.release((*model).document);
 (*model).binary=0;(*model).document=0;
 (*model).binary_offset=0.0;(*model).binary_length=0.0;
};
f64(*Model,std.utf8) items=fn(model,property){
 if((*model).document<=1){0.0}else{
  i32 collection=io.get((*model).document,property);
  f64 value=if(collection>1){numeric(collection,"length")}else{0.0};
  io.release(collection);value
 }
};
u8[32] stock_apollo=[235,17,188,201,167,196,129,112,53,221,220,92,182,248,94,151,158,78,162,204,233,242,131,118,30,3,246,166,1,44,121,193];
i32(i32) signature=fn(raw){
 i32 crypto=io.root(13);
 i32 subtle=io.get(crypto,"subtle");
 i32 algorithm=io.string("SHA-256");
 i32 pending=io.call2(subtle,"digest",io.handle(algorithm),io.handle(raw));
 io.release(algorithm);io.release(subtle);io.release(crypto);
 pending
};
bool(i32,u64) expected_byte=fn(view,slot){
 if(slot>=32){true}else{
  i32 byte=io.call1(view,"at",io.scalar(core.sint_to_float<f64>(core.int_trunc<i32>(slot))));
  f64 value=io.numeric(byte);io.release(byte);
  value==core.sint_to_float<f64>(core.int_extend<i32>(stock_apollo[slot]))&&expected_byte(view,slot+1)
 }
};
bool(i32) is_stock_apollo=fn(digest){
 if(numeric(digest,"byteLength")!=32.0){false}else{
  i32 classes=io.root(20);
  i32 view=io.construct1(classes,io.handle(digest));
  bool match=expected_byte(view,0);io.release(view);io.release(classes);match
 }
};
%%end

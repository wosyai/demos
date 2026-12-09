%%start
io=namespace orbital "browser_device.w";
std=namespace std "bootstrap.w";
text=namespace orbital "browser_cross_memory_text.w";
wasm=namespace orbital "browser_wasm.w";

# SOURCE: Native provider for the canonical opening selector's URL option imports.
# SOURCE: The document URL is read through the ordinary browser ABI. No game option
# SOURCE: name or decision is exported to JavaScript.
i32 query=0;
i32() initialize=fn{
 if(query>1){1}else{
  i32 document=io.root(0);i32 address=io.get(document,"URL");i32 url_type=io.root(5);
  i32 url=if(address>1&&url_type>1){io.construct1(url_type,io.handle(address))}else{0};
  if(url>1){query=io.get(url,"searchParams");};
  io.release(url);io.release(url_type);io.release(address);io.release(document);
  if(query>1){1}else{0}
 }
};
i32 memory=0;
i32 decoder=0;
i32(i32) attach_memory=fn(provider){
 if(provider<=1||memory>1){0}else{
  i32 view=io.get(provider,"memory");
  if(view<=1){io.release(view);0}else{
   i32 codec=text.decoder();
   if(codec<=1){io.release(codec);io.release(view);0}else{
    memory=view;decoder=codec;1
   }
  }
 }
};
i32(i32,i32) value=fn(address,count){
 if(initialize()==0){0}else{
  i32 name=text.read(decoder,memory,address,count);
  i32 result=if(name>1){io.call1(query,"get",io.handle(name))}else{0};
  io.release(name);result
 }
};
# SOURCE: All selectors accepted by the canonical opening are ASCII and at most
# SOURCE: twelve units. Other URLs are rejected rather than truncated to a match.
i32(i32,i32,*!(u8[16])) read=fn(address,count,destination){
 i32 result=value(address,count);
 i32 bytes=if(result>1){io.utf8_length(result)}else{0};
 i32 out=if(bytes>0&&bytes<=12){io.utf8_encode(result,destination,bytes)}else{0};
 io.release(result);out
};
i32(i32,i32) length=fn(address,count){
 u8[16] data=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
 read(address,count,&!data)
};
i32(i32,i32,i32) code_unit=fn(address,count,index){
 u8[16] data=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
 i32 extent=read(address,count,&!data);
 if(index>=0&&index<extent){
  u8 item=data[core.int_extend<u64>(index)];
  if(item<128){core.int_extend<i32>(item)}else{255}
 }else{0}
};
bool(i32,i32) install=fn(imports,consumer_exports){
 i32 provider=wasm.import_object();
 bool valid=wasm.export_install(provider,"value_length",consumer_exports,"opening_query_length")&&
  wasm.export_install(provider,"value_unit",consumer_exports,"opening_query_unit")&&
  wasm.namespace_install(imports,"native_url_query",provider);
 io.release(provider);valid
};
%%end

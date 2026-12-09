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
i32[2] memories=[0,0];
i32 decoder=0;
# OWNERSHIP: Imports receive offsets into their own module, not the world memory.
i32(i32,u64) attach=fn(provider,slot){
 if(slot>=2||provider<=1||memories[slot]>1){0}else{
  i32 view=io.get(provider,"memory");
  if(view<=1){io.release(view);0}else{
   if(decoder<=1){decoder=text.decoder();};
   if(decoder<=1){io.release(view);0}else{memories[slot]=view;1}
  }
 }
};
i32(i32) attach_memory=fn(provider){attach(provider,0)};
i32(i32) attach_session=fn(provider){attach(provider,1)};
i32(i32,i32,u64) value=fn(address,count,slot){
 if(slot>=2||initialize()==0){0}else{
  i32 name=text.read(decoder,memories[slot],address,count);
  i32 result=if(name>1){io.call1(query,"get",io.handle(name))}else{0};
  io.release(name);result
 }
};
# SOURCE: All selectors accepted by the canonical opening are ASCII and at most
# SOURCE: twelve units. Other URLs are rejected rather than truncated to a match.
i32(i32,i32,u64,*!(u8[16])) read=fn(address,count,slot,destination){
 i32 result=value(address,count,slot);
 i32 bytes=if(result>1){io.utf8_length(result)}else{0};
 i32 out=if(bytes>0&&bytes<=12){io.utf8_encode(result,destination,bytes)}else{0};
 io.release(result);out
};
i32(i32,i32,u64) length_from=fn(address,count,slot){
 u8[16] data=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
 read(address,count,slot,&!data)
};
i32(i32,i32,i32,u64) unit_from=fn(address,count,index,slot){
 u8[16] data=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
 i32 extent=read(address,count,slot,&!data);
 if(index>=0&&index<extent){
  u8 item=data[core.int_extend<u64>(index)];
  if(item<128){core.int_extend<i32>(item)}else{255}
 }else{0}
};
i32(i32,i32) length=fn(address,count){length_from(address,count,0)};
i32(i32,i32,i32) code_unit=fn(address,count,index){unit_from(address,count,index,0)};
i32(i32,i32) session_length=fn(address,count){length_from(address,count,1)};
i32(i32,i32,i32) session_unit=fn(address,count,index){unit_from(address,count,index,1)};
bool(i32,i32,std.utf8,std.utf8) install_names=fn(imports,receiver,length_name,unit_name){
 i32 provider=wasm.import_object();
 bool valid=wasm.export_install(provider,"value_length",receiver,length_name)&&
  wasm.export_install(provider,"value_unit",receiver,unit_name)&&
  wasm.namespace_install(imports,"native_url_query",provider);
 io.release(provider);valid
};
bool(i32,i32) install=fn(imports,receiver){
 install_names(imports,receiver,"opening_query_length","opening_query_unit")
};
bool(i32,i32) install_session=fn(imports,receiver){
 install_names(imports,receiver,"session_query_length","session_query_unit")
};
%%end

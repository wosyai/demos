%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
text=namespace orbital "browser_cross_memory_text.w";
wasm=namespace orbital "browser_wasm.w";

# SOURCE: The authoritative selector supplies logical resource names; the
# SOURCE: pinned package document supplies their local immutable URLs.
# OWNERSHIP: A single synchronous name callback reads a bounded selector span.
i32 memory=0;
i32 decoder=0;
i32 name=0;
bool receiving=false;
bool invalid=false;

i32(i32) attach=fn(selector){
 if(selector<=1||memory>1){0}else{
  i32 view=io.get(selector,"memory");
  if(view<=1){io.release(view);0}else{
   i32 codec=text.decoder();
   if(codec<=1){io.release(codec);io.release(view);0}else{memory=view;decoder=codec;1}
  }
 }
};
unit(i32,i32) resource_name=fn(address,count){
 if(!receiving||name>1||invalid||count<1||count>512){invalid=true;}
 else{
  name=text.read(decoder,memory,address,count);
  if(name<=1){invalid=true;};
 };
};
i32(i32,i32,std.utf8) published_node=fn(selector,slot,method){
 if(receiving){invalid=true;0}else{if(memory<=1||selector<=1||slot<0){0}else{
  name=0;invalid=false;receiving=true;
  io.release(io.call1(selector,method,io.scalar(core.sint_to_float<f64>(slot))));
  receiving=false;
  i32 found=if(!invalid&&name>1){
   i32 document=io.root(0);
   i32 item=io.call1(document,"getElementById",io.handle(name));
   io.release(document);item
  }else{0};
  io.release(name);name=0;found
 }}
};
i32(i32,i32) document_role=fn(selector,slot){published_node(selector,slot,"opening_document_node")};
i32(i32,i32) url=fn(selector,slot){
 i32 node=published_node(selector,slot,"opening_asset_name");
 i32 href=if(node>1){
  i32 field=io.string("data-wosy-resource");
  i32 value=io.call1(node,"getAttribute",io.handle(field));
  io.release(field);value
 }else{0};
 io.release(node);href
};
bool(i32,i32) install=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 provider=wasm.import_object();
  bool installed=wasm.export_install(provider,"resource_name",owner,"opening_resource_name")&&
   wasm.namespace_install(imports,"native_boot_resource",provider);
  io.release(provider);installed
 }
};
%%end

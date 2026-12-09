%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
cross=namespace orbital "browser_cross_memory_text.w";
wasm=namespace orbital "browser_wasm.w";

# SOURCE: Synchronous menu_view text sink for the canonical Menu program.
# OWNERSHIP: Only the currently drawing Menu memory is borrowed; output is a host string.
i32 memory=0;
i32 decoder=0;
i32 string_box=0;
bool capturing=false;
bool failed=false;
i32 units=0;
i32(i32) begin=fn(menu){
 if(menu<=1||capturing){0}else{
  i32 source=io.get(menu,"memory");
  i32 codec=cross.decoder();
  i32 empty=io.string("");
  i32 factory=io.root(25);
  i32 box=io.construct1(factory,io.handle(empty));
  io.release(factory);io.release(empty);
  if(source<=1||codec<=1||box<=1){io.release(box);io.release(codec);io.release(source);0}
  else{memory=source;decoder=codec;string_box=box;capturing=true;failed=false;units=0;1}
 }
};
unit(i32,i32) append=fn(value,count){
 if(capturing&&!failed){
  if(value<=1||count<0||count>16384-units){failed=true;}else{
   i32 text=io.call1(string_box,"concat",io.handle(value));i32 factory=io.root(25);
   i32 box=if(text>1){io.construct1(factory,io.handle(text))}else{0};
   io.release(factory);io.release(text);
   if(box<=1){failed=true;}else{io.release(string_box);string_box=box;units=units+count;};
  };
 };
};
unit(i32,i32,i32,i32) piece=fn(slot,part,address,count){
 if(capturing&&!failed){
  if(slot<0||part<0||count<0||count>16384-units){failed=true;}else{
   i32 result=cross.read(decoder,memory,address,count);
   append(result,count);io.release(result);
  };
 };
};
unit(i32) integer=fn(value){
 if(capturing&&!failed){
  i32 factory=io.root(25);
  i32 text=io.invoke1(factory,io.scalar(core.sint_to_float<f64>(value)));
  append(text,io.utf8_length(text));io.release(text);io.release(factory);
 };
};
i32() take=fn{
 if(!capturing){0}else{
  i32 result=if(failed){0}else{io.call0(string_box,"valueOf")};
  io.release(string_box);io.release(decoder);io.release(memory);
  string_box=0;decoder=0;memory=0;capturing=false;units=0;failed=false;result
 }
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 view=wasm.import_object();
  bool ok=wasm.export_install(view,"text",owner,"opening_menu_text_piece")&&
   wasm.export_install(view,"integer",owner,"opening_menu_text_integer")&&
   wasm.namespace_install(imports,"menu_view",view);
  io.release(view);ok
 }
};
%%end

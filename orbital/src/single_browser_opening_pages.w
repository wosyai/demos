%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
text=namespace orbital "browser_cross_memory_text.w";
# SOURCE: Readout only. The canonical Relay commits residency; this receipt cannot load or upload a tile.
i32[9] ids=[-1,-1,-1,-1,-1,-1,-1,-1,-1];
bool changed=false;
i32 generation=0;
i32() version=fn{generation};
i32(i32) read=fn(layer){if(layer>=0&&layer<9){ids[core.int_extend<u64>(layer)]}else{-1}};
unit(i32,i32) page=fn(layer,id){
 if(layer>=0&&layer<9&&id>=-1&&id<512){
  u64 index=core.int_extend<u64>(layer);
  if(ids[index]!=id){
   ids[index]=id;changed=true;
   if(generation==2147483647){generation=1;}else{generation=generation+1;};
  };
 };
};
i32() take_changed=fn{
 i32 result=if(changed){1}else{0};changed=false;result
};
# SOURCE: Capture the canonical issued tile request. A separate validated consumer owns fetching.
i32 memory=0;
i32 decoder=0;
i32 request=0;
bool rejected=false;
i32(i32) begin_request=fn(module){
 if(memory>1||module<=1){0}else{
  i32 view=io.get(module,"memory");i32 codec=text.decoder();
  if(view<=1||codec<=1){io.release(view);io.release(codec);0}else{
   request=0;rejected=false;memory=view;decoder=codec;1
  }
 }
};
i32(i32,i32) character=fn(box,index){
 i32 input=io.call1(box,"charCodeAt",io.scalar(core.sint_to_float<f64>(index)));
 f64 code=io.numeric(input);io.release(input);
 if(code>=0.0&&code<=127.0){core.float_to_sint_trunc<i32>(code)}else{-1}
};
bool(i32,i32) matches=fn(key,tile){
 i32 row=tile/32;i32 column=tile%32;
 i32 factory=io.root(25);i32 box=io.construct1(factory,io.handle(key));
 bool ok=box>1&&character(box,0)==46&&character(box,1)==47&&
  character(box,2)==48+row/10&&character(box,3)==48+row%10&&character(box,4)==45&&
  character(box,5)==48+column/10&&character(box,6)==48+column%10&&character(box,7)==46&&
  character(box,8)==97&&character(box,9)==118&&character(box,10)==105&&character(box,11)==102;
 io.release(box);io.release(factory);ok
};
unit(i32,i32,i32,i32) launch=fn(layer,id,address,bytes){
 if(memory>1&&!rejected){
  if(request>1||layer<0||layer>=9||id<0||id>=512||bytes!=12){rejected=true;}else{
   i32 key=text.read(decoder,memory,address,bytes);
   if(key<=1||!matches(key,id)){rejected=true;}else{
    request=io.list1(io.scalar(core.sint_to_float<f64>(layer)));
    io.release(io.call2(request,"push",io.scalar(core.sint_to_float<f64>(id)),io.handle(key)));
   };
   io.release(key);
  };
 };
};
i32() finish_request=fn{
 if(memory<=1){0}else{
  i32 result=if(rejected){0}else{io.retain(request)};
  io.release(request);io.release(memory);io.release(decoder);request=0;decoder=0;memory=0;rejected=false;result
 }
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 view=wasm.import_object();
  bool ok=wasm.export_install(view,"page",owner,"opening_pages_page")&&
   wasm.export_install(view,"launch",owner,"opening_pages_launch")&&
   wasm.namespace_install(imports,"earth_residency_view",view);
  io.release(view);ok
 }
};
%%end

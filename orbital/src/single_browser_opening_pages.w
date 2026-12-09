%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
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
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 view=wasm.import_object();
  bool ok=wasm.export_install(view,"page",owner,"opening_pages_page")&&
   wasm.namespace_install(imports,"earth_residency_view",view);
  io.release(view);ok
 }
};
%%end

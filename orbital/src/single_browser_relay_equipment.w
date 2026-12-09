%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
rows=namespace orbital "single_browser_relay_hierarchy.w";
typed=extern wasm "browser" {unsafe i32(*?u8,i32) list;};
# OWNERSHIP: Borrow the exact suit gear and pivot matrices only for the Relay projection.
i32 memory=0;
i32 gear=0;
i32 pivots=0;
i32 palette=0;
i32 mounts=0;
i32 seen=0;
bool failed=false;
bool(i32,i32) extent=fn(record,last){rows.contains(record,last)&&!rows.contains(record,last+1)};
i32(i32,i32,i32,i32) begin=fn(module,transform,articulation,output){
 if(memory>1||module<=1||!extent(transform,15)||!extent(articulation,1)||!extent(output,1423)){0}else{
  i32 view=io.get(module,"memory");
  if(view<=1){io.release(view);0}else{
   memory=view;gear=io.retain(transform);pivots=io.retain(articulation);
   palette=io.retain(output);mounts=unsafe{typed.list(null,0)};
   seen=0;failed=false;1
  }
 }
};
i32() finish=fn{
 if(memory<=1){0}else{
  i32 result=if(seen==3&&!failed){io.retain(mounts)}else{0};
  io.release(mounts);io.release(palette);io.release(pivots);io.release(gear);io.release(memory);
  memory=0;gear=0;pivots=0;palette=0;mounts=0;seen=0;failed=false;result
 }
};
unit(i32,i32) move_in=fn(data,address){
 i32 target=rows.borrowed_view(memory,address,16,5,8);
 if(target<=1||!extent(data,15)){failed=true;}else{
  io.release(io.call1(target,"set",io.handle(data)));
 };
 io.release(target);
};
unit(i32) gear_source=fn(address){if(memory>1&&!failed){move_in(gear,address);};};
unit(i32,i32) pivot_source=fn(id,address){
 if(memory>1&&!failed){
  i32 matrix=rows.item(pivots,id);move_in(matrix,address);io.release(matrix);
 };
};
unit(i32,i32) effect=fn(slot,address){
 if(memory>1&&!failed){
  i32 record=rows.borrowed_view(memory,address,16,5,8);
  if(slot<84||slot>88||record<=1){failed=true;}else{
   io.release(io.call2(palette,"set",io.handle(record),io.scalar(core.sint_to_float<f64>(slot*16))));
  };
  io.release(record);
 };
};
unit(i32,i32) mount_effect=fn(id,address){
 if(memory>1&&!failed){
  i32 record=rows.borrowed_view(memory,address,16,5,8);
  if(id<0||id>1||record<=1||(seen&(1<<id))!=0){failed=true;}else{
   i32 result=io.call0(record,"slice");
   if(result<=1){failed=true;}else{
    seen=seen|(1<<id);
    i32 tuple=unsafe{typed.list(null,0)};
    io.release(io.call2(tuple,"push",io.scalar(core.sint_to_float<f64>(id)),io.handle(result)));
    io.release(io.call1(mounts,"push",io.handle(tuple)));io.release(tuple);
   };
   io.release(result);
  };
  io.release(record);
 };
};
bool(i32,i32) bind=fn(imports,owner){
 if(imports<=1||owner<=1){false}else{
  i32 view=wasm.import_object();
  bool ok=wasm.export_install(view,"gear_source",owner,"opening_equipment_gear_source")&&
   wasm.export_install(view,"pivot_source",owner,"opening_equipment_pivot_source")&&
   wasm.export_install(view,"effect",owner,"opening_equipment_effect")&&
   wasm.export_install(view,"mount_effect",owner,"opening_equipment_mount_effect")&&
   wasm.namespace_install(imports,"apollo_equipment_view",view);
  io.release(view);ok
 }
};
%%end

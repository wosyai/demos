%%start
std=namespace std "bootstrap.w";
native_apple_gpu=extern wasm "native_webgl" {
 unit(i32,i32,f64,f64,f64,f64) execute;
 unit(i32,i32,i32,i32,i32,i32) attribute;
 unit(i32,i32,i32,i32,i32) integer_attribute;
 unit(i32,i32,i32,i32,i32,i32) volume_storage;
 unit(i32,i32,i32,i32,i32,i32,i32,i32,i32,i32,i32) volume_upload;
 unsafe unit(*?u8,i32,i32) define_uniform;
};
unit(i32,std.utf8) apple_draw_location=fn(slot,name){
 unsafe{native_apple_gpu.define_uniform(name.data,core.int_trunc<i32>(name.length),slot);};
};
unit() apple_draw_locations=fn{
 apple_draw_location(0,"depthClip");apple_draw_location(1,"center");
 apple_draw_location(2,"rigid");apple_draw_location(3,"reachable");
 apple_draw_location(4,"worldBasis");apple_draw_location(5,"spin");
 apple_draw_location(6,"sun");apple_draw_location(7,"map");
 apple_draw_location(8,"shade");apple_draw_location(9,"painted");
};
apple_frame=namespace orbital "apple_frame.w";
f64(i32) apple_center=fn(i){apple_frame.center_value(i)};
unit(f64,f64,f64,f64,f64) apple_draw_frame=fn(near,far,sx,sy,sz){
 i32 rigid=apple_frame.is_rigid();i32 reachable=apple_frame.is_reachable();
 native_apple_gpu.execute(2,0,near,far,0.0,0.0);
 native_apple_gpu.execute(8,1,apple_frame.center_value(0),apple_frame.center_value(1),apple_frame.center_value(2),0.0);
 native_apple_gpu.execute(1,2,core.sint_to_float<f64>(rigid),0.0,0.0,0.0);
 native_apple_gpu.execute(1,3,core.sint_to_float<f64>(reachable),0.0,0.0,0.0);
 if(rigid!=0){apple_frame.submit_basis();}
 else{native_apple_gpu.execute(2,5,apple_frame.spin_value(0),apple_frame.spin_value(1),0.0,0.0);};
 native_apple_gpu.execute(8,6,sx,sy,sz,0.0);
 native_apple_gpu.execute(1,7,5.0,0.0,0.0,0.0);
};
unit(i32,i32,i32,f64,f64,f64,f64) apple_draw_part=fn(painted,count,index_type,r,g,b,a){
 native_apple_gpu.execute(7,8,r,g,b,a);
 native_apple_gpu.execute(1,9,core.sint_to_float<f64>(painted),0.0,0.0,0.0);
 native_apple_gpu.execute(5,1,5.0,0.0,0.0,0.0);
 native_apple_gpu.execute(9,0,0.0,0.0,0.0,0.0);
 native_apple_gpu.execute(14,0,4.0,core.sint_to_float<f64>(count),core.sint_to_float<f64>(index_type),0.0);
};
# OWNERSHIP: Stock color images and the prop's decoded images use distinct authored formats.
native_batch=extern wasm "native_draw_batch" {i32(i32) bind;f64(i32,i32) value;};
unit(i32,i32) apple_batch_run=fn(row,count){
 if(row<count){
  if(native_batch.bind(row)!=0){
   apple_draw_part(core.float_to_sint_trunc<i32>(native_batch.value(row,0)),core.float_to_sint_trunc<i32>(native_batch.value(row,1)),
    core.float_to_sint_trunc<i32>(native_batch.value(row,2)),native_batch.value(row,3),native_batch.value(row,4),
    native_batch.value(row,5),native_batch.value(row,6));
  };
  apple_batch_run(row+1,count);
 };
};
unit(i32) apple_draw_batch=fn(count){if(count>=0&&count<=256){apple_batch_run(0,count);};};
unit(i32) asset_texture_begin=fn(kind){
 native_apple_gpu.execute(44,0,if(kind==0){8.0}else{5.0},0.0,0.0,0.0);
};
unit(i32) asset_texture_image=fn(kind){
 native_apple_gpu.execute(30,0,0.0,0.0,0.0,0.0);
 native_apple_gpu.execute(48,1,if(kind==0){35907.0}else{32856.0},6408.0,5121.0,0.0);
 if(kind==0){native_apple_gpu.execute(26,0,10241.0,9987.0,0.0,0.0);};
 native_apple_gpu.execute(49,0,0.0,0.0,0.0,0.0);
 if(kind!=0){native_apple_gpu.execute(26,0,10241.0,9987.0,0.0,0.0);};
};
unit() asset_untextured_texel=fn{
 native_apple_gpu.execute(30,0,0.0,0.0,0.0,0.0);
 native_apple_gpu.execute(50,1,32856.0,6408.0,1.0,1.0);
 native_apple_gpu.execute(26,0,10241.0,9729.0,0.0,0.0);
};
# OWNERSHIP: Asset geometry upload and attribute formats use named, typed WebGL primitives.
unit() asset_mesh_begin=fn{
 native_apple_gpu.execute(9,0,0.0,0.0,0.0,0.0);
};
unit(i32,i32,i32,i32) asset_mesh_attribute=fn(slot,width,format,integer){
 native_apple_gpu.execute(24,0,34962.0,0.0,0.0,0.0);
 native_apple_gpu.execute(41,1,34962.0,35044.0,0.0,0.0);
 if(integer!=0){native_apple_gpu.integer_attribute(slot,width,format,0,0);}
 else{native_apple_gpu.attribute(slot,width,format,0,0,0);};
};
unit() asset_mesh_elements=fn{
 native_apple_gpu.execute(24,0,34963.0,0.0,0.0,0.0);
 native_apple_gpu.execute(41,1,34963.0,35044.0,0.0,0.0);
};
equipment=namespace orbital "apollo_equipment_relay.w";
f64(f64,f64,f64) apollo_equipment=fn(x,y,z){equipment.project(x,y,z)};
f64() apollo_equipment_record=fn{apollo_equipment(relay_observation.float_at(23),relay_observation.float_at(24),relay_observation.float_at(25))};
hierarchy=namespace orbital "apollo_hierarchy.w";
i32(i32,i32,i32) apollo_hierarchy_prepare=fn(n,r,q){hierarchy.prepare(n,r,q)};
unit(i32) apollo_hierarchy_apply=fn(n){hierarchy.apply(n);};
# SOURCE: Canonical hierarchy columns are node/row order, parent, child cursor and subtree end.
i32() apollo_hierarchy_columns=fn{5};
unit(i32) apollo_hierarchy_descendants=fn(n){hierarchy.descendants(n);};
palette=namespace orbital "apollo_palette.w";
unit() apollo_palette_banks=fn{palette.banks();};
unit() apollo_palette_skin=fn{palette.multiply(0);};
unit() apollo_palette_assembled=fn{palette.assembled();};
frame_plan=namespace orbital "scene_plan.w";
i32(i32,i32,i32,i32,i32,i32,i32,i32,i32) scene_visibility=fn(a,p,s,v,i,e,k,h,c){frame_plan.visibility(a,p,s,v,i,e,k,h,c)};
i32(i32,i32,i32) scene_contact_mask=fn(a,d,r){frame_plan.contacts(a,d,r)};
i32(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) scene_plaque_dismissal=fn(t,x,y,z,yaw,pitch,ox,oy,oz,oyaw,opitch){
 frame_plan.plaque_dismissal(t,x-ox,y-oy,z-oz,yaw-oyaw,pitch-opitch)
};
relay_guide=namespace orbital "relay_guide.w";
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) relay_waypoint=fn(ex,ey,ez,a,b,c,d,r,s,ox,oy,z,route,x,y,edge){
 relay_guide.waypoint(ex,ey,ez,a,b,c,d,r,s,ox,oy,z,route,x,y,edge);
};
f64(i32) relay_waypoint_value=fn(lane){relay_guide.read(lane)};
earth_residency=namespace orbital "earth_residency.w";
relay_observation=extern wasm "native_numeric_record" {f64(i32) float_at;};
unit(i32) earth_tile_accept_slots=fn(layer){
 if(layer<earth_residency.raster(1,1)){
  earth_residency.set(layer,core.float_to_sint_trunc<i32>(relay_observation.float_at(layer+1)));
  earth_tile_accept_slots(layer+1);
 };
};
f64(i32) earth_tile_accept=fn(scanned){
 if(scanned!=0){earth_tile_accept_slots(0);};
 relay_observation.float_at(0)
};
earth_observation=extern wasm "earth_residency_scene" {i32(f64,f64) globe_tiles_observe;f64(i32) globe_tile_lane;};
unit(i32) earth_tile_sync=fn(layer){
 if(layer<earth_residency.raster(1,1)){
  earth_residency.set(layer,core.float_to_sint_trunc<i32>(earth_observation.globe_tile_lane(layer+1)));
  earth_tile_sync(layer+1);
 };
};
i32(f64,f64) earth_tile_refresh=fn(now,height){
 i32 scanned=earth_observation.globe_tiles_observe(now,height);
 if(scanned!=0){earth_tile_sync(0);};
 scanned
};
f64() earth_tile_angle=fn{earth_observation.globe_tile_lane(0)};
i32(i32,i32,i32) earth_tile_current=fn(layer,id,phase){earth_residency.transfer(layer,id,phase)};
i32(i32,i32) earth_tile_upload=fn(layer,id){earth_residency.upload_plan(layer,id)};
i32(i32,i32,i32) earth_tile_upload_result=fn(stage,lost,wrote){earth_residency.upload_result(stage,lost,wrote)};
unit(i32) earth_tile_upload_committed=fn(plan){earth_residency.upload_committed(plan);};
i32(f64) earth_tile_next=fn(now){earth_residency.next(now)};
i32(i32,i32,i32,f64) earth_tile_finish=fn(layer,id,status,now){earth_residency.finish(layer,id,status,now)};
i32(i32,i32) earth_tile_raster=fn(fine,lane){earth_residency.raster(fine,lane)};
i32(i32) earth_tile_mip_side=fn(level){earth_residency.mip_side(level)};
unit() earth_tile_pages=fn{earth_residency.expose_pages(0);};
i32(i32) earth_tile_uniform=fn(commit){earth_residency.uniform_receipt(commit)};
f64 earth_texture_unit=8.0;
unit() earth_tile_locations=fn{
 apple_draw_location(0,"earthPages[0]");
 apple_draw_location(1,"earthFine");
 apple_draw_location(2,"earthTexelAngle");
};
unit(i32) earth_tile_bind=fn(resource){native_apple_gpu.execute(15,resource,earth_texture_unit,0.0,0.0,0.0);};
unit(i32) earth_tile_allocate=fn(fine){
 i32 width=earth_tile_raster(fine,0);
 i32 levels=earth_tile_raster(fine,2);
 bool mipmapped=earth_tile_raster(fine,3)!=0;
 earth_tile_bind(0);
 native_apple_gpu.volume_storage(35866,levels,33321,width,width,earth_tile_raster(fine,1));
 native_apple_gpu.execute(52,35866,10241.0,if(mipmapped){9987.0}else{9729.0},0.0,0.0);
 native_apple_gpu.execute(52,35866,33085.0,core.sint_to_float<f64>(levels-1),0.0,0.0);
 native_apple_gpu.execute(52,35866,10240.0,9729.0,0.0,0.0);
 native_apple_gpu.execute(52,35866,10242.0,33071.0,0.0,0.0);
 native_apple_gpu.execute(52,35866,10243.0,33071.0,0.0,0.0);
};
unit(i32,i32) earth_tile_texels=fn(layer,level){
 i32 width=earth_tile_mip_side(level);
 native_apple_gpu.volume_upload(2,35866,level,0,0,layer,width,width,1,6403,5121);
};
earth_transfer=extern wasm "native_texture_transaction" {i32(i32,i32) stage;};
i32(i32,i32) earth_mip_status=fn(mode,fault){
 if(fault!=0){earth_residency.upload_result(1,if(fault== -3){1}else{0},if(mode==1){1}else{0})}else{
  if(mode==2){
   earth_transfer.stage(5,0);
   earth_residency.upload_committed(mode);
   i32 dispose=earth_transfer.stage(6,0);
   if(dispose!=0){earth_residency.upload_result(1,if(dispose== -3){1}else{0},0)}else{1}
  }else{1}
 }
};
i32(i32,i32) earth_tile_transfer=fn(layer,id){
 i32 mode=earth_residency.upload_plan(layer,id);
 if(mode==0){0}else{
  i32 pre=earth_transfer.stage(0,0);
  if(pre!=0){earth_residency.upload_result(0,if(pre== -3){1}else{0},0)}else{
   i32 creation=if(mode==2){earth_transfer.stage(1,0)}else{0};
   if(creation!=0){earth_residency.upload_result(1,if(creation== -3){1}else{0},0)}else{
    i32 allocation=if(mode==2){earth_transfer.stage(2,0)}else{0};
    if(allocation!=0){allocation}else{
     i32 binding=earth_transfer.stage(3,0);
     if(binding!=0){binding}else{earth_mip_status(mode,earth_transfer.stage(4,layer))}
    }
   }
  }
 }
};
i32(f64) earth_tile_present=fn(angle){
 earth_tile_bind(0);
 native_apple_gpu.execute(1,1,earth_texture_unit,0.0,0.0,0.0);
 native_apple_gpu.execute(6,2,angle,0.0,0.0,0.0);
 i32 dirty=earth_tile_uniform(0);
 if(dirty!=0){native_apple_gpu.execute(51,0,1.0,0.0,0.0,0.0);};
 dirty
};
i32() earth_tile_version=fn{earth_residency.version()};
apollo_asset=namespace orbital "apollo_asset.w";
i32(i32) apollo_arm_joint=fn(length){apollo_asset.arm_joint(length)};
i32(i32) apollo_glove_joint=fn(length){if(length<0){apollo_asset.mmu_joint(-length)}else{apollo_asset.glove_joint(length)}};
i32(i32) apollo_mesh_flags=fn(length){apollo_asset.mesh_flags(length)};
i32(i32) apollo_stock_hash=fn(length){apollo_asset.registered(length)};
i32(i32,i32,i32) apollo_sleeve=fn(joints,weights,indices){apollo_asset.sleeve(joints,weights,indices)};
f64(f64,i32) apollo_glb_section=fn(n,k){apollo_asset.glb_section(n,k)};
f64(f64,f64,f64,f64,f64,f64,f64,f64) apollo_accessor_start=fn(b,s,a,z,o,c,e,t){apollo_asset.accessor_start(b,s,a,z,o,c,e,t)};
i32(i32,f64) apollo_mesh_node=fn(m,s){apollo_asset.mesh_node(m,s)};
f64(f64,f64,i32) apple_glb_section=fn(t,n,k){apple_glb.section(t,n,k)};
f64(f64,f64,i32,f64,f64,i32) apple_embedded_start=fn(b,s,r,o,n,e){apple_glb.embedded_start(b,s,r,o,n,e)};
f64(f64,f64,f64,f64,f64,i32) apple_accessor_lane=fn(b,o,s,i,a,l){apple_glb.accessor_lane(b,o,s,i,a,l)};
f64(i32,f64) glb_color_channel=fn(specified,value){if(specified==0){1.0}else{value}};
i32(f64) glb_index=fn(raw){
 if(raw>=0.0&&raw<=2147483647.0){
  i32 as_index=core.float_to_sint_trunc<i32>(raw);
  if(core.sint_to_float<f64>(as_index)==raw){as_index}else{-1}
 }else{-1}
};
i32(f64) glb_mesh_fact=fn(raw){
 if(raw>=0.0&&raw-raw==0.0){
  if(raw>=4503599627370496.0){1}else{
   i64 whole=core.float_to_sint_trunc<i64>(raw);
   if(core.sint_to_float<f64>(whole)==raw){1}else{0}
  }
 }else{0}
};
i32(i32,i32) glb_scene=fn(declared,scene_id){if(declared!=0){scene_id}else{0}};
i32(i32) apollo_local_source=fn(declared_matrix){if(declared_matrix!=0){1}else{0}};
i32(i32,i32,i32,i32) glb_shape_fact=fn(present,valid_array,array_length,allow_empty){
 if(present==0){0}else{if(valid_array!=0&&(array_length!=0||allow_empty!=0)){array_length}else{-1}}
};
i32(i32) apollo_sleeve_vertices=fn(joint_values){joint_values/4};
i32(i32) glb_arity=fn(n){apollo_asset.glb_arity(n)};
f64(i32,f64,f64,i32,f64,f64,i32,f64,i32,f64,f64,f64,f64) apollo_checked_accessor=fn(k,b,s,vs,v,z,os,o,ss,t,c,a,p){apollo_asset.checked_accessor(k,b,s,vs,v,z,os,o,ss,t,c,a,p)};
f64(f64,f64,i32,f64,f64) apollo_image_start=fn(b,s,os,o,n){apollo_asset.image_start(b,s,os,o,n)};
i32(f64) apollo_matrix_count=fn(n){apollo_asset.matrix_count(n)};
i32(i32,i32) apollo_matrix_lane=fn(i,k){apollo_asset.matrix_lane(i,k)};
f64(i32,f64,f64,f64,f64,i32,f64,i32,f64,f64) apple_checked_accessor=fn(k,s,b,p,c,os,o,ss,t,a){apple_glb.checked_accessor(k,s,b,c,os,o,ss,t,a,apollo_asset.component_width(p))};
i32(f64,f64,f64,f64,i32,f64,i32,f64,f64) apple_decode_accessor=fn(s,b,p,c,os,o,ss,t,a){
 f64 width=apollo_asset.component_width(p);
 if(width<=0.0){0}else{apple_glb.decode_accessor(s,b,c,width,os,o,ss,t,a,core.float_to_sint_trunc<i32>(p))}
};
i32(i32) apple_blank_uv=fn(n){apple_glb.blank_uv(n)};
material_browser=extern wasm "glb_material_browser" {
 unsafe unit(*?u8,i32) white_pixel;
};
asset_std=namespace std "bootstrap.w";
# OWNERSHIP: Native JSON is a typed observation of paths owned exclusively by this module.
json_fields=extern wasm "native_json_fields" {unsafe f64(*?u8,i32,i32,i32,i32,i32) read;};
f64(asset_std.utf8,i32,i32,i32,i32) field=fn(path,index,slot,lane,kind){
 unsafe{json_fields.read(path.data,core.int_trunc<i32>(path.length),index,slot,lane,kind)}
};
# OWNERSHIP: Host reports absent, finite numeric, other present value, or explicit null.
i32(f64,f64) wire_index=fn(tag,value){
 if(tag==0.0){-1}else{if(tag==1.0){
  i32 index=glb_index(value);
  if(index<0){-2}else{index}
 }else{-2}}
};
i32(asset_std.utf8,i32,i32,i32) indexed_field=fn(path,index,slot,lane){
 f64 value=field(path,index,slot,lane,7);
 if(value== -1.0){-1}else{if(value<0.0){-2}else{
  i32 index_value=glb_index(value);
  if(index_value<0){-2}else{index_value}
 }}
};
i32(i32) glb_image_at=fn(material){
 if(material<0||field("/materials/$0",material,0,0,3)==0.0){-2}else{
  asset_std.utf8 factor="/materials/$0/pbrMetallicRoughness/baseColorTexture";
  if(field(factor,material,0,0,4)==0.0){-1}else{
   i32 texture=indexed_field("/materials/$0/pbrMetallicRoughness/baseColorTexture/index",material,0,0);
   if(texture<0){-2}else{
    i32 image=indexed_field("/textures/$0/source",texture,0,0);
    if(image<0||field("/images/$0",image,0,0,3)==0.0){-2}else{image}
   }
  }
 }
};
u8[4] white_texel=[255,255,255,255];
unit() apple_white_pixel=fn{unsafe{material_browser.white_pixel(core.pointer_cast<*?u8>(&?white_texel[0]),4);};};
i32(i32,i32) glb_index_format=fn(kind,component){
 if(component==5121&&kind==0){5121}else{if(component==5123){5123}else{if(component==5125){5125}else{0}}}
};
asset_spans=extern wasm "native_asset_spans" {
 unit(i32,f64,f64) typed_view;
 unit(f64,f64,i32) blob_view;
 unit(i32,i32) integer_lane;
};
f64(asset_std.utf8,i32) asset_number=fn(key,index){
 field(key,index,0,0,7)
};
i32(asset_std.utf8,i32) asset_present=fn(key,index){
 if(field(key,index,0,0,4)!=0.0){1}else{0}
};
asset_std.utf8 view_offset_key="/bufferViews/$0/byteOffset";
asset_std.utf8 accessor_offset_key="/accessors/$0/byteOffset";
asset_std.utf8 view_stride_key="/bufferViews/$0/byteStride";
i32(i32,f64,f64,i32) glb_document_accessor=fn(packed,base,bin,accessor){
 i32 view=indexed_field("/accessors/$0/bufferView",accessor,0,0);
 f64 component=asset_number("/accessors/$0/componentType",accessor);
 f64 members=asset_number("/accessors/$0/count",accessor);
 i32 arity_key_len=core.float_to_sint_trunc<i32>(field("/accessors/$0/type",accessor,0,0,5));
 i32 arity=if(arity_key_len>0){apollo_asset.glb_arity(arity_key_len)}else{0};
 f64 width=core.sint_to_float<f64>(arity);
 if(view<0||component<=0.0||members<0.0||arity<=0){0}else{
  i32 vs=asset_present(view_offset_key,view);
  f64 vo=asset_number(view_offset_key,view);
  f64 span=asset_number("/bufferViews/$0/byteLength",view);
  i32 as_offset=asset_present(accessor_offset_key,accessor);
  f64 ao=asset_number(accessor_offset_key,accessor);
  i32 ss=asset_present(view_stride_key,view);
  f64 stride=asset_number(view_stride_key,view);
  i32 buffer=indexed_field("/bufferViews/$0/buffer",view,0,0);
  if(packed!=0){
   i32 sparse=asset_present("/accessors/$0/sparse",accessor);
   i32 normalized=core.float_to_sint_trunc<i32>(field("/accessors/$0/normalized",accessor,0,0,6));
   if(apple_glb.access_shape(component,arity,members,sparse,normalized)==0){0}else{
    f64 address=apple_glb.embedded_start(base,bin,vs,vo,span,if(buffer==0){1}else{0});
    if(address<0.0){0}else{apple_decode_accessor(span,address,component,members,as_offset,ao,ss,stride,width)}
   }
  }else{
   if(buffer!=0){0}else{
    f64 address=apollo_asset.checked_accessor(0,base,bin,vs,vo,span,as_offset,ao,ss,stride,members,width,component);
    if(address<0.0){0}else{
     asset_spans.typed_view(core.float_to_sint_trunc<i32>(component),address,members*width);1
    }
   }
  }
 }
};
i32(i32,f64,f64,i32) glb_document_image=fn(packed,base,bin,image){
 i32 view=indexed_field("/images/$0/bufferView",image,0,0);
 if(view<0){0}else{
  i32 vs=asset_present(view_offset_key,view);
  f64 vo=asset_number(view_offset_key,view);
  f64 span=asset_number("/bufferViews/$0/byteLength",view);
  i32 buffer=indexed_field("/bufferViews/$0/buffer",view,0,0);
  f64 address=if(packed!=0){
   apple_glb.embedded_start(base,bin,vs,vo,span,if(buffer==0){1}else{0})
  }else{
   if(buffer!=0){-1.0}else{apollo_asset.image_start(base,bin,vs,vo,span)}
  };
  if(address<0.0){0}else{
   i32 units=core.float_to_sint_trunc<i32>(field("/images/$0/mimeType",image,0,0,5));
   if(units<1||units>128){0}else{asset_spans.blob_view(address,span,units);1}
  }
 }
};
bool(i32,i32,i32,i32) asset_stock_lane=fn(kind,scene_index,at,count){
 if(at>=count){true}else{
  i32 index=if(kind==1){indexed_field("/skins/0/joints/$0",at,0,0)}
   else{indexed_field("/scenes/$0/nodes/$1",scene_index,at,0)};
  if(index<0){false}else{
   asset_spans.integer_lane(kind,index);
   asset_stock_lane(kind,scene_index,at+1,count)
  }
 }
};
i32() glb_stock_skin_plan=fn{
 i32 inverse=indexed_field("/skins/0/inverseBindMatrices",0,0,0);
 i32 scene_index=if(field("/scene",0,0,0,3)==0.0){0}else{indexed_field("/scene",0,0,0)};
 i32 joints=core.float_to_sint_trunc<i32>(field("/skins/0/joints",0,0,0,2));
 i32 roots=if(scene_index<0){-1}else{core.float_to_sint_trunc<i32>(field("/scenes/$0/nodes",scene_index,0,0,2))};
 if(inverse<0||joints<=0||roots<=0){0}else{
  asset_spans.integer_lane(0,inverse);
  if(asset_stock_lane(1,scene_index,0,joints)&&asset_stock_lane(2,scene_index,0,roots)){1}else{0}
 }
};
graph=extern wasm "apollo_upload_graph" {
 unit(i32) image;
 unit(i32,i32,i32,i32,i32,i32,f64,f64,f64,f64) part;
 unit(i32,i32,i32,i32,i32) vertex;
 unit(i32,i32,i32,i32,i32,i32,i32,f64,f64,f64,f64) apple_part;
};
asset_std.utf8[5] attribute_paths=["/meshes/$0/primitives/$1/attributes/POSITION","/meshes/$0/primitives/$1/attributes/NORMAL","/meshes/$0/primitives/$1/attributes/TEXCOORD_0","/meshes/$0/primitives/$1/attributes/JOINTS_0","/meshes/$0/primitives/$1/attributes/WEIGHTS_0"];
i32(i32,i32,i32) plan_accessor=fn(mesh,part,slot){
 indexed_field(attribute_paths[core.int_extend<u64>(slot)],mesh,part,0)
};
i32(asset_std.utf8,i32) graph_span=fn(path,i){
 core.float_to_sint_trunc<i32>(field(path,i,0,0,2))
};
i32(asset_std.utf8) graph_count=fn(path){
 i32 n=graph_span(path,0);
 if(n== -1){0}else{n}
};
i32(i32,i32,i32) plan_channels=fn(mesh,part,slot){
 if(slot>=5){1}else{
  i32 accessor=plan_accessor(mesh,part,slot);
  if(accessor<0){0}else{
   i32 format=indexed_field("/accessors/$0/componentType",accessor,0,0);
   i32 integer=if(slot==3){1}else{0};
   bool admitted=if(integer!=0){format==5121||format==5123}else{format==5126};
   if(!admitted){0}else{
    graph.vertex(slot,accessor,if(slot<2){3}else{if(slot==2){2}else{4}},format,integer);
    plan_channels(mesh,part,slot+1)
   }
  }
 }
};
struct UploadImages { u8[] visited; i32 slots; }
i32(*!UploadImages,i32) mark_image=fn(images,image){
 if(image<0){1}else{if(image>=(*images).slots){0}else{
  u64 at=core.int_extend<u64>(image);
  if((*images).visited[at]==0){(*images).visited[at]=1;graph.image(image);};
  1
 }}
};
asset_std.utf8 color_path="/materials/$0/pbrMetallicRoughness/baseColorFactor";
asset_std.utf8 color_lane_path="/materials/$0/pbrMetallicRoughness/baseColorFactor/$1";
bool(i32,i32) valid_color=fn(material,lane){
 if(lane==4){true}else{
  field(color_lane_path,material,lane,0,0)==1.0&&valid_color(material,lane+1)
 }
};
bool(i32) draw_color_valid=fn(material){
 field(color_path,material,0,0,4)==0.0||(graph_span(color_path,material)>=4&&valid_color(material,0))
};
f64(i32,i32) draw_color=fn(material,lane){
 if(field(color_path,material,0,0,4)==0.0){1.0}else{field(color_lane_path,material,lane,0,1)}
};
i32(*!UploadImages,i32,i32,i32,i32) plan_primitives=fn(images,mesh,flags,slot,count){
 if(slot>=count){1}else{
  i32 indices=indexed_field("/meshes/$0/primitives/$1/indices",mesh,slot,0);
  i32 material=indexed_field("/meshes/$0/primitives/$1/material",mesh,slot,0);
  i32 image=glb_image_at(material);
  if(indices<0||image< -1||!draw_color_valid(material)){0}else{
   i32 format=glb_index_format(1,indexed_field("/accessors/$0/componentType",indices,0,0));
   if(format==0||mark_image(&!(*images),image)==0){0}else{
    bool sleeve=(flags&2)!=0;
    i32 sleeve_joints=if(sleeve){plan_accessor(mesh,slot,3)}else{-1};
    i32 sleeve_weights=if(sleeve){plan_accessor(mesh,slot,4)}else{-1};
    graph.part(flags,image,indices,format,sleeve_joints,sleeve_weights,draw_color(material,0),draw_color(material,1),draw_color(material,2),draw_color(material,3));
    if(plan_channels(mesh,slot,0)==0){0}else{plan_primitives(&!(*images),mesh,flags,slot+1,count)}
   }
  }
 }
};
i32(*!UploadImages,i32,i32) plan_glb_nodes=fn(images,node,count){
 if(node>=count){1}else{
  i32 mesh=indexed_field("/nodes/$0/mesh",node,0,0);
  i32 skin=indexed_field("/nodes/$0/skin",node,0,0);
  if(mesh== -2||skin== -2){0}else{
   if(apollo_asset.mesh_node(if(mesh>=0){1}else{0},core.sint_to_float<f64>(skin))==0){plan_glb_nodes(&!(*images),node+1,count)}else{
    i32 length=core.float_to_sint_trunc<i32>(field("/nodes/$0/name",node,0,0,5));
    i32 flags=if(length<0){0}else{apollo_asset.mesh_flags(length)};
    i32 primitives=graph_span("/meshes/$0/primitives",mesh);
    if(length<0||primitives<0||plan_primitives(&!(*images),mesh,flags,0,primitives)==0){0}else{plan_glb_nodes(&!(*images),node+1,count)}
   }
  }
 }
};
unit(*!UploadImages,i64,i64) clear_upload_images=fn(images,begin,end){
 if(end-begin>1){
  i64 mid=begin+(end-begin)/2;clear_upload_images(&!(*images),begin,mid);clear_upload_images(&!(*images),mid,end);
 }else{if(begin<end){
  (*images).visited[core.bitcast<u64>(begin)]=0;
 };};
};
i32(*!UploadImages,i32,i32,i32) apple_parts_plan=fn(images,mesh,slot,count){
 if(slot>=count){1}else{
  i32 mode_fact=indexed_field("/meshes/$0/primitives/$1/mode",mesh,slot,0);
  i32 mode=if(mode_fact== -1){4}else{mode_fact};
  i32 indices=indexed_field("/meshes/$0/primitives/$1/indices",mesh,slot,0);
  i32 material=indexed_field("/meshes/$0/primitives/$1/material",mesh,slot,0);
  i32 image=if(material== -1){-1}else{glb_image_at(material)};
  i32 position=plan_accessor(mesh,slot,0);
  i32 normals=plan_accessor(mesh,slot,1);
  i32 uv=plan_accessor(mesh,slot,2);
  bool paint_valid=material== -1||draw_color_valid(material);
  if(mode!=4||indices<0||image< -1||position<0||normals<0||uv== -2||!paint_valid){0}else{
   i32 format=glb_index_format(0,indexed_field("/accessors/$0/componentType",indices,0,0));
   if(format==0||mark_image(&!(*images),image)==0){0}else{
    f64 red=if(material== -1){1.0}else{draw_color(material,0)};
    f64 green=if(material== -1){1.0}else{draw_color(material,1)};
    f64 blue=if(material== -1){1.0}else{draw_color(material,2)};
    f64 alpha=if(material== -1){1.0}else{draw_color(material,3)};
    graph.apple_part(position,normals,uv,indices,format,image,if(image>=0){1}else{0},red,green,blue,alpha);
    apple_parts_plan(&!(*images),mesh,slot+1,count)
   }
  }
 }
};
asset_std.utf8[3] transform_paths=["/nodes/$0/rotation","/nodes/$0/scale","/nodes/$0/translation"];
asset_std.utf8[3] transform_lanes=["/nodes/$0/rotation/$1","/nodes/$0/scale/$1","/nodes/$0/translation/$1"];
bool(i32,i32,i32,i32) identity_lanes=fn(node,which,count,lane){
 if(lane==count){true}else{
  asset_std.utf8 path=transform_lanes[core.int_extend<u64>(which)];
  f64 expected=if(which==1||(which==0&&lane==3)){1.0}else{0.0};
  field(path,node,lane,0,7)==expected&&identity_lanes(node,which,count,lane+1)
 }
};
bool(i32,i32,i32) identity_node_transform=fn(node,which,count){
 i32 n=graph_span(transform_paths[core.int_extend<u64>(which)],node);
 n== -1||(n==count&&identity_lanes(node,which,count,0))
};
i32(i32,i32) apple_json_node=fn(roots,node){
 i32 child_count=graph_span("/nodes/$0/children",node);
 bool valid=roots==1&&(child_count== -1||child_count==0)&&
  field("/nodes/$0",node,0,0,3)!=0.0&&indexed_field("/nodes/$0/mesh",node,0,0)>=0&&
  field("/nodes/$0/matrix",node,0,0,3)==0.0&&
  identity_node_transform(node,0,4)&&identity_node_transform(node,1,3)&&identity_node_transform(node,2,3);
 if(valid){1}else{0}
};
i32(*!UploadImages) apple_scene_plan=fn(images){
 f64 stage_tag=field("/scene",0,0,0,0);
 i32 stage=if(stage_tag==0.0||stage_tag==3.0){0}else{wire_index(stage_tag,field("/scene",0,0,0,1))};
 if(stage<0){0}else{
  i32 roots=graph_span("/scenes/$0/nodes",stage);
  if(roots!=1){0}else{
   i32 node=indexed_field("/scenes/$0/nodes/$1",stage,0,0);
   if(node<0){0}else{
    i32 mesh=indexed_field("/nodes/$0/mesh",node,0,0);
    if(mesh<0){0}else{
     i32 accepted=apple_json_node(roots,node);
     i32 parts=graph_span("/meshes/$0/primitives",mesh);
     if(accepted==0||parts<=0){0}else{apple_parts_plan(&!(*images),mesh,0,parts)}
    }
   }
  }
 }
};
i32(i32) glb_upload_plan=fn(kind){
 i32 slots=graph_count("/images");
 i32 nodes=graph_count("/nodes");
 if(slots<0||nodes<0){0}else{
  u64 capacity=core.int_extend<u64>(if(slots==0){1}else{slots});
  u8[capacity] marks;
  UploadImages images={.visited=marks;.slots=slots;};
  clear_upload_images(&!images,0,core.int_extend<i64>(slots));
  if(kind==0){apple_scene_plan(&!images)}else{plan_glb_nodes(&!images,0,nodes)}
 }
};
i32() apollo_upload_plan=fn{glb_upload_plan(1)};
i32() apple_upload_plan=fn{glb_upload_plan(0)};
i32(i32,i32) apple_vertex_layout=fn(slot,lane){
 if(lane==0){if(slot<0){3}else{slot}}else{if(lane==1){if(slot==2){2}else{3}}else{5126}}
};
i32(i32,i32) apple_material_binding=fn(image,lane){
 if(lane==0){image}else{if(image>=0){1}else{0}}
};
i32(i32,i32) apple_uv_span=fn(k,n){apple_glb.uv_span(k,n)};
f64(f64) apollo_glb_json_length=fn(size){apollo_asset.glb_json_length(size)};
i32(f64,f64,f64) apollo_byte_range=fn(s,o,n){apollo_asset.byte_range(s,o,n)};
i32(f64,f64,f64,f64,f64,f64,f64) apollo_access=fn(bin,a,b,c,d,e,s){apollo_asset.access(bin,a,b,c,d,e,s)};
apple_glb=namespace orbital "apple_glb.w";
i32(f64) apple_glb_header=fn(size){apple_glb.inspect(size)};
i32(f64,f64,f64) apple_glb_view=fn(size,offset,length){apple_glb.view(size,offset,length)};
i32(f64,f64,f64,f64,f64) apple_glb_accessor=fn(size,count,width,stride,offset){apple_glb.accessor(size,count,width,stride,offset)};
i32(f64,f64) apple_glb_primitive=fn(mode,indices){apple_glb.primitive(mode,indices)};
i32(f64,i32,f64,i32,i32) apple_glb_shape=fn(component,arity,count,sparse,norm){apple_glb.access_shape(component,arity,count,sparse,norm)};
i32(i32,i32,i32,i32,i32,i32) apple_glb_attributes=fn(p,n,t,k,f,i){apple_glb.attributes(p,n,t,k,f,i)};
debris_mesh=namespace orbital "debris_mesh.w";
i32(f64) debris_decode=fn(size){debris_mesh.decode(size)};
apple_asset=namespace orbital "apple_asset.w";
i32(i32,i32) apple_asset_policy=fn(op,flag){
 if(op==0){2200}else{if(op==1){if(flag!=0){0}else{1}}
 else{if(op==2){if(flag!=0){1}else{0}}else{4}}}
};
i32(i32,f64) apple_normalize=fn(count,radius){apple_asset.normalize(count,radius)};
i32(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) apple_render_frame=fn(asset,age,radius,ex,ey,ez,c,s,cp,sp,rc,rs,ox,oy){
    apple_frame.frame(asset,age,radius,ex,ey,ez,c,s,cp,sp,rc,rs,ox,oy)
};
ephemera=namespace orbital "scene_ephemera.w";
unit(i32,i32) field_render_frame=fn(visible,playing){ephemera.fields(visible,playing);};
i32(i32,i32,f64,f64) relay_live_frame=fn(active,playing,deck,kit){ephemera.produce(active,playing,deck,kit)};
i32(i32,i32) relay_live_observed=fn(active,playing){
 relay_live_frame(active,playing,scene.flight_record_value(15),core.sint_to_float<f64>(scene.kit_status()))
};
f64(i32) relay_spark_state=fn(lane){ephemera.spark_state(lane)};
unit(i32) relay_spark_render=fn(slot){ephemera.spark_render(slot);};
cargo_draw = namespace orbital "cargo_presentation.w";
i32(i32,i32,i32,f64,f64,f64) cargo_render_packet=fn(station,asset,playing,x,y,z){cargo_draw.prepare(station,asset,playing,x,y,z)};
projection = namespace orbital "presentation.w";
scene = extern wasm "relay_parts_scene" {
    f64(i32) visual_record_value;
    f64(i32) flight_record_value;
    i32() kit_status;
    f64(i32,i32) relay_part_descriptor;
    f32(f32,f32,f32,f32,f32,f32) camera_clip;
};
out = extern wasm "relay_parts_view" {
    unit(i32,f64,f64,f64,i32,i32,i32,i32,i32) ink;
};
struct copy Part {f64 phase;f64 id;f64 x;f64 y;f64 z;f64 radius;f64 yaw;f64 reach;}
Part empty={.phase=0.0;.id=0.0;.x=0.0;.y=0.0;.z=0.0;.radius=0.0;.yaw=0.0;.reach=0.0;};
Part before_first=empty;
Part before_second=empty;
bool has_snapshot=false;
bool(Part,Part) same=fn(p,q){p.phase==q.phase&&p.id==q.id&&p.x==q.x&&p.y==q.y&&p.z==q.z&&p.radius==q.radius&&p.yaw==q.yaw&&p.reach==q.reach};
Part(i32,i32) read_part=fn(slot,visible){
    if(visible==0){empty}else{
        f64 phase=scene.relay_part_descriptor(slot,0);
        if(phase==1.0||phase==2.0){
            {.phase=phase;.id=scene.relay_part_descriptor(slot,1);.x=scene.relay_part_descriptor(slot,2);.y=scene.relay_part_descriptor(slot,3);.z=scene.relay_part_descriptor(slot,4);.radius=scene.relay_part_descriptor(slot,5);.yaw=scene.relay_part_descriptor(slot,6);.reach=scene.relay_part_descriptor(slot,7);}
        }else{empty}
    }
};
part_draw=extern wasm "native_indexed_scene" {
    unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) submit;
};
unit(Part) paint_pose=fn(p){
    if(p.phase!=0.0){
        f64 c=projection.cos(p.yaw);f64 s=projection.sin(p.yaw);
        part_draw.submit(p.id,p.x,p.y,p.z,if(p.reach==1.0){1.0}else{0.0},p.radius,c,0.0,s,0.0,1.0,0.0,0.0-s,0.0,c);
    };
};
unit(i32,Part,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) emit_ink=fn(slot,p,scan,ex,ey,ez,a,b,c,d,r,s,ox,oy){
    if(p.phase==1.0&&scan!=0){
        f64 x=p.x;f64 y=p.y;f64 z=p.z;
        bool reach=p.reach==1.0;
            f64 dx=x-ex;f64 dy=y-ey;f64 dz=z-ez;
            f64 qx=a*dx+b*dz;f64 qz= -b*dx+a*dz;
            f64 up=c*dy+d*qz;f64 depth=d*dy-c*qz;
            if(depth>=0.025){
                f64 px=(r*qx+s*up)*ox/depth;f64 py=(-s*qx+r*up)*oy/depth;
                if(projection.abs(px)<=1.0&&projection.abs(py)<=1.0&&core.float_extend<f64>(scene.camera_clip(core.float_trunc<f32>(ex),core.float_trunc<f32>(ey),core.float_trunc<f32>(ez),core.float_trunc<f32>(x),core.float_trunc<f32>(y),core.float_trunc<f32>(z)))>=0.97){
                    if(reach||projection.norm(px,py,0.0)<0.30){
                        out.ink(11+slot,px,py,projection.norm(dx,dy,dz),2,40+slot,0,0,if(reach){0}else{1});
                    };
                };
            };
        };
};
i32(i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) relay_parts_packet=fn(visible,scan,ex,ey,ez,a,b,c,d,r,s,ox,oy){
    Part first=read_part(1,visible);
    Part second=read_part(2,visible);
    bool changed=!has_snapshot||!same(first,before_first)||!same(second,before_second);
    if(changed){
        has_snapshot=true;
        before_first=first;
        before_second=second;
    };
    emit_ink(1,first,scan,ex,ey,ez,a,b,c,d,r,s,ox,oy);
    emit_ink(2,second,scan,ex,ey,ez,a,b,c,d,r,s,ox,oy);
    if(changed){1}else{0}
};
# OWNERSHIP: Pull the committed WOSY viewport directly, with no game camera record in the browser adapter.
i32(i32,f64,f64,f64) apple_render_observed=fn(asset,age,radius,zoom){
 apple_render_frame(asset,age,radius,scene.visual_record_value(38),scene.visual_record_value(39),scene.visual_record_value(40),
  scene.visual_record_value(54),scene.visual_record_value(55),scene.visual_record_value(56),scene.visual_record_value(57),
  scene.visual_record_value(46),scene.visual_record_value(47),scene.visual_record_value(44)*zoom,scene.visual_record_value(45)*zoom)
};
f64(i32) cargo_render_value=fn(lane){cargo_draw.observed_value(lane)};
i32(i32,i32,i32) cargo_render_observed=fn(station,asset,playing){
 cargo_render_packet(station,asset,playing,scene.visual_record_value(38),scene.visual_record_value(39),scene.visual_record_value(40))
};
i32(i32,i32,f64) relay_parts_observed=fn(visible,scan,zoom){
 relay_parts_packet(visible,scan,scene.visual_record_value(38),scene.visual_record_value(39),scene.visual_record_value(40),
  scene.visual_record_value(54),scene.visual_record_value(55),scene.visual_record_value(56),scene.visual_record_value(57),
  scene.visual_record_value(46),scene.visual_record_value(47),scene.visual_record_value(44)*zoom,scene.visual_record_value(45)*zoom)
};
# SOURCE: Only visible uncollected contacts appear in this committed scene snapshot.
i32() relay_contact_count=fn{
 (if(before_first.phase==1.0){1}else{0})+(if(before_second.phase==1.0){1}else{0})
};
f64(i32,i32) relay_contact_field=fn(index,lane){
 if(index<0||index>=relay_contact_count()){-1.0}else{
  Part contact=if(before_first.phase==1.0&&index==0){before_first}else{before_second};
  if(lane==0){contact.id}else{if(lane==1){contact.x}else{if(lane==2){contact.y}else{if(lane==3){contact.z}
  else{if(lane==4){contact.radius}else{if(lane==5){contact.yaw}else{if(lane==6){contact.reach}else{-1.0}}}}}}}
 }
};
i32() relay_rock_visible=fn{ephemera.rock_visible()};
i32(i32,i32) scene_contact_observed=fn(apple,asset){scene_contact_mask(apple,asset,ephemera.rock_visible())};
unit(i32,i32,i32) relay_draw_debris=fn(mode,include_ambient,playing){
 if(mode==0){ephemera.draw_rock();}else{
  if(mode==1){paint_pose(before_first);paint_pose(before_second);ephemera.fields(include_ambient,playing);};
 };
};
f64(i32) relay_debris_phase=fn(slot){if(slot==1){before_first.phase}else{before_second.phase}};
%%end

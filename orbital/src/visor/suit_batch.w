%%start
mesh_source=namespace orbital "visor/suit_mesh_source.w";
out=extern wasm "apollo_batch_view" {
 i32(i32,i32) info;
 f64(i32,i32) lane;
 f64(i32,i32) material;
 unsafe unit(*?u8,i32,*?u8,i32) vertices;
 unit(i32) index;
 unsafe unit(*?u8,i32) packed_elements;
 unit(i32,i32,i32) range_span;
 unit(i32,i32,i32,i32) counts;
};
gpu=extern wasm "native_webgl" {
 unit(i32,i32,f64,f64,f64,f64) execute;
 unsafe unit(i32,*?u8,i32,i32) buffer_bytes_span;
};
bool report_indices=true;
i32(*mesh_source.Product,i32,i32) source_info=fn(input,group,lane){
 if(input==null){out.info(group,lane)}else{mesh_source.info(&(*input),group,lane)}
};
f64(*mesh_source.Product,i32,i32) source_lane=fn(input,group,lane){
 if(input==null){out.lane(group,lane)}else{mesh_source.row_lane(&(*input),group,lane)}
};
f64(*mesh_source.Product,i32,i32) source_material=fn(input,group,lane){
 if(input==null){out.material(group,lane)}else{mesh_source.palette_lane(&(*input),group,lane)}
};
i32(*mesh_source.Product,i32) group_vertices=fn(input,group){source_info(if(input==null){null}else{&(*input)},group,2)/6};
struct copy Key {i32 a;i32 b;i32 c;i32 d;i32 e;i32 f;}
i32[16] z=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
i32[16][16] part=[z,z,z,z,z,z,z,z,z,z,z,z,z,z,z,z];
i32[16][16][16] block=[part,part,part,part,part,part,part,part,part,part,part,part,part,part,part,part];
i32[16][16][16][32] occupy=[block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block];
i32[16][16][16][32] lookup=[block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block];
i32[16][16][16][32] epoch=[block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block,block];
i32 generation=0;
i32 vertex_count=0;
i32 element_count=0;
i32 close_count=0;
i32 near_count=0;
bool failed=false;
bool variant_required=false;
i32 packed_offset=0;
struct SuitMesh { u16[] original; f32[] vertices; u8[] joints; }
struct Variants { u16[] elements; }
unit(*!SuitMesh,i32,f64) store_vertex_lane=fn(mesh,ordinal,lane_value){
 (*mesh).vertices[core.int_extend<u64>(ordinal)]=core.float_trunc<f32>(lane_value);
};
unit(*mesh_source.Product,*!SuitMesh,i32,i32,Key) store_vertex=fn(input,mesh,g,index,k){
 i32 j=index*10;
 store_vertex_lane(&!(*mesh),j,value(k.a));store_vertex_lane(&!(*mesh),j+1,value(k.b));store_vertex_lane(&!(*mesh),j+2,value(k.c));
 store_vertex_lane(&!(*mesh),j+3,value(k.d));store_vertex_lane(&!(*mesh),j+4,value(k.e));store_vertex_lane(&!(*mesh),j+5,value(k.f));
 store_vertex_lane(&!(*mesh),j+6,source_material(if(input==null){null}else{&(*input)},g,0));store_vertex_lane(&!(*mesh),j+7,source_material(if(input==null){null}else{&(*input)},g,1));
 store_vertex_lane(&!(*mesh),j+8,source_material(if(input==null){null}else{&(*input)},g,2));store_vertex_lane(&!(*mesh),j+9,source_material(if(input==null){null}else{&(*input)},g,3));
 (*mesh).joints[core.int_extend<u64>(index)]=core.int_trunc<u8>(source_info(if(input==null){null}else{&(*input)},g,3));
};
unit(*SuitMesh,*!Variants,i32,i32,i32) copy_elements=fn(mesh,packed,source,destination,count){
 if(count>1){
  i32 half=count/2;
  copy_elements(mesh,&!(*packed),source,destination,half);copy_elements(mesh,&!(*packed),source+half,destination+half,count-half);
 }else{if(count==1){
  (*packed).elements[core.int_extend<u64>(destination)]=(*mesh).original[core.int_extend<u64>(source)];
 };};
};
i32(f64) quantize=fn(x){
 f64 q=x*100000.0;
 i32 base=core.float_to_sint_trunc<i32>(q);
 f64 fraction=q-core.sint_to_float<f64>(base);
 if(fraction>=0.5){base+1}else{if(fraction< -0.5){base-1}else{base}}
};
f64(i32) value=fn(q){core.sint_to_float<f64>(q)/100000.0};
Key(*mesh_source.Product,i32,i32) key=fn(input,g,i){
 Key k={.a=quantize(source_lane(if(input==null){null}else{&(*input)},g,i*6+0));.b=quantize(source_lane(if(input==null){null}else{&(*input)},g,i*6+1));.c=quantize(source_lane(if(input==null){null}else{&(*input)},g,i*6+2));.d=quantize(source_lane(if(input==null){null}else{&(*input)},g,i*6+3));.e=quantize(source_lane(if(input==null){null}else{&(*input)},g,i*6+4));.f=quantize(source_lane(if(input==null){null}else{&(*input)},g,i*6+5));};k
};
bool(Key,Key) same=fn(a,b){a.a==b.a&&a.b==b.b&&a.c==b.c&&a.d==b.d&&a.e==b.e&&a.f==b.f};
i64(i32,i64) hash_word=fn(x,h){((h^(core.int_extend<i64>(x)&4294967295))*16777619)&4294967295};
i32(Key) bin=fn(k){core.int_trunc<i32>(hash_word(k.f,hash_word(k.e,hash_word(k.d,hash_word(k.c,hash_word(k.b,hash_word(k.a,2166136261))))))&131071)};
i32(*mesh_source.Product,*!SuitMesh,i32,i32,i32,Key) find=fn(input,mesh,g,row,at,k){
 u64 p=core.int_extend<u64>(at/4096);
 u64 q=core.int_extend<u64>(at/256%16);
 u64 r=core.int_extend<u64>(at/16%16);
 u64 s=core.int_extend<u64>(at%16);
 if(epoch[p][q][r][s]!=generation){
  if(vertex_count>65535){-1}else{
   i32 index=vertex_count;vertex_count=vertex_count+1;
   epoch[p][q][r][s]=generation;occupy[p][q][r][s]=row;lookup[p][q][r][s]=index;
   store_vertex(if(input==null){null}else{&(*input)},&!(*mesh),g,index,k);
   index
  }
 }else{if(same(key(if(input==null){null}else{&(*input)},g,occupy[p][q][r][s]),k)){lookup[p][q][r][s]}else{find(if(input==null){null}else{&(*input)},&!(*mesh),g,row,(at+1)&131071,k)}}
};
unit(*mesh_source.Product,*!SuitMesh,i32,i32,i32) rows=fn(input,mesh,g,i,n){
 if(i<n&&!failed){
  Key k=key(if(input==null){null}else{&(*input)},g,i);i32 index=find(if(input==null){null}else{&(*input)},&!(*mesh),g,i,bin(k),k);
  if(index<0){failed=true;}else{if(report_indices){out.index(index);};(*mesh).original[core.int_extend<u64>(element_count)]=core.int_trunc<u16>(index);element_count=element_count+1;rows(if(input==null){null}else{&(*input)},&!(*mesh),g,i+1,n);};
 };
};
bool(i32,i32,i32) includes=fn(first,detail,variant){
 i32 want=if(variant>=2){2}else{1};
 (detail==0||detail==want)&&(if(variant%2==1){first!=0}else{first!=2})
};
i32(*mesh_source.Product,*SuitMesh,*!Variants,i32,i32,i32,i32,i32) variant_groups=fn(input,mesh,packed,g,total,first,variant,source){
 if(g>=total){source}else{
  if(source_info(if(input==null){null}else{&(*input)},g,0)!=first){variant_groups(if(input==null){null}else{&(*input)},mesh,packed,g+1,total,first,variant,source)}else{
   i32 count=group_vertices(if(input==null){null}else{&(*input)},g);
   if(includes(first,source_info(if(input==null){null}else{&(*input)},g,1),variant)){
    if(packed!=null){copy_elements(mesh,&!(*packed),source,packed_offset,count);};
    packed_offset=packed_offset+count;
   };
   variant_groups(if(input==null){null}else{&(*input)},mesh,packed,g+1,total,first,variant,source+count)
  }
 }
};
unit(*mesh_source.Product,*SuitMesh,*!Variants,i32,i32) variants=fn(input,mesh,packed,variant,total){
 if(variant<4){
  i32 begin=packed_offset;
  i32 a=variant_groups(if(input==null){null}else{&(*input)},mesh,if(packed==null){null}else{&!(*packed)},0,total,0,variant,0);
  i32 b=variant_groups(if(input==null){null}else{&(*input)},mesh,if(packed==null){null}else{&!(*packed)},0,total,1,variant,a);
  variant_groups(if(input==null){null}else{&(*input)},mesh,if(packed==null){null}else{&!(*packed)},0,total,2,variant,b);
  if(packed!=null){out.range_span(begin,packed_offset-begin,0);};
  variants(if(input==null){null}else{&(*input)},mesh,packed,variant+1,total);
 };
};
unit(*mesh_source.Product,*!SuitMesh,i32,i32,i32) groups=fn(input,mesh,g,total,first){
 if(g<total&&!failed){
  if(source_info(if(input==null){null}else{&(*input)},g,0)==first){
   if(generation==2147483647){failed=true;}else{
    generation=generation+1;
    rows(if(input==null){null}else{&(*input)},&!(*mesh),g,0,group_vertices(if(input==null){null}else{&(*input)},g));
    variant_required=variant_required||source_info(if(input==null){null}else{&(*input)},g,1)!=0;
    if(first!=2){near_count=element_count;};
    if(first==0){close_count=element_count;};
   };
  };
  groups(if(input==null){null}else{&(*input)},&!(*mesh),g+1,total,first);
 };
};
i64(*mesh_source.Product,i32,i32) input_size=fn(input,group,total){
 if(group>=total){0}else{core.int_extend<i64>(group_vertices(if(input==null){null}else{&(*input)},group))+input_size(if(input==null){null}else{&(*input)},group+1,total)}
};
# OWNERSHIP: GPU transport consumes only the exact typed owner extents while they are still live.
unit() gpu_elements=fn{
 gpu.execute(9,0,0.0,0.0,0.0,0.0);
 gpu.execute(24,1,34963.0,0.0,0.0,0.0);
};
unit(*SuitMesh) gpu_transfer=fn(mesh){
 gpu.execute(24,2,34962.0,0.0,0.0,0.0);
 unsafe{gpu.buffer_bytes_span(34962,core.pointer_cast<*?u8>(&?(*mesh).vertices[0]),vertex_count*40,35044);};
 gpu.execute(24,3,34962.0,0.0,0.0,0.0);
 unsafe{gpu.buffer_bytes_span(34962,core.pointer_cast<*?u8>(&?(*mesh).joints[0]),vertex_count,35044);};
};
i32(*mesh_source.Product,*!SuitMesh,i32,i32) pack_rows=fn(input,mesh,total,upload){
 report_indices=upload==0;
 vertex_count=0;element_count=0;near_count=0;close_count=0;failed=false;variant_required=false;packed_offset=0;
 groups(if(input==null){null}else{&(*input)},&!(*mesh),0,total,0);groups(if(input==null){null}else{&(*input)},&!(*mesh),0,total,1);groups(if(input==null){null}else{&(*input)},&!(*mesh),0,total,2);
 if(failed){0}else{if(variant_required){
  variants(if(input==null){null}else{&(*input)},&(*mesh),null,0,total);
  u64 extent=core.int_extend<u64>(if(packed_offset==0){1}else{packed_offset});
  u16[extent] elements;
  Variants packed={.elements=elements;};
  packed_offset=0;
  variants(if(input==null){null}else{&(*input)},&(*mesh),&!packed,0,total);
  if(upload!=0){gpu_elements();unsafe{gpu.buffer_bytes_span(34963,core.pointer_cast<*?u8>(&?packed.elements[0]),packed_offset*2,35044);};gpu_transfer(&(*mesh));}
  else{unsafe{out.packed_elements(core.pointer_cast<*?u8>(&?packed.elements[0]),packed_offset);};};
  out.counts(element_count,near_count,close_count,packed_offset);
  1
 }else{
  if(upload!=0){gpu_elements();unsafe{gpu.buffer_bytes_span(34963,core.pointer_cast<*?u8>(&?(*mesh).original[0]),element_count*2,35044);};gpu_transfer(&(*mesh));}
  else{unsafe{out.packed_elements(core.pointer_cast<*?u8>(&?(*mesh).original[0]),element_count);};};
  out.counts(element_count,near_count,close_count,-1);
  1
 }}
};
i32(*mesh_source.Product,i32,i32) pack=fn(input,total,upload){
 i64 count=input_size(if(input==null){null}else{&(*input)},0,total);
 # OWNERSHIP: Every packed variant is a subset of these input elements. Four variants share a single signed offset ABI.
 if(count<0||count>536870911){0}else{
  i64 source_count=if(count==0){1}else{count};
  i64 vertex_capacity=if(count==0){1}else{if(count>65536){65536}else{count}};
  u64 source_extent=core.bitcast<u64>(source_count);
  u64 capacity=core.bitcast<u64>(vertex_capacity);
  u64 vertex_extent=capacity*10;
  u16[source_extent] original;
  f32[vertex_extent] vertices;
  u8[capacity] joints;
  SuitMesh scratch={.original=original;.vertices=vertices;.joints=joints;};
  i32 status=pack_rows(if(input==null){null}else{&(*input)},&!scratch,total,upload);
  if(status!=0&&upload==0){
   unsafe{out.vertices(core.pointer_cast<*?u8>(&?scratch.vertices[0]),vertex_count*10,core.pointer_cast<*?u8>(&?scratch.joints[0]),vertex_count);};
  };
  status
 }
};
%%end

%%start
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
i32(i32) group_vertices=fn(group){out.info(group,2)/6};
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
*?u8 original_elements=null;
*?u8 final_elements=null;
*?u8 vertex_buffer=null;
*?u8 joint_buffer=null;
unit(i32,f64) store_vertex_lane=fn(ordinal,value){
 *?f32 cells=unsafe{core.pointer_cast<*?f32>(vertex_buffer)};
 *!f32 slot=unsafe{core.pointer_cast<*!f32>(core.offset<f32>(cells,core.int_extend<i64>(ordinal)))};
 *slot=core.float_trunc<f32>(value);
};
unit(i32,i32,Key) store_vertex=fn(g,index,k){
 i32 j=index*10;
 store_vertex_lane(j,value(k.a));store_vertex_lane(j+1,value(k.b));store_vertex_lane(j+2,value(k.c));
 store_vertex_lane(j+3,value(k.d));store_vertex_lane(j+4,value(k.e));store_vertex_lane(j+5,value(k.f));
 store_vertex_lane(j+6,out.material(g,0));store_vertex_lane(j+7,out.material(g,1));
 store_vertex_lane(j+8,out.material(g,2));store_vertex_lane(j+9,out.material(g,3));
 *!u8 joint=unsafe{core.pointer_cast<*!u8>(core.offset<u8>(joint_buffer,core.int_extend<i64>(index)))};
 *joint=core.int_trunc<u8>(out.info(g,3));
};
unit(*?u8,i32,i32) store_element=fn(address,ordinal,value){
 *?u16 cells=unsafe{core.pointer_cast<*?u16>(address)};
 *!u16 slot=unsafe{core.pointer_cast<*!u16>(core.offset<u16>(cells,core.int_extend<i64>(ordinal)))};
 *slot=core.int_trunc<u16>(value);
};
unit(i32,i32,i32) copy_elements=fn(source,destination,count){
 if(count>1){
  i32 half=count/2;
  copy_elements(source,destination,half);copy_elements(source+half,destination+half,count-half);
 }else{if(count==1){
  *?u16 cells=unsafe{core.pointer_cast<*?u16>(original_elements)};
  u16 value=unsafe{core.load<u16>(core.offset<u16>(cells,core.int_extend<i64>(source)))};
  store_element(final_elements,destination,core.int_extend<i32>(value));
 };};
};
i32(f64) quantize=fn(x){
 f64 q=x*100000.0;
 i32 base=core.float_to_sint_trunc<i32>(q);
 f64 fraction=q-core.sint_to_float<f64>(base);
 if(fraction>=0.5){base+1}else{if(fraction< -0.5){base-1}else{base}}
};
f64(i32) value=fn(q){core.sint_to_float<f64>(q)/100000.0};
Key(i32,i32) key=fn(g,i){
 Key k={.a=quantize(out.lane(g,i*6+0));.b=quantize(out.lane(g,i*6+1));.c=quantize(out.lane(g,i*6+2));.d=quantize(out.lane(g,i*6+3));.e=quantize(out.lane(g,i*6+4));.f=quantize(out.lane(g,i*6+5));};k
};
bool(Key,Key) same=fn(a,b){a.a==b.a&&a.b==b.b&&a.c==b.c&&a.d==b.d&&a.e==b.e&&a.f==b.f};
i64(i32,i64) hash_word=fn(x,h){((h^(core.int_extend<i64>(x)&4294967295))*16777619)&4294967295};
i32(Key) bin=fn(k){core.int_trunc<i32>(hash_word(k.f,hash_word(k.e,hash_word(k.d,hash_word(k.c,hash_word(k.b,hash_word(k.a,2166136261))))))&131071)};
i32(i32,i32,i32,Key) find=fn(g,row,at,k){
 u64 p=core.int_extend<u64>(at/4096);
 u64 q=core.int_extend<u64>(at/256%16);
 u64 r=core.int_extend<u64>(at/16%16);
 u64 s=core.int_extend<u64>(at%16);
 if(epoch[p][q][r][s]!=generation){
  if(vertex_count>65535){-1}else{
   i32 index=vertex_count;vertex_count=vertex_count+1;
   epoch[p][q][r][s]=generation;occupy[p][q][r][s]=row;lookup[p][q][r][s]=index;
   store_vertex(g,index,k);
   index
  }
 }else{if(same(key(g,occupy[p][q][r][s]),k)){lookup[p][q][r][s]}else{find(g,row,(at+1)&131071,k)}}
};
unit(i32,i32,i32) rows=fn(g,i,n){
 if(i<n&&!failed){
  Key k=key(g,i);i32 index=find(g,i,bin(k),k);
  if(index<0){failed=true;}else{out.index(index);store_element(original_elements,element_count,index);element_count=element_count+1;rows(g,i+1,n);};
 };
};
bool(i32,i32,i32) includes=fn(first,detail,variant){
 i32 want=if(variant>=2){2}else{1};
 (detail==0||detail==want)&&(if(variant%2==1){first!=0}else{first!=2})
};
i32(i32,i32,i32,i32,i32) variant_groups=fn(g,total,first,variant,source){
 if(g>=total){source}else{
  if(out.info(g,0)!=first){variant_groups(g+1,total,first,variant,source)}else{
   i32 count=group_vertices(g);
   if(includes(first,out.info(g,1),variant)){
    if(final_elements!=null){copy_elements(source,packed_offset,count);};
    packed_offset=packed_offset+count;
   };
   variant_groups(g+1,total,first,variant,source+count)
  }
 }
};
unit(i32,i32) variants=fn(variant,total){
 if(variant<4){
  i32 begin=packed_offset;
  i32 a=variant_groups(0,total,0,variant,0);
  i32 b=variant_groups(0,total,1,variant,a);
  variant_groups(0,total,2,variant,b);
  if(final_elements!=null){out.range_span(begin,packed_offset-begin,0);};
  variants(variant+1,total);
 };
};
unit(i32,i32,i32) groups=fn(g,total,first){
 if(g<total&&!failed){
  if(out.info(g,0)==first){
   if(generation==2147483647){failed=true;}else{
    generation=generation+1;
    rows(g,0,group_vertices(g));
    variant_required=variant_required||out.info(g,1)!=0;
    if(first!=2){near_count=element_count;};
    if(first==0){close_count=element_count;};
   };
  };
  groups(g+1,total,first);
 };
};
i64(i32,i32) input_size=fn(group,total){
 if(group>=total){0}else{core.int_extend<i64>(group_vertices(group))+input_size(group+1,total)}
};
i32(i32) pack_rows=fn(total){
 vertex_count=0;element_count=0;near_count=0;close_count=0;failed=false;variant_required=false;packed_offset=0;
 groups(0,total,0);groups(0,total,1);groups(0,total,2);
 if(failed){0}else{if(variant_required){
  variants(0,total);
  u64 bytes=core.int_extend<u64>(packed_offset)*2;
  final_elements=unsafe{core.alloc(if(bytes==0){2}else{bytes},2)};
  if(final_elements==null){0}else{
   packed_offset=0;
   variants(0,total);
   unsafe{out.packed_elements(final_elements,packed_offset);core.free(final_elements);};
   final_elements=null;
   out.counts(element_count,near_count,close_count,packed_offset);
   1
  }
 }else{
  unsafe{out.packed_elements(original_elements,element_count);};
  out.counts(element_count,near_count,close_count,-1);
  1
 }}
};
i32(i32) pack=fn(total){
 i64 count=input_size(0,total);
 # OWNERSHIP: Every packed variant is a subset of these input elements. Four variants share a single signed offset ABI.
 if(count<0||count>536870911){0}else{
  u64 bytes=core.int_extend<u64>(count)*2;
  original_elements=unsafe{core.alloc(if(bytes==0){2}else{bytes},2)};
  if(original_elements==null){0}else{
   i64 capacity=if(count==0){1}else{if(count>65536){65536}else{count}};
   vertex_buffer=unsafe{core.alloc(core.int_extend<u64>(capacity)*40,4)};
   joint_buffer=unsafe{core.alloc(core.int_extend<u64>(capacity),1)};
   i32 status=if(vertex_buffer==null||joint_buffer==null){0}else{pack_rows(total)};
   if(status!=0){unsafe{out.vertices(vertex_buffer,vertex_count*10,joint_buffer,vertex_count);};};
   unsafe{core.free(original_elements);};
   if(vertex_buffer!=null){unsafe{core.free(vertex_buffer);};};
   if(joint_buffer!=null){unsafe{core.free(joint_buffer);};};
   original_elements=null;vertex_buffer=null;joint_buffer=null;
   status
  }
 }
};
%%end

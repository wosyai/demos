%%start
out=extern wasm "apollo_batch_view" {
 i32(i32,i32) info;
 f64(i32,i32) lane;
 unit(i32,i32,f64,f64,f64,f64,f64,f64) vertex;
 unit(i32) index;
 unit(i32,i32,i32) copy_span;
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
   out.vertex(g,index,value(k.a),value(k.b),value(k.c),value(k.d),value(k.e),value(k.f));
   index
  }
 }else{if(same(key(g,occupy[p][q][r][s]),k)){lookup[p][q][r][s]}else{find(g,row,(at+1)&131071,k)}}
};
unit(i32,i32,i32) rows=fn(g,i,n){
 if(i<n&&!failed){
  Key k=key(g,i);i32 index=find(g,i,bin(k),k);
  if(index<0){failed=true;}else{out.index(index);element_count=element_count+1;rows(g,i+1,n);};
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
    out.copy_span(source,count,packed_offset);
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
  out.range_span(begin,packed_offset-begin,0);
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
i32(i32) pack=fn(total){
 vertex_count=0;element_count=0;near_count=0;close_count=0;failed=false;variant_required=false;packed_offset=0;
 groups(0,total,0);groups(0,total,1);groups(0,total,2);
 if(failed){0}else{
  if(variant_required){variants(0,total);};
  out.counts(element_count,near_count,close_count,if(variant_required){packed_offset}else{-1});
  1
 }
};
%%end

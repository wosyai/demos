%%start
scene=extern wasm "ship_scene" {f32(i32,i32,i32) network_shape; i32(i32) scenery_motion;};
io=extern wasm "ship_io" {
 unsafe unit(i32,*?u8,i32) asset_section;
 unsafe unit(i32,*?u8,i32) assembly_section;
 unsafe unit(*?u8,i32,*?u8,i32) mesh;
 unit(i32,i32) select_range;
 i32(i32) static_index;
 f64(i32) static_word;
};
f32[16] tabled0=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f32[16][16] tabled83=[tabled0,tabled0,tabled0,tabled0,tabled0,tabled0,tabled0,tabled0,tabled0,tabled0,tabled0,tabled0,tabled0,tabled0,tabled0,tabled0];
f32[16][16][16] tabled235=[tabled83,tabled83,tabled83,tabled83,tabled83,tabled83,tabled83,tabled83,tabled83,tabled83,tabled83,tabled83,tabled83,tabled83,tabled83,tabled83];
f32[16][16][16][1] tabled408=[tabled235];
f32(i32) get_table=fn(i){tabled408[core.int_extend<u64>(i/4096)][core.int_extend<u64>((i/256)%16)][core.int_extend<u64>((i/16)%16)][core.int_extend<u64>(i%16)]};
f32[16] assetvd0=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f32[16][16] assetvd84=[assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0,assetvd0];
f32[16][16][16] assetvd253=[assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84,assetvd84];
f32[16][16][16][13] assetvd443=[assetvd253,assetvd253,assetvd253,assetvd253,assetvd253,assetvd253,assetvd253,assetvd253,assetvd253,assetvd253,assetvd253,assetvd253,assetvd253];
f32(i32) get_assetv=fn(i){assetvd443[core.int_extend<u64>(i/4096)][core.int_extend<u64>((i/256)%16)][core.int_extend<u64>((i/16)%16)][core.int_extend<u64>(i%16)]};
u16[16] assetid0=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
u16[16][16] assetid52=[assetid0,assetid0,assetid0,assetid0,assetid0,assetid0,assetid0,assetid0,assetid0,assetid0,assetid0,assetid0,assetid0,assetid0,assetid0,assetid0];
u16[16][16][16] assetid221=[assetid52,assetid52,assetid52,assetid52,assetid52,assetid52,assetid52,assetid52,assetid52,assetid52,assetid52,assetid52,assetid52,assetid52,assetid52,assetid52];
u16[16][16][16][3] assetid411=[assetid221,assetid221,assetid221];
u16(i32) get_asseti=fn(i){assetid411[core.int_extend<u64>(i/4096)][core.int_extend<u64>((i/256)%16)][core.int_extend<u64>((i/16)%16)][core.int_extend<u64>(i%16)]};
f64[16] boundsd0=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f64[16][16] boundsd84=[boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0,boundsd0];
f64[16][16][16] boundsd253=[boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84,boundsd84];
f64[16][16][16][1] boundsd443=[boundsd253];
f64(i32) get_bounds=fn(i){boundsd443[core.int_extend<u64>(i/4096)][core.int_extend<u64>((i/256)%16)][core.int_extend<u64>((i/16)%16)][core.int_extend<u64>(i%16)]};
f32[16] basevd0=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f32[16][16] basevd83=[basevd0,basevd0,basevd0,basevd0,basevd0,basevd0,basevd0,basevd0,basevd0,basevd0,basevd0,basevd0,basevd0,basevd0,basevd0,basevd0];
f32[16][16][16] basevd235=[basevd83,basevd83,basevd83,basevd83,basevd83,basevd83,basevd83,basevd83,basevd83,basevd83,basevd83,basevd83,basevd83,basevd83,basevd83,basevd83];
f32[16][16][16][4] basevd408=[basevd235,basevd235,basevd235,basevd235];
f32(i32) get_basev=fn(i){basevd408[core.int_extend<u64>(i/4096)][core.int_extend<u64>((i/256)%16)][core.int_extend<u64>((i/16)%16)][core.int_extend<u64>(i%16)]};
u16[16] baseid0=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
u16[16][16] baseid51=[baseid0,baseid0,baseid0,baseid0,baseid0,baseid0,baseid0,baseid0,baseid0,baseid0,baseid0,baseid0,baseid0,baseid0,baseid0,baseid0];
u16[16][16][16] baseid203=[baseid51,baseid51,baseid51,baseid51,baseid51,baseid51,baseid51,baseid51,baseid51,baseid51,baseid51,baseid51,baseid51,baseid51,baseid51,baseid51];
u16[16][16][16][1] baseid376=[baseid203];
u16(i32) get_basei=fn(i){baseid376[core.int_extend<u64>(i/4096)][core.int_extend<u64>((i/256)%16)][core.int_extend<u64>((i/16)%16)][core.int_extend<u64>(i%16)]};
f32[16] outvd0=[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0];
f32[16][16] outvd82=[outvd0,outvd0,outvd0,outvd0,outvd0,outvd0,outvd0,outvd0,outvd0,outvd0,outvd0,outvd0,outvd0,outvd0,outvd0,outvd0];
f32[16][16][16] outvd217=[outvd82,outvd82,outvd82,outvd82,outvd82,outvd82,outvd82,outvd82,outvd82,outvd82,outvd82,outvd82,outvd82,outvd82,outvd82,outvd82];
f32[16][16][16][17] outvd373=[outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217,outvd217];
f32(i32) get_outv=fn(i){outvd373[core.int_extend<u64>(i/4096)][core.int_extend<u64>((i/256)%16)][core.int_extend<u64>((i/16)%16)][core.int_extend<u64>(i%16)]};
unit(i32,f32) put_outv=fn(i,x){outvd373[core.int_extend<u64>(i/4096)][core.int_extend<u64>((i/256)%16)][core.int_extend<u64>((i/16)%16)][core.int_extend<u64>(i%16)]=x;};
u16[16] outid0=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
u16[16][16] outid50=[outid0,outid0,outid0,outid0,outid0,outid0,outid0,outid0,outid0,outid0,outid0,outid0,outid0,outid0,outid0,outid0];
u16[16][16][16] outid185=[outid50,outid50,outid50,outid50,outid50,outid50,outid50,outid50,outid50,outid50,outid50,outid50,outid50,outid50,outid50,outid50];
u16[16][16][16][3] outid341=[outid185,outid185,outid185];
u16(i32) get_outi=fn(i){outid341[core.int_extend<u64>(i/4096)][core.int_extend<u64>((i/256)%16)][core.int_extend<u64>((i/16)%16)][core.int_extend<u64>(i%16)]};
unit(i32,u16) put_outi=fn(i,x){outid341[core.int_extend<u64>(i/4096)][core.int_extend<u64>((i/256)%16)][core.int_extend<u64>((i/16)%16)][core.int_extend<u64>(i%16)]=x;};
i32(i32) load_static_asset=fn(total){
 i32 table_bytes=1848;i32 vertex_bytes=212608;i32 element_bytes=19788;i32 bounds_bytes=2016;
 if(total!=table_bytes+vertex_bytes+element_bytes+bounds_bytes){0}else{
  unsafe {
   io.asset_section(0,core.pointer_cast<*?u8>(&?tabled408[0][0][0][0]),table_bytes);
   io.asset_section(table_bytes,core.pointer_cast<*?u8>(&?assetvd443[0][0][0][0]),vertex_bytes);
   io.asset_section(table_bytes+vertex_bytes,core.pointer_cast<*?u8>(&?assetid411[0][0][0][0]),element_bytes);
   io.asset_section(table_bytes+vertex_bytes+element_bytes,core.pointer_cast<*?u8>(&?boundsd443[0][0][0][0]),bounds_bytes);
  };1
 }
};
i32(i32,i32) load_assembly=fn(vertices_bytes,indices_bytes){
 if(vertices_bytes<0||vertices_bytes>65536||indices_bytes<0||indices_bytes>8192){0}else{
  unsafe {
   io.assembly_section(0,core.pointer_cast<*?u8>(&?basevd408[0][0][0][0]),vertices_bytes);
   io.assembly_section(1,core.pointer_cast<*?u8>(&?baseid376[0][0][0][0]),indices_bytes);
  };1
 }
};
i32 cursor_v=0;i32 cursor_i=0;i32 base_at=0;i32 base_words=0;i32 base_indices=0;bool valid=true;
f64 lo_x=0.0;f64 lo_y=0.0;f64 lo_z=0.0;f64 hi_x=0.0;f64 hi_y=0.0;f64 hi_z=0.0;
f64(f64,f64) min=fn(a,b){if(a<b){a}else{b}};
f64(f64,f64) max=fn(a,b){if(a>b){a}else{b}};
unit(f64,f64,f64) bound=fn(x,y,z){
 lo_x=min(lo_x,x);lo_y=min(lo_y,y);lo_z=min(lo_z,z);hi_x=max(hi_x,x);hi_y=max(hi_y,y);hi_z=max(hi_z,z);
};
bool(i32,i32,i32,i32) part_matches=fn(site,row,record,lane){
 if(lane>=7){true}else{
  if(scene.network_shape(site,row,lane)!=get_table(record*11+lane)){false}
  else{part_matches(site,row,record,lane+1)}
 }
};
i32(i32,i32,i32) lookup=fn(site,row,i){
 if(i>=42){-1}else{if(part_matches(site,row,i,0)){i}else{lookup(site,row,i+1)}}
};
unit(i32,i32,i32) vertex=fn(mode,from,lane){
 if(lane<8){
  f32 v=if(mode==1){get_assetv(from*8+lane)}else{get_basev(from*8+lane)};
  if(!(v>= -100000.0&&v<=100000.0)){valid=false;}
  else{put_outv(cursor_v*8+lane,v);vertex(mode,from,lane+1);};
 };
};
unit(i32,i32) copy_authored_v=fn(from,left){
 if(left>0&&valid){
  if(cursor_v>=8500){valid=false;}
  else{
   vertex(1,from,0);cursor_v=cursor_v+1;copy_authored_v(from+1,left-1);
  };
 };
};
unit(i32,i32,i32,i32) copy_authored_i=fn(from,left,first,nv){
 if(left>0&&valid){
  i32 local=core.int_extend<i32>(get_asseti(from));
  if(cursor_i>=9900||local>=nv){valid=false;}
  else{put_outi(cursor_i,core.int_trunc<u16>(first+local));
   cursor_i=cursor_i+1;copy_authored_i(from+1,left-1,first,nv);
  };
 };
};
unit(i32) copy_control=fn(left){
 if(left>0&&valid){
  if(cursor_v>=8500||cursor_i>=9900||base_at>=base_indices){valid=false;}
  else{
   i32 i=core.int_extend<i32>(get_basei(base_at));
   if(i*8+7>=base_words){valid=false;}
   else{bound(core.float_extend<f64>(get_basev(i*8)),core.float_extend<f64>(get_basev(i*8+1)),core.float_extend<f64>(get_basev(i*8+2)));vertex(0,i,0);
    put_outi(cursor_i,core.int_trunc<u16>(cursor_v));
    cursor_v=cursor_v+1;cursor_i=cursor_i+1;base_at=base_at+1;copy_control(left-1);
   };
  };
 };
};
i32(f32,f32) counter=fn(value,limit){if(value>=0.0&&value<=limit){core.float_to_sint_trunc<i32>(value)}else{-1}};
unit(i32) copy_record=fn(record){
 i32 j=record*11;
 i32 fv=counter(get_table(j+7),6644.0);i32 nv=counter(get_table(j+8),6644.0);
 i32 fi=counter(get_table(j+9),9894.0);i32 ni=counter(get_table(j+10),9894.0);
 if(fv<0||nv<0||fi<0||ni<0||fv+nv>6644||fi+ni>9894||ni%3!=0){valid=false;}
 else{i32 first=cursor_v; i32 b=record*6;
  bound(get_bounds(b),get_bounds(b+1),get_bounds(b+2));bound(get_bounds(b+3),get_bounds(b+4),get_bounds(b+5));
  copy_authored_v(fv,nv);copy_authored_i(fi,ni,first,nv);base_at=base_at+36;};
};
unit(i32,i32,i32) rows=fn(site,row,total){
 if(row<total&&valid){
  if(scene.network_shape(site,row,0)!=0.0){
   i32 record=lookup(site,row,0);
   if(record<0){copy_control(36);}else{copy_record(record);};
  };
  rows(site,row+1,total);
 };
};
struct copy MeshRange {i32 start;i32 count;f64 lx;f64 ly;f64 lz;f64 hx;f64 hy;f64 hz;}
MeshRange no_range={.start=0;.count=0;.lx=0.0;.ly=0.0;.lz=0.0;.hx=0.0;.hy=0.0;.hz=0.0;};
MeshRange[3] pending_ranges=[no_range,no_range,no_range];
MeshRange[3] ready_ranges=[no_range,no_range,no_range];
bool ranges_valid=false;
unit(i32) sites=fn(site){
 if(site<=3&&valid){
  lo_x=100000.0;lo_y=100000.0;lo_z=100000.0;hi_x= -100000.0;hi_y= -100000.0;hi_z= -100000.0;
  i32 first=cursor_i;rows(site,0,counter(scene.network_shape(site,-1,0),256.0));
  u64 lane=core.int_extend<u64>(site-1);
  pending_ranges[lane]={.start=first;.count=cursor_i-first;
   .lx=lo_x;.ly=lo_y;.lz=lo_z;.hx=hi_x;.hy=hi_y;.hz=hi_z;};
  sites(site+1);
 };
};
i32(i32,i32) assemble=fn(vwords,icount){
 if(vwords<0||vwords>16384||icount<0||icount>4096||vwords%8!=0||icount%3!=0){0}else{
  cursor_v=0;cursor_i=0;base_at=0;base_words=vwords;base_indices=icount;valid=true;sites(1);
  if(!valid||base_at!=icount){0}else{
   ready_ranges=pending_ranges;ranges_valid=true;
   unsafe{io.mesh(core.pointer_cast<*?u8>(&?outvd373[0][0][0][0]),cursor_v*8,core.pointer_cast<*?u8>(&?outid341[0][0][0][0]),cursor_i);};
   1
  }
 }
};
struct copy View {f64 x;f64 y;f64 z;f64 a;f64 b;f64 c;f64 d;f64 ox;f64 oy;f64 r;f64 s;}
struct copy Bounds {f64 lx;f64 ly;f64 lz;f64 hx;f64 hy;f64 hz;}
i32(View,Bounds,i32,i32) clip=fn(v,b,i,mask){
 if(i>=8){if(mask==0){1}else{0}}else{
  f64 dx=if((i&1)==0){b.lx-v.x}else{b.hx-v.x};
  f64 dy=if((i&2)==0){b.ly-v.y}else{b.hy-v.y};
  f64 dz=if((i&4)==0){b.lz-v.z}else{b.hz-v.z};
  f64 qx=v.a*dx+v.b*dz;f64 qz= -v.b*dx+v.a*dz;f64 h=v.c*dy+v.d*qz;
  f64 px=(v.r*qx+v.s*h)*v.ox;f64 py=(-v.s*qx+v.r*h)*v.oy;f64 depth=v.d*dy-v.c*qz;
  i32 here=if(depth<=0.0){1}else{0};
  if(px< -depth){here=here|2;};if(px>depth){here=here|4;};
  if(py< -depth){here=here|8;};if(py>depth){here=here|16;};
  clip(v,b,i+1,mask&here)
 }
};
i32(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) visible=fn(x,y,z,a,b,c,d,ox,oy,r,s,lx,ly,lz,hx,hy,hz){
 clip({.x=x;.y=y;.z=z;.a=a;.b=b;.c=c;.d=d;.ox=ox;.oy=oy;.r=r;.s=s;},{.lx=lx;.ly=ly;.lz=lz;.hx=hx;.hy=hy;.hz=hz;},0,31)
};

Bounds hull={.lx=0.0;.ly=0.0;.lz=0.0;.hx=0.0;.hy=0.0;.hz=0.0;};
Bounds room_bounds={.lx=0.0;.ly=0.0;.lz=0.0;.hx=0.0;.hy=0.0;.hz=0.0;};
Bounds captured={.lx=0.0;.ly=0.0;.lz=0.0;.hx=0.0;.hy=0.0;.hz=0.0;};
bool hull_ready=false;bool room_ready=false;
Bounds[6] room_regions=[room_bounds,room_bounds,room_bounds,room_bounds,room_bounds,room_bounds];
bool[6] room_present=[false,false,false,false,false,false];
i32[5] room_starts=[0,0,0,0,0];i32[5] room_sizes=[0,0,0,0,0];i32[5] room_bases=[0,0,0,0,0];
i32 room_words=0;i32 room_indices=0;i32 room_static_end=0;
bool(f64) finite=fn(v){v>= -3.402823466385289e38&&v<=3.402823466385289e38};
bool(i32,i32,i32) indexed_extent=fn(start,end,words){
 if(start==end){true}else{
  if(end-start==1){
   i32 index=io.static_index(start);
   if(index<0||index>=words/8){false}else{
    i32 lane=index*8;
    f64 x=io.static_word(lane);f64 y=io.static_word(lane+1);f64 z=io.static_word(lane+2);
    if(!finite(x)||!finite(y)||!finite(z)){false}else{
     if(start==0){captured={.lx=x;.ly=y;.lz=z;.hx=x;.hy=y;.hz=z;};}else{
      captured={.lx=min(captured.lx,x);.ly=min(captured.ly,y);.lz=min(captured.lz,z);
            .hx=max(captured.hx,x);.hy=max(captured.hy,y);.hz=max(captured.hz,z);};
     };
     true
    }
   }
  }else{
   i32 mid=start+(end-start)/2;
   indexed_extent(start,mid,words)&&indexed_extent(mid,end,words)
  }
 }
};
bool(i32,i32) capture_extent=fn(words,indices){
 bool ready=words>0&&words%8==0&&indices>0&&indices%3==0&&indexed_extent(0,indices,words);
 if(ready){
  captured={.lx=captured.lx-1.0;.ly=captured.ly-1.0;.lz=captured.lz-1.0;
            .hx=captured.hx+1.0;.hy=captured.hy+1.0;.hz=captured.hz+1.0;};
 };
 ready
};
i32(i32,i32) capture_hull=fn(words,indices){
 hull_ready=capture_extent(words,indices);
 if(hull_ready){hull=captured;1}else{0}
};
Bounds(Bounds,Bounds) unite=fn(a,b){
 {.lx=min(a.lx,b.lx);.ly=min(a.ly,b.ly);.lz=min(a.lz,b.lz);.hx=max(a.hx,b.hx);.hy=max(a.hy,b.hy);.hz=max(a.hz,b.hz);}
};
Bounds(Bounds) padded=fn(a){
 {.lx=a.lx-1.0;.ly=a.ly-1.0;.lz=a.lz-1.0;.hx=a.hx+1.0;.hy=a.hy+1.0;.hz=a.hz+1.0;}
};
bool(i32,i32,i32) layout_room=fn(id,last_element,last_vertex){
 if(id==5){last_vertex<0||last_vertex==room_words/8}else{
  u64 lane=core.int_extend<u64>(id);
  i32 first=scene.scenery_motion(2*id);i32 count=scene.scenery_motion(2*id+1);i32 base=scene.scenery_motion(11+id);
  if(first<0||count<0||first%24!=0||count%24!=0||base<0){false}else{
   room_starts[lane]=first/8;room_sizes[lane]=count/8;room_bases[lane]=base;
   if(count==0){first==0&&base==0&&layout_room(id+1,last_element,last_vertex)}else{
    i32 n=count/8;i32 at=first/8;
    if(at<last_element||n>room_indices-at||base<last_vertex||n>room_words/8-base||(last_vertex>=0&&base!=last_vertex)){false}else{
     room_static_end=min_room_end(room_static_end,base);
     layout_room(id+1,at+n,base+n)
    }
   }
  }
 }
};
i32(i32,i32) min_room_end=fn(a,b){if(a<b){a}else{b}};
i32(i32,i32) region_of=fn(at,id){
 if(id==5){5}else{
  u64 i=core.int_extend<u64>(id);
  if(at>=room_starts[i]&&at-room_starts[i]<room_sizes[i]){id}else{region_of(at,id+1)}
 }
};
bool(i32,i32,i32,bool) read_room=fn(start,end,base,full){
 if(end-start==1){
  i32 slot=if(full){region_of(start,0)}else{base};
  u64 i=core.int_extend<u64>(slot);
  i32 offset=if(full||slot==5){0}else{room_bases[i]};
  i32 first=if(slot==5){0}else{room_bases[i]};
  i32 limit=if(slot==5){room_static_end}else{first+room_sizes[i]};
  i32 idx=io.static_index(start);
  if(idx<first||idx>=limit){false}else{
   i32 lane=(idx-offset)*8;
   f64 x=io.static_word(lane);f64 y=io.static_word(lane+1);f64 z=io.static_word(lane+2);
   if(!finite(x)||!finite(y)||!finite(z)){false}else{
    Bounds p={.lx=x;.ly=y;.lz=z;.hx=x;.hy=y;.hz=z;};
    room_regions[i]=if(room_present[i]){unite(room_regions[i],p)}else{p};room_present[i]=true;true
   }
  }
 }else{
  i32 mid=start+(end-start)/2;
  read_room(start,mid,base,full)&&read_room(mid,end,base,full)
 }
};
Bounds(i32,Bounds) collect_room=fn(i,a){
 if(i==5){a}else{
  u64 k=core.int_extend<u64>(i);
  collect_room(i+1,if(room_present[k]){unite(a,room_regions[k])}else{a})
 }
};
i32(i32,i32) capture_room=fn(words,indices){
 room_ready=false;
 room_words=words;room_indices=indices;room_static_end=words/8;
 room_present=[false,false,false,false,false,false];
 if(words>0&&words%8==0&&indices>0&&indices%3==0&&layout_room(0,0,-1)&&read_room(0,indices,0,true)&&room_present[5]){
  room_bounds=padded(collect_room(0,room_regions[5]));room_ready=true;1
 }else{0}
};
bool(i32,i32,i32) slice_indices=fn(start,end,limit){
 if(end-start==1){io.static_index(start)<limit}else{
  i32 mid=start+(end-start)/2;
  slice_indices(start,mid,limit)&&slice_indices(mid,end,limit)
 }
};
i32(i32,i32,i32,i32,i32) capture_room_slice=fn(slot,base,start,words,indices){
 if(!room_ready||slot<0||slot>=5){0}else{
  u64 i=core.int_extend<u64>(slot);
  room_ready=false;
  if(base==room_bases[i]&&start==room_starts[i]&&indices==room_sizes[i]&&indices>0&&words>0&&words%8==0&&words/8<=indices&&slice_indices(0,indices,base+words/8)){
   room_present[i]=false;
   if(read_room(0,indices,slot,false)){room_bounds=padded(collect_room(0,room_regions[5]));room_ready=true;1}else{0}
  }else{0}
 }
};
unit() invalidate_room=fn{room_ready=false;};
f64(i32,i32) mesh_range_value=fn(site,lane){
 if(!ranges_valid||site<0||site>=3){0.0}else{
  MeshRange row=ready_ranges[core.int_extend<u64>(site)];
  if(lane==0){core.sint_to_float<f64>(row.start)}
  else{if(lane==1){core.sint_to_float<f64>(row.count)}
  else{if(lane==2){row.lx}else{if(lane==3){row.ly}else{if(lane==4){row.lz}else{
   if(lane==5){row.hx}else{if(lane==6){row.hy}else{if(lane==7){row.hz}else{0.0}}}
  }}}}}
 }
};
unit(View,i32) choose_range=fn(v,at){
 if(at<3){
  MeshRange row=ready_ranges[core.int_extend<u64>(at)];
  Bounds b={.lx=row.lx;.ly=row.ly;.lz=row.lz;.hx=row.hx;.hy=row.hy;.hz=row.hz;};
  if(row.count>0&&clip(v,b,0,31)!=0){io.select_range(row.count,row.start);};
  choose_range(v,at+1);
 };
};
unit(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) collect_visible_ranges=
fn(x,y,z,a,b,c,d,ox,oy,r,s){
 if(ranges_valid){choose_range({.x=x;.y=y;.z=z;.a=a;.b=b;.c=c;.d=d;.ox=ox;.oy=oy;.r=r;.s=s;},0);};
};
i32(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) hull_visible=fn(x,y,z,a,b,c,d,ox,oy,r,s){
 if(!hull_ready){0}else{
  clip({.x=x;.y=y;.z=z;.a=a;.b=b;.c=c;.d=d;.ox=ox;.oy=oy;.r=r;.s=s;},hull,0,31)
 }
};

i32(i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) room_visible=fn(station,x,y,z,a,b,c,d,ox,oy,r,s){
 if(!room_ready){0}else{
  if(station==0||(x>=room_bounds.lx&&x<=room_bounds.hx&&y>=room_bounds.ly&&y<=room_bounds.hy&&z>=room_bounds.lz&&z<=room_bounds.hz)){1}else{
   clip({.x=x;.y=y;.z=z;.a=a;.b=b;.c=c;.d=d;.ox=ox;.oy=oy;.r=r;.s=s;},room_bounds,0,31)
  }
 }
};
i32[6] rack_records=[1,2,3,20,24,28];
i32(View,i32) rack_clip=fn(v,lane){
 if(lane>=6){0}else{
  i32 b=rack_records[core.int_extend<u64>(lane)]*6;
  Bounds limits={.lx=get_bounds(b);.ly=get_bounds(b+1);.lz=get_bounds(b+2);
   .hx=get_bounds(b+3);.hy=get_bounds(b+4);.hz=get_bounds(b+5);};
  if(clip(v,limits,0,31)!=0){1}else{rack_clip(v,lane+1)}
 }
};
i32(i32,i32,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) rack_redraw=
fn(exterior,phase_changed,x,y,z,a,b,c,d,ox,oy,r,s){
 if(exterior==0||phase_changed==0||!valid||cursor_v==0){0}else{
  rack_clip({.x=x;.y=y;.z=z;.a=a;.b=b;.c=c;.d=d;.ox=ox;.oy=oy;.r=r;.s=s;},0)
 }
};

%%end

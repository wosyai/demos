%%start
scene=extern wasm "ship_scene" {f32(i32,i32,i32) network_shape;};
io=extern wasm "ship_io" {
 unsafe unit(i32,*?u8,i32) storage;
 unsafe unit(*?u8,i32,*?u8,i32) mesh;
 unit(i32,i32,i32,f64,f64,f64,f64,f64,f64) range;
 i32(i32) hull_index;
 f64(i32) hull_word;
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
unit() expose=fn{unsafe {
io.storage(0,core.pointer_cast<*?u8>(&?tabled408[0][0][0][0]),1848);
io.storage(1,core.pointer_cast<*?u8>(&?assetvd443[0][0][0][0]),212608);
io.storage(2,core.pointer_cast<*?u8>(&?assetid411[0][0][0][0]),19788);
io.storage(3,core.pointer_cast<*?u8>(&?boundsd443[0][0][0][0]),2016);
io.storage(4,core.pointer_cast<*?u8>(&?basevd408[0][0][0][0]),65536);
io.storage(5,core.pointer_cast<*?u8>(&?baseid376[0][0][0][0]),8192);
};};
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
unit(i32) sites=fn(site){
 if(site<=3&&valid){
  lo_x=100000.0;lo_y=100000.0;lo_z=100000.0;hi_x= -100000.0;hi_y= -100000.0;hi_z= -100000.0;
  i32 first=cursor_i;rows(site,0,counter(scene.network_shape(site,-1,0),256.0));
  io.range(site,first,cursor_i-first,lo_x,lo_y,lo_z,hi_x,hi_y,hi_z);
  sites(site+1);
 };
};
i32(i32,i32) assemble=fn(vwords,icount){
 if(vwords<0||vwords>16384||icount<0||icount>4096||vwords%8!=0||icount%3!=0){0}else{
  cursor_v=0;cursor_i=0;base_at=0;base_words=vwords;base_indices=icount;valid=true;sites(1);
  if(!valid||base_at!=icount){0}else{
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

// Capture the indexed hull once, using exactly the packed data submitted to GL.
Bounds hull={.lx=0.0;.ly=0.0;.lz=0.0;.hx=0.0;.hy=0.0;.hz=0.0;};
bool hull_ready=false;
bool(f64) finite=fn(v){v>= -3.402823466385289e38&&v<=3.402823466385289e38};
bool(i32,i32,i32) hull_extent=fn(start,end,words){
 if(start==end){true}else{
  if(end-start==1){
   i32 index=io.hull_index(start);
   if(index<0||index>=words/8){false}else{
    i32 lane=index*8;
    f64 x=io.hull_word(lane);f64 y=io.hull_word(lane+1);f64 z=io.hull_word(lane+2);
    if(!finite(x)||!finite(y)||!finite(z)){false}else{
     if(start==0){hull={.lx=x;.ly=y;.lz=z;.hx=x;.hy=y;.hz=z;};}else{
      hull={.lx=min(hull.lx,x);.ly=min(hull.ly,y);.lz=min(hull.lz,z);
            .hx=max(hull.hx,x);.hy=max(hull.hy,y);.hz=max(hull.hz,z);};
     };
     true
    }
   }
  }else{
   i32 mid=start+(end-start)/2;
   hull_extent(start,mid,words)&&hull_extent(mid,end,words)
  }
 }
};
bool(i32,i32) capture_hull=fn(words,indices){
 hull_ready=words>0&&words%8==0&&indices>0&&indices%3==0&&hull_extent(0,indices,words);
 if(hull_ready){
  // Keep the clip test conservative at the float32 raster boundary.
  hull={.lx=hull.lx-1.0;.ly=hull.ly-1.0;.lz=hull.lz-1.0;
        .hx=hull.hx+1.0;.hy=hull.hy+1.0;.hz=hull.hz+1.0;};
 };
 hull_ready
};
i32(f64,f64,f64,f64,f64,f64,f64,f64,f64,f64,f64) hull_visible=fn(x,y,z,a,b,c,d,ox,oy,r,s){
 if(!hull_ready){0}else{
  clip({.x=x;.y=y;.z=z;.a=a;.b=b;.c=c;.d=d;.ox=ox;.oy=oy;.r=r;.s=s;},hull,0,31)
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

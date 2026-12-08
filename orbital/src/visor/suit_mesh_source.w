%%start
struct copy Group {
 i32 bone;i32 material;i32 pass;i32 detail;f64[4] color;i32 extent;i32 begin;i32 written;
}
struct copy Shape {
 i32 group;i32 kind;i32 sides;i32 caps;i32 point_begin;i32 point_count;f64[7] bounds;
}
struct Tape {
 i32 phase;i32 shape_count;i32 group_count;i32 group_base;i32 point_count;i32 open_shape;
 i32[] groups; f64[] colors; i32[] headers; f64[] bounds; f64[] points; f64[4][11] palette;
}
struct Product {
 i32[] groups; f64[] colors; i32[] headers; f64[] bounds; f64[] rows; f64[] points; i32 vertex;
}
u64(i32) at=fn(i){core.int_extend<u64>(i)};
u64(i32) group_fields=fn(i){at(i)*7};
u64(i32) group_pigments=fn(i){at(i)*4};
u64(i32) shape_fields=fn(i){at(i)*6};
u64(i32) shape_bounds=fn(i){at(i)*7};
unit(*!Tape) section=fn(t){if(t!=null){(*t).group_base=(*t).group_count;};};
i32(*!Tape,i32,i32,i32,i32,i32) group_add=fn(t,i,j,m,f,d){
 u64 row=group_fields(i);
 if(i>=(*t).group_count){
  u64 color=group_pigments(i);u64 material=at(m);
  (*t).groups[row]=j;(*t).groups[row+1]=m;(*t).groups[row+2]=f;(*t).groups[row+3]=d;
  (*t).groups[row+4]=0;(*t).groups[row+5]=0;(*t).groups[row+6]=0;
  (*t).colors[color]=(*t).palette[material][0];(*t).colors[color+1]=(*t).palette[material][1];
  (*t).colors[color+2]=(*t).palette[material][2];(*t).colors[color+3]=(*t).palette[material][3];
  (*t).group_count=i+1;i
 }else{
  if((*t).groups[row]==j&&(*t).groups[row+1]==m&&(*t).groups[row+2]==f&&(*t).groups[row+3]==d){i}
  else{group_add(&!(*t),i+1,j,m,f,d)}
 }
};
unit(*!Tape,i32,f64,f64,f64,f64) pigment=fn(t,m,r,g,b,a){
 if((*t).phase!=0){(*t).palette[at(m)]=[r,g,b,a];};
};
unit(*!Tape,i32,i32,i32,i32,i32,i32,f64[7]) add_recipe=fn(p,n,g,kind,sides,caps,points,bounds){
 u64 row=shape_fields(n);u64 b=shape_bounds(n);
 (*p).headers[row]=g;(*p).headers[row+1]=kind;(*p).headers[row+2]=sides;(*p).headers[row+3]=caps;
 (*p).headers[row+4]=points;(*p).headers[row+5]=0;
 (*p).bounds[b]=bounds[0];(*p).bounds[b+1]=bounds[1];(*p).bounds[b+2]=bounds[2];(*p).bounds[b+3]=bounds[3];
 (*p).bounds[b+4]=bounds[4];(*p).bounds[b+5]=bounds[5];(*p).bounds[b+6]=bounds[6];
};
unit(*!Tape,i32,i32,i32,i32,i32,i32,i32,f64[7]) record_shape=fn(t,j,m,f,d,kind,sides,caps,bounds){
 i32 n=(*t).shape_count;
 if((*t).phase!=0){
  i32 g=group_add(&!(*t),(*t).group_base,j,m,f,d);
  add_recipe(&!(*t),n,g,kind,sides,caps,(*t).point_count,bounds);(*t).open_shape=n;
 };
 (*t).shape_count=n+1;
};
unit(*!Tape,i32) extend_recipe=fn(p,i){
 u64 k=shape_fields(i)+5;(*p).headers[k]=(*p).headers[k]+1;
};
unit(*!Tape,f64,f64,f64,f64) record_point=fn(t,x,y,z,r){
 i32 n=(*t).point_count;
 if((*t).phase!=0){
  u64 i=at(n)*4;
  (*t).points[i]=x;(*t).points[i+1]=y;(*t).points[i+2]=z;(*t).points[i+3]=r;
  extend_recipe(&!(*t),(*t).open_shape);
 };
 (*t).point_count=n+1;
};
Shape(*Tape,i32) shape_at=fn(p,n){
 u64 r=shape_fields(n);u64 b=shape_bounds(n);
 Shape v={.group=(*p).headers[r];.kind=(*p).headers[r+1];.sides=(*p).headers[r+2];.caps=(*p).headers[r+3];
  .point_begin=(*p).headers[r+4];.point_count=(*p).headers[r+5];
  .bounds=[(*p).bounds[b],(*p).bounds[b+1],(*p).bounds[b+2],(*p).bounds[b+3],(*p).bounds[b+4],(*p).bounds[b+5],(*p).bounds[b+6]];};
 v
};
Shape(*Product,i32) product_shape_at=fn(p,n){
 u64 r=shape_fields(n);u64 b=shape_bounds(n);
 Shape v={.group=(*p).headers[r];.kind=(*p).headers[r+1];.sides=(*p).headers[r+2];.caps=(*p).headers[r+3];
  .point_begin=(*p).headers[r+4];.point_count=(*p).headers[r+5];
  .bounds=[(*p).bounds[b],(*p).bounds[b+1],(*p).bounds[b+2],(*p).bounds[b+3],(*p).bounds[b+4],(*p).bounds[b+5],(*p).bounds[b+6]];};
 v
};
i32(*Product,i32,i32) info=fn(p,group,lane){
 u64 g=group_fields(group);
 if(lane==0){(*p).groups[g+2]}else{if(lane==1){(*p).groups[g+3]}else{if(lane==2){(*p).groups[g+4]*6}else{(*p).groups[g]}}}
};
f64(*Product,i32,i32) row_lane=fn(p,group,lane){(*p).rows[at((*p).groups[group_fields(group)+5]*6+lane)]};
f64(*Product,i32,i32) palette_lane=fn(p,group,lane){(*p).colors[group_pigments(group)+at(lane)]};
f64(*Product,i32,i32,i32) tube_lane=fn(p,first,i,lane){(*p).points[at((first+i)*4+lane)]};
unit(*!Product,f64,f64,f64,f64,f64,f64) vertex=fn(p,x,y,z,nx,ny,nz){
 u64 i=at((*p).vertex)*6;
 (*p).rows[i]=x;(*p).rows[i+1]=y;(*p).rows[i+2]=z;
 (*p).rows[i+3]=nx;(*p).rows[i+4]=ny;(*p).rows[i+5]=nz;
 (*p).vertex=(*p).vertex+1;
};
%%end

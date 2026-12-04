%%start
struct ContactLink {
 *?u8 target;
}
*?u8 first_contact=null;
i32 free_contacts=0;
i32 touch_contacts=0;
*?u8(*?u8) following=fn(cell){unsafe{(*core.pointer_cast<*ContactLink>(cell)).target}};
unit(*?u8,*?u8) link=fn(cell,next){
 *!ContactLink field=unsafe{core.pointer_cast<*!ContactLink>(cell)};
 (*field).target=next;
};
i32(*?u8,i64) fact=fn(cell,offset){
 unsafe{core.load<i32>(core.pointer_cast<*?i32>(core.offset<u8>(cell,offset)))}
};
unit(*?u8,i64,i32) write=fn(cell,offset,value){
 *!i32 field=unsafe{core.pointer_cast<*!i32>(core.offset<u8>(cell,offset))};
 *field=value;
};
*?u8(*?u8,i32) locate=fn(cell,key){
 if(cell==null||fact(cell,4)==key){cell}else{locate(following(cell),key)}
};
i32(i32,i32) contains=fn(key,mask){
 *?u8 known=locate(first_contact,key);
 if(known!=null&&(fact(known,8)&mask)!=0){1}else{0}
};
unit(i32,i32) adjust=fn(mask,delta){
 if(mask==1){touch_contacts=touch_contacts+delta;}else{free_contacts=free_contacts+delta;};
};
i32(i32,i32) add=fn(key,mask){
 *?u8 known=locate(first_contact,key);
 if(known!=null){
  i32 old=fact(known,8);
  if((old&mask)==0){write(known,8,old|mask);adjust(mask,1);};
  1
 }else{
  *?u8 cell=unsafe{core.alloc(12,4)};
  if(cell==null){0}else{
   link(cell,first_contact);write(cell,4,key);write(cell,8,mask);
   first_contact=cell;adjust(mask,1);1
  }
 }
};
i32(*?u8,*?u8,i32,i32) detach=fn(prev,cell,key,mask){
 if(cell==null){0}else{
  if(fact(cell,4)!=key){detach(cell,following(cell),key,mask)}else{
   i32 old=fact(cell,8);
   if((old&mask)==0){0}else{
    i32 remaining=old-mask;adjust(mask,-1);
    if(remaining==0){
     *?u8 next=following(cell);
     if(prev==null){first_contact=next;}else{link(prev,next);};
     unsafe{core.free(cell);};
    }else{write(cell,8,remaining);};
    1
   }
  }
 }
};
i32(i32,i32) remove=fn(key,mask){detach(null,first_contact,key,mask)};
unit() destroy=fn{
 *?u8 cell=first_contact;
 if(cell!=null){
  *?u8 following_cell=following(cell);
  first_contact=following_cell;
  unsafe{core.free(cell);};
  destroy();
 };
};
unit() clear=fn{
 touch_contacts=0;free_contacts=0;
 destroy();
};
i32() free_count=fn{free_contacts};
i32() touch_count=fn{touch_contacts};
%%end

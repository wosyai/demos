%%start
struct copy Contact { i32 key; i32 mask; }
Contact[] live_contacts=[];
i32 used_contacts=0;
i32 free_contacts=0;
i32 touch_contacts=0;
i32(i32,i32) locate=fn(at,key){
 if(at>=used_contacts){-1}else{if(live_contacts[core.int_extend<u64>(at)].key==key){at}else{locate(at+1,key)}}
};
i32(i32,i32) contains=fn(key,mask){
 i32 known=locate(0,key);
 if(known>=0&&(live_contacts[core.int_extend<u64>(known)].mask&mask)!=0){1}else{0}
};
unit(i32,i32) adjust=fn(mask,delta){
 if(mask==1){touch_contacts=touch_contacts+delta;}else{free_contacts=free_contacts+delta;};
};
struct ContactBuffer { Contact[] entries; }
unit(*!ContactBuffer,i32,i32) move_contacts=fn(next,begin,end){
 if(end-begin>1){
  i32 mid=begin+(end-begin)/2;
  move_contacts(&!(*next),begin,mid);move_contacts(&!(*next),mid,end);
 }else{if(begin<end){
  u64 at=core.int_extend<u64>(begin);
  Contact current=live_contacts[at];
  (*next).entries[at]=current;
 };};
};
unit(u64) reserve=fn(capacity){
 Contact[capacity] storage;
 ContactBuffer next={.entries=storage;};
 move_contacts(&!next,0,used_contacts);
 live_contacts=next.entries;
};
i32(i32,i32) add=fn(key,mask){
 i32 known=locate(0,key);
 if(known>=0){
  u64 at=core.int_extend<u64>(known);
  i32 old=live_contacts[at].mask;
  if((old&mask)==0){
   live_contacts[at]={.key=key;.mask=old|mask;};adjust(mask,1);
  };
  1
 }else{
  u64 active=core.int_extend<u64>(used_contacts);
  if(active==core.array_len(&live_contacts)){reserve(active*2+1);};
  live_contacts[active]={.key=key;.mask=mask;};used_contacts=used_contacts+1;
  adjust(mask,1);1
 }
};
i32(i32,i32) remove=fn(key,mask){
 i32 known=locate(0,key);
 if(known<0){0}else{
  u64 at=core.int_extend<u64>(known);i32 old=live_contacts[at].mask;
  if((old&mask)==0){0}else{
   i32 remaining=old-mask;adjust(mask,-1);
   if(remaining==0){
    used_contacts=used_contacts-1;
    if(known!=used_contacts){live_contacts[at]=live_contacts[core.int_extend<u64>(used_contacts)];};
    if(used_contacts==0){live_contacts=[];};
   }else{live_contacts[at]={.key=key;.mask=remaining;};};
   1
  }
 }
};
unit() clear=fn{
 live_contacts=[];used_contacts=0;touch_contacts=0;free_contacts=0;
};
i32() free_count=fn{free_contacts};
i32() touch_count=fn{touch_contacts};
%%end

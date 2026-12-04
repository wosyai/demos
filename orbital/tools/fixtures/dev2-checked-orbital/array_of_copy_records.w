%%start
struct copy Contact { i32 key; i32 mask; }
struct ContactBuffer { Contact[] entries; }
unit(*!ContactBuffer,u64,Contact) store=fn(next,at,current){
 (*next).entries[at]=current;
};
i32() main=fn{
 u64 count=2;
 Contact[count] entries;
 ContactBuffer owner={.entries=entries;};
 Contact row={.key=31;.mask=2;};
 store(&!owner,0,row);
 Contact saved=owner.entries[0];saved.key
};
%%end

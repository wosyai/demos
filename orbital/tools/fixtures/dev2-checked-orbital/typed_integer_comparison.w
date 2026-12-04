%%start
bool(i64,i64) range=fn(begin,end){end-begin>1};
bool(i64,i64) room=fn(begin,count){begin+1<count};
bool(i64,i64) aligned=fn(absolute,alignment){absolute%alignment!=0};
i32() main=fn{if(range(3,5)&&room(3,5)&&aligned(3,2)){1}else{0}};
%%end

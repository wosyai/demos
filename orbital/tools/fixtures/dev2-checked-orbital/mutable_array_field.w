%%start
struct UploadImages { u8[] visited; }
unit(*!UploadImages,u64) mark=fn(images,at){
 if((*images).visited[at]==0){(*images).visited[at]=1;};
};
i32() main=fn{
 u64 count=2;u8[count] storage;
 UploadImages table={.visited=storage;};
 table.visited[0]=0;
 mark(&!table,0);
 core.int_extend<i32>(table.visited[0])
};
%%end

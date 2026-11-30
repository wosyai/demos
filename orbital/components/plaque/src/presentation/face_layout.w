%%start
# OWNERSHIP: The authored wall composition is measured in board pixels,independent of display density.
i32[17] landscape=[832, 30, 144, 115, 82, 64, 10, 33, 31, 820, 39, 42, 33, 33, 31, 29, 41];
i32[17] portrait=[519, 34, 130, 111, 76, 61, 16, 35, 34, 580, 42, 49, 43, 47, 36, 32, 44];
i32(i32,i32) measure=fn(form,key){
    if(key<0||key>=17){0}else{
        u64 index=core.int_extend<u64>(key);
        if(form==0){landscape[index]}else{portrait[index]}
    }
};
%%end

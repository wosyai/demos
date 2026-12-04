%%start
u64(u64) measure=fn(count){
 u8[count] samples;
 core.array_len(&samples)
};
i32() main=fn{core.int_trunc<i32>(measure(2))};
%%end

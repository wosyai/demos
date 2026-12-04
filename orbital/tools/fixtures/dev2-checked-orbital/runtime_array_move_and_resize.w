%%start
u8[] holder = [];
unit(u64, u8) refill = fn(count, value) {
 u8[count] next;
 if(count > 0) { next[0] = value; };
 holder = next;
};
i32() observed_result = fn {
 refill(2, 7);
 u64 first = core.array_len(&holder);
 refill(0, 0);
 u64 second = core.array_len(&holder);
 refill(4, 5);
 u64 third = core.array_len(&holder);
 i32 a = core.int_trunc<i32>(first); i32 b = core.int_trunc<i32>(second); i32 c = core.int_trunc<i32>(third);
 a * 20 + b * 10 + c + core.int_extend<i32>(holder[0])
};
%%end

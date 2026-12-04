%%start
struct copy OpeningRow { f64[2] values; }
f64(*OpeningRow,u64) read=fn(record,lane){(*record).values[lane]};
i32() main=fn{
 OpeningRow row={.values=[2.0,3.0];};
 core.float_to_sint_trunc<i32>(read(&row,1))
};
%%end

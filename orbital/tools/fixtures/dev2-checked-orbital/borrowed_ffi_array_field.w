%%start
view=extern wasm "browser" { unsafe unit(*?u8,i32) output; };
struct copy OpeningRow { f64[2] values; }
unit(*OpeningRow,u64) span=fn(record,lane){
 unsafe{view.output(core.pointer_cast<*?u8>(&?(*record).values[lane]),1);};
};
i32() main=fn{
 OpeningRow row={.values=[2.0,3.0];};span(&row,1);0
};
%%end

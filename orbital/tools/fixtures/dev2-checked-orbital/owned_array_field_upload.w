%%start
view = extern wasm "browser" { unsafe unit(*?u8, i32) upload_words; };
struct Scratch { f32[] lanes; }
unit(*!Scratch, u64, u64) fill = fn(words, at, count) {
 if(at < count) {
  (*words).lanes[at] = core.float_trunc<f32>(core.uint_to_float<f64>(at) + 0.5);
  fill(words, at+1, count);
 };
};
i32(i32) upload = fn(n) {
 if(n <= 0) { 0 } else {
  u64 count = core.int_extend<u64>(n);
  f32[count] samples;
  Scratch owner = { .lanes = samples; };
  fill(&!owner, 0, count);
  unsafe { view.upload_words(core.pointer_cast<*?u8>(&?owner.lanes[0]), n); };
  1
 }
};
i32() observed_result = fn { upload(4) };
%%end

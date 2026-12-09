%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
object=extern wasm "browser" {unsafe i32(i32,*?u8,i32,i32) buffer;};
struct copy Matrix {f64[16] words;}
f64[16] zero_words=[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
Matrix blank_matrix={.words=zero_words;};
Matrix[119] rest=[
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix
];
Matrix[119] world=[
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix
];
Matrix[84] inverse=[
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix
];
Matrix[89] palette=[
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix,
 blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix, blank_matrix
];
i32[119] parents=[
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0
];
u64[119] dfs=[
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0
];
u64[119] rank=[
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0
];
u64[119] tail=[
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0
];
u64[84] bindings=[
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
 0, 0, 0, 0
];
f64[8] thumbs=[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
f64[140] hands=[
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0
];
f32[1424] gpu_words=[
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0
];
f64(i32,u64) atom=fn(list,index){
 i32 v=io.call1(list,"at",io.scalar(core.uint_to_float<f64>(index)));
 f64 answer=io.numeric(v);io.release(v);answer
};
i32(i32,u64) array_index=fn(list,index){
 io.call1(list,"at",io.scalar(core.uint_to_float<f64>(index)))
};
unit(i32,u64,u64,*!(f64[16])) read_words=fn(data,row,lane,words){
 if(lane<16){(*words)[lane]=atom(data,row*16+lane);read_words(data,row,lane+1,&!(*words));};
};
Matrix(i32,u64) json_matrix=fn(data,row){
 f64[16] n=zero_words;
 read_words(data,row,0,&!n);
 {.words=n;}
};
bool(i32,u64) sized=fn(data,n){
 i32 length=io.get(data,"length");
 f64 actual=io.numeric(length);io.release(length);
 actual==core.uint_to_float<f64>(n)
};
bool(i32,i32,i32,i32,i32,u64) nodes_load=fn(local,parent,order,ranks,tails,i){
 if(i==119){true}else{
  f64 p=atom(parent,i);f64 d=atom(order,i);f64 r=atom(ranks,i);f64 t=atom(tails,i);
  if(!(p>=-1.0&&p<119.0&&d>=0.0&&d<119.0&&r>=0.0&&r<119.0&&t>r&&t<=119.0)){false}else{
   rest[i]=json_matrix(local,i);parents[i]=core.float_to_sint_trunc<i32>(p);
   dfs[i]=core.float_to_uint_trunc<u64>(d);rank[i]=core.float_to_uint_trunc<u64>(r);tail[i]=core.float_to_uint_trunc<u64>(t);
   nodes_load(local,parent,order,ranks,tails,i+1)
  }
 }
};
bool(i32,i32,u64) slots_load=fn(data,slot,i){
 if(i==84){true}else{
  f64 j=atom(slot,i);
  if(!(j>=0.0&&j<119.0)){false}else{
   bindings[i]=core.float_to_uint_trunc<u64>(j);inverse[i]=json_matrix(data,i);slots_load(data,slot,i+1)
  }
 }
};
bool(i32,u64,u64) knuckle_load=fn(rows,i,j){
 if(j==14){true}else{
  i32 row=array_index(rows,j);bool ok=sized(row,5);
  if(ok){u64 base=i*70+j*5;hands[base]=atom(row,0);hands[base+1]=atom(row,1);hands[base+2]=atom(row,2);hands[base+3]=atom(row,3);hands[base+4]=atom(row,4);};
  io.release(row);ok&&knuckle_load(rows,i,j+1)
 }
};
bool(i32,i32,u64) grip_load=fn(thumb_data,knuckle_data,i){
 if(i==2){true}else{
  i32 thumb=array_index(thumb_data,i);i32 rows=array_index(knuckle_data,i);
  bool valid=sized(thumb,4)&&sized(rows,14);
  if(valid){u64 base=i*4;thumbs[base]=atom(thumb,0);thumbs[base+1]=atom(thumb,1);thumbs[base+2]=atom(thumb,2);thumbs[base+3]=atom(thumb,3);};
  bool ok=valid&&knuckle_load(rows,i,0);
  io.release(thumb);io.release(rows);ok&&grip_load(thumb_data,knuckle_data,i+1)
 }
};
bool(i32) load=fn(data){
 i32 local=io.get(data,"local");i32 inv=io.get(data,"inverse");
 i32 parent=io.get(data,"parents");i32 order=io.get(data,"order");
 i32 ranks=io.get(data,"ranks");i32 tails=io.get(data,"tail");
 i32 slot=io.get(data,"joints");i32 thumbs_data=io.get(data,"thumb");i32 hands_data=io.get(data,"knuckles");
 bool sizes=sized(local,1904)&&sized(inv,1344)&&sized(parent,119)&&sized(order,119)&&sized(ranks,119)&&sized(tails,119)&&sized(slot,84)&&sized(thumbs_data,2)&&sized(hands_data,2);
 bool ok=sizes&&nodes_load(local,parent,order,ranks,tails,0)&&slots_load(inv,slot,0)&&grip_load(thumbs_data,hands_data,0);
 io.release(local);io.release(inv);io.release(parent);io.release(order);
 io.release(ranks);io.release(tails);io.release(slot);io.release(thumbs_data);io.release(hands_data);
 ok
};
unit(*Matrix,*Matrix,u64,*!(f64[16])) multiply=fn(a,b,i,out){
 if(i<16){
  u64 c=i/4*4;u64 r=i%4;
  (*out)[i]=(*a).words[r]*(*b).words[c]+(*a).words[4+r]*(*b).words[c+1]+(*a).words[8+r]*(*b).words[c+2]+(*a).words[12+r]*(*b).words[c+3];
  multiply(a,b,i+1,&!(*out));
 };
};
Matrix(*Matrix,*Matrix) product=fn(a,b){
 f64[16] result=zero_words;multiply(a,b,0,&!result);{.words=result;}
};
unit(u64,u64,*Matrix) propagate=fn(first,end,root){
 if(first<end&&first<119){
  u64 node=dfs[first];if(node<119){
   i32 p=parents[node];world[node]=if(p<0){product(root,&rest[node])}else{if(p<119){product(&world[core.int_extend<u64>(p)],&rest[node])}else{rest[node]}};
  };
  propagate(first+1,end,root);
 };
};
f64(i32,i32,i32) read=fn(kind,side,lane){
 if(kind==8&&side>=0&&side<119&&lane>=0&&lane<16){*Matrix current=&world[core.int_extend<u64>(side)];(*current).words[core.int_extend<u64>(lane)]}else{0.0}
};
f64(i32,i32,i32,i32) fact=fn(kind,side,field,lane){
 if(kind==2&&side>=0&&side<2){u64 s=core.int_extend<u64>(side);
  if(field==0){1.0}else{if(field==1){thumbs[s*4]}else{if(field==2&&lane>=0&&lane<3){thumbs[s*4+1+core.int_extend<u64>(lane)]}else{0.0}}}
 }else{0.0}
};
f64(i32,i32,i32) knuckle=fn(side,row,lane){
 if(side>=0&&side<2&&row>=0&&row<14&&lane>=0&&lane<5){hands[core.int_extend<u64>(side)*70+core.int_extend<u64>(row)*5+core.int_extend<u64>(lane)]}else{0.0}
};
unit(i32,i32,Matrix) update=fn(kind,j,m){
 if(kind==0){propagate(0,119,&m);}else{if(kind==1&&j>=0&&j<119){
  u64 node=core.int_extend<u64>(j);world[node]=m;propagate(rank[node]+1,tail[node],&m);
 }else{if(kind==2&&j>=1344&&j<1424&&j%16==0){palette[core.int_extend<u64>(j)/16]=m;};};};
};
unit(u64,u64,*Matrix) palette_words=fn(s,l,current){
 if(l<16){gpu_words[s*16+l]=core.float_trunc<f32>((*current).words[l]);palette_words(s,l+1,current);};
};
unit(u64) prepare_palette=fn(s){
 if(s<89){
  if(s<84){u64 node=bindings[s];if(node<119){palette[s]=product(&world[node],&inverse[s]);};};
  palette_words(s,0,&palette[s]);prepare_palette(s+1);
 };
};
bool(i32,i32,bool) upload=fn(device,buffer,reuse){
 prepare_palette(0);
 # OWNERSHIP: WebGL borrows this fixed resident typed matrix array only for the synchronous transfer.
 i32 view=unsafe{object.buffer(4,core.pointer_cast<*?u8>(&?gpu_words[0]),1424,0)};
 if(view<=1){false}else{
  gpu.bind_buffer(device,35345.0,buffer);
  if(reuse){gpu.buffer_subrange(device,35345.0,0.0,view);}else{gpu.buffer_data(device,35345.0,view,35048.0);};
  io.release(view);true
 }
};
%%end

%%start
std=namespace std "bootstrap.w";
chart_shader=extern wasm "native_shader" {
 unit(i32) begin;
 unsafe unit(i32,*?u8,i32) packet;
 unit(i32) append;
 unit(i32) bind;
 unit(i32) compose;
};
unit() declare_chart=fn{
 std.utf8 data_name="axis";
 chart_shader.begin(7);
 unsafe{chart_shader.packet(91,data_name.data,core.int_trunc<i32>(data_name.length));};
 chart_shader.bind(24);
 chart_shader.begin(12);
 chart_shader.append(-25);
 chart_shader.compose(2);
};
%%end

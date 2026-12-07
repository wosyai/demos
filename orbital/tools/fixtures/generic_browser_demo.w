%%start
std=namespace std "bootstrap.w";
measurement_provider=extern wasm "measurement_source" {f64(f64) sample_profile;};
f64(f64) sample_profile=fn(at){at*2.0+1.0};
f64(f64) linked_sample=fn(at){measurement_provider.sample_profile(at)};
native_gl=extern wasm "native_webgl" {
 unit(i32,i32,f64,f64,f64,f64) execute;
 unsafe unit(*?u8,i32,i32) define_uniform;
};
native_dom=extern wasm "native_dom" {unsafe unit(*?u8,i32,f64,i32) style_pixel;};
u8[4] label_x=[108,101,102,116];
unit(f64) place_plot_label=fn(x){
 unsafe{native_dom.style_pixel(&?label_x[0],4,x,2);};
};
u8[14] inputs=[115,97,109,112,108,101,115,101,114,105,101,115,73,100];
unit() declare_plot_input=fn{
 unsafe{
  native_gl.define_uniform(&?inputs[0],6,0);
  native_gl.define_uniform(&?inputs[6],8,1);
 };
};
unit() declare_plot_geometry=fn{
 std.utf8 transform="matrix";
 std.utf8 samples="values";
 unsafe{
  native_gl.define_uniform(transform.data,core.int_trunc<i32>(transform.length),0);
  native_gl.define_uniform(samples.data,core.int_trunc<i32>(samples.length),1);
 };
};
unit() show_plot_geometry=fn{
 native_gl.execute(37,0,0.0,0.0,0.0,0.0);
 native_gl.execute(38,1,1.0,0.0,0.0,0.0);
};
# OWNERSHIP: Independent data-plot sample. Only API operation and location IDs cross the boundary.
unit(f64,f64,i32) show_sample=fn(time,value,series){
 native_gl.execute(0,0,0.0,0.0,0.0,0.0);
 native_gl.execute(2,0,time,value,0.0,0.0);
 native_gl.execute(1,1,core.sint_to_float<f64>(series),0.0,0.0,0.0);
};
document_port=extern wasm "native_document" {
 unsafe unit(*?u8,i32) title;
 unsafe unit(i32,i32,*?u8,i32) stage_text;
 unit(i32,i32) stage_integer;
 unsafe unit(*?u8,i32,f64,i32) style_rotation;
 unsafe unit(*?u8,i32,*?u8,i32,*?u8,i32) set_attribute;
 unsafe unit(i32,i32,*?u8,i32) present_text;
 unsafe unit(*?u8,i32) select_node;
 unsafe unit(*?u8,i32,*?u8,i32) write_root_data;
 unsafe unit(i32,i32,*?u8,i32,*?u8,i32,i32) listen_options;
 unsafe unit(i32,i32,i32,*?u8,i32,i32) listen_global_options;
 unit(i32) event_effect;
 unit(i32,i32,i32,i32) broadcast_pairs;
};
unit(i32,std.utf8) stage_plot_signal=fn(channel,what){
 unsafe{document_port.stage_text(channel,0,what.data,core.int_trunc<i32>(what.length));};
};
unit() publish_plot_signal=fn{
 stage_plot_signal(14,"plot:composed");
 stage_plot_signal(15,"ready");
 stage_plot_signal(16,"series");
 stage_plot_signal(17,"density");
 stage_plot_signal(18,"unit");
 stage_plot_signal(19,"kg/m³");
 document_port.broadcast_pairs(14,15,16,2);
};
unit() bind_plot_status=fn{
 std.utf8 id="plot-status";
 std.utf8 button_event="click";
 std.utf8 chart_move="pointermove";
 unsafe{
  document_port.listen_options(7,34,id.data,core.int_trunc<i32>(id.length),button_event.data,core.int_trunc<i32>(button_event.length),2);
  document_port.listen_global_options(0,7,34,chart_move.data,core.int_trunc<i32>(chart_move.length),1);
 };
};
unit(i32,i32) plot_event=fn(slot,op){
 if(slot==7&&op==34){document_port.event_effect(1);};
};
history=extern wasm "native_url_history" {
 unsafe unit(*?u8,i32,*?u8,i32,i32) replace_query;
};
unit() bookmark_plot_state=fn{
 std.utf8 key="series";
 std.utf8 value="profiles";
 unsafe{history.replace_query(key.data,core.int_trunc<i32>(key.length),value.data,core.int_trunc<i32>(value.length),1);};
};
unit() show_plot_document=fn{
 std.utf8 title="Scientific sample plot";
 std.utf8 status_id="plot-status";
 std.utf8 status="Samples";
 std.utf8 ready_suffix=" ready";
 std.utf8 key="plot-state";
 std.utf8 ready="ready";
 unsafe{
  document_port.title(title.data,core.int_trunc<i32>(title.length));
  document_port.stage_text(7,0,status.data,core.int_trunc<i32>(status.length));
  document_port.stage_text(7,1,ready_suffix.data,core.int_trunc<i32>(ready_suffix.length));
  document_port.present_text(7,0,status_id.data,core.int_trunc<i32>(status_id.length));
  document_port.write_root_data(key.data,core.int_trunc<i32>(key.length),ready.data,core.int_trunc<i32>(ready.length));
 };
};
unit() select_plot_status=fn{
 std.utf8 status_id="plot-status";
 unsafe{document_port.select_node(status_id.data,core.int_trunc<i32>(status_id.length));};
};
unit(i32,f64) plot_display_count=fn(count,angle){
 std.utf8 id="plot-status";
 std.utf8 prefix="Samples: ";
 std.utf8 field="data-diagram";
 std.utf8 route="polar";
 unsafe{
  document_port.stage_text(12,0,prefix.data,core.int_trunc<i32>(prefix.length));
  document_port.style_rotation(id.data,core.int_trunc<i32>(id.length),angle,1);
  document_port.set_attribute(id.data,core.int_trunc<i32>(id.length),field.data,core.int_trunc<i32>(field.length),route.data,core.int_trunc<i32>(route.length));
 };
 document_port.stage_integer(12,count);
 unsafe{document_port.present_text(12,0,id.data,core.int_trunc<i32>(id.length));};
};
resource=extern wasm "native_boot_resource" { unsafe unit(*?u8,i32) resource_name; };
unit() plot_dataset=fn{
 std.utf8 key="data/samples.csv";
 unsafe{resource.resource_name(key.data,core.int_trunc<i32>(key.length));};
};
%%end

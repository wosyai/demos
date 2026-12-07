%%start
native_gl=extern wasm "native_webgl" {
 unit(i32,i32,f64,f64,f64,f64) execute;
 unsafe unit(*?u8,i32,i32) define_uniform;
};
u8[14] inputs=[115,97,109,112,108,101,115,101,114,105,101,115,73,100];
unit() declare_plot_input=fn{
 unsafe{
  native_gl.define_uniform(&?inputs[0],6,0);
  native_gl.define_uniform(&?inputs[6],8,1);
 };
};
# OWNERSHIP: Independent data-plot sample. Only API operation and location IDs cross the boundary.
unit(f64,f64,i32) show_sample=fn(time,value,series){
 native_gl.execute(0,0,0.0,0.0,0.0,0.0);
 native_gl.execute(2,0,time,value,0.0,0.0);
 native_gl.execute(1,1,core.sint_to_float<f64>(series),0.0,0.0,0.0);
};
%%end

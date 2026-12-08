%%start
io=namespace orbital "browser_device.w";
std=namespace std "bootstrap.w";
i32(i32,i32,i32) compile_shader=fn(gl,kind,source){
 i32 shader=io.call1(gl,"createShader",io.scalar(core.sint_to_float<f64>(kind)));
 if(shader<=1){0}else{
  io.release(io.call2(gl,"shaderSource",io.handle(shader),io.handle(source)));
  io.release(io.call1(gl,"compileShader",io.handle(shader)));
  i32 compiled=io.call2(gl,"getShaderParameter",io.handle(shader),io.scalar(35713.0));
  bool accepted=io.numeric(compiled)!=0.0;
  io.release(compiled);
  if(accepted){shader}else{
   io.release(io.call1(gl,"deleteShader",io.handle(shader)));
   io.release(shader);
   0
  }
 }
};
i32(i32,i32,i32) build_program=fn(gl,vertex,fragment){
 i32 shader=io.call0(gl,"createProgram");
 if(shader<=1){0}else{
  io.release(io.call2(gl,"attachShader",io.handle(shader),io.handle(vertex)));
  io.release(io.call2(gl,"attachShader",io.handle(shader),io.handle(fragment)));
  io.release(io.call1(gl,"linkProgram",io.handle(shader)));
  i32 linked=io.call2(gl,"getProgramParameter",io.handle(shader),io.scalar(35714.0));
  bool accepted=io.numeric(linked)!=0.0;
  io.release(linked);
  if(accepted){shader}else{
   io.release(io.call1(gl,"deleteProgram",io.handle(shader)));
   io.release(shader);
   0
  }
 }
};
unit(i32,i32) close_shader=fn(gl,shader){
 if(shader>1){
  io.release(io.call1(gl,"deleteShader",io.handle(shader)));
  io.release(shader);
 };
};
i32(i32,i32,i32) link_pair=fn(gl,vertex_text,fragment_text){
 i32 vertex=compile_shader(gl,35633,vertex_text);
 i32 fragment=compile_shader(gl,35632,fragment_text);
 i32 program=if(vertex>1&&fragment>1){build_program(gl,vertex,fragment)}else{0};
 close_shader(gl,vertex);close_shader(gl,fragment);
 program
};
%%end

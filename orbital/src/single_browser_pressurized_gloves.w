%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gpu=namespace orbital "single_webgl.w";
views=extern wasm "browser" { i32(i32,i32,i32,i32,i32) buffer; };
i32 array=0;
i32 storage=0;
i32 draw_words=0;
unit(i32) start=fn(context){
 array=gpu.new_array(context);
 storage=gpu.new_buffer(context);
 if(array>1&&storage>1){
  gpu.vertex_array(context,array);
  gpu.bind_buffer(context,34962.0,storage);
  gpu.vertex_attribute(context,0.0,3.0,5126.0,false,32.0,0.0);
  gpu.vertex_attribute(context,1.0,3.0,5126.0,false,32.0,12.0);
  gpu.vertex_attribute(context,2.0,2.0,5126.0,false,32.0,24.0);
 };
};
i32(i32,i32,i32,i32) upload=fn(context,memory,address,words){
 if(array<=1||storage<=1||memory<=1||address<0||address%4!=0||words<0||words%24!=0){0}else{
  if(words==0){draw_words=0;1}else{
   i32 base=io.get(memory,"buffer");i32 bound=io.get(base,"byteLength");
   f64 length=io.numeric(bound);io.release(bound);io.release(base);
   if(core.sint_to_float<f64>(address)+4.0*core.sint_to_float<f64>(words)>length){0}else{
    # OWNERSHIP: WebGL receives the original world-space gloves during the single engine upload callback.
    i32 data=views.buffer(4,address,words,0,memory);
    gpu.vertex_array(context,array);gpu.bind_buffer(context,34962.0,storage);
    gpu.buffer_data(context,34962.0,data,35048.0);io.release(data);
    draw_words=words;1
   }
  }
 }
};
unit(i32) draw=fn(context){
 if(draw_words>0&&array>1){
  gpu.vertex_array(context,array);
  gpu.draw_arrays(context,4.0,0.0,core.sint_to_float<f64>(draw_words/8));
 };
};
%%end

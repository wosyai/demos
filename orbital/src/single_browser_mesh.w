%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
gl=namespace orbital "single_webgl.w";
views=extern wasm "browser" { i32(i32,i32,i32,i32,i32) buffer; };
struct copy MeshReceipt {
 i32 vertices;
 i32 words;
 i32 elements;
 i32 indices;
 i32 base;
 i32 start;
}
bool(MeshReceipt,i32) ready=fn(mesh,mode){
 (mode==1||mode==2)&&mesh.vertices>=0&&mesh.elements>=0&&mesh.words>0&&mesh.words%8==0&&
 mesh.indices>0&&mesh.indices%3==0&&mesh.vertices%4==0&&mesh.elements%2==0&&mesh.base>=0&&mesh.start>=0&&
 (mode==2||mesh.base==0&&mesh.start==0)
};
f64(i32) f=fn(value){core.sint_to_float<f64>(value)};
bool(i32,MeshReceipt) within=fn(memory,mesh){
 i32 store=io.get(memory,"buffer");i32 size=io.get(store,"byteLength");
 f64 bytes=io.numeric(size);io.release(size);io.release(store);
 f(mesh.vertices)+4.0*f(mesh.words)<=bytes&&f(mesh.elements)+2.0*f(mesh.indices)<=bytes
};
# OWNERSHIP: The engine's existing WASM views are borrowed only for its synchronous GPU receipt.
i32(i32,i32,i32,i32,i32,MeshReceipt,i32) upload_from_engine=
 fn(context,vao,vertex_buffer,element_buffer,engine_memory,mesh,mode){
 if(!ready(mesh,mode)||!within(engine_memory,mesh)){0}else{
  i32 vertices=views.buffer(4,mesh.vertices,mesh.words,0,engine_memory);
  i32 indices=views.buffer(1,mesh.elements,mesh.indices,0,engine_memory);
  gl.vertex_array(context,vao);
  gl.bind_buffer(context,34962.0,vertex_buffer);
  if(mode==1){gl.buffer_data(context,34962.0,vertices,35044.0);}
  else{gl.buffer_subrange(context,34962.0,core.sint_to_float<f64>(mesh.base)*32.0,vertices);};
  gl.bind_buffer(context,34963.0,element_buffer);
  if(mode==1){gl.buffer_data(context,34963.0,indices,35044.0);}
  else{gl.buffer_subrange(context,34963.0,core.sint_to_float<f64>(mesh.start)*2.0,indices);};
  io.release(vertices);io.release(indices);
  1
 }
};
%%end

%%start
io=namespace orbital "browser_device.w";
std=namespace std "bootstrap.w";
# OWNERSHIP: Programs and native handle tables belong to WOSY; their exact size comes from the producing program's layout.
struct Bindings {
 i32 context;
 i32 program;
 i32[] objects;
 i32[] uniforms;
}
i32(*Bindings,u64) object_at=fn(socket,slot){(*socket).objects[slot]};
i32(*Bindings,u64) uniform_at=fn(socket,slot){(*socket).uniforms[slot]};
i32(i32,i32,std.utf8) locate=fn(context,program,name){
 i32 key=io.string(name);
 i32 location=io.call2(context,"getUniformLocation",io.handle(program),io.handle(key));
 io.release(key);
 location
};
unit(i32,i32) activate=fn(context,program){io.release(io.call1(context,"useProgram",io.handle(program)));};
unit(i32,i32) vertex_array=fn(context,vao){io.release(io.call1(context,"bindVertexArray",io.handle(vao)));};
unit(i32,f64,f64,f64,f64) viewport=fn(context,x,y,width,height){
 io.release(io.call4(context,"viewport",io.scalar(x),io.scalar(y),io.scalar(width),io.scalar(height)));
};
unit(i32,i32,f64,f64) uniform2f=fn(context,key,x,y){
 io.release(io.call3(context,"uniform2f",io.handle(key),io.scalar(x),io.scalar(y)));
};
unit(i32,i32,f64,f64,f64) uniform3f=fn(context,key,x,y,z){
 io.release(io.call4(context,"uniform3f",io.handle(key),io.scalar(x),io.scalar(y),io.scalar(z)));
};
unit(i32,f64,f64,f64) draw_arrays=fn(context,mode,first,count){
 io.release(io.call3(context,"drawArrays",io.scalar(mode),io.scalar(first),io.scalar(count)));
};
unit(i32,f64,f64,f64,f64) draw_elements=fn(context,mode,count,shape,offset){
 io.release(io.call4(context,"drawElements",io.scalar(mode),io.scalar(count),io.scalar(shape),io.scalar(offset)));
};
unit(i32,f64,i32) bind_buffer=fn(context,target,buffer){
 io.release(io.call2(context,"bindBuffer",io.scalar(target),io.handle(buffer)));
};
unit(i32,f64,i32,f64) buffer_data=fn(context,target,typed_view,usage){
 io.release(io.call3(context,"bufferData",io.scalar(target),io.handle(typed_view),io.scalar(usage)));
};
unit(i32,f64,f64,i32) buffer_subrange=fn(context,target,offset,typed_view){
 io.release(io.call3(context,"bufferSubData",io.scalar(target),io.scalar(offset),io.handle(typed_view)));
};
unit(i32,f64,i32) framebuffer=fn(context,target,buffer){
 io.release(io.call2(context,"bindFramebuffer",io.scalar(target),io.handle(buffer)));
};
unit(i32,bool) depth_mask=fn(context,enabled){
 io.release(io.call1(context,"depthMask",io.handle(if(enabled){3}else{2})));
};
unit(i32,f64,bool) state=fn(context,flag,enabled){
 if(enabled){io.release(io.call1(context,"enable",io.scalar(flag)));}
 else{io.release(io.call1(context,"disable",io.scalar(flag)));};
};
unit(i32,f64,f64) blend=fn(context,source,dest){
 io.release(io.call2(context,"blendFunc",io.scalar(source),io.scalar(dest)));
};
unit(i32,f64,f64) depth_range=fn(context,near,far){
 io.release(io.call2(context,"depthRange",io.scalar(near),io.scalar(far)));
};
unit(i32,f64,f64) polygon_offset=fn(context,factor,units){
 io.release(io.call2(context,"polygonOffset",io.scalar(factor),io.scalar(units)));
};
unit(i32,f64) clear=fn(context,mask){io.release(io.call1(context,"clear",io.scalar(mask)));};

i32(i32) new_buffer=fn(context){io.call0(context,"createBuffer")};
i32(i32) new_array=fn(context){io.call0(context,"createVertexArray")};
i32(i32) new_texture=fn(context){io.call0(context,"createTexture")};
unit(i32,f64,i32) bind_texture=fn(context,target,texture){
 io.release(io.call2(context,"bindTexture",io.scalar(target),io.handle(texture)));
};
unit(i32,f64,f64,f64) parameter=fn(context,target,key,value){
 io.release(io.call3(context,"texParameteri",io.scalar(target),io.scalar(key),io.scalar(value)));
};
unit(i32,f64,f64,f64,bool,f64,f64) vertex_attribute=fn(context,index,count,kind,normalized,stride,offset){
 io.release(io.call1(context,"enableVertexAttribArray",io.scalar(index)));
 io.release(io.call6(context,"vertexAttribPointer",io.scalar(index),io.scalar(count),io.scalar(kind),
  io.handle(if(normalized){3}else{2}),io.scalar(stride),io.scalar(offset)));
};
unit(i32,f64,f64,f64,f64,f64) integer_attribute=fn(context,index,count,kind,stride,offset){
 io.release(io.call1(context,"enableVertexAttribArray",io.scalar(index)));
 io.release(io.call5(context,"vertexAttribIPointer",io.scalar(index),io.scalar(count),io.scalar(kind),io.scalar(stride),io.scalar(offset)));
};
unit(i32,i32,f64) uniform1i=fn(context,key,value){
 io.release(io.call2(context,"uniform1i",io.handle(key),io.scalar(value)));
};
unit(i32,i32,f64) uniform1f=fn(context,key,value){
 io.release(io.call2(context,"uniform1f",io.handle(key),io.scalar(value)));
};
unit(i32,i32,f64,f64,f64,f64) uniform4f=fn(context,key,x,y,z,w){
 io.release(io.call5(context,"uniform4f",io.handle(key),io.scalar(x),io.scalar(y),io.scalar(z),io.scalar(w)));
};
unit(i32,i32,i32) matrix4=fn(context,key,values){
 io.release(io.call3(context,"uniformMatrix4fv",io.handle(key),io.handle(2),io.handle(values)));
};

struct copy Texture2D {
 f64 target; f64 level; f64 internal; f64 width; f64 height; f64 layout; f64 element;
}
struct copy Texture3D {
 f64 target; f64 level; f64 internal; f64 width; f64 height; f64 depth; f64 layout; f64 element;
}
struct copy Region3D {
 f64 target; f64 level; f64 x; f64 y; f64 z; f64 width; f64 height; f64 depth; f64 layout; f64 element;
}
unit(i32,Texture2D,i32) texture2d=fn(context,request,pixels){
 io.release(io.call9(context,"texImage2D",io.scalar(request.target),io.scalar(request.level),io.scalar(request.internal),
  io.scalar(request.width),io.scalar(request.height),io.scalar(0.0),io.scalar(request.layout),io.scalar(request.element),io.handle(pixels)));
};
unit(i32,Texture3D,i32) texture3d=fn(context,request,pixels){
 io.release(io.call10(context,"texImage3D",io.scalar(request.target),io.scalar(request.level),io.scalar(request.internal),
  io.scalar(request.width),io.scalar(request.height),io.scalar(request.depth),io.scalar(0.0),io.scalar(request.layout),
  io.scalar(request.element),io.handle(pixels)));
};
unit(i32,Region3D,i32) subtexture3d=fn(context,request,pixels){
 io.release(io.call11(context,"texSubImage3D",io.scalar(request.target),io.scalar(request.level),io.scalar(request.x),io.scalar(request.y),
  io.scalar(request.z),io.scalar(request.width),io.scalar(request.height),io.scalar(request.depth),io.scalar(request.layout),
  io.scalar(request.element),io.handle(pixels)));
};
%%end

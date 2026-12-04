import {readShader} from "./browser-boundary.mjs";
const [glsl1,glsl2]=await Promise.all([
 readShader(new URL("./shaders/visor-boot-lidar-wosy-vertex-1.glsl",import.meta.url)),
 readShader(new URL("./shaders/visor-boot-lidar-wosy-fragment-2.glsl",import.meta.url))
]);
export function createVisorBoot(gl,program,art,drawRecords){
 const p0=program(glsl1,glsl2);
 const p=p0.p,vao=gl.createVertexArray(),buf=gl.createBuffer();
 const vp=gl.getUniformLocation(p,'viewport'),progress=gl.getUniformLocation(p,'progress');
 gl.bindVertexArray(vao);gl.bindBuffer(gl.ARRAY_BUFFER,buf);
 for(const [i,sz,offset] of [[0,2,0],[1,2,8],[2,3,16]]){
  gl.enableVertexAttribArray(i);gl.vertexAttribPointer(i,sz,gl.FLOAT,false,28,offset);
 }
 gl.bindVertexArray(null);
 let count=0;
 return (phase,{width,height,safe},panels)=>{
  if(!art.bootObserve(width,height,safe,panels)){
   const mesh=art.boot(width,height,safe,panels);
   gl.bindBuffer(gl.ARRAY_BUFFER,buf);gl.bufferData(gl.ARRAY_BUFFER,mesh,gl.STATIC_DRAW);
   count=drawRecords(mesh.length);art.bootObserved();
  }
  if(!count)return false;
  gl.useProgram(p);gl.uniform2f(vp,width,height);gl.uniform1f(progress,art.progress(phase));
  gl.disable(gl.DEPTH_TEST);gl.depthMask(false);gl.enable(gl.BLEND);
  gl.blendFuncSeparate(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA,gl.ONE,gl.ONE_MINUS_SRC_ALPHA);
  gl.bindVertexArray(vao);gl.drawArrays(gl.TRIANGLES,0,count);
  gl.disable(gl.BLEND);gl.depthMask(true);gl.enable(gl.DEPTH_TEST);
  return true;
 };
}

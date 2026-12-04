import {readShader,composeShader} from "./browser-boundary.mjs";
const [glsl1,glsl2]=await Promise.all([
 readShader(new URL("./shaders/coolant-cartridge-recessed-vertex-1.glsl",import.meta.url)),
 readShader(new URL("./shaders/coolant-cartridge-recessed-fragment-2.glsl",import.meta.url))
]);
import {interactionMix} from './cargo-interaction-mix.mjs';
// Mesh only: actual dimensions, possession, placement and hit tests are Wosy.
export function initCartridgeArt(gl,program,view,mesh,count){
 const verts=mesh.cartridge,vao=gl.createVertexArray(),vbo=gl.createBuffer();
 gl.bindVertexArray(vao);gl.bindBuffer(gl.ARRAY_BUFFER,vbo);gl.bufferData(gl.ARRAY_BUFFER,verts,gl.STATIC_DRAW);
 for(let n=0;n<3;n++){gl.vertexAttribPointer(n,3,gl.FLOAT,false,40,12*n);gl.enableVertexAttribArray(n);}
 gl.vertexAttribPointer(3,1,gl.FLOAT,false,40,36);gl.enableVertexAttribArray(3);
 gl.bindVertexArray(null);
 const p=program(composeShader(glsl1,view),composeShader(glsl2,interactionMix));
 const u=name=>gl.getUniformLocation(p.p,name);
 const center=u("center"),size=u("dimensions"),yaw=u("turn"),sun=u("sun"),useLight=u("reachable"),fill=u("fillLevel");
 return (bind,clip,light,position,half,heading,reachable,level)=>{
  bind(p);gl.uniform2fv(p.depthClip,clip);gl.uniform3fv(center,position);gl.uniform3fv(size,half);
  gl.uniform2fv(yaw,mesh.rotation(heading));gl.uniform3fv(sun,light);gl.uniform1f(useLight,reachable?1:0);gl.uniform1f(fill,level);
  gl.bindVertexArray(vao);gl.drawArrays(gl.TRIANGLES,0,count);
 };
}

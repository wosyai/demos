import {readShader,composeShader} from "./browser-boundary.mjs";
const [glsl1,glsl2]=await Promise.all([
 readShader(new URL("./shaders/power-module-drawing-vertex-1.glsl",import.meta.url)),
 readShader(new URL("./shaders/power-module-drawing-fragment-2.glsl",import.meta.url))
]);
// Draw the exact detached module envelope supplied by Wosy, not a second static hull.
export function createPowerModuleArt(gl,program,view,mesh) {
 const vao=gl.createVertexArray(),vbo=gl.createBuffer();gl.bindVertexArray(vao);gl.bindBuffer(gl.ARRAY_BUFFER,vbo);
 gl.bufferData(gl.ARRAY_BUFFER,mesh.power,gl.STATIC_DRAW);
 for(const i of [0,1]){gl.enableVertexAttribArray(i);gl.vertexAttribPointer(i,3,gl.FLOAT,false,24,i*12);}
 gl.bindVertexArray(null);
 const box=program(composeShader(glsl1,view),glsl2);
 const u=n=>gl.getUniformLocation(box.p,n);
 const center=u("center"),extent=u("halfExtent"),light=u("sun"),eligible=u("reachable");
 return (bind,clip,sun,p0,half,blue)=>{
  bind(box);gl.uniform2fv(box.depthClip,clip);gl.uniform3fv(center,p0);gl.uniform3fv(extent,half);
  gl.uniform3fv(light,sun);gl.uniform1i(eligible,Number(blue));
  const cull=gl.isEnabled(gl.CULL_FACE);if(cull)gl.disable(gl.CULL_FACE);
  gl.bindVertexArray(vao);gl.drawArrays(gl.TRIANGLES,0,mesh.powerVertices);
  if(cull)gl.enable(gl.CULL_FACE);
 };
}

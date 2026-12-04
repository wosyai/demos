import {readShader,composeShader} from "./browser-boundary.mjs";
const [glsl1,glsl2]=await Promise.all([
 readShader(new URL("./shaders/relay-effects-continuous-vertex-1.glsl",import.meta.url)),
 readShader(new URL("./shaders/relay-effects-continuous-fragment-2.glsl",import.meta.url))
]);
export function initRelaySparks(gl,program,view,stroke,count) {
 const p=program(composeShader(glsl1,view),glsl2);
 const vao=gl.createVertexArray(),u=k=>gl.getUniformLocation(p.p,k);
 const knots=u("knots[0]"),size=u("rasterSize"),strength=u("strength"),width=u("width"),edge=u("edge");
 return (bind,clip,frame)=>{
  bind(p);gl.uniform2fv(p.depthClip,clip);gl.uniform3fv(knots,frame.points);
  gl.uniform2f(size,gl.drawingBufferWidth,gl.drawingBufferHeight);
  gl.uniform1f(strength,frame.strength);gl.bindVertexArray(vao);
  const px=gl.drawingBufferWidth,css=gl.canvas.clientWidth;
  // Keep both the dark optical boundary against Earth and a hot core against space.
  const oldDepthMask=gl.getParameter(gl.DEPTH_WRITEMASK);
  const hadCull=gl.isEnabled(gl.CULL_FACE);
  gl.depthMask(false);if(hadCull)gl.disable(gl.CULL_FACE);
  gl.uniform1i(edge,1);gl.uniform1f(width,stroke(1,px,css));gl.drawArrays(gl.TRIANGLES,0,count());
  gl.uniform1i(edge,0);gl.uniform1f(width,stroke(0,px,css));gl.drawArrays(gl.TRIANGLES,0,count());
  gl.depthMask(oldDepthMask);if(hadCull)gl.enable(gl.CULL_FACE);
 };
}

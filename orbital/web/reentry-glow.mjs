import {readShader} from "./browser-boundary.mjs";
const [glsl1,glsl2]=await Promise.all([
 readShader(new URL("./shaders/reentry-glow-vertex-1.glsl",import.meta.url)),
 readShader(new URL("./shaders/reentry-glow-fragment-2.glsl",import.meta.url))
]);
// A local shock sheath and trailing hot flow, not a full-screen tint.
// Wosy owns the airflow vector, heating threshold and mission outcome.
const vs=glsl1;
const fs=glsl2;
export function reentryGlow(gl,mesh,count){
 const program=gl.createProgram();
 for(const [kind,source] of [[gl.VERTEX_SHADER,vs],[gl.FRAGMENT_SHADER,fs]]){
  const s=gl.createShader(kind);gl.shaderSource(s,source);gl.compileShader(s);
  if(!gl.getShaderParameter(s,gl.COMPILE_STATUS))throw new Error(gl.getShaderInfoLog(s));
  gl.attachShader(program,s);gl.deleteShader(s);
 }
 gl.linkProgram(program);if(!gl.getProgramParameter(program,gl.LINK_STATUS))throw new Error(gl.getProgramInfoLog(program));
 const u=Object.fromEntries(['origin','axis','crossX','crossY','basis','optics','roll','heat','clock'].map(key=>[key,gl.getUniformLocation(program,key)]));
 const vao=gl.createVertexArray(),buffer=gl.createBuffer();
 gl.bindVertexArray(vao);gl.bindBuffer(gl.ARRAY_BUFFER,buffer);
 gl.bufferData(gl.ARRAY_BUFFER,mesh,gl.STATIC_DRAW);
 gl.enableVertexAttribArray(0);gl.vertexAttribPointer(0,4,gl.FLOAT,false,16,0);
 gl.bindVertexArray(null);
 return (sample,basis,optics,roll)=>{
  gl.useProgram(program);
  gl.uniform3fv(u.origin,sample.subarray(0,3));gl.uniform3fv(u.axis,sample.subarray(3,6));
  gl.uniform3fv(u.crossX,sample.subarray(6,9));gl.uniform3fv(u.crossY,sample.subarray(9,12));
  gl.uniform4fv(u.basis,basis);
  gl.uniform2fv(u.optics,optics);gl.uniform2fv(u.roll,roll);
  gl.uniform1f(u.heat,sample[12]);gl.uniform1f(u.clock,sample[13]);
  gl.bindVertexArray(vao);gl.depthMask(false);gl.enable(gl.BLEND);gl.blendFunc(gl.SRC_ALPHA,gl.ONE);
  gl.drawArrays(gl.TRIANGLES,0,count);
  gl.disable(gl.BLEND);gl.depthMask(true);
 };
}

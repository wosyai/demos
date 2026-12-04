import {readShader,composeShader} from "./browser-boundary.mjs";
const [glsl1,glsl2]=await Promise.all([
 readShader(new URL("./shaders/drift-projection-vertex-1.glsl",import.meta.url)),
 readShader(new URL("./shaders/drift-projection-fragment-2.glsl",import.meta.url))
]);
// WebAssembly receives the exact frame lanes and publishes typed draw uniforms.
export async function bindDriftPolicy(engine,bytes,draw){
 let currentBind,currentClip,rasterScale;
 const {instance}=await WebAssembly.instantiate(bytes,{drift_scene:engine,drift_view:{
  draw(x,y,z,vx,vy,vz,horizon,count,contact,r,g,b,vertexCount){
   draw(currentBind,currentClip,rasterScale,x,y,z,vx,vy,vz,horizon,count,contact,r,g,b,vertexCount);
  }
 }});
 const policy=instance.exports;policy._start();
 return {
  clear:policy.drift_clear,
  step(bind,clip,raster,active,playing,station,hidden,mode,tracked,now,frame){
   currentBind=bind;currentClip=clip;rasterScale=raster;
   policy.drift_packet(active,playing,station,hidden,mode,tracked,now,frame[0],frame[1],frame[2],frame[5],frame[6],frame[7]);
  }
 };
}

export function createDriftProjection(gl,program,view){
 const {p}=program(composeShader(glsl1,view),glsl2);
 const o={p};
 for(const k of ["eye","basis","optics","roll","origin","drift","depthClip","horizon","dotCount","raster","contact","tint"])
  o[k]=gl.getUniformLocation(p,k);
 const vao=gl.createVertexArray();
 if(!vao)throw Error("Drift projection VAO unavailable");
 return function draw(bind,clip,rasterScale,x,y,z,vx,vy,vz,horizon,count,contact,r,g,b,vertexCount){
  bind(o);
  gl.uniform2fv(o.depthClip,clip);gl.uniform3f(o.origin,x,y,z);
  gl.uniform3f(o.drift,vx,vy,vz);
  gl.uniform1f(o.horizon,horizon);gl.uniform1f(o.dotCount,count);gl.uniform1f(o.raster,rasterScale);
  gl.uniform1i(o.contact,contact);
  gl.uniform3f(o.tint,r,g,b);
  gl.bindVertexArray(vao);gl.depthMask(false);gl.enable(gl.BLEND);
  gl.blendFunc(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA);
  gl.drawArrays(gl.POINTS,0,vertexCount);
  gl.disable(gl.BLEND);gl.depthMask(true);gl.bindVertexArray(null);
 };
}

import {readShader,composeShader} from "./browser-boundary.mjs";
const [glsl1,glsl2]=await Promise.all([
 readShader(new URL("./shaders/field-debris-drawing-vertex-1.glsl",import.meta.url)),
 readShader(new URL("./shaders/field-debris-drawing-fragment-2.glsl",import.meta.url))
]);
// GL only. The Wosy frame is the sole owner of position, rotation and envelope.
export async function initRelayDebris(gl,program,view,asset,decode,{reload=false,deadline}){
 const res=await fetch(asset,{signal:AbortSignal.timeout(deadline),cache:reload?"reload":"default"});
 if(!res.ok)throw Error("Relay debris asset unavailable");
 const meshes=decode(await res.arrayBuffer());
 const p=program(composeShader(glsl1,view),glsl2);
 const uniform=k=>gl.getUniformLocation(p.p,k);
 const position=uniform('center'),axes=uniform('bodyAxes'),r=uniform('radius'),sun=uniform('sun'),reachable=uniform('reachable');
 const gpu=new Map();
 for(const [id,{verts,indices}] of meshes){
  const vao=gl.createVertexArray();gl.bindVertexArray(vao);
  gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ARRAY_BUFFER,verts,gl.STATIC_DRAW);
  for(let n=0;n<3;n++){gl.enableVertexAttribArray(n);gl.vertexAttribPointer(n,3,gl.FLOAT,false,36,12*n);}
  gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,indices,gl.STATIC_DRAW);
  gpu.set(id,{vao,num:indices.length});
 }
 gl.bindVertexArray(null);
 return (bind,clip,direction,pose)=>{
  const mesh=gpu.get(pose?.id);if(!mesh)return;
  bind(p);gl.uniform2fv(p.depthClip,clip);gl.uniform3fv(position,pose.center);gl.uniformMatrix3fv(axes,false,pose.axes);
  gl.uniform1i(reachable,Number(Boolean(pose.reachable)));gl.uniform1f(r,pose.radius);gl.uniform3fv(sun,direction);
  gl.bindVertexArray(mesh.vao);gl.drawElements(gl.TRIANGLES,mesh.num,gl.UNSIGNED_SHORT,0);
 };
}

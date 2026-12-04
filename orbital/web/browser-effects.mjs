// Native WebGL driver. Orbital WOSY owns layout, passes, counts, and frame values.
import {readShader,composeShader} from "./browser-boundary.mjs";
const sources=await Promise.all([
 ["./shaders/reentry-glow-vertex-1.glsl","./shaders/reentry-glow-fragment-2.glsl"],
 ["./shaders/power-module-drawing-vertex-1.glsl","./shaders/power-module-drawing-fragment-2.glsl"],
 ["./shaders/coolant-cartridge-recessed-vertex-1.glsl","./shaders/coolant-cartridge-recessed-fragment-2.glsl"],
 ["./shaders/field-debris-drawing-vertex-1.glsl","./shaders/field-debris-drawing-fragment-2.glsl"],
 ["./shaders/relay-effects-continuous-vertex-1.glsl","./shaders/relay-effects-continuous-fragment-2.glsl"],
].map(pair=>Promise.all(pair.map(path=>readShader(new URL(path,import.meta.url))))));
const cargo=await readShader(new URL("./shaders/cargo-interaction-mix-interactionMix-1.glsl",import.meta.url));

export function bindBrowserEffects(gl,program,view,policy){
 function mesh(role,vertices,indices){
  const vao=gl.createVertexArray();
  gl.bindVertexArray(vao);
  if(vertices){
   const stride=policy.fxLayout(role,-1,1);
   gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());
   gl.bufferData(gl.ARRAY_BUFFER,vertices,gl.STATIC_DRAW);
   for(let i=0,n=policy.fxLayout(role,-1,0);i<n;i++){
    const location=policy.fxLayout(role,i,0),extent=policy.fxLayout(role,i,1),offset=policy.fxLayout(role,i,2);
    gl.enableVertexAttribArray(location);
    gl.vertexAttribPointer(location,extent,gl.FLOAT,false,stride,offset);
   }
  }
  if(indices){
   gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,gl.createBuffer());
   gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,indices,gl.STATIC_DRAW);
  }
  gl.bindVertexArray(null);
  return vao;
 }
 function make(role,ports){
  const [vs,fs]=sources[role];
  const shader=program(composeShader(vs,view),composeShader(fs,cargo));
  const u=Object.fromEntries(ports.map(name=>[name,gl.getUniformLocation(shader.p,name)]));
  function draw(vao,count){
   gl.bindVertexArray(vao);
   let depth,cull;
   const drawTriangles=()=>gl.drawArrays(gl.TRIANGLES,0,count);
   function spark(edge){
    gl.uniform1i(u.edge,edge);
    gl.uniform1f(u.width,policy.spark(edge,gl.drawingBufferWidth,gl.canvas.clientWidth));
    drawTriangles();
   }
   const commands=[
    null,
    ()=>{depth=gl.getParameter(gl.DEPTH_WRITEMASK);gl.depthMask(false);},
    ()=>{gl.enable(gl.BLEND);gl.blendFunc(gl.SRC_ALPHA,gl.ONE);},
    drawTriangles,
    ()=>gl.disable(gl.BLEND),
    ()=>gl.depthMask(true),
    ()=>{cull=gl.isEnabled(gl.CULL_FACE);if(cull)gl.disable(gl.CULL_FACE);},
    ()=>{if(cull)gl.enable(gl.CULL_FACE);},
    ()=>gl.drawElements(gl.TRIANGLES,count,gl.UNSIGNED_SHORT,0),
    ()=>spark(1),
    ()=>spark(0),
    ()=>gl.depthMask(depth)
   ];
   for(let slot=0,length=policy.fxStep(role,-1);slot<length;slot++)commands[policy.fxStep(role,slot)]();
  }
  return {shader,u,draw};
 }
 return {
  reentry(vertices,count){
   const role=0,{shader,u,draw}=make(role,['origin','axis','crossX','crossY','basis','optics','roll','heat','clock']);
   const vao=mesh(role,vertices);
   return (sample,basis,optics,roll)=>{
    gl.useProgram(shader.p);
    gl.uniform3fv(u.origin,sample.subarray(0,3));gl.uniform3fv(u.axis,sample.subarray(3,6));
    gl.uniform3fv(u.crossX,sample.subarray(6,9));gl.uniform3fv(u.crossY,sample.subarray(9,12));
    gl.uniform4fv(u.basis,basis);gl.uniform2fv(u.optics,optics);gl.uniform2fv(u.roll,roll);
    gl.uniform1f(u.heat,sample[12]);gl.uniform1f(u.clock,sample[13]);draw(vao,count);
   };
  },
  power(model){
   const role=1,vao=mesh(role,model.power),{shader,u,draw}=make(role,["center","halfExtent","sun","reachable"]);
   return (bind,clip,sun,center,extent,reach)=>{
    bind(shader);gl.uniform2fv(shader.depthClip,clip);
    gl.uniform3fv(u.center,center);gl.uniform3fv(u.halfExtent,extent);
    gl.uniform3fv(u.sun,sun);gl.uniform1i(u.reachable,Number(reach));
    draw(vao,model.powerVertices);
   };
  },
  cartridge(model,count){
   const role=2,vao=mesh(role,model.cartridge),{shader,u,draw}=make(role,["center","dimensions","turn","sun","reachable","fillLevel"]);
   return (bind,clip,sun,center,extent,heading,reach,fill)=>{
    bind(shader);gl.uniform2fv(shader.depthClip,clip);
    gl.uniform3fv(u.center,center);gl.uniform3fv(u.dimensions,extent);gl.uniform2fv(u.turn,model.rotation(heading));
    gl.uniform3fv(u.sun,sun);gl.uniform1f(u.reachable,Number(Boolean(reach)));gl.uniform1f(u.fillLevel,fill);
    draw(vao,count);
   };
  },
  async debris(asset,decode,cache,deadline){
   const response=await fetch(asset,{signal:AbortSignal.timeout(deadline),cache});
   if(!response.ok)throw Error("Relay debris asset unavailable");
   const meshes=decode(await response.arrayBuffer()),role=3;
   const {shader,u,draw}=make(role,["center","bodyAxes","radius","sun","reachable"]);
   const native=new Map(Array.from(meshes,([id,{verts,indices}])=>[id,{vao:mesh(role,verts,indices),count:indices.length}]));
   return (bind,clip,sun,pose)=>{
    const row=native.get(pose?.id);if(!row)return;
    bind(shader);gl.uniform2fv(shader.depthClip,clip);
    gl.uniform3fv(u.center,pose.center);gl.uniformMatrix3fv(u.bodyAxes,false,pose.axes);
    gl.uniform1i(u.reachable,Number(pose.reachable));gl.uniform1f(u.radius,pose.radius);gl.uniform3fv(u.sun,sun);
    draw(row.vao,row.count);
   };
  },
  sparks(){
   const role=4,{shader,u,draw}=make(role,["knots[0]","rasterSize","strength","width","edge"]);
   const vao=gl.createVertexArray();
   return (bind,clip,frame)=>{
    bind(shader);gl.uniform2fv(shader.depthClip,clip);gl.uniform3fv(u["knots[0]"],frame.points);
    gl.uniform2f(u.rasterSize,gl.drawingBufferWidth,gl.drawingBufferHeight);
    gl.uniform1f(u.strength,frame.strength);draw(vao,policy.sparkCount());
   };
  }
 };
}

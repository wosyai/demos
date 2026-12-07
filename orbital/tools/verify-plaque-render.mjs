import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindPlaquePolicy,nativeDocument,nativeWebGLPort} from '../web/browser-boundary.mjs';
const bytes=readFileSync(process.argv[2]??new URL('../components/plaque/.wosy/artifacts/plaque/dev/main/main',import.meta.url));
const policy=await bindPlaquePolicy(bytes,false,nativeDocument({documentElement:{}}));
const calls=[],record=(op)=>(...args)=>calls.push([op,...args]);
const gl={TEXTURE0:33984,TEXTURE_2D:3553,
 getUniformLocation(_program,name){calls.push(['uniform',name]);return name;},
 uniform2fv:record('clip'),uniform3fv:record('sun'),uniform1f:record('focus'),uniform4fv:record('link'),uniform1i:record('unit'),
 bindTexture:record('texture'),activeTexture:record('select'),bindVertexArray:record('vao'),drawArrays:record('draw'),
 bindBuffer:record('buffer'),bufferData:record('upload'),enableVertexAttribArray:record('enable'),vertexAttribPointer:record('attr')};
const finalPort=nativeWebGLPort(gl,{},[],['art','mesh']),send=(command,...args)=>policy.withGraphics(finalPort,policy.wasm[command],...args);
send('plaque_surface_locations');
assert.deepEqual(calls.splice(0),['depthClip','art','sunDirection','linkFocus','linkBounds'].map(name=>['uniform',name]));
for(const f of policy.forms){
 const {wire,count}=policy.mesh(f);
 const port=nativeWebGLPort(gl,{},[],['mesh','data',wire,null]);
 policy.withGraphics(port,policy.wasm.plaque_surface_mesh);
 assert.deepEqual(calls.splice(0),[['vao','mesh'],['buffer',34962,'data'],['upload',34962,wire,35044],['enable',0],
 ['attr',0,3,5126,false,24,0],['enable',1],['attr',1,3,5126,false,24,12],['vao',null]]);
 for(const index of [0,1,2,3]){
  const kind=policy.actionKinds[Math.max(0,index-1)];
  send('plaque_surface_draw',0,f.id,index,1.001,.08,.45,0,.66,count);
  assert.deepEqual(calls.splice(0),[['clip','depthClip',[1.001,.08]],['sun','sunDirection',[.45,0,.66]],['focus','linkFocus',+!!index],
   ['link','linkBounds',f.uv[kind]],['select',33989],['texture',3553,'art'],['unit','art',5],['vao','mesh'],['draw',4,0,count]]);
 }
 send('plaque_surface_draw',1,f.id,0,1.001,.08,0,0,0,0);
 assert.deepEqual(calls.splice(0),[['clip','depthClip',[1.001,.08]],['select',33989],['texture',3553,'art']]);
}
console.log('PASS all plaque layouts, Float32 meshes, one declared depth clip, cutout focus, artwork, and probe preparation');

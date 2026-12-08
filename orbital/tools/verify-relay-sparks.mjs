import {preparedOpeningShaders} from './fixtures/opening-shader-fixture.mjs';
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const showSources=await preparedOpeningShaders();
const displaySources=nativeProgramRecipes(new Map([[0,showSources('opening_display_sources',new Map())]]),showSources.wasm.opening_display_pipeline);
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindSceneRenderPolicy} from '../web/browser-boundary.mjs';
import {nativeEffectGraphics,nativeProgramRecipes} from '../web/browser-boundary.mjs';

const wav=readFileSync(process.env.ORBITAL_RENDER_SCENE_WASM??new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url));
const scene=await bindFixture(wav);
for(const width of [0,1,800,1920])for(const css of [0,.5,1,375,1280,NaN])for(const edge of [0,1]){
 assert.equal(scene.spark(edge,width,css),(edge?1.55:.65)*(width/Math.max(1,css||width)));
}
for(const pending of [0,1])for(const ready of [0,1])for(const visible of [0,1]){
 assert.equal(Boolean(scene.plan(pending?8:0,0,0,0,0,0,0,0,0,ready,visible,0,0,0)&64),Boolean(pending&&ready&&visible));
}
for(const depth of [false,true])for(const cull of [false,true]){
 const draws=[];let edge,width;
 const gl={drawingBufferWidth:1200,drawingBufferHeight:600,canvas:{clientWidth:800},CULL_FACE:2884,DEPTH_WRITEMASK:2930,TRIANGLES:4,
  createVertexArray(){return {};},getUniformLocation(_,n){return n;},isEnabled(){return cull;},getParameter(){return depth;},
  depthMask(v){draws.push(['depth',v]);},disable(v){draws.push(['disable',v]);},enable(v){draws.push(['enable',v]);},
  uniform1i(_,v){edge=v;},uniform1f(n,v){if(n==='width')width=v;},
  bindVertexArray(){},uniform2fv(){},uniform2f(){},uniform3fv(){},
  drawArrays(mode,first,num){draws.push([mode,first,num,edge,width]);}
 };
 const effects=nativeEffectGraphics(gl,()=>({p:{}}),displaySources,scene);
 effects.bind(4,effects.mesh(4))(()=>{},[1,[1,.1]],[]);
 assert.deepEqual(draws,[['depth',false],...(cull?[['disable',gl.CULL_FACE]]:[]),[4,0,96,1,1.55*1.5],[4,0,96,0,.65*1.5],['depth',depth],...(cull?[['enable',gl.CULL_FACE]]:[])]);
}
console.log('PASS relay visibility, 48 exact width inputs, and both draw strokes with depth/cull restoration');

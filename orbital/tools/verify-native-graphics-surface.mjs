import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {pathToFileURL} from "node:url";
const {nativeBoot,nativeBootGraphicsSurface,nativeGraphicsSurface}=await import(pathToFileURL(process.argv[2]));
const encoded=await readFile(process.argv[3],{encoding:"base64"});
const document={documentElement:{removeAttribute(){},setAttribute(){assert.fail("shell bootstrap failed");}}};
let boot=false;
await nativeBoot(document,{dataset:{wosyShell:encoded,wosyAssets:"{}"}},()=>{boot=true},"?entry=orbital");
assert(boot);
for(const [mode,ext] of [[null,null],["webgl2",null],["webgl2","extension"]]){
 const tokens=[Symbol(),Symbol(),Symbol(),Symbol()];
 const values=[new Int32Array([4096,2048]),8192,4096,"A simulated GPU"];
 const counts=[];
 const canvas={getContext(name,options){
  assert.equal(name,"webgl2");
  assert.deepEqual({...options},{alpha:false,antialias:false,preserveDrawingBuffer:false});
  counts.push("context");
  if(!mode)return null;
  return Object.assign(Object.fromEntries(["MAX_VIEWPORT_DIMS","MAX_TEXTURE_SIZE","MAX_RENDERBUFFER_SIZE"].map((k,i)=>[k,tokens[i]])),{
    getExtension(name){assert.equal(name,"WEBGL_debug_renderer_info");counts.push(name);return ext?{UNMASKED_RENDERER_WEBGL:tokens[3]}:null;},
    getParameter(value){assert(value);counts.push(value);return values[tokens.indexOf(value)];}
  });
 }};
 const {context,capabilities,extensions}=nativeBootGraphicsSurface(document,canvas);
 assert.equal(Boolean(context),Boolean(mode));
 assert.deepEqual(extensions,mode?[Boolean(ext)]:[]);
 assert.deepEqual(capabilities,mode?[...values.slice(0,3),ext?values[3]:null]:[null,null,null,null]);
 assert.equal(counts.length,1+(mode?4:Number(ext))+(ext?1:0));
}
const keys=[["2d"],["desynchronized"],["DPI"],[]];
const layout={getContext(type,attributes){assert.equal(type,"2d");assert.equal(attributes.desynchronized,true);return {DPI:13,getParameter(x){return x*2;}};}};
const alternatives=(k,i)=>i===-1?keys[k].length:k===1?1:-1;
assert.deepEqual(nativeGraphicsSurface(layout,(k,i)=>keys[k][i],alternatives).capabilities,[26]);
assert.throws(()=>nativeGraphicsSurface(layout,(k,i)=>keys[k][i],(k,i)=>i>=0&&k===2?0:alternatives(k,i)),RangeError);
console.log("Authored WOSY WebGL2 configuration, missing context/extension, typed native capability order, independently shaped alternate surface, malformed provider pass");

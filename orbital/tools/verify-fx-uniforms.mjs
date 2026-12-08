import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {bindSceneRenderPolicy,nativeWebGLPort} from '../web/browser-boundary.mjs';
import {bindSceneFixture} from "./fixtures/scene-binding.mjs";
const bindFixture=(...args)=>bindSceneFixture(bindSceneRenderPolicy,...args);
const wasm=readFileSync(process.argv[2]??new URL('../.wosy/artifacts/render_scene/dev/main/main',import.meta.url));
const policy=await bindFixture(wasm);
const calls=[];
const uniform=(name,location,...value)=>calls.push([name,location,...value]);
const gl={
 drawingBufferWidth:1440,drawingBufferHeight:810,canvas:{clientWidth:960},
 getUniformLocation(_p,name){calls.push(['location',name]);return name;},
 useProgram(){calls.push(['program']);},
 uniform1f(loc,x){uniform('f',loc,x);},uniform1i(loc,x){uniform('i',loc,x);},
 uniform2f(loc,x,y){uniform('2f',loc,x,y);},uniform2fv(loc,vs){uniform('2fv',loc,...vs);},
 uniform3fv(loc,vs){uniform('3fv',loc,...vs);},uniform4fv(loc,vs){uniform('4fv',loc,...vs);},
 uniformMatrix3fv(loc,transpose,vs){uniform('m3',loc,transpose,...vs);},
 bindVertexArray(vao){calls.push(['vao',vao]);},drawArrays(...a){calls.push(['draw',...a]);},drawElements(...a){calls.push(['indexed',...a]);},
 depthMask(v){calls.push(['depth',v]);},enable(n){calls.push(['enable',n]);},disable(n){calls.push(['disable',n]);},
 blendFunc(...a){calls.push(['blend',...a]);},isEnabled(){return true;},getParameter(){return true;},
 DEPTH_WRITEMASK:2930,CULL_FACE:2884,
};
const verify=(role,method,input,names,expected,buffer)=>{
 calls.length=0;
 const resources=[{},buffer];
 const port=nativeWebGLPort(gl,{},[],resources);
 policy.withNativePort(port,policy.effectLocations,role);
 assert.deepEqual(calls.splice(0),names.map(name=>['location',name]));
 policy.withNativePort(port,policy[method],...input);
 assert.deepEqual(calls,expected);
 policy.withNativePort(port,policy.effectCommands,role,role===4?96:24);
 const ordered=calls.splice(0);
 assert.equal(policy.effectInputWidth(role),input.length);
 policy.withNumericRecord(Float64Array.from(input),policy.withNativePort,port,policy.effectFrame,role,24,input.length);
 assert.deepEqual(calls.splice(0),ordered);
 policy.withNumericRecord(input,policy.withNativePort,port,policy.effectFrame,role,24,input.length-1);
 assert.deepEqual(calls,[],'partially populated frame must not touch GL');
};
const seq=(n)=>Array.from({length:n},(_,index)=>index+1);
verify(0,'fxReentry',seq(22),['origin','axis','crossX','crossY','basis','optics','roll','heat','clock'],[
 ['program'],['3fv','origin',1,2,3],['3fv','axis',4,5,6],['3fv','crossX',7,8,9],['3fv','crossY',10,11,12],
 ['4fv','basis',15,16,17,18],['2fv','optics',19,20],['2fv','roll',21,22],['f','heat',13],['f','clock',14]
]);
verify(1,'fxPower',[...seq(9),1,1.002,.05],['center','halfExtent','sun','reachable','depthClip'],[
 ['2fv','depthClip',1.002,.05],
 ['3fv','center',1,2,3],['3fv','halfExtent',4,5,6],['3fv','sun',7,8,9],['i','reachable',1]
]);
verify(2,'fxCartridge',[...seq(11),0,.25,1.003,.06],['center','dimensions','turn','sun','reachable','fillLevel','depthClip'],[
 ['2fv','depthClip',1.003,.06],
 ['3fv','center',1,2,3],['3fv','dimensions',4,5,6],['2fv','turn',7,8],['3fv','sun',9,10,11],['f','reachable',0],['f','fillLevel',.25]
]);
verify(3,'fxDebris',[1,2,3,1,.75,4,5,6,1.004,.07],['center','bodyAxes','radius','sun','reachable','depthClip'],[
 ['2fv','depthClip',1.004,.07],
 ['3fv','center',1,2,3],['m3','bodyAxes',false,...seq(9)],['i','reachable',1],['f','radius',.75],['3fv','sun',4,5,6]
],Float32Array.from(seq(9)));
verify(4,'fxSparks',[.5,1.005,.08],['knots[0]','rasterSize','strength','width','edge','depthClip'],[
 ['2fv','depthClip',1.005,.08],
 ['3fv','knots[0]',11,22,33,44,55,66],['2f','rasterSize',1440,810],['f','strength',.5]
],Float32Array.of(11,22,33,44,55,66));
console.log('PASS old exact uniform names, values, native call order and matrix/point arrays across all five effects');

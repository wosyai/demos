import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {nativeUniformPort,nativeWebGLDispatch,nativeWasi} from '../web/browser-boundary.mjs';

const wasm=readFileSync(process.argv[2]??new URL('../.wosy/artifacts/generic_browser_demo/dev/main/main',import.meta.url));
const dispatch=nativeWebGLDispatch();
const {instance}=await WebAssembly.instantiate(wasm,{...dispatch.imports,wasi_snapshot_preview1:nativeWasi('generic port fixture')});
const seen=[];
const program={};
const timeLocation={},seriesLocation={};
const gl={
 useProgram:id=>seen.push(['program',id]),
 uniform2fv:(location,value)=>seen.push(['vector',location,value]),
 uniform1i:(location,value)=>seen.push(['int',location,value]),
};
instance.exports._start();
const port=nativeUniformPort(gl,program,[timeLocation,seriesLocation]);
assert.throws(()=>port.execute(46,0,0,0,0,0),RangeError);
assert.throws(()=>port.execute(1,2,0,0,0,0),RangeError);
assert.throws(()=>instance.exports.show_sample(.125,2.75,4),/outside a submission/);
dispatch.withNativePort(port,instance.exports.show_sample,.125,2.75,4);
assert.deepEqual(seen,[['program',program],['vector',timeLocation,[.125,2.75]],['int',seriesLocation,4]]);
console.log('PASS independent data plot uses the unmodified Orbital WebGL transport');

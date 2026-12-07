// Build-only Wasm inspection; the application provides the logical list.
import {readFileSync} from 'node:fs';
const bytes=readFileSync(process.argv[2]),module=new WebAssembly.Module(bytes),imports={};
let memory,path;
for(const entry of WebAssembly.Module.imports(module)){
 if(entry.kind!=='function')throw new TypeError('Unexpected compiled opening import');
 (imports[entry.module]??=Object.create(null))[entry.name]=()=>{
  throw new Error('Opening resource discovery invoked an unrelated import');
 };
}
imports.native_boot_resource.resource_name=(p,n)=>{
 if(path!==null||n<1||n>512)throw new RangeError('Invalid compiled opening resource');
 path=new TextDecoder('utf-8',{fatal:true}).decode(new Uint8Array(memory.buffer,p,n));
};
const {exports}=new WebAssembly.Instance(module,imports);memory=exports.memory;
const count=exports.opening_resource_count();
if(count<1||count>128)throw new RangeError('Invalid compiled opening resource count');
const names=Array.from({length:count},(_,i)=>{
 path=null;exports.opening_asset_name(i);
 if(path===null)throw new ReferenceError('Opening resource name missing');
 return path;
});
console.log(JSON.stringify(names));

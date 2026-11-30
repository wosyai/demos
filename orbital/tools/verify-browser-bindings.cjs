const {readFileSync}=require("node:fs");
const {parse}=require("internal/deps/acorn/acorn/dist/acorn");
const browser=new Set(("globalThis undefined Infinity NaN Math Object Function Boolean Number String Array BigInt Symbol "+
 "RegExp Date Promise Set WeakSet Map WeakMap ArrayBuffer SharedArrayBuffer DataView Uint8Array Uint8ClampedArray "+
 "Float32Array Float64Array Uint16Array Uint32Array BigUint64Array Int8Array Int16Array Int32Array BigInt64Array "+
 "Error TypeError RangeError ReferenceError SyntaxError AggregateError JSON Intl Reflect Proxy Atomics WebAssembly "+
 "console document window location devicePixelRatio innerWidth innerHeight HTMLElement navigator performance requestAnimationFrame cancelAnimationFrame addEventListener removeEventListener "+
 "WebGL2RenderingContext matchMedia getComputedStyle fetch URL URLSearchParams TextDecoder TextEncoder Image ImageData "+
 "createImageBitmap ResizeObserver IntersectionObserver MutationObserver CSS AudioContext AudioBuffer Blob File Event "+
 "CustomEvent PointerEvent MouseEvent WheelEvent AbortController AbortSignal FontFace DOMException Response Request Headers structuredClone "+
 "setInterval clearInterval setTimeout clearTimeout queueMicrotask parseFloat parseInt isNaN isFinite "+
 "encodeURIComponent decodeURIComponent atob btoa crypto history screen localStorage sessionStorage FormData"+
 " OffscreenCanvas HTMLCanvasElement HTMLImageElement DOMMatrix Worker MessageChannel").split(/\s+/));
const ids=new Set(), declarations=new WeakSet();
const scopes=new Set(["Program","BlockStatement","CatchClause","ForStatement","ForOfStatement","ForInStatement","SwitchStatement","ClassExpression","ClassDeclaration","StaticBlock"]);
const isFn=n=>/^(Function|ArrowFunction)(Declaration|Expression)$/.test(n.type);
function lint(filename){
 const src=readFileSync(filename,"utf8"),ast=parse(src,{ecmaVersion:"latest",sourceType:"module",locations:true});
 const unresolved=[];
 const mk=(outer,fn)=>({outer,fn,names:new Set()});
 const put=(sc,node)=>{if(node){declarations.add(node);sc.names.add(node.name);}};
 function entries(n,visit){
  Object.keys(n).forEach(key=>{
   const v=n[key];if(Array.isArray(v)){for(const item of v)if(item&&item.type)visit(item,key);}
   else if(v&&v.type)visit(v,key);
  });
 }
 function bind(n,sc){
  if(!n)return;
  if(n.type==="Identifier"){put(sc,n);return;}
  if(n.type==="RestElement"){bind(n.argument,sc);return;}
  if(n.type==="AssignmentPattern"){bind(n.left,sc);return;}
  if(n.type==="ObjectPattern"){for(const p of n.properties)bind(p.value??p.argument,sc);return;}
  if(n.type==="ArrayPattern"){for(const e of n.elements)bind(e,sc);return;}
  throw Error("Unexpected binding "+n.type);
 }
 function first(n,out,depth=0){
  const f=isFn(n),sc=f||scopes.has(n.type)?mk(out,f||n.type==="Program"):out;
  if(n.type==="VariableDeclaration"){
   let target=sc;if(n.kind==="var")while(target&&!target.fn)target=target.outer;
   for(const d of n.declarations)bind(d.id,target);
  }
  if(f){
   if(n.type==="FunctionDeclaration")put(out,n.id);
   if(n.id)put(sc,n.id);
   if(n.type!=="ArrowFunctionExpression")sc.names.add("arguments");
   for(const param of n.params)bind(param,sc);
  }
  if(n.type==="ClassDeclaration")put(out,n.id);
  if(n.type==="ClassDeclaration"||n.type==="ClassExpression")put(sc,n.id);
  if(n.type==="CatchClause")bind(n.param,sc);
  if(n.type==="ImportDeclaration")for(const b of n.specifiers)put(sc,b.local);
  const row={n,sc,children:[]};
  entries(n,(x,k)=>row.children.push([first(x,sc,depth+1),k]));
  return row;
 }
 function second(row,parent,key){
  const n=row.n;
  if(n.type==="Identifier"&&!declarations.has(n)){
   const p=parent;
   const nonref= (key==="property"&&(p.type==="MemberExpression"||p.type==="OptionalMemberExpression")&&!p.computed)
    ||(key==="key"&&["Property","MethodDefinition","PropertyDefinition"].includes(p.type)&&!p.computed)
    || key==="label" || p.type==="MetaProperty" || p.type==="ImportSpecifier"
    || (p.type==="ExportSpecifier"&&key==="exported") || p.type==="ExportAllDeclaration";
   if(!nonref){
    let scope=row.sc;
    while(scope&&!scope.names.has(n.name))scope=scope.outer;
    if(!scope&&!browser.has(n.name))unresolved.push([n.loc.start.line,n.loc.start.column+1,n.name]);
   }
  }
  for(const [child,k] of row.children)second(child,n,k);
 }
 second(first(ast,null),null,"");
 for(const entry of unresolved)console.log(filename+":"+entry[0]+":"+entry[1]+": "+entry[2]);
 return unresolved.length;
}
let count=0;
for(const path of process.argv.slice(2))count+=lint(path);
process.exitCode=count?1:0;

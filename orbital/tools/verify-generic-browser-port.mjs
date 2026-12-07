import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {nativeWasmModule,nativeWasmInterlinks,nativeWebGLPort,nativeWebGLDispatch,nativeDOMStyle,nativeDocument,nativeTextFields,nativeStringStorage,nativeUrlHistory,nativeWasi,nativeResourcePort,prepareNativePresentationResources} from '../web/browser-boundary.mjs';

const wasm=readFileSync(process.argv[2]??new URL('../.wosy/artifacts/generic_browser_demo/dev/main/main',import.meta.url));
const dispatch=nativeWebGLDispatch(), style=nativeDOMStyle();
const rootAttrs=new Map(),attrs=new Map(),status={textContent:"",style:{},setAttribute:(key,value)=>attrs.set(key,value)};
const bound=[];
status.addEventListener=(name,fn,options)=>bound.push([name,fn,options,"element"]);
const notices=[],frames=[],realm={
 parent:{postMessage:(payload,origin)=>frames.push([payload,origin])},
 location:{origin:"https://example.invalid"},
 addEventListener:(name,fn,options)=>bound.push([name,fn,options,"window"]),
 CustomEvent:class {constructor(type,{detail}){this.type=type;this.detail=detail;}},
 dispatchEvent:({type,detail})=>notices.push([type,detail])
};
const document={title:"",defaultView:realm,documentElement:{setAttribute:(k,v)=>rootAttrs.set(k,v)},getElementById:id=>id==="plot-status"?status:null};
const dom=nativeDocument(document),resource=nativeResourcePort(),urls=[];
const history=nativeUrlHistory({
 location:{href:"https://example.invalid/data?x=17"},
 history:{replaceState:(_state,_title,url)=>urls.push(url.href)},
});
const imports={...dispatch.imports,...style.imports,...dom.imports,...history.imports,...resource.imports,wasi_snapshot_preview1:nativeWasi('generic port fixture')};
const module=new WebAssembly.Module(wasm);
const provider=new WebAssembly.Instance(module,{...imports,measurement_source:{sample_profile(){assert.fail("Provider export must not call the unlinked import");}}}).exports;
const links=[["measurement_source",17]],producers=new Map([[17,provider]]);
const moduleImports={...imports,...nativeWasmInterlinks(module,links,producers)};
await assert.rejects(()=>nativeWasmModule(module,moduleImports,{name:"missing-native-entry",requireZero:true,delayed:false}),WebAssembly.LinkError);
const instance=await nativeWasmModule(module,moduleImports,{name:"_start",requireZero:false,delayed:true},exports=>{
 assert(exports.memory instanceof WebAssembly.Memory);
 dispatch.attach(exports.memory);style.attach(exports.memory);dom.attach(exports.memory);history.attach(exports.memory);resource.attach(exports.memory);
});
assert.equal(instance.exports.linked_sample(20.25),41.5);
assert.equal(instance.exports.linked_sample(-1.125),-1.25);
assert.throws(()=>nativeWasmInterlinks(module,links,new Map()),ReferenceError);
assert.throws(()=>nativeWasmInterlinks(module,links,new Map([[17,{}]])),WebAssembly.LinkError);
assert.throws(()=>nativeWasmInterlinks(module,[...links,...links],producers),RangeError);
assert.throws(()=>nativeWasmInterlinks(module,[["unused",17]],producers),WebAssembly.LinkError);
const seen=[];
const program={};
const timeLocation={},seriesLocation={};
const gl={
 getUniformLocation:(id,name)=>{assert.equal(id,program);return {sample:timeLocation,seriesId:seriesLocation}[name];},
 useProgram:id=>seen.push(['program',id]),
 uniform2fv:(location,value)=>seen.push(['vector',location,value]),
 uniform1i:(location,value)=>seen.push(['int',location,value]),
};
instance.initialize();
assert.throws(()=>instance.initialize(),/already invoked/);
assert.throws(()=>dom.registerEvents(null,instance.exports.bind_plot_status),TypeError);
dom.registerEvents((slot,op)=>instance.exports.plot_event(slot,op),instance.exports.bind_plot_status);
assert.deepEqual(bound.map(([name,,options,scope])=>[name,options,scope]),[
 ["click",{capture:false,passive:false},"element"],["pointermove",{capture:true},"window"],
]);
let suppressed=0;
instance.exports.plot_event(7,34); // No browser event exists outside its synchronous listener.
assert.equal(suppressed,0);
for(const [,dispatch] of bound)dispatch({preventDefault(){suppressed++;}});
assert.equal(suppressed,2);
dom.renderText(instance.exports.publish_plot_signal);
assert.deepEqual(notices,[["plot:composed","ready"]]);
assert.deepEqual(frames,[[{series:"density",unit:"kg/m³"},"https://example.invalid"]]);

const captionMemory=new WebAssembly.Memory({initial:1});
const captions=nativeTextFields(3);
const captionBytes=new TextEncoder().encode("λ · kg/m³");
new Uint8Array(captionMemory.buffer).set(captionBytes,10);
captions.attach(captionMemory);
assert.deepEqual(captions.collect(()=>{
 captions.select(0);captions.append(10,2);
 captions.select(2);captions.append(10,4,2);captions.append(10,captionBytes.length-6,6);
 return 1;
}),["λ",""," · kg/m³"]);
assert.equal(captions.collect(()=>0),null);
assert.throws(()=>captions.append(10,1),RangeError);
assert.throws(()=>captions.collect(()=>captions.select(3)),RangeError);
assert.throws(()=>captions.collect(()=>{captions.select(0);captions.append(65535,2);}),RangeError);
assert.throws(()=>captions.collect(()=>captions.collect(()=>1)),/nested/i);

const strings=new Map();
let mayRead=true;
const preferences=nativeStringStorage(()=>{
 if(!mayRead)throw new Error("Denied fixture storage");
 return {getItem:k=>strings.get(k),setItem:(k,v)=>strings.set(k,v)};
});
const store=preferences.imports.native_string_storage;
preferences.attach(captionMemory);
store.write(10,2,12,captionBytes.length-2);
store.select(10,2);
assert.equal(store.length()," · kg/m³".length);
assert.equal(store.unit_at(1),"·".charCodeAt(0));
assert.equal(strings.get("λ")," · kg/m³");
mayRead=false;
store.select(10,2);
assert.equal(store.length(),0);
store.write(10,2,12,captionBytes.length-2);
assert.throws(()=>store.select(65535,2),RangeError);

const port=nativeWebGLPort(gl,program);
dispatch.withNativePort(port,instance.exports.declare_plot_input);
assert.throws(()=>port.execute(46,0,0,0,0,0),RangeError);
assert.throws(()=>port.execute(1,2,0,0,0,0),RangeError);
assert.throws(()=>instance.exports.show_sample(.125,2.75,4),/outside a submission/);
dispatch.withNativePort(port,instance.exports.show_sample,.125,2.75,4);
assert.deepEqual(seen,[['program',program],['vector',timeLocation,[.125,2.75]],['int',seriesLocation,4]]);
const transform=Float32Array.of(1,0,0,0,1,0,2,3,1), plotPoints=Float32Array.of(1,3,5,2,7,8);
const rendered=[];
const dataPort=nativeWebGLPort({
 getUniformLocation:(_p,name)=>name,
 uniformMatrix3fv:(loc,transpose,value)=>rendered.push([loc,transpose,[...value]]),
 uniform3fv:(loc,value)=>rendered.push([loc,[...value]]),
},program,[],[transform,plotPoints]);
dispatch.withNativePort(dataPort,instance.exports.declare_plot_geometry);
dispatch.withNativePort(dataPort,instance.exports.show_plot_geometry);
assert.deepEqual(rendered,[['matrix',false,[...transform]],['values',[...plotPoints]]]);
const props=new Map(),layer={style:{getPropertyValue:key=>props.get(key),setProperty:(key,value)=>props.set(key,value)}};
style.submit(layer,instance.exports.place_plot_label,12.346);
assert.deepEqual([...props], [['left','12.35px']]);
assert.throws(()=>instance.exports.show_plot_document(),RangeError);
dom.renderText(instance.exports.show_plot_document);
assert.equal(dom.lookupNode(instance.exports.select_plot_status),status);
assert.equal(dom.lookupNode(()=>{}),null);
assert.throws(()=>instance.exports.select_plot_status(),Error);
assert.equal(document.title,"Scientific sample plot");
assert.equal(status.textContent,"Samples ready");
dom.renderText(instance.exports.plot_display_count,132,15);
assert.equal(status.textContent,"Samples: 132");
assert.equal(status.style.transform,"rotate(15deg)");
assert.deepEqual([...attrs],[["data-diagram","polar"]]);
assert.deepEqual([...rootAttrs],[["data-plot-state","ready"]]);
instance.exports.bookmark_plot_state();
assert.deepEqual(urls,["https://example.invalid/data?x=17&series=profiles"]);
const base="https://example.invalid/data/";
const dataset=instance.exports.plot_dataset;
assert.equal(resource.resolve({"data/samples.csv":"./samples.74f1.csv"},base,dataset).href,"https://example.invalid/data/samples.74f1.csv");
const directory=resource.resolve({"data/samples.csv":"./series.f601/"},base,dataset);
assert.equal(new URL("part-1.csv",directory).href,"https://example.invalid/data/series.f601/part-1.csv");
assert.throws(()=>resource.resolve({},base,dataset),ReferenceError);
assert.throws(()=>resource.resolve({"data/samples.csv":"../samples.csv"},base,dataset),TypeError);
assert.throws(()=>resource.resolve({"data/samples.csv":"https://example.invalid/samples.csv"},base,dataset),TypeError);
assert.throws(()=>resource.resolve({"data/samples.csv":"./samples.csv"},base,()=>{dataset();dataset();}),RangeError);
console.log('PASS independent data plot uses the unmodified WebGL, document and history transport');

const loadCalls=[];
const figure={width:320};
const loadPlan={
 fonts:[{family:"Plot Serif",url:new URL("https://example.invalid/f.woff2"),weight:400}],
 image:new URL("https://example.invalid/mark.webp"),timeout:1000,timeoutMessage:"Plot assets timed out",
 loadFont:async(...v)=>loadCalls.push(["font",...v]),loadImage:async url=>{loadCalls.push(["image",url]);return figure;},
};
assert.equal(await prepareNativePresentationResources(loadPlan),figure);
assert.deepEqual(loadCalls,[["font","Plot Serif",new URL("https://example.invalid/f.woff2"),400],["image",new URL("https://example.invalid/mark.webp")]]);
await assert.rejects(()=>prepareNativePresentationResources({...loadPlan,timeout:1,loadImage:()=>new Promise(()=>{})}),/Plot assets timed out/);
console.log('PASS generic visual-resource loading order and timeout text supplied by the caller');

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
loader=namespace orbital "browser_component_load.w";
link=namespace orbital "single_browser_opening_link.w";
resources=namespace orbital "single_browser_opening_resources.w";
document=namespace orbital "single_browser_opening_document.w";
shaders=namespace orbital "single_browser_opening_shader_parts.w";
handoff=namespace orbital "single_browser_opening_handoff.w";
event_port=namespace orbital "single_browser_opening_events.w";
session_fetch=namespace orbital "single_browser_session_fetch.w";

# SOURCE: The only accepted selector is instantiated with all four of its
# SOURCE: original host namespaces. A missing document event port is fatal.
# OWNERSHIP: Nothing is started until the selector returns its exact route.
i32 stage=0;
i32 selector=0;
i32 selected=-1;
i32 selected_owner=0;
i32 selected_events=0;
unit() release_providers=fn{
 io.release(selected_owner);io.release(selected_events);
 selected_owner=0;selected_events=0;
};
unit() failed_load=fn{
 release_providers();stage=-1;
};
# SOURCE: The executable URL comes from the pinned package entry, not JS game logic.
i32() declared=fn{
 i32 doc=io.root(0);i32 method=io.get(doc,"querySelector");
 i32 key=io.string("meta[data-wosy-select-opening]");
 i32 node=if(method>1){io.call1(doc,"querySelector",io.handle(key))}else{0};
 i32 ready=if(node>1){1}else{0};
 io.release(node);io.release(key);io.release(method);io.release(doc);ready
};
i32(i32,i32) load_from_document=fn(owner,events){
 if(stage!=0){-1}else{
  if(owner<=1||events<=1){stage=-1;-1}else{
   i32 doc=io.root(0);
   i32 selector_node=io.string("meta[data-wosy-select-opening]");
   i32 node=io.call1(doc,"querySelector",io.handle(selector_node));
   i32 field=io.string("data-wosy-select-opening");
   i32 url=if(node>1){io.call1(node,"getAttribute",io.handle(field))}else{0};
   io.release(field);io.release(node);io.release(selector_node);io.release(doc);
   if(url<=1){io.release(url);stage=-1;-1}else{
    i32 fetch=io.root(16);
    i32 request=io.invoke1(fetch,io.handle(url));
    selected_owner=io.retain(owner);selected_events=io.retain(events);
    stage=3;io.settle(request,325,328);
    io.release(request);io.release(fetch);io.release(url);1
   }
  }
 }
};
i32(i32,i32,i32) begin=fn(module,owner,events){
 if(stage!=0){-1}else{
  if(module<=1||owner<=1||events<=1){stage=-1;-1}else{
   i32 scope=wasm.import_object();
   bool linked=link.query_namespace(scope,owner)==1&&
    resources.install(scope,owner)&&document.install(scope,owner,events)&&shaders.install(scope,owner);
   if(!linked){io.release(scope);stage=-1;-1}else{
    stage=1;loader.instantiate(module,scope,323,324);io.release(scope);1
   }
  }
 }
};
unit(i32,i32) event=fn(tag,value){
 if(stage==3&&tag==325){
  if(loader.bytes(value,326,328)!=1){failed_load();}else{stage=4;};
 }else{if(stage==4&&tag==326){
  stage=5;loader.compile(value,327,328);
 }else{if(stage==5&&tag==327){
  stage=0;begin(value,selected_owner,selected_events);release_providers();
 }else{if(stage>=3&&stage<=5&&tag==328){failed_load();};};};};
 if(stage==1){
  if(tag==324){stage=-1;}else{if(tag==323){
   i32 exports=wasm.exports(value);
   i32 route=if(exports>1&&resources.attach(exports)==1&&shaders.attach(exports)&&document.attach(exports)==1&&event_port.attach(exports)==1){
    handoff.select(exports)
   }else{-1};
   i32 ready=if(route>=0){io.get(exports,"browser_boot_ready")}else{0};
   if(route<0||ready<=1){io.release(exports);stage=-1;}
   else{
    io.release(io.call0(exports,"browser_boot_ready"));
    selector=exports;selected=route;stage=2;session_fetch.start(exports,route);
   };
   io.release(ready);
  };};
 };
};
i32() state=fn{stage};
i32() current_route=fn{if(stage==2){selected}else{-1}};
i32() runtime_exports=fn{if(stage==2){selector}else{0}};
%%end

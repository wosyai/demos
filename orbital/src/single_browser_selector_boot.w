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

# SOURCE: The only accepted selector is instantiated with all four of its
# SOURCE: original host namespaces. A missing document event port is fatal.
# OWNERSHIP: Nothing is started until the selector returns its exact route.
i32 stage=0;
i32 selector=0;
i32 selected=-1;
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
 if(stage==1){
  if(tag==324){stage=-1;}else{if(tag==323){
   i32 exports=wasm.exports(value);
   i32 route=if(exports>1&&resources.attach(exports)==1&&shaders.attach(exports)&&document.attach(exports)==1){
    handoff.select(exports)
   }else{-1};
   i32 ready=if(route>=0){io.get(exports,"browser_boot_ready")}else{0};
   if(route<0||ready<=1){io.release(exports);stage=-1;}
   else{
    io.release(io.call0(exports,"browser_boot_ready"));
    selector=exports;selected=route;stage=2;
   };
   io.release(ready);
  };};
 };
};
i32() state=fn{stage};
i32() current_route=fn{if(stage==2){selected}else{-1}};
i32() runtime_exports=fn{if(stage==2){selector}else{0}};
%%end

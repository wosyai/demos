%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
wasm=namespace orbital "browser_wasm.w";
load=namespace orbital "browser_component_load.w";
link=namespace orbital "single_browser_opening_link.w";
bindings=namespace orbital "single_browser_session_imports.w";
handoff=namespace orbital "single_browser_opening_handoff.w";

# SOURCE: Start the canonical session only when all real providers are linked.
# OWNERSHIP: The import object lives through the asynchronous instantiation and
# OWNERSHIP: the module exports are retained only after the route agrees.
i32 stage=0;
i32 active=0;
i32 expected_route=-1;
i32 options=-1;

i32(i32,i32,i32,i32,i32,i32,i32) begin=fn(module,route,engine,menu,relay,trace,owner){
 if(stage!=0){-1}else{
  if(module<=1||route<0||route>1||owner<=1){stage=-1;-1}else{
   i32 scope=wasm.import_object();
   bool ready=bindings.bind_application(scope,engine,menu,relay,trace)&&
     bindings.bind_lifecycle(scope,owner)&&link.session_namespace(scope,owner)==1;
   if(!ready){io.release(scope);stage=-1;-1}else{
    expected_route=route;stage=1;
    load.instantiate(module,scope,321,322);
    io.release(scope);1
   }
  }
 }
};
unit(i32,i32) event=fn(tag,value){
 if(stage==1){
  if(tag==322){stage=-1;}else{if(tag==321){
    i32 exports=wasm.exports(value);
    handoff.Choice selected=handoff.qualify(exports,expected_route);
    if(selected.route!=expected_route){io.release(exports);stage=-1;}
    else{active=exports;options=selected.options;stage=2;};
  };};
 };
};
i32() state=fn{stage};
i32() flight_exports=fn{if(stage==2){active}else{0}};
i32() selected_options=fn{if(stage==2){options}else{-1}};
%%end

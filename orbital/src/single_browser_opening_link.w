%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
query=namespace orbital "single_browser_opening_query.w";

# SOURCE: Install the existing selector's option callbacks, then accept its actual
# SOURCE: exported memory after instantiation. No release is qualified by this alone.
i32(i32,i32) query_namespace=fn(imports,host_exports){
 if(imports<=1||host_exports<=1){0}else{if(query.install(imports,host_exports)){1}else{0}}
};
i32(i32) accept_selector=fn(opening_exports){
 if(opening_exports<=1){0}else{
  i32 route=io.get(opening_exports,"opening_native_request");
  i32 resources=io.get(opening_exports,"opening_resource_count");
  bool expected=route>1&&resources>1;
  io.release(route);io.release(resources);
  if(expected){query.attach_memory(opening_exports)}else{0}
 }
};
i32(i32,i32) session_namespace=fn(imports,host_exports){
 if(imports<=1||host_exports<=1){0}else{if(query.install_session(imports,host_exports)){1}else{0}}
};
i32(i32) accept_session=fn(session_exports){
 if(session_exports<=1){0}else{
  i32 options=io.get(session_exports,"opening_native_options");
  i32 fields=io.get(session_exports,"opening_native_field");
  i32 reason=io.get(session_exports,"session_opening_failure");
  bool expected=options>1&&fields>1&&reason>1;
  io.release(options);io.release(fields);io.release(reason);
  if(expected){query.attach_session(session_exports)}else{0}
 }
};
%%end

%%start
std=namespace std "bootstrap.w";
io=namespace orbital "browser_device.w";
document=namespace orbital "single_browser_opening_menu_document.w";

# OWNERSHIP: The pinned Flight Session chooses the phase. The existing Menu
# OWNERSHIP: owns its authored text and controls the corresponding document receipt.
i32(i32,i32) reflect=fn(session,menu){
 if(session<=1||menu<=1){0}else{
  i32 receipt=io.call4(session,"session",io.scalar(0.0),io.scalar(0.0),io.scalar(0.0),io.scalar(0.0));
  f64 phase=io.numeric(receipt);io.release(receipt);
  if((phase!=0.0&&phase!=1.0&&phase!=2.0)||document.begin(menu)!=1){0}else{
   io.release(io.call1(menu,"flight_document_phase",io.scalar(phase)));
   document.finish()
  }
 }
};
%%end

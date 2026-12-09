%%start
control=namespace orbital "controls.w";
i32() control_contract=fn{
 control.clear();i32 failures=0;
 control.key(4,1);if(control.command_mask()!=4||control.rotation_key()!=0.0){failures=failures|1;};control.clear();
 control.key(6,1);if(control.command_mask()!=8||control.rotation_key()!=0.0){failures=failures|2;};control.clear();
 control.key(0,1);if(control.command_mask()!=0||control.rotation_key()!=-1.0){failures=failures|4;};control.clear();
 control.key(2,1);if(control.command_mask()!=0||control.rotation_key()!=1.0){failures=failures|8;};control.clear();
 control.key(1,1);if(control.command_mask()!=1||control.rotation_key()!=0.0){failures=failures|16;};control.clear();
 control.key(3,1);if(control.command_mask()!=2||control.rotation_key()!=0.0){failures=failures|32;};control.clear();
 control.key(5,1);if(control.command_mask()!=16||control.rotation_key()!=0.0){failures=failures|64;};control.clear();
 control.key(7,1);if(control.command_mask()!=32||control.rotation_key()!=0.0){failures=failures|128;};control.clear();
 control.stick(0,390.0,175.0,-100.0);
 if(control.axis(0)!=0.0||control.axis(1)!=1.0||control.axis(6)!=0.0){failures=failures|256;};
 control.stick(1,390.0,100.0,-100.0);
 if(control.axis(0)<=0.0||control.axis(1)!=1.0||control.axis(6)<=0.0){failures=failures|512;};
 control.release(0);if(control.axis(1)!=0.0||control.axis(0)<=0.0||control.axis(6)<=0.0){failures=failures|1024;};
 control.release(1);if(control.axis(1)!=0.0||control.axis(0)!=0.0||control.axis(6)!=0.0){failures=failures|2048;};
 control.pointer(20.0,-12.0,1);
 if(control.axis(2)<=0.0||control.axis(3)<=0.0||control.axis(0)!=0.0||control.axis(1)!=0.0){failures=failures|4096;};
 control.clear();failures
};
%%end

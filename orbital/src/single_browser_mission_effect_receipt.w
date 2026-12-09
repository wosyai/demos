%%start
# OWNERSHIP: Effects from the pinned Mission callback are acknowledged only by a
# OWNERSHIP: completed consumer. Overlay op 2 is not part of the non-visor transaction.
struct copy Effects {
 bool relay;bool captions;bool controls;bool redraw;
}
Effects empty={.relay=false;.captions=false;.controls=false;.redraw=false;};
Effects pending=empty;
i32 mission_owner=0;
i32(i32,i32) enqueue=fn(owner,operation){
 if(owner<=1||(mission_owner>1&&owner!=mission_owner)){0}else{
  if(operation<0||operation>5||operation==2){-1}else{
   mission_owner=owner;
   if(operation==0){pending.relay=true;};
   if(operation==1||operation==5){pending.captions=true;};
   if(operation==3){pending.controls=true;};
   if(operation==4){pending.redraw=true;};
   1
  }
 }
};
Effects(i32) take=fn(owner){
 if(owner<=1||mission_owner!=owner){empty}else{
  Effects row=pending;pending=empty;mission_owner=0;row
 }
};
%%end

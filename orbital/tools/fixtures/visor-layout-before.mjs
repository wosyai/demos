export function visorLayout(width,height,coarse,safe={left:0,right:0,top:0,bottom:0},leaveWindow=false,statusSlot=0){
 if(width<260||height<250)return null;
 const portrait=width<650,low=height<480;
 const left=Math.max(safe.left+9,10),right=Math.max(safe.right+9,10);
 const top=Math.max(safe.top+54,low?53:72);
 const capacity=width-left-right;
 const sideBySide=low&&width>=440;
 const routeW=Math.min(sideBySide?capacity*.54:portrait?capacity*.88:387,capacity),routeH=height<350&&width<440?84:low?108:113;
 const statusW=Math.min(sideBySide?capacity*.40:portrait?capacity*.69:241,capacity);
 const statusH=height<350&&width<440?48:54;
 const routeY=leaveWindow&&portrait?Math.max(top,height*.26):top;
 const status=statusSlot===1?[left,routeY+routeH+8,statusW,statusH]:
   [width-right-statusW,sideBySide?top+8:coarse||portrait?Math.max(top+routeH+7,height-Math.max(148,safe.bottom+125)-statusH):top+8,statusW,statusH];
 return {
  route:[left,routeY,routeW,routeH],
  status,
  alertW:Math.min(255,capacity*.82),alertH:37,
  width,height,portrait,low,
 };
}

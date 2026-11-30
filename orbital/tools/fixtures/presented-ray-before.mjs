export function screenRay(x,y,{basis:[a,b,c,d],optics:[ox,oy],roll:[r,s]}) {
 const px=x/ox,py=y/oy;
 const xx=r*px-s*py,yy=s*px+r*py;
 const qy=c*yy+d,qz=d*yy-c;
 return [a*xx-b*qz,qy,b*xx+a*qz];
}

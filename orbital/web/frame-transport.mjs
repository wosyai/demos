export function borrowRow(Type, memory) {
 let row, previousBuffer, previousOffset, previousCount;
 return (offset,count)=>{
  const buffer=memory().buffer;
  if(buffer!==previousBuffer||offset!==previousOffset||count!==previousCount){
   row=new Type(buffer,offset,count);previousBuffer=buffer;previousOffset=offset;previousCount=count;
  }
  return row;
 };
}
export function presentationPair(drawFallback) {
 function make() {
  const eye=new Float32Array(3),basis=new Float32Array(4),optics=new Float32Array(2),roll=new Float32Array(2);
  const pose=new Float64Array(38),suitPose=new Float64Array(38),depthClip=new Float64Array(2),equipment=new Float32Array(15);
  const earth=new Float64Array(4),camera={eye:new Float64Array(3),yaw:0,pitch:0};
  const rect={left:0,top:0,width:0,height:0};
  const options={camera,optics,roll};
  const s={eye,basis,optics,roll,pose,suitPose,depthClip,equipment,rect,options,earth,body:null,eva:false,
   drawOccluder:program=>s.body?s.body.draw(s.suitPose,s.options):drawFallback(program,s.eva,s.pose)};
  return s;
 }
 const slots=[make(),make()];let front=0;
 return { write(){return slots[front^1];},commit(){front^=1;return slots[front];} };
}

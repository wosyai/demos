import {ApolloPose as Stock,ProceduralPose as Generated} from '../../web/browser-boundary.mjs';

// The physical probes need joint labels; rendering consumes only GPU pose receipts.
const sides=['Left','Right',null,'LeftLeg','RightLeg'];
const arm=['shoulder','elbow','wrist','palm','requested'];
const leg=['hip','knee','ankle','ball'];
function withObserver(Base, count){
 return class extends Base {
  solve(frame,options={}){
   const joints=Object.fromEntries(sides.slice(0,count).filter(Boolean).map(key=>[key,{}]));
   const rig=this.rig, native=rig.handPolicy;
   const report=(side,lane,value)=>{
    const row=joints[sides[side]], names=side<2?arm:leg;
    row[Array.isArray(value)?names[lane]:side<2?'error':'mode']=value;
   };
   let pose;
   this.rig={...rig,handPolicy:{...native,solvePose(ports,...args){
    return native.solvePose({...ports,reportScalar:report,reportVector(side,lane,value){
     if(side===2)ports.reportVector(side,lane,value);else report(side,lane,value);
    }},...args.slice(0,-1),true);
   }}};
   try{pose=super.solve(frame,options);}finally{this.rig=rig;}
   const {detailedHand,...receipt}=pose;
   return count===5?{...receipt,joints,activeGrip:pose.pressureGrip}:{...receipt,joints,detailedHand};
  }
 };
}
export const ApolloPose=withObserver(Stock,5);
export const ProceduralPose=withObserver(Generated,2);


// Numerical world-basis comparisons borrow the real native rig receipt. The
// normal browser path submits the computed suit pose and never asks for this.
export function observeRigBasis(instance,read,handPolicy,frame){
 const p=read(()=>instance.avatar_facing(...handPolicy.rigFrame(frame,1)));
 if(!p||p.length!==18)throw Error("Invalid WOSY avatar basis fixture");
 const at=i=>({forward:[...p.slice(i,i+3)],up:[...p.slice(i+3,i+6)],right:[...p.slice(i+6,i+9)]});
 return {body:at(0),head:at(9)};
}

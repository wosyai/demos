import {ApolloPose as Stock,ProceduralPose as Generated} from '../../web/browser-boundary.mjs';

// The physical probes need joint labels; rendering consumes only GPU pose receipts.
const sides=['Left','Right',null,'LeftLeg','RightLeg'];
const arm=['shoulder','elbow','wrist','palm','requested'];
const leg=['hip','knee','ankle','ball'];
function withObserver(Base, count){
 return class extends Base {
  solve(frame,options={}){
   const joints=Object.fromEntries(sides.slice(0,count).filter(Boolean).map(key=>[key,{}]));
   const pose=super.solve(frame,{...options,observePose(side,lane,value){
    const row=joints[sides[side]], names=side<2?arm:leg;
    row[Array.isArray(value)?names[lane]:side<2?'error':'mode']=value;
   }});
   const {detailedHand,...receipt}=pose;
   return count===5?{...receipt,joints,activeGrip:pose.pressureGrip}:{...receipt,joints,detailedHand};
  }
 };
}
export const ApolloPose=withObserver(Stock,5);
export const ProceduralPose=withObserver(Generated,2);

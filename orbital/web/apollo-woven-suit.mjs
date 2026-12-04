import {readShader,composeShader} from "./browser-boundary.mjs";
const [glsl1,glsl3,glsl4,glsl5,glsl6,glsl7,glsl8,glsl9,glsl2]=await Promise.all([
 readShader(new URL("./shaders/apollo-woven-suit-vertex-1.glsl",import.meta.url)),
 readShader(new URL("./shaders/apollo-woven-suit-fragment-variant-3.glsl",import.meta.url)),
 readShader(new URL("./shaders/apollo-woven-suit-fragment-variant-4.glsl",import.meta.url)),
 readShader(new URL("./shaders/apollo-woven-suit-fragment-variant-5.glsl",import.meta.url)),
 readShader(new URL("./shaders/apollo-woven-suit-fragment-variant-6.glsl",import.meta.url)),
 readShader(new URL("./shaders/apollo-woven-suit-fragment-variant-7.glsl",import.meta.url)),
 readShader(new URL("./shaders/apollo-woven-suit-fragment-variant-8.glsl",import.meta.url)),
 readShader(new URL("./shaders/apollo-woven-suit-fragment-variant-9.glsl",import.meta.url)),
 readShader(new URL("./shaders/apollo-woven-suit-fragment-2.glsl",import.meta.url))
]);
// GLB semantic names and lane layouts for the typed WOSY pose receipt.
const sideName=["Left","Right"],jointNames=[
 "Neck","UpperLeg","LowerLeg","FootAnkle","FootBall","ArmUpper","ArmLower","HandWrist","HandPalm",
 "Shoulder","HandIndexMetacarpal","HandLittleMetacarpal"
];
const armDiagnostic=["shoulder","elbow","wrist","palm","requested"];
const legDiagnostic=["hip","knee","ankle","ball"];

function resolvePose(suit,frame,options,stock){
 const {rig,palette}=suit;
 const arms=[{},{}],legs=[{},{}],legPackets=[],stylePackets=[];
 let contactRow,controlRows,plume,helmetForward;
 const names=side=>sideName[side];
 const profile=side=>suit.mmuGrip[names(side)];
 const knuckles=side=>suit.knuckles[names(side)];
 const readers=[
  (_side,n)=>frame[n],(_side,n)=>options.wrist[n],(_side,n)=>options.gripForward[n],
  (_side,n)=>contactRow[n],(side,n)=>(legPackets[side]??=rig.legPosePacket(side))[n],
  (side,n)=>controlRows[side][n],(side,n)=>profile(side).local[n],(side,n)=>profile(side).bends[n],
  (joint,n)=>suit.globals[joint][n],(side,n)=>stylePackets[side][n],
  null,
  (side,n)=>{
   const row=profile(side);
   if(n===0)return Number(Boolean(row));
   return [row.thumb[0],...row.thumb[1],row.opposition][n-1];
  },
 ];
 const contactSource=[
  ()=>options.contact,()=>rig.stationGrip(frame),()=>rig.stationGrip(frame,true)
 ];
 const ports={
  read(kind,side,lane){return readers[kind](side,lane);},
  jointIndex(side,part){
   const key=(names(side)??"")+jointNames[part],id=suit.names.get(key);
   if(id===undefined)throw Error("Incomplete Apollo skeleton: "+key);
   return id;
  },
  selectContact(kind){
   const c=contactSource[kind]();
   contactRow=c?[...c.center,...c.wrist,c.up?.[0],c.up?.[1],c.up?.[2],
    c.direction?.[0],c.direction?.[1],c.direction?.[2],c.radius,c.theta,c.progress,Number(c.direction!=null)]:null;
   return Number(Boolean(c));
  },
  knuckleCount(side){return knuckles(side).length;},
  knuckleRow(side,row,lane){return knuckles(side)[row][lane];},
  style(side,reach,span,registered,phase,leg){
   if(side<0){stylePackets[0]=rig.apolloHandRoute(reach,phase);return;}
   const row=rig.railArticulation(reach,span,Boolean(registered),side,phase,leg);
   stylePackets[side]=[row.collar,row.collarBlend,row.palm,...row.flex,...row.heldFingerFlex];
  },
  equipment(gear){
   const result=rig.equipment(palette,frame,gear);
   plume=result.plume;
   controlRows=result.controls.map(c=>[...c.stem,...c.handle,c.fit,0,...c.mount]);
  },
  write(kind,joint,matrix){
   const operations=[
    ()=>suit.hierarchy.solve(matrix),
    ()=>suit.hierarchy.install(joint,matrix),
    ()=>palette.set(matrix,joint*16),
   ];
   operations[kind]();
  },
  reportVector(side,lane,row){
   if(side===2){helmetForward=row;return;}
   if(side<2)arms[side][armDiagnostic[lane]]=row;
   else legs[side-3][legDiagnostic[lane]]=row;
  },
  reportScalar(side,_lane,value){
   if(side<2)arms[side].error=value;
   else legs[side-3].mode=value;
  }
 };
 const option=rig.handPolicy.contactOption(options.contact!==undefined,options.contact!==null);
 const flags=rig.handPolicy.solvePose(ports,palette,stock,option,options.wrist!=null,options.gripForward!=null,frame.length);
 const pressureGrip=rig.handPolicy.pressureGrip(stock,flags);
 if(!stock)return {palette,joints:{Left:arms[0],Right:arms[1]},detailedHand:Boolean(flags&1),pressureGrip,plume};
 suit.skin(suit.globals,suit.joints,palette);
 return {palette,activeGrip:pressureGrip,pressureGrip,
  joints:{LeftLeg:legs[0],RightLeg:legs[1],Left:arms[0],Right:arms[1]},helmetForward,plume};
}

export class ApolloPose {
 constructor(asset,rig,assets){
  this.rig=rig;
  if(asset.bind.length!==rig.handPolicy.skeletonSize(1))throw Error('Unexpected Apollo skeleton');
  this.asset=asset;
  const {localTRS,axis}=rig.handPolicy.arm;
  this.skin=assets.apolloSkin(asset.bind);
  this.nodes=asset.json.nodes;
  this.local=this.nodes.map(n=>{
   const source=assets.apolloLocalSource(Boolean(n.matrix));
   return source===1?n.matrix:localTRS(n.translation,n.rotation,n.scale);
  });
  this.names=new Map(this.nodes.map((n,i)=>[n.name,i]));
  this.joints=asset.json.skins[0].joints;
  this.hierarchy=assets.apolloHierarchy(this.nodes,asset.json.scenes[assets.glbScene(Boolean(asset.json.scene),asset.json.scene)].nodes,this.local,this.joints);
  this.globals=this.hierarchy.world;
  this.palette=new Float32Array(rig.handPolicy.paletteFloats());
  const mmuProfiles=rig.mmuGrasps();
  const flags=this.joints.map(node=>assets.apolloGloveJoint(this.nodes[node].name,true));
  this.mmuGrip=Object.fromEntries(['Left','Right'].map((side,i)=>{
   const g=mmuProfiles[i],skin=rig.handPolicy.mmu(flags,i,g.bends.length),inverse=asset.bind[skin];
   if(!inverse)throw Error("Apollo MMU thumb joint missing: "+side);
   const jointAxis=axis(inverse.slice(4,7));
   if(!rig.handPolicy.directionPresent(...jointAxis))throw Error("Apollo MMU thumb axis missing: "+side);
   return [side,{...g,local:localTRS(g.translation,g.orientation),thumb:[this.joints[skin],jointAxis]}];
  }));
  this.gloveMasks=rig.handPolicy.gloveMasks(1,flags);
  this.knuckles={Left:[],Right:[]};
  this.joints.forEach((node,ib)=>{
   const tag=flags[ib],route=rig.handPolicy.jointRoute,side=route(0,tag,ib);
   if(side<0)return;
   if(!route(1,tag,ib))return;
   const inv=asset.bind[ib];
   this.knuckles[side?'Right':'Left'].push([node,tag,...axis(inv.slice(0,3))]);
  });
 }
 solve(frame,options={}){return resolvePose(this,frame,options,true);}
}

const components={5121:Uint8Array,5123:Uint16Array,5125:Uint32Array,5126:Float32Array};
export function openApolloGLB(bytes,assets){
 const {json:jsonBytes,offset:jsonOffset,base,bin}=assets.apolloContainer(bytes);
 const json=JSON.parse(new TextDecoder().decode(new Uint8Array(bytes,jsonOffset,jsonBytes)));
 function accessor(i){
  const a=json.accessors[i],v=json.bufferViews[a.bufferView],C=components[a.componentType],size=assets.glbArity(a.type);
  if(!C||!size)throw Error("Invalid Apollo GLB accessor type.");
  const facts=[base,bin,v.byteOffset!=null,v.byteOffset,v.byteLength,a.byteOffset!=null,a.byteOffset,v.byteStride!=null,v.byteStride,a.count,size,a.componentType];
  const address=assets.apolloCheckedAccessor(0,...facts);
  if(address<0)throw Error("Invalid Apollo GLB accessor.");
  return new C(bytes,address,assets.apolloCheckedAccessor(1,...facts));
 }
 const ibm=accessor(json.skins[0].inverseBindMatrices);
 const bind=Array.from({length:assets.apolloMatrixCount(ibm.length)},
  (_,i)=>ibm.subarray(assets.apolloMatrixLane(i,0),assets.apolloMatrixLane(i,1)));
 function image(i){
  const a=json.images[i],v=json.bufferViews[a.bufferView];
  const address=assets.apolloImageStart(base,bin,v.byteOffset!=null,v.byteOffset,v.byteLength);
  if(address<0)throw Error("Invalid Apollo GLB image.");
  return new Blob([new Uint8Array(bytes,address,v.byteLength)],{type:a.mimeType});
 }
 return {json,bind,image,accessor};
}

const vertex=glsl1;
const fragment=sunVisibility=>composeShader(glsl2,(sunVisibility?composeShader(glsl3,sunVisibility):""),(sunVisibility?glsl4:""),(sunVisibility?glsl5:""),(sunVisibility?glsl6:glsl7),(sunVisibility?glsl8:""),(sunVisibility?glsl9:""));
function program(gl,sunVisibility){
 const p=gl.createProgram();
 for(const [kind,src] of [[gl.VERTEX_SHADER,vertex],[gl.FRAGMENT_SHADER,fragment(sunVisibility)]]){
  const s=gl.createShader(kind);gl.shaderSource(s,src);gl.compileShader(s);
  if(!gl.getShaderParameter(s,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(s));
  gl.attachShader(p,s);gl.deleteShader(s);
 }
 gl.linkProgram(p);
 if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));
 return p;
}
function requireApolloGraphics(gl,body){
 const code=gl.getError();
 if(gl.isContextLost()||code!==gl.NO_ERROR)throw Error("Apollo WebGL initialization failed ("+code+").");
 return body;
}
export async function loadApolloBody(gl,url,rig,sunVisibility,assets){
 const response=await fetch(url);
 if(!response.ok)throw Error('Apollo mesh: '+response.status);
 const raw=await response.arrayBuffer();
 // The Wosy eye registration belongs only to this exact original skin.
 const hash=await globalThis.crypto.subtle.digest("SHA-256",raw);
 if(!assets.apolloStock(hash))throw Error("Unexpected Apollo suit asset.");
 const asset=openApolloGLB(raw,assets), pose=new ApolloPose(asset,rig,assets);
 const textures=[];
 const TEX=8;
 for(let i=0;i<asset.json.images.length;i++){
  const pixels=await createImageBitmap(asset.image(i),{colorSpaceConversion:'none'});
  const tex=gl.createTexture();
  gl.activeTexture(gl.TEXTURE0+TEX);gl.bindTexture(gl.TEXTURE_2D,tex);
  gl.texImage2D(gl.TEXTURE_2D,0,gl.SRGB8_ALPHA8,gl.RGBA,gl.UNSIGNED_BYTE,pixels);pixels.close();
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR);gl.generateMipmap(gl.TEXTURE_2D);
  textures.push(tex);
 }
 const meshes=[];
 for(const node of asset.json.nodes){
  if(!assets.apolloNode(node.mesh!==undefined,typeof node.skin==="number"?node.skin:NaN))continue;
  const flags=assets.apolloMesh(node.name);
  for(const part of asset.json.meshes[node.mesh].primitives){
   const vao=gl.createVertexArray();gl.bindVertexArray(vao);
   for(const [i,key,dim] of [[0,'POSITION',3],[1,'NORMAL',3],[2,'TEXCOORD_0',2],[3,'JOINTS_0',4],[4,'WEIGHTS_0',4]]){
    const data=asset.accessor(part.attributes[key]);
    gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ARRAY_BUFFER,data,gl.STATIC_DRAW);
    gl.enableVertexAttribArray(i);
    if(i===3)gl.vertexAttribIPointer(i,dim,data instanceof Uint8Array?gl.UNSIGNED_BYTE:gl.UNSIGNED_SHORT,0,0);
    else gl.vertexAttribPointer(i,dim,gl.FLOAT,false,0,0);
   }
   const indices=asset.accessor(part.indices);
   const elements=gl.createBuffer();
   gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,elements);gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,indices,gl.STATIC_DRAW);
   let nearElements=null,nearCount=0;
   if(flags&2){
    const names=asset.json.skins[0].joints.map(i=>asset.json.nodes[i].name);
    const sleeve=assets.apolloSleeve(names,asset.accessor(part.attributes.JOINTS_0),
      asset.accessor(part.attributes.WEIGHTS_0),indices);
    nearElements=gl.createBuffer();nearCount=sleeve.length;
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,nearElements);gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,sleeve,gl.STATIC_DRAW);
   }
   const mat=asset.json.materials[part.material].pbrMetallicRoughness;
   const tex=mat.baseColorTexture?textures[asset.json.textures[mat.baseColorTexture.index].source]:null;
   const mesh={flags,vao,first:(flags&1)!==0,elements,nearElements,nearCount,len:indices.length,kind:indices instanceof Uint16Array?gl.UNSIGNED_SHORT:gl.UNSIGNED_INT,tex,color:assets.materialTint(mat.baseColorFactor)};
   meshes.push(mesh);
  }
 }
 if(!meshes.length)throw Error("Missing Apollo suit meshes.");
 return requireApolloGraphics(gl,renderAvatar(gl,pose,meshes,false,sunVisibility,true));
}

function renderAvatar(gl,pose,meshes,hasEquipment=false,sunVisibility,stock=false){
 const p=program(gl,sunVisibility);
 const U=Object.fromEntries(['eye','basis','optics','roll','depthClip','sunDirection','firstPerson','stockEyeSeat','plume','interiorOptic','helmetInteriorPart','helmetForward','stockVisorCenter','baseColor','baked','mapped','albedo','pressureFabric','activeGrip','leftPressureGlove','rightPressureGlove'].map(n=>[n,gl.getUniformLocation(p,n)]));
 const S=sunVisibility?Object.fromEntries(['stationSun','sunMap','detailedShadow','earthLighting'].map(n=>[n,gl.getUniformLocation(p,n)])):null;
 const gloveMasks=pose.gloveMasks;
 gl.useProgram(p);
 gl.uniform3uiv(U.leftPressureGlove,gloveMasks[0]);gl.uniform3uiv(U.rightPressureGlove,gloveMasks[1]);
 const pass=pose.rig.handPolicy.suitPass,unlitEarth=pass.unlitEarth();
 const UBO=3, TEX=8, palette=gl.createBuffer();
 gl.uniformBlockBinding(p,gl.getUniformBlockIndex(p,'ApolloJoints'),UBO);
 gl.bindBuffer(gl.UNIFORM_BUFFER,palette);gl.bufferData(gl.UNIFORM_BUFFER,pose.palette.byteLength,gl.DYNAMIC_DRAW);
 if(pass.equip(hasEquipment))meshes.push(...rigidMesh(gl,pose.rig.handPolicy,createEquipment(pose.rig.neutralControls(),pose.rig.handPolicy)));
 const plume=createPlume(gl,pose.rig.handPolicy.plumeMeshReceipt());
 const defaults=pass.defaults(),sun=defaults.slice(0,3),rollBasis=defaults.slice(3,5),clip=defaults.slice(5);
 const plumes=Array.from({length:pass.plumes(-1)},(_,i)=>({...plume,joint:pass.plumes(i)}));
 gl.bindVertexArray(null);
 let last=null,visor=null;
 return {
  stockEyeSeat:stock,
  draw(frame,{camera, optics, thirdPerson=false, sunDirection=sun, roll=rollBasis,stationSun=false,earthLighting,shadowDetail=false,depthClip=clip,...opts}){
   last=pose.solve(frame,opts);visor=null;
   gl.useProgram(p);gl.uniform3fv(U.eye,camera.eye);
   const mode=pass.seatMode(thirdPerson,Boolean(opts.cameraTransfer),stock,frame[32]),flags=pass.flags(mode);
   gl.uniform2f(U.activeGrip,pass.grip(mode,last.pressureGrip[0]),pass.grip(mode,last.pressureGrip[1]));
   if(S){
    gl.uniform1i(S.sunMap,2);
    gl.uniform1i(S.stationSun,Number(stationSun));
    if(stationSun){
     gl.uniform1i(S.detailedShadow,Number(shadowDetail));
     gl.uniform4fv(S.earthLighting,earthLighting??unlitEarth);
    }
   }
   const basis=pose.rig.handPolicy.cameraBasis(camera.yaw,camera.pitch);
   gl.uniform4f(U.basis,basis[0],basis[1],basis[2],basis[3]);
   gl.uniform2fv(U.depthClip,depthClip);gl.uniform2fv(U.optics,optics);gl.uniform2fv(U.roll,roll);gl.uniform3fv(U.sunDirection,sunDirection);
   gl.uniform1i(U.albedo,TEX);gl.uniform1f(U.plume,0);gl.uniform1i(U.firstPerson,flags&1);
   gl.bindBuffer(gl.UNIFORM_BUFFER,palette);gl.bufferSubData(gl.UNIFORM_BUFFER,0,last.palette);
   gl.bindBufferBase(gl.UNIFORM_BUFFER,UBO,palette);gl.activeTexture(gl.TEXTURE0+TEX);
   const fullInterior=(flags&2)!==0;
   gl.uniform1i(U.stockEyeSeat,Number(fullInterior));
   gl.uniform1i(U.interiorOptic,0);gl.uniform1i(U.helmetInteriorPart,0);
   if(fullInterior){
    gl.uniform3fv(U.helmetForward,last.helmetForward);
    // The original, hash-registered visor and lining share rigid Chest slot 5.
    // +X is outward; coordinates are within the clear stock visor bounds.
    const hand=pose.rig.handPolicy,[, ...point]=hand.helmetAnchor();
    gl.uniform3fv(U.stockVisorCenter,hand.arm.transform(last.palette.subarray(hand.helmetPaletteBound(0),hand.helmetPaletteBound(1)),point));
   }
   let lining=0, fabric=false;
   gl.uniform1i(U.pressureFabric,0);
   for(const m of meshes){
    const command=pass.mesh(mode,Boolean(m.first),m.flags,Boolean(m.nearElements));
    if(command===1){visor=m;continue;}
    if(command===0)continue;
    const inside=command>>>4;
    if(inside!==lining){gl.uniform1i(U.helmetInteriorPart,inside);lining=inside;}
    const useFabric=(command&4)!==0;
    if(useFabric!==fabric){gl.uniform1i(U.pressureFabric,useFabric);fabric=useFabric;}
    gl.bindVertexArray(m.vao);
    if(m.tex)gl.bindTexture(gl.TEXTURE_2D,m.tex);
    gl.uniform1i(U.mapped,Boolean(m.tex));gl.uniform1i(U.baked,Boolean(m.baked));
    if(m.baked){
     gl.vertexAttrib4f(4,1,0,0,0);
     const cull=pass.cull(mode)&&!gl.isEnabled(gl.CULL_FACE);
     if(cull)gl.enable(gl.CULL_FACE);
     const range=m.ranges?.[pass.range(mode,Boolean(last.detailedHand))];
     const args=[thirdPerson,m.len,m.nearCount,m.closeCount,range?.[0]??-1,range?.[1]??0];
     gl.drawElements(gl.TRIANGLES,pass.baked(0,...args),gl.UNSIGNED_SHORT,pass.bakedBytes(...args));
     if(cull)gl.disable(gl.CULL_FACE);
    }else{
     gl.uniform4fv(U.baseColor,m.color);
     const near=(command&8)!==0;
     gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,near?m.nearElements:m.elements);
     gl.drawElements(gl.TRIANGLES,near?m.nearCount:m.len,m.kind,0);
    }
   }
   if(lining)gl.uniform1i(U.helmetInteriorPart,0);
   if(pass.plume(last.plume)){
    gl.depthMask(false);gl.enable(gl.BLEND);gl.blendFunc(gl.SRC_ALPHA,gl.ONE);
    gl.uniform1f(U.plume,last.plume);gl.uniform1i(U.baked,0);gl.vertexAttrib4f(4,1,0,0,0);
    for(const m of plumes){
     gl.bindVertexArray(m.vao);gl.vertexAttribI4ui(3,m.joint,0,0,0);
     gl.drawArrays(gl.TRIANGLES,0,m.len);
    }
    gl.disable(gl.BLEND);gl.depthMask(true);
   }
   gl.bindVertexArray(null);gl.vertexAttrib4f(3,0,0,0,1);
  },
  drawInteriorVisor(){
   if(!visor)return;
   gl.useProgram(p);gl.uniform1i(U.baked,0);gl.uniform1f(U.plume,0);
   gl.depthMask(false);gl.enable(gl.BLEND);gl.blendFunc(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA);
   gl.bindVertexArray(visor.vao);gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,visor.elements);
   gl.uniform1i(U.interiorOptic,1);gl.uniform4fv(U.baseColor,visor.color);
   gl.drawElements(gl.TRIANGLES,visor.len,visor.kind,0);
   gl.disable(gl.BLEND);gl.depthMask(true);gl.uniform1i(U.interiorOptic,0);gl.bindVertexArray(null);
  },
  diagnostics:()=>last?.joints,
 };
}

// Round the load-bearing silhouette; seams and fasteners are physical geometry.
function rigidMesh(gl,hand,groups){
 // Draw the near prefix or the full rigid suit as one indexed batch. The
 // original bone palette supplies transforms without CPU vertex uploads.
 const vao=gl.createVertexArray();gl.bindVertexArray(vao);
 const {vertices,indices,joints,elements,ranges,nearCount,closeCount}=hand.packSuit(groups);
 gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,elements,gl.STATIC_DRAW);
 gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ARRAY_BUFFER,new Float32Array(vertices),gl.STATIC_DRAW);
 for(const [i,n,offset] of [[0,3,0],[1,3,12],[5,4,24]]){
  gl.enableVertexAttribArray(i);gl.vertexAttribPointer(i,n,gl.FLOAT,false,40,offset);
 }
 gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ARRAY_BUFFER,new Uint8Array(joints),gl.STATIC_DRAW);
 gl.enableVertexAttribArray(3);gl.vertexAttribIPointer(3,1,gl.UNSIGNED_BYTE,1,0);
 return [{vao,len:indices.length,nearCount,closeCount,first:true,baked:true,ranges}];
}
function meshCatalog(hand,emit,controls){
 const groups=[];
 emit({
  group(i,joint,first,detail,color){groups[i]={joint,color,first,detail,buf:[]};},
  box(j,c,h,k,first,r,group){hand.boxInto(groups[group].buf,c,h,r);},
  tube(j,points,radii,k,first,sides,caps,group){hand.tubeInto(groups[group].buf,points,radii,sides,caps);},
  shell(j,center,rx,ry,rz,k,first,detail,group){hand.shellInto(groups[group].buf,j,center,rx,ry,rz);}
 },controls);
 return groups;
}
function createEquipment(neutralControls,hand){
 return meshCatalog(hand,hand.equipmentCatalog,neutralControls);
}
function createPlume(gl,{span,count}){
 const vao=gl.createVertexArray(),buffer=gl.createBuffer();
 gl.bindVertexArray(vao);gl.bindBuffer(gl.ARRAY_BUFFER,buffer);
 gl.bufferData(gl.ARRAY_BUFFER,span,gl.STATIC_DRAW);
 gl.enableVertexAttribArray(0);gl.vertexAttribPointer(0,3,gl.FLOAT,false,20,0);
 gl.enableVertexAttribArray(2);gl.vertexAttribPointer(2,2,gl.FLOAT,false,20,12);
 return {vao,len:count};
}

// Original low-poly EVA suit. No download, imported topology, texture, or bone store.
export function loadProceduralSuit(gl,rig){
 const hand=rig.handPolicy,groups=meshCatalog(hand,hand.bodyCatalog);
 return requireApolloGraphics(gl,renderAvatar(gl,new ProceduralPose(rig),rigidMesh(gl,rig.handPolicy,[...groups,...createEquipment(rig.neutralControls(),rig.handPolicy)]),true));
}

export class ProceduralPose{
 constructor(rig){this.palette=new Float32Array(rig.handPolicy.paletteFloats());this.gloveMasks=rig.handPolicy.gloveMasks(0);this.rig=rig;}
 solve(frame,options={}){return resolvePose(this,frame,options,false);}
}

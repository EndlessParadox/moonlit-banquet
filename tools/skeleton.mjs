// glTF 2 skin in model space. One connected skeleton, named joints, four
// influences per vertex. Rest rotations are identity and bind offsets are in heads.
import {clips,pose} from './motion.mjs'
import {zero,I,sub,add,mul,mix,ramp,sat,abs,PI,qdot,qrot,euler,dot,inv as inverse,qmul} from './solvers.mjs'
export function createRig(doc,accessor,{id,arms}){
 const role=id%4, archer=role===2&&id!==14, crossbow=id===6
 const bones=[],B={},base=doc.nodes.push({name:'Root',children:[]})-1
 const put=(name,parent,point)=>{
  const index=bones.length
  const local=parent?sub(point,B[parent].p):point
  const node=doc.nodes.push({name,translation:local})-1
  const par=doc.nodes[parent?B[parent].node:base]
  ;(par.children??=[]).push(node)
  const bone={name,parent,p:point,node,index,local}
  bones.push(bone);B[name]=bone
 }
 const cape=role===2?1.72:1.286
 put('Rig',null,zero)
 put('Hips','Rig',[0,1.204,0])
 put('Spine','Hips',[0,1.342,0])
 put('Chest','Spine',[0,1.534,0])
 put('Neck','Chest',[0,2.012,0])
 put('HairRoot','Neck',[0,2.39,-.21])
 put('Brim','Neck',[0,2.783,0])
 put('HatTip','Brim',[0,3.02,-.07])
 put('Coat',role===2?'Chest':'Hips',[0,cape,-.063])
 const hands={}
 for(const s of [1,-1]){
  const f=s===1?'L':'R',a=arms[f]
  put('Curl_'+f,'HairRoot',[s*.29,1.938,-.263])
  put('Hem_'+f,'Coat',[s*.21,1.03,-.188])
  put('Skirt_'+f,'Hips',[s*.134,1.175,.013])
  put('UpperArm_'+f,'Chest',a.p)
  put('Forearm_'+f,'UpperArm_'+f,a.elbow)
  put('Hand_'+f,'Forearm_'+f,a.hand)
  if(s===1||!role||id===14)put('Grip_'+f,'Hand_'+f,a.hand)
  const x=s*([.219,.205,.219,.19][role]),z=s<0?.086:-.044
  const hip=[s*.136,1.204,0],knee=[x*.446+hip[0]*.554,.665,z*.446+.038],ankle=[x,.14,z]
  put('Thigh_'+f,'Hips',hip)
  put('Shin_'+f,'Thigh_'+f,knee)
  put('Foot_'+f,'Shin_'+f,ankle)
  hands[f]={...a,hip,knee,ankle,s,f}
 }
 if(id===14){
  put('ScarfRoot','Chest',[-.247,1.864,-.213])
  put('ScarfTip','ScarfRoot',[-.682,1.685,-.394])
 }
 if(id===13){
  const plane=euler([.855,.227,-.16].map(a=>a*180/PI))
  put('Page','Grip_L',add([.76,1.846,.479],qrot(plane,[0,0,-.038])))
 }
 let bow
 if(archer){
  const q=euler((crossbow?[PI/2,.012,-.064]:[.11,.332,-.163]).map(n=>n*180/PI))
  const center=crossbow?[.60,1.51,.38]:add(arms.L.hand,[.028,-.063,.046]),w=crossbow?.14:.248
  const axis=qrot(q,[1,0,0]),nock=add(center,mul(axis,-.632*w))
  put('String_L','Grip_L',nock)
  put('Arrow_L','String_L',nock)
  bow={axis,q,center,nock,w,h:crossbow?.428:.89,up:qrot(q,[0,1,0])}
 }
 const inv=bones.flatMap(({p:[x,y,z]})=>[1,0,0,0,0,1,0,0,0,0,1,0,-x,-y,-z,1])
 doc.skins=[{name:'Atelier',skeleton:B.Rig.node,joints:bones.map(b=>b.node),inverseBindMatrices:accessor(inv,16,'track')}]
 doc.asset.generator='Moonlit Coven / Atelier • skeletal edition'
 doc.animations=[]
 const actor={id,role,school:id>>2,crossbow,archer,bow,hands,B,bones}
 const fabrics=[]
 function seal(){
 for(const [name,frames,impact,loop] of clips){
  const extras={fps:30,loop:Boolean(loop)}
  if(impact!=null)extras.contactFrame=impact
  const seq={name,channels:[],samplers:[],extras}
  const input=accessor(Array.from({length:frames+1},(_,k)=>k/30),1,'track')
  const samples=Array.from({length:frames+1},(_,k)=>pose(actor,name,k/frames))
  drape(actor,samples,fabrics,loop)
  // Keep local bone directions continuous through the quaternion seam.
  for(const b of bones){
   const paths=b.name==='Hips'||b.name==='String_L'||/^(Hem|Skirt)_/.test(b.name)?['translation','rotation']:b.name==='Arrow_L'?['translation','scale']:['rotation']
   for(const path of paths){
    const channel=path==='rotation'?'r':path==='translation'?'t':'s'
    const rest=channel==='r'?I:channel==='t'?b.local:[1,1,1]
    const values=samples.map(s=>s[b.name]?.[channel]||rest)
    if(channel==='r')for(let k=1;k<values.length;k++){
     if(qdot(values[k-1],values[k])<0)values[k]=values[k].map(v=>-v)
    }
    if(!/^(Arrow_L|String_L)$/.test(b.name)&&values.every(v=>v.every((x,i)=>abs(x-rest[i])<.000001)))continue
    if(b.name==='String_L'&&channel==='r')continue
    const output=accessor(values.flat(),rest.length,'track')
    const sampler=seq.samplers.push({input,output,interpolation:'LINEAR'})-1
    seq.channels.push({sampler,target:{node:b.node,path}})
   }
  }
  doc.animations.push(seq)
 }
 }
 function attach(g){
  const N=g.vs.length/3
  const joints=new Uint8Array(N*4), weights=new Float32Array(N*4)
  let off=0
  const push=(key,w=1)=>{if(w>1e-7){joints[off]=B[key].index;weights[off++]=w}}
  const pair=(a,b,t)=>{push(a,1-t);push(b,t)}
  for(let i=0;i<N;i++){
   off=i*4
   const j=i*3
   let x=g.vs[j]+=g.pivot[0],y=g.vs[j+1]+=g.pivot[1],z=g.vs[j+2]+=g.pivot[2]
   const tag=g.tags?.[i],side=g.name.at(-1),L=ramp(-.29,.29,x)
   if(tag==='string'){
    const t=1-sat(abs(dot(sub([x,y,z],bow.center),bow.up))/bow.h)
    pair('Grip_L','String_L',t>.98?1:t<.02?0:t)
   }else if(tag?.startsWith('sleeve:')){
    pair('Forearm_'+side,'UpperArm_'+side,ramp(.08,.81,+tag.slice(7)))
   }else if(tag)push(tag)
   else switch(g.name){
    case 'LegL':case 'LegR':
     if(y<.442)pair('Foot_'+side,'Shin_'+side,ramp(.105,.256,y))
     else pair('Shin_'+side,'Thigh_'+side,ramp(.569,.756,y))
     break
    case 'ArmL':case 'ArmR': {
     const a=arms[side],u=sub(a.elbow,a.p),v=sub(a.hand,a.elbow),p=sub([x,y,z],a.elbow)
     const t=dot(p,v)/dot(v,v),s=dot(p,u)/dot(u,u)
     const f=ramp(.758,1.003,t)
     if(f>0)pair('Forearm_'+side,'Hand_'+side,f)
     else pair('UpperArm_'+side,'Forearm_'+side,ramp(-.223,.223,(s+t)*.5))
     break
    }
    case 'Head':case 'Complexion':push('Neck');break
    case 'Tresses':{
     const k=ramp(2.048,2.392,y),t=ramp(2.102,1.54,y)
     push('Neck',k);push('HairRoot',1-t-k);push('Curl_L',L*t);push('Curl_R',(1-L)*t)
     break
    }
    case 'Headdress':pair('Brim','HatTip',ramp(2.947,3.235,y));break
    case 'Body':{
     if(y<1.301){
      const k=ramp(1.217,.948,y),mix=ramp(-.123,.123,x)
      push('Hips',1-k);push('Skirt_R',k*(1-mix));push('Skirt_L',k*mix)
     }else if(y<1.461)pair('Hips','Spine',ramp(1.301,1.461,y))
     else if(y<1.85)pair('Spine','Chest',ramp(1.461,1.669,y))
     else pair('Chest','Neck',ramp(1.897,2.039,y))
     break
    }
    case 'Cape':{
     const tip=ramp(1.16,.472,y)
     const anchor=ramp(cape-.178,cape+.032,y)
     push(role===2?'Chest':'Hips',anchor)
     push('Coat',(1-anchor)*(1-tip))
     push('Hem_L',tip*L*(1-anchor));push('Hem_R',tip*(1-L)*(1-anchor))
     break
    }
    case 'Streamers':{
     const down=ramp(-.282,-.557,x)*ramp(1.85,1.64,y)
     const loose=ramp(-.557,-.878,x)
     push('Chest',1-down)
     push('ScarfRoot',down*(1-loose))
     push('ScarfTip',down*loose)
     break
    }
    case 'Focus':push('Grip_L');break
    case 'Blade':push('Grip_R');break
    default:throw Error('No skin for '+g.name)
   }
   const sum=weights[i*4]+weights[i*4+1]+weights[i*4+2]+weights[i*4+3]
   if(abs(sum-1)>.00001||off>(i+1)*4)throw Error('Skin weight '+g.name+' '+sum)
  }
  if(['Cape','Body'].includes(g.name))fabrics.push({vs:g.vs,joints,weights,part:g.name==='Cape'?'Hem':'Skirt'})
  return {JOINTS_0:accessor(joints,4,'joints'),WEIGHTS_0:accessor(weights,4)}
 }
 return {attach,seal}
}

// Build a world-space floor constraint into each clip. A shared upward offset
// for each pair of lower panels preserves the embroidered edge. The anticipation
// on either side of contact stops the material popping when it touches the floor.
function drape({bones,B},samples,fabrics,loop){
 for(const {vs,joints,weights,part} of fabrics){
  const ids=[B[part+'_L'].index,B[part+'_R'].index], points=[]
  for(let i=0;i<vs.length/3;i++){
   let w=0
   for(let l=i*4;l<i*4+4;l++)if(ids.includes(joints[l]))w+=weights[l]
   if(w>.12&&vs[i*3+1]<1.06)points.push([i,w])
  }
  const vals=samples.map(sample=>{
   const p=[],q=[],Y=[]
   for(const {parent,name,p:bind,index,local} of bones){
    const item=sample[name],base=q[parent]||I
    q[name]=qmul(base,item?.r||I)
    p[name]=add(p[parent]||zero,qrot(base,item?.t||local))
    const v=qrot(inverse(q[name]),[0,1,0])
    Y[index]=[...v,p[name][1]-dot(v,bind)]
   }
   let lift=0
   for(const [i,w] of points){
    let y=0
    const m=i*3,n=i*4
    for(let a=n;a<n+4&&weights[a];a++){
     const row=Y[joints[a]]
     y+=weights[a]*(row[0]*vs[m]+row[1]*vs[m+1]+row[2]*vs[m+2]+row[3])
    }
    lift=Math.max(lift,(.022-y)/w)
   }
   return {lift,up:qrot(inverse(q[bones[ids[0]].parent]),[0,1,0])}
  })
  for(let k=0;k<samples.length;k++){
   const target=vals[k]
   const near=i=>vals[loop?(i+samples.length-1)%(samples.length-1):Math.min(samples.length-1,Math.max(0,i))].lift
   const h=Math.max(target.lift,near(k-1)*.866,near(k+1)*.81,near(k-2)*.603,near(k+2)*.49,near(k-3)*.323,near(k+3)*.185)
   if(h>.000001)for(const id of ids){
    const a=samples[k][bones[id].name]
    a.t=add(a.t,mul(target.up,h))
   }
  }
 }
}

// Evaluate the actual encoded channels, joint palette and skinned soles outside Godot.
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {clips} from './motion.mjs'
import {qrot,add,mul,qmul,qdot,inv,I,zero,sub} from './solvers.mjs'
const options=process.argv.slice(2),ids=options.filter(x=>/^\d+$/.test(x)).map(Number)
const verbose=options.includes('details'),thorough=options.includes('all')
let count=0,poses=0,vertices=0,record=0
for(const id of ids.length?ids:Array.from({length:30},(_,i)=>i)){
 const file=readFileSync('game/models/witch_'+String(id).padStart(2,'0')+'.glb')
 const len=file.readUInt32LE(12)
 const doc=JSON.parse(file.subarray(20,len+20).toString('utf8'))
 assert.deepEqual(doc.animations.map(a=>a.name),clips.map(a=>a[0]))
 const skin=doc.skins[0]
 const read=i=>{
  const a=doc.accessors[i],v=doc.bufferViews[a.bufferView]
  const T=({5121:Uint8Array,5126:Float32Array})[a.componentType]
  return new T(file.buffer,file.byteOffset+28+len+v.byteOffset+(a.byteOffset||0),a.count*({VEC3:3,VEC4:4,SCALAR:1,MAT4:16})[a.type])
 }
 const bones=skin.joints.map(j=>doc.nodes[j])
 const invRest=read(skin.inverseBindMatrices)
 const joints=bones.map((b,i)=>({
  key:b.name,parent:bones.findIndex(n=>n.children?.includes(skin.joints[i])),
  at:[-invRest[i*16+12],-invRest[i*16+13],-invRest[i*16+14]],l:b.translation,
  Y:new Float64Array(4)
 }))
 const B=Object.fromEntries(joints.map(j=>[j.key,j]))
 assert(joints.length>=28)
 let bins=[]
 for(let m of doc.meshes){
  let a=m.primitives[0].attributes
  const vs=read(a.POSITION),js=read(a.JOINTS_0),ws=read(a.WEIGHTS_0)
  assert.equal(vs.length*4,ws.length*3)
  assert.equal(ws.length,js.length)
  vertices+=vs.length/3
  const data=[],seen=new Set()
  for(let k=0;k<vs.length/3;k++){
   let n=0
   for(let l=k*4;l<k*4+4;l++){
    assert(js[l]<joints.length&&ws[l]>=0&&ws[l]<=1)
    n+=ws[l]
   }
   assert(Math.abs(n-1)<1e-5)
   if(!thorough&&['Head','Headdress','Tresses','Complexion','ArmL','ArmR'].includes(m.name))continue
   const code=Math.round(vs[k*3]*21)*1e6+Math.round(vs[k*3+1]*21)*1e3+Math.round(vs[k*3+2]*21)
   if(!thorough&&seen.has(code))continue
   seen.add(code)
   data.push(k)
  }
  if(data.length)bins.push({name:m.name,vs,ws,js,idx:Uint32Array.from(data)})
 }
 let deepest={},peak=0,where='',floor=1
 for(const [c,clip] of doc.animations.entries()){
  let max=0,last={},worst='',low={},cur={},err=0
  const [name,frames,contact,loop]=clips[c]
  const channels=clip.channels.map(({sampler,target})=>{
   const {input,output}=clip.samplers[sampler]
   const timeline=read(input),out=read(output)
   assert(timeline.length===frames+1&&timeline[0]===0)
   const n=target.path==='rotation'?4:3
   for(let i=0;i<=frames;i++){
    assert(Math.abs(timeline[i]-i/30)<1e-5)
    if(n===4){
     assert(Math.abs(Math.hypot(...out.subarray(i*4,i*4+4))-1)<1e-5)
     if(i){
      const dif=Math.abs(qdot(out.subarray(4*i,4*i+4),out.subarray(4*i-4,4*i)))
      const delta=Math.acos(Math.min(1,dif))*360/Math.PI
      if(max<delta){max=delta;worst=doc.nodes[target.node].name+'@'+i}
     }
    }
   }
   if(loop)for(let j=0;j<n;j++)assert(Math.abs(out[j]-out[frames*n+j])<1e-5,'loop seam')
   return {b:joints[skin.joints.indexOf(target.node)],n,path:target.path,out}
  })
  assert(channels.length>=14,name+' channels missing')
  for(let k=0;k<=frames;k++){
   poses++
   for(let b of joints){b.translation=b.l;b.rotation=I;b.scale=[1,1,1]}
   for(let {b,n,path,out} of channels)b[path]=out.subarray(k*n,k*n+n)
   for(let b of joints){
    const par=joints[b.parent]
    b.q=par?qmul(par.q,b.rotation):b.rotation
    b.p=par?add(par.p,qrot(par.q,b.translation)):b.translation
    const row=qrot(inv(b.q),[0,1,0]),y=b.Y
    for(let j=0;j<3;j++)y[j]=row[j]*b.scale[j]
    y[3]=b.p[1]-b.at[0]*y[0]-b.at[1]*y[1]-b.at[2]*y[2]
   }
   if((id===2||id===10)&&contact&&['Attack','Cast'].includes(name)&&k===contact-2){
    err=Math.hypot(...sub(B.Hand_R.p,B.String_L.p))
   }
   for(let {vs,ws,js,name:key,idx} of bins){
    let v=10
    for(let i=0;i<idx.length;i++){
     const j=idx[i]*3,n=idx[i]*4
     let y=0
     for(let s=n;s<n+4&&ws[s]>0;s++){
      const row=joints[js[s]].Y
      y+=ws[s]*(row[0]*vs[j]+row[1]*vs[j+1]+row[2]*vs[j+2]+row[3])
     }
     if(v>y)v=y
    }
    assert(Number.isFinite(v))
    if((low[key]??10)>v){low[key]=v;cur[key]=k}
    if(deepest[key]?.v===undefined||deepest[key].v>v)deepest[key]={v,clip:name,k}
    floor=Math.min(v,floor)
   }
  }
  assert(max<66,'joint angular discontinuity at '+id+' '+name+' '+worst)
  assert(err<.024,'arrow hand error '+id+' '+name+' '+err)
  if(max>peak){peak=max;where=name+' '+worst}
  if(verbose)console.log(name,worst,max.toFixed(0),'°',Object.keys(low).filter(key=>low[key]<-.002).map(key=>key+' '+low[key].toFixed(3)+'@'+cur[key]).join(' '),err?'draw '+err.toFixed(4):'')
  count++
 }
 assert(floor>-.009,'floor penetration '+id+' '+floor)
 record=Math.min(record,floor)
 console.log(id,'joints',bones.length,peak.toFixed(0)+'°',where,'   low',Object.entries(deepest).filter(([key,d])=>d.v<-.007).map(([key,d])=>key+':'+d.v.toFixed(3)+' '+d.clip+'@'+d.k).join(' '))
}
console.log('Clips',count,'samples',poses,'vertices',vertices,'minimum y',record.toFixed(5))

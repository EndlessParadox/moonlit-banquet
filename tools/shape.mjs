import {bake} from './bake.mjs'
import {surfaces} from './polish.mjs'
import {createRig} from './skeleton.mjs'
// Moonlit Banquet. Small dependency-free mesh authoring kit (Y up, character faces +Z).
import {writeFileSync,readFileSync} from 'node:fs'
export const PI=Math.PI, TAU=PI*2, {sin,cos,sqrt,abs,min,max,pow}=Math
export const add=(p,q)=>p.map((x,i)=>x+q[i]), mul=(p,n)=>p.map(x=>x*n)
export const sub=(p,q)=>p.map((x,i)=>x-q[i]), mix=(p,q,t)=>p.map((x,i)=>x+(q[i]-x)*t)
const dot=(p,q)=>p[0]*q[0]+p[1]*q[1]+p[2]*q[2], norm=p=>mul(p,1/(Math.hypot(...p)||1))
const cross=([x,y,z],[u,v,w])=>[y*w-z*v,z*u-x*w,x*v-y*u]
const lerp=(a,b,t)=>a+(b-a)*t
const clamp=x=>min(1,max(0,x))
export const rgb=s=>Array.isArray(s)?s:(s.replace('#','').match(/../g).map(c=>parseInt(c,16)/255))
export const tint=(s,r)=>rgb(s).map(c=>clamp(c*r))
export const blend=(s,t,r)=>mix(rgb(s),rgb(t),r)
export function rotate([x,y,z],[ax=0,ay=0,az=0]=[]){
 if(ax) [y,z]=[y*cos(ax)-z*sin(ax),y*sin(ax)+z*cos(ax)]
 if(ay) [x,z]=[x*cos(ay)+z*sin(ay),-x*sin(ay)+z*cos(ay)]
 if(az) [x,y]=[x*cos(az)-y*sin(az),x*sin(az)+y*cos(az)]
 return [x,y,z]
}
let groups,cur,space,deform=null,tag=''
// Optional per-surface binding. Empty restores the seamless position-based falloff.
export const bindTo=bone=>{tag=bone||''}
// Move hair behind the exposed ear, with a smooth transition from brow to nape.
export function hairShape(part){
 if(!part){deform=null;return}
 const fringe=part==='fringe'
 deform=([x,y,z])=>{
   // Lead face-framing locks inward just below the cheeks to echo the jaw.
   if(fringe&&abs(x)>.22&&z>.111){
    const tuck=Math.exp(-(((y-2.123)/.113)**2)-(((abs(x)-.336)/.148)**2)-(((z-.222)/.139)**2))
    x-=Math.sign(x)*.031*tuck
    z-=.014*tuck
   }
   if(y<1.83||y>2.78||z<-.55||z>.35||Math.abs(x)<.225)return [x,y,z]
   let a=(y-2.308)/.211,b=(z-.06)/.295
   let h=min(1,max(0,(abs(x)-.225)/.21))
   const q=Math.exp(-a*a-b*b)*h
   if(!fringe){
      let t=min(1,max(0,(.34-z)/.152))
      return [x*(1.-.085*q),y,z-.193*q*t]
   }
   let r=min(1,max(0,(.172-z)/.135))
   r=r*r*(3.-2.*r)
   return [x*(1.-.051*q),y,z-.205*r*q]
 }
}
export const begin=()=>{groups=[];space=[p=>p];group('Root',[0,0,0],null)}
export const group=(name,pivot=[0,0,0],parent='Root')=>{
 if(!groups.find(g=>g.name===name)) groups.push({name,pivot,parent,vs:[],ns:[],cs:[],is:[]})
 tag='';cur=groups.find(g=>g.name===name)
}
export const local=(pos,rot,cb)=>{
 const f=space.at(-1)
 space.push(p=>f(add(rotate(p,rot),pos)))
 cb()
 space.pop()
}
const srgbToLinear=x=>x<=0.04045?x/12.92:((x+0.055)/1.055)**2.4
const vertex=(v,c)=>{
 let idx=cur.vs.length/3
 let pt=space.at(-1)(v)
 cur.vs.push(...sub(deform?deform(pt):pt,cur.pivot))
 if(tag)(cur.tags??=[])[idx]=tag
 cur.ns.push(0,0,0)
 cur.cs.push(...rgb(c).map(srgbToLinear))
 return idx
}
function tri(i,j,k) {
 let {vs,ns,is}=cur
 const a=i*3,b=j*3,c=k*3
 const nx=vs[b]-vs[a],ny=vs[b+1]-vs[a+1],nz=vs[b+2]-vs[a+2]
 const mx=vs[c]-vs[a],my=vs[c+1]-vs[a+1],mz=vs[c+2]-vs[a+2]
 let x=ny*mz-nz*my,y=nz*mx-nx*mz,z=nx*my-ny*mx
 const l=Math.hypot(x,y,z)
 if(l<1e-11) return
 for(let n of [a,b,c]) {ns[n]+=x/l;ns[n+1]+=y/l;ns[n+2]+=z/l}
 is.push(i,j,k)
}
function bridge(a,b,closed=true,reverse=false) {
 for(let i=0; i<a.length-(closed?0:1);i++){
  const j=(i+1)%a.length
  if(reverse){tri(a[i],b[i],a[j]);tri(a[j],b[i],b[j])}
  else {tri(a[i],a[j],b[i]);tri(a[j],b[j],b[i])}
 }
}
// Parametric surface. Callback returns [position,color].
export function surface(n,m,fn,closed=true,reverse=false){
 let prev
 for(let j=0;j<=m;j++){
  let r=[]
  for(let i=0;i<n+(closed?0:1);i++) r.push(vertex(...fn(i/n,j/m,i,j)))
  if(j)bridge(prev,r,closed,reverse)
  prev=r
 }
}
export function lathe(rows,col,n=24,change=null,arc=[0,TAU]){
 surface(n,rows.length-1,(u,v,i,j)=>{
  const [y,xr,zr=xr,dx=0,dz=0,c=col]=rows[j],t=lerp(arc[0],arc[1],u)
  const pt=[dx+sin(t)*xr,y,dz+cos(t)*zr]
  return change?change(pt,c,t,j,v):[pt,c]
 },arc[1]-arc[0]>=TAU-.001)
}
export function orb(p,r,c,rot=[],n=14,m=9){
 if(!Array.isArray(r))r=[r,r,r]
 surface(n,m,(u,v)=>{
  const a=TAU*u,b=(v-.5)*PI,f=cos(b)
  const q=[sin(a)*f,sin(b),cos(a)*f]
  return [add(p,rotate(q.map((x,i)=>x*r[i]),rot)),typeof c==='function'?c(q,a,v):c]
 })
}
export function path(points,col,n=10,facing=[0,0,1],cap=true){
 // Sections are [x, y, z, widthRadius, depthRadius?, color?].
 const tmp=points.map(p=>p.slice(0,3))
 let prev,axis,norm0
 for(let j=0;j<points.length;j++){
  const [x,y,z,rx,rz=rx,c=col]=points[j],p=tmp[j]
  const dir=norm(sub(tmp[min(tmp.length-1,j+1)],tmp[max(0,j-1)]))
  if(!j){
   axis=norm(cross(dir,abs(dot(dir,facing))>.98?[1,0,0]:facing))
   norm0=norm(cross(axis,dir))
  } else {
   axis=norm(cross(dir,norm0))
   norm0=norm(cross(axis,dir))
  }
  let row=[]
  for(let i=0;i<n;i++){
   const a=TAU*i/n
   row.push(vertex(add(add(p,mul(axis,rx*sin(a))),mul(norm0,rz*cos(a))),typeof c==='function'?c(a,j):c))
  }
  if(j)bridge(prev,row)
  if(cap&&(!j||j===points.length-1)){
   const mid=vertex(p,typeof c==='function'?c(0,j):c)
   for(let i=0;i<n;i++){
    if(j)tri(mid,row[i],row[(i+1)%n])
    else tri(mid,row[(i+1)%n],row[i])
   }
  }
  prev=row
 }
}
export function spline(points,steps=4){
 let out=[]
 for(let i=0;i<points.length-1;i++){
  let p0=points[max(i-1,0)],p1=points[i],p2=points[i+1],p3=points[min(points.length-1,i+2)]
  for(let k=0;k<steps;k++){
   let t=k/steps
   out.push(p1.map((b,s)=>{
    const a=p0[s],c=p2[s],d=p3[s]
    return .5*(2*b+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t*t*t)
   }))
  }
 }
 out.push(points.at(-1))
 return out
}
export const line=(pts,r,c,n=8,smooth=1)=>path((smooth>1?spline(pts,smooth):pts).map(p=>[...p,r]),c,n)
export const rod=(p,q,r,c,n=10)=>path([[...p,r],[...q,r]],c,n)
export function loop(p,rx,rz,r,c,rot=[],n=36,k=7){
 local(p,rot,()=>{
  let prev,start
  for(let i=0;i<n;i++) {
   const a=i*TAU/n
   let arr=[]
   for(let j=0;j<k;j++){
    const b=j*TAU/k
    arr.push(vertex([sin(a)*(rx+cos(b)*r),sin(b)*r,cos(a)*(rz+cos(b)*r)],c))
   }
   if(i)bridge(prev,arr,true,true)
   else start=arr
   prev=arr
  }
  bridge(prev,start,true,true)
 })
}
export function panel(pts,c,back=false){
 const a=pts.map(p=>vertex(p,c))
 for(let i=1;i<a.length-1;i++) {if(back)tri(a[0],a[i+1],a[i]);else tri(a[0],a[i],a[i+1])}
}
export function block(pos,scale,col,rot=[]){
 local(pos,rot,()=>{
  let p=[]
  for(let i=0;i<8;i++)p.push(scale.map((s,j)=>s*(i&(1<<j)?.5:-.5)))
  for(let f of [[0,2,3,1],[4,5,7,6],[6,7,3,2],[0,1,5,4],[0,4,6,2],[5,1,3,7]]) panel(f.map(i=>p[i]),col)
 })
}
export function gem(pos,r,col,rot=[],n=6){
 local(pos,rot,()=>{
  let [x,y,z]=Array.isArray(r)?r:[r,r,r*.75]
  let t=[0,y,0],b=[0,-y,0]
  let p=i=>[sin(TAU*i/n)*x,0,cos(TAU*i/n)*z]
  for(let i=0;i<n;i++){
   panel([p(i),p(i+1),t],i%2?col:blend(col,'ffffff',.4))
   panel([p(i+1),p(i),b],tint(col,i%2?.8:.95))
  }
 })
}
export function star(pos,r,col,arms=4,rot=[],inner=.4){
 local(pos,rot,()=>{
  const f=[0,0,r*.34],b=[0,0,-r*.18]
  function p(i){const a=i*PI/arms,s=i%2?r*inner:r;return [-sin(a)*s,cos(a)*s,0]}
  for(let i=0;i<arms*2;i++) {
   panel([p(i),p(i+1),f],i%2?col:blend(col,'fff6cb',.35))
   panel([p(i+1),p(i),b],tint(col,.85))
  }
 })
}
// Store an artist-authored color texture directly on a subset of nodes.
export function uvMap(file,project){
 cur.texture=file
 cur.uvs=[]
 for(let i=0;i<cur.vs.length;i+=3){
  let pt=add(cur.vs.slice(i,i+3),cur.pivot),uv=project(pt)
  cur.uvs.push(...uv)
 }
}
export function write(file,actor=null){
 if(actor)surfaces(groups,actor)
 if(file.includes('witch_'))bake(groups)
 const doc={asset:{version:'2.0',generator:'Moonlit Banquet | sculpture kit'},scene:0,scenes:[{nodes:[0]}],nodes:[],meshes:[],buffers:[{}],bufferViews:[],accessors:[],materials:[{name:'Silk',pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:0,roughnessFactor:.73},doubleSided:true}]}
 let buffers=[],offset=0,faces=0
 const accessor=(arr,cnt,indices=false)=>{
  const idx=indices===true,joints=indices==='joints',channel=indices==='track'
  let vals=idx?new Uint32Array(arr):joints?new Uint8Array(arr):new Float32Array(arr)
  if(!vals.every(Number.isFinite))throw Error('Nonfinite '+file)
  const data=Buffer.from(vals.buffer)
  const view=doc.bufferViews.push({buffer:0,byteOffset:offset,byteLength:data.length,...(channel?{}:{target:idx?34963:34962})})-1
  buffers.push(data);offset+=data.length
  let lo=Array(cnt).fill(Infinity),hi=Array(cnt).fill(-Infinity)
  for(let i=0;i<arr.length;i++){let j=i%cnt;lo[j]=min(lo[j],vals[i]);hi[j]=max(hi[j],vals[i])}
  return doc.accessors.push({bufferView:view,byteOffset:0,componentType:idx?5125:joints?5121:5126,count:arr.length/cnt,type:cnt===1?'SCALAR':cnt===16?'MAT4':'VEC'+cnt,...(cnt===16?{}:{min:lo,max:hi})})-1
 }
 const rig=actor?createRig(doc,accessor,actor):null
 for(let g of groups){
  const parent=groups.find(a=>a.name===g.parent)
  const node={name:g.name}
  if(rig){
   if(!g.vs.length)continue
   node.skin=0
   doc.nodes[0].children.push(doc.nodes.length)
  }else{
   node.translation=sub(g.pivot,parent?parent.pivot:[0,0,0])
   const children=groups.flatMap((a,i)=>a.parent===g.name?[i]:[])
   if(children.length)node.children=children
  }
  doc.nodes.push(node)
  if(!g.vs.length)continue
  for(let i=0;i<g.ns.length;i+=3){
   let normal=norm(g.ns.slice(i,i+3))
   if(!Math.hypot(...normal))normal=[0,1,0]
   g.ns[i]=normal[0];g.ns[i+1]=normal[1];g.ns[i+2]=normal[2]
  }
  const skin=rig?rig.attach(g):{}
  const attrs={POSITION:accessor(g.vs,3),NORMAL:accessor(g.ns,3),COLOR_0:accessor(g.cs,3),...skin}
  if(g.finish)attrs.TEXCOORD_0=accessor(g.finish,2)
  let material=0
  if(g.texture){
    attrs.TEXCOORD_0=accessor(g.uvs,2)
    doc.images??=[];doc.textures??=[]
    const data=readFileSync(g.texture),padding=Buffer.alloc((4-data.length%4)%4)
    const imageView=doc.bufferViews.push({buffer:0,byteOffset:offset,byteLength:data.length})-1
    buffers.push(data,padding);offset+=data.length+padding.length
    const source=doc.images.push({name:g.texture.split('/').at(-1).split('.')[0],bufferView:imageView,mimeType:'image/png'})-1
    const index=doc.textures.push({source})-1
    material=doc.materials.push({name:'Complexion',pbrMetallicRoughness:{baseColorTexture:{index},metallicFactor:0,roughnessFactor:.85},doubleSided:false})-1
  }
  node.mesh=doc.meshes.push({name:g.name,primitives:[{attributes:attrs,indices:accessor(g.is,1,true),material}]})-1
  faces+=g.is.length/3
 }
 rig?.seal()
 doc.buffers[0].byteLength=offset
 const js=Buffer.from(JSON.stringify(doc)),pad=Buffer.alloc((4-js.length%4)%4,32)
 const u=v=>{let b=Buffer.alloc(4);b.writeUInt32LE(v);return b}
 const size=js.length+pad.length
 writeFileSync(file,Buffer.concat([Buffer.from('glTF'),u(2),u(28+size+offset),u(size),Buffer.from('JSON'),js,pad,u(offset),Buffer.from('BIN\0'),...buffers]))
 console.log(file,faces,'triangles',Math.round(offset/1024)+'K')
}


// Hand-painted fallback polish in linear colour. The game additionally reads
// the two finish masks from the unused half plane of the meshes' first UV set.
const toLinear=x=>x<=.04045?x/12.92:((x+.055)/1.055)**2.4
const key=hex=>parseInt(hex,16)
const brass=new Set(['e5a444','ddad62','ffdf89','a5642a','f3bb4f','ffdf84','ffe990','aa5c29','ad5c26',
 '945024','eea846','ffdc80','fff1be','d6aa5f','ffd379','f7d58e','b17a3d','fff0bf','9f6029','ffc763'].map(key))
const silver=new Set(['d8efff','deeaff','cadffb','d2e2ff','eff7ff','d2ebff','deebff','b8d6f3','7698c6','e9f4ff'].map(key))
const srgb=n=>Math.round((n<.0031308?n*12.92:1.055*Math.pow(n,1/2.4)-.055)*255)
export function surfaces(groups,actor){
 const gem=parseInt(actor.accent,16)
 for(const g of groups){
  if(g.texture||!g.vs.length)continue
  g.finish=[]
  const leg=g.name==='LegL'||g.name==='LegR'
  if(leg){
   // Reinforce the toe and outsole without moving the ground plane or knee.
   const side=g.name==='LegL'?1:-1
   const x=side*[.219,.205,.219,.19][actor.id%4],z=side<0?.086:-.044
   for(let j=0;j<g.vs.length;j+=3){
    const y=g.vs[j+1]+g.pivot[1]
    const u=Math.min(1,Math.max(0,(.711-y)/.482))
    g.vs[j]+=(g.vs[j]+g.pivot[0]-x)*(.178*u+.043)
    g.vs[j+2]+=(g.vs[j+2]+g.pivot[2]-z)*.137*u
   }
  }
  const hair=g.name==='Head'||g.name==='Tresses'
  const dress=g.name==='Body'||g.name==='Cape'
  for(let i=0;i<g.cs.length;i+=3){
   const c=g.cs
   const code=(srgb(c[i])<<16)|(srgb(c[i+1])<<8)|srgb(c[i+2])
   let a=brass.has(code),b=silver.has(code),j=code===gem
   const x=g.vs[i]+g.pivot[0],y=g.vs[i+1]+g.pivot[1],z=g.vs[i+2]+g.pivot[2]
   const material=j?-.68:a||b?-.28:hair?-.99:-.21
   g.finish.push(material,a?.774:b?.716:j?.77:0)
   const length=Math.hypot(g.ns[i],g.ns[i+1],g.ns[i+2])||1
   const u=g.ns[i]/length,v=g.ns[i+1]/length,w=g.ns[i+2]/length
   if(a||b){
    const st=Math.cos(6.82*v-2.2*u+.73*w+1.41*y+3.62*x)
    const h=Math.pow(Math.max(0,st),5)*.392
    const lower=.719+.18*v+.048*w+.086*Math.cos(3.14*x+y*4.3)
    const tones=a?[1,.97,1.25]:[1,1,1.05]
    for(let k=0;k<3;k++){
     const n=c[i+k]*lower*tones[k]
     c[i+k]=Math.min(1,n+h*(a?[1,.813,.484][k]:1)+.13*c[i+k])
    }
   }else if(j){
    const f=Math.pow(Math.max(0,w*.664-u*.52+v*.622),4)
    for(let k=0;k<3;k++)c[i+k]=Math.min(1,c[i+k]*(.859+.219*v)+f*.348)
   }else if(hair){
    // Cooler bounce under the curls and warm glints over the silhouette.
    const f=Math.min(1,Math.max(0,(y-1.52)*.786))
    const k=.973+.078*Math.max(v,0)+.048*w*w
    c[i]*=k*(.973+.063*f);c[i+1]*=k;c[i+2]*=k*(1.08-.061*f)
   }else if(dress&&y<1.94){
    const fold=Math.max(0,.57*u+.82*w)
    const satin=.956+.144*fold*fold+.097*Math.cos(6.5*y+x)
    c[i]*=satin;c[i+1]*=satin;c[i+2]*=satin*.981+.062
   }
   for(let k=0;k<3;k++)c[i+k]=Math.max(0,Math.min(1,c[i+k]))
  }
 }
}

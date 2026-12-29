// Deterministic vertex ambient occlusion for an articulated figure in a rest pose.
// Project into orthographic depth maps sampled evenly on the sphere. Close contacts
// matter most. The sky weighting leaves softer bounce light on the lower face.
const {min,max,cos,sin,sqrt,ceil,floor}=Math
const STEPS=104
const S=512
const PX=(S-2)/4.65
function depthMap(f,x,y,z,depth){
 depth.fill(-20)
 for(let i=0;i<f.length;i+=3){
   const a=f[i],b=f[i+1],c=f[i+2],x0=x[a],x1=x[b],x2=x[c],y0=y[a],y1=y[b],y2=y[c]
   const xl=max(0,ceil(min(x0,x1,x2))),xr=min(S-1,floor(max(x0,x1,x2)))
   const yl=max(0,ceil(min(y0,y1,y2))),yr=min(S-1,floor(max(y0,y1,y2)))
   if(xl>xr||yl>yr)continue
   const u=x1-x0,v=y1-y0,r=x2-x0,t=y2-y0
   const det=u*t-r*v
   if(Math.abs(det)<1.e-8)continue
   const q=1/det,b0=t*q,b1=-r*q,c0=-v*q,c1=u*q
   const h0=z[a],h1=z[b]-h0,h2=z[c]-h0
   for(let py=yl;py<=yr;py++){
    let bi=(py-y0)*b1+(xl-x0)*b0
    let ci=(py-y0)*c1+(xl-x0)*c0
    let index=py*S+xl
    for(let px=xl;px<=xr;px++,index++,bi+=b0,ci+=c0){
     if(bi>=-.00001&&ci>=-.00001&&bi+ci<=1.00001){
       const d=h0+h1*bi+h2*ci
       if(d>depth[index])depth[index]=d
     }
    }
   }
 }
}
export function bake(groups){
 const N=groups.reduce((n,g)=>n+g.vs.length/3,0)
 const M=groups.reduce((n,g)=>n+g.is.length,0)
 const ar=()=>new Float32Array(N)
 const X=ar(),Y=ar(),Z=ar(),NX=ar(),NY=ar(),NZ=ar(),F=new Uint32Array(M)
 const x=ar(),y=ar(),z=ar(),block=ar(),total=ar(),depth=new Float32Array(S*S)
 let base=0,off=0
 for(const g of groups){
   let start=base
   for(let i=0;i<g.vs.length;i+=3,base++){
    X[base]=g.vs[i]+g.pivot[0]
    Y[base]=g.vs[i+1]+g.pivot[1]-1.94
    Z[base]=g.vs[i+2]+g.pivot[2]
    const q=1/(Math.hypot(g.ns[i],g.ns[i+1],g.ns[i+2])||1)
    NX[base]=q*g.ns[i]
    NY[base]=q*g.ns[i+1]
    NZ[base]=q*g.ns[i+2]
   }
   for(let k=0;k<g.is.length;k++)F[off++]=start+g.is[k]
 }
 // A Fibonacci lattice makes this independent of build order, time and random state.
 for(let k=0;k<STEPS;k++){
   const ang=2.399963229728653*k,ny=(k+.5)*2/STEPS-1,flat=sqrt(1-ny*ny)
   const nx=sin(ang)*flat,nz=cos(ang)*flat,u=cos(ang),v=-sin(ang)
   const wx=v*ny,wy=flat,wz=-u*ny
   for(let i=0;i<N;i++){
     x[i]=S*.5+PX*(X[i]*u+Z[i]*v)
     y[i]=S*.5+PX*(X[i]*wx+Y[i]*wy+Z[i]*wz)
     z[i]=X[i]*nx+Y[i]*ny+Z[i]*nz
   }
   depthMap(F,x,y,z,depth)
   const sky=(1.+.54*ny+.216*nz)**2
   for(let i=0;i<N;i++){
     const l=NX[i]*nx+NY[i]*ny+NZ[i]*nz
     if(l<=.058)continue
     const w=sky*l
     total[i]+=w
     const ix=floor(x[i]+.5),iy=floor(y[i]+.5)
     if(ix<0||ix>=S||iy<0||iy>=S)continue
     const d=depth[iy*S+ix]-z[i]
     if(d>.0055/max(.14,l)+.0018){
       block[i]+=w/(1.+12.*d*d)
     }
   }
 }
 let shadow=ar()
 const neighbors=ar(),sum=ar()
 for(let i=0;i<N;i++)shadow[i]=block[i]/(total[i]||1)
 for(let round=0;round<2;round++){
   sum.fill(0);neighbors.fill(0)
   for(let i=0;i<M;i+=3){
     const p=F[i],q=F[i+1],r=F[i+2]
     sum[p]+=shadow[q]+shadow[r]
     sum[q]+=shadow[p]+shadow[r]
     sum[r]+=shadow[p]+shadow[q]
     neighbors[p]+=2;neighbors[q]+=2;neighbors[r]+=2
   }
   for(let i=0;i<N;i++)if(neighbors[i])shadow[i]=shadow[i]*.525+.475*sum[i]/neighbors[i]
 }
 base=0
 for(const g of groups){
   const face=g.name==='Complexion',top=g.name==='Head'||g.name==='Tresses'
   for(let j=0;j<g.cs.length;j+=3,base++){
     const occ=max(0,min(1,(shadow[base]-.01)*1.24))
     const glow=face?1.:top?1.118:1.073
     // Skin is warm in shadow and hair catches a cool rim along the silhouette.
     const scale=face?[.322,.573,.514]:top?[.817,.849,.719]:[.67,.736,.653]
     for(let c=0;c<3;c++)g.cs[j+c]=min(1,g.cs[j+c]*glow*(1.-occ*scale[c]))
   }
 }
}

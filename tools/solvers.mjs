// Left and right are the wearer's. +Z is forward. Eulers are intrinsic ZYX in degrees.
export const {abs,min,max,sin,cos,PI,hypot,sqrt}=Math, TAU=PI*2
export const zero=[0,0,0],I=[0,0,0,1]
export const add=([a,b,c],[d,e,f])=>[a+d,b+e,c+f]
export const sub=([a,b,c],[d,e,f])=>[a-d,b-e,c-f]
export const mul=([a,b,c],s)=>[a*s,b*s,c*s],dot=([a,b,c],[d,e,f])=>a*d+b*e+c*f
export const unit=v=>mul(v,1/(hypot(...v)||1)),lerp=(a,b,t)=>a+(b-a)*t
export const mix=(a,b,t)=>add(mul(a,1-t),mul(b,t))
export const cross=([x,y,z],[u,v,w])=>[y*w-z*v,z*u-x*w,x*v-y*u]
export const sat=t=>max(0,min(1,t)),smooth=t=>(t=sat(t),t*t*(3-2*t)),ramp=(a,b,t)=>smooth((t-a)/(b-a))
export const inv=([x,y,z,w])=>[-x,-y,-z,w]
export const qmul=([x,y,z,w],[a,b,c,d])=>[w*a+x*d+y*c-z*b,w*b-x*c+y*d+z*a,w*c+x*b-y*a+z*d,w*d-x*a-y*b-z*c]
export const qrot=(q,v)=>{let t=mul(cross(q,v),2);return add(v,add(mul(t,q[3]),cross(q,t)))}
export const asQuat=v=>{const l=hypot(...v);return l<1e-8?I:v.map(x=>x/l)}
export const euler=([x=0,y=0,z=0])=>{
 x*=PI/360;y*=PI/360;z*=PI/360
 return qmul([0,0,sin(z),cos(z)],qmul([0,sin(y),0,cos(y)],[sin(x),0,0,cos(x)]))
}
export const qdot=(a,b)=>dot(a,b)+a[3]*b[3]
export function nlerp(a,b,t){const s=qdot(a,b)<0?-1:1;return asQuat(a.map((x,i)=>lerp(x,b[i]*s,t)))}
export function between(a,b){
 const v=unit(a),w=unit(b),d=dot(v,w)
 if(d<-.9999999)return [...unit(cross(v,abs(v[0])>.9?[0,1,0]:[1,0,0])),0]
 return asQuat([...cross(v,w),1+d])
}
// Solve a hinge chain geometrically in world space. Keep the elbow plane stable by
// transporting its bind vector through the shortest shoulder swing. Knees use a pole.
export function solve(p,j,k,start,end,pole=null,weight=1){
 const u=sub(j,p),v=sub(k,j),a=hypot(...u),b=hypot(...v),bind=sub(k,p),wish=sub(end,start)
 const d=max(abs(a-b)+.00001,min(a+b-.00001,hypot(...wish))),dir=unit(wish)
 const m=(d*d+a*a-b*b)/(2*d),h=sqrt(max(0,a*a-m*m))
 const aim=between(bind,wish)
 let up=unit(qrot(aim,sub(u,mul(unit(bind),dot(u,unit(bind))))))
 if(pole){
  const v=unit(sub(pole,mul(dir,dot(dir,pole))))
  up=unit(mix(up,v,weight))
 }
 const u2=add(mul(dir,m),mul(up,h)),v2=sub(mul(dir,d),u2)
 return {upper:between(u,u2),lower:between(v,v2),joint:add(start,u2),end:add(start,mul(dir,d))}
}
// Hermite interpolation with limited slopes keeps handles inside joint limits.
export function curve(t,keys){
 if(t<=keys[0][0])return keys[0][1]
 if(t>=keys.at(-1)[0])return keys.at(-1)[1]
 let n=0
 while(keys[n+1][0]<t)n++
 let [a,x]=keys[n],[b,y]=keys[n+1],v=(t-a)/(b-a),m=(y-x)/(b-a)
 const slope=(lo,hi)=>{let s=(hi[1]-lo[1])/(hi[0]-lo[0]);return s*m>0?2*s*m/(s+m):0}
 let l=n?slope(keys[n-1],keys[n]):0,r=n+2<keys.length?slope(keys[n+1],keys[n+2]):0
 return lerp(x,y,smooth(v))+(b-a)*v*(1-v)*((1-v)*l-v*r)
}

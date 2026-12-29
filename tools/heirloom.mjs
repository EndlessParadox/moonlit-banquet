// Heraldic metalwork, set stones and carved weapon profiles.
import {PI,TAU,sin,cos,abs,sqrt,min,max,pow,add,sub,mul,mix,blend,tint,rotate,local,surface,lathe,orb,path,spline,line,rod,loop,panel,block,gem,star} from './shape.mjs'
const sides=[-1,1],gold='e5a444',high='ffdf89',edge='fff1be',old='a5642a',silver='deeaff'
export function drop(center,r,c,rot=[]){
 local(center,rot,()=>{
  // An open four-point bezel with a lower facet, crown and pin-light.
  gem([0,.001,0],[r,r*1.74,r*.66],old,[],4)
  gem([0,0,.004],[r*.964,r*1.681,r*.78],high,[],4)
  gem([0,0,.009],[r*.749,r*1.233,r*.949],c,[],4)
  for(let k of sides)line([[0,r*1.68,.005],[r*.973*k,0,.007],[0,-r*1.68,.005]],r*.106,high,6)
  star([-r*.17,r*.26,r*.873+.011],r*.232,'ffffff',4,[0,0,.158])
 })
}
export function cabochon(center,r,c,rot=[]){
 local(center,rot,()=>{
  loop([0,0,.016],r,r,.013,old,[PI*.5,0,0],28)
  loop([0,0,.019],r*.908,r*.908,.011,high,[PI*.5,0,0],28)
  orb([0,0,.009],[r*.901,r*.899,r*.781],([x,y,z])=>{
   let t=max(0,.421-.67*y+.25*z)
   return blend(tint(c,.419),blend(c,'e7ffff',.47),min(1,t))
  },[],26,14)
  orb([-.28*r,.266*r,r*.689+.01],[r*.193,r*.117,.008],edge,[-.31,-.291,.552],11,6)
  orb([-.376*r,.021*r,r*.749+.01],r*.063,'ffffff',[],8,6)
  for(let j=0;j<8;j++){
   const a=TAU*(j+.5)/8
   orb([sin(a)*r,cos(a)*r,.025],r*.107,j%2?gold:high,[],8,5)
  }
 })
}
export function blade(id,s,ink,accent,serial=id){
 // Length, maximum half-width, sweep, honed edge, blade, insert.
 const diver={
  16:[.768,.102,.137,'ffe199','f34624','ff962f'],
  17:[.799,.083,-.014,'f4ffff','68b4ff','64faff'],
  24:[.737,.137,-.247,'c5ffff','0eadaf','25f0dc']
 }[serial]
 const short=id===14,ice=id===4,oak=id===8,thorn=id===12
 const end=diver?diver[0]:short?.702:ice?.996:oak?.945:thorn?.988:1.025
 const width=diver?diver[1]:short?.106:oak?.182:ice?.138:thorn?.169:.152
 const metal=ice||serial===17?silver:gold,ridge=diver?diver[3]:ice?'ffffff':thorn?'f9d3ff':short?'ffcefc':'eff7ff'
 const steel=diver?diver[4]:ice?'8dc7fb':oak?'9dc7b1':thorn?'9469bb':short?'df47a9':'9cb8d1'
 const insert=diver?diver[5]:ice?'2a8cef':oak?'a1e73d':thorn?'d663ff':short?'ff71cc':'ff7626'
 rod([0,.193,0],[0,-.131,0],.043,ink,12)
 for(let i=0;i<7;i++)loop([0,.14-i*.037,0],.044,.044,.0055,i%2?old:metal,[0,0,-.138],12)
 lathe([[.105,.046],[.124,.055],[.146,.042],[.192,.051],[.211,.03],[.24,.001]],metal,10)
 gem([0,.164,.031],[.035,.044,.027],insert)
 const wave=diver?diver[2]*s:thorn?.036:short?-.061*s:0
 const rows=[[.114,.87],[.192,1],[.231,.866],[.286,.878],[.312,oak?1:.831],[end*.74,.701],[end*.839,.512],[end,0]]
 if(serial===16) rows.splice(3,2,[.281,1.126],[.396,.688],[.456,.862])
 if(serial===17) rows.splice(1,4,[.186,.54],[.269,1.29],[.298,.74],[.414,.69])
 if(serial===24) rows.splice(1,4,[.191,.63],[.284,.517],[.369,.817],[.484,1.098])
 const at=(j,k,face=1)=>{
  let [y,w]=rows[j]
  return [wave*(y/end)**3+k*width*w,-y,(.046-.042*abs(k))*(.7+.3*w)*face*(w===0?0:1)]
 }
 for(let z of sides)for(let d of sides){
  for(let j=0;j<rows.length-1;j++)for(let layer=0;layer<2;layer++){
   let u=layer?.76:0,v=layer?1:.76
   let pts=[at(j,d*u,z),at(j+1,d*u,z),at(j+1,d*v,z),at(j,d*v,z)]
   if(z*d<0)pts.reverse()
   panel(pts,layer?ridge:blend(steel,ridge,(d<0?.526:.099)+(j%3)*.095))
  }
  const ridgeAt=j=>add(at(j,.056*d,z),[0,0,z*.007])
  line([ridgeAt(3),ridgeAt(4),ridgeAt(5),ridgeAt(6)],short?.0039:.005,high,6)
  line([add(at(2,.613*d,z),[0,0,.008*z]),add(at(3,.496*d,z),[0,0,z*.008]),add(at(4,.13*d,z),[0,0,z*.008])],.007,metal,6)
 }
 const span=short?.171:.273
 for(let d of sides){
  const handle=[[0,-.127,0,.061,.048],[.082*d,-.119,0,.048,.043],[span*d*.709,-.087,0,.029,.032],[span*d,-.073,0,.018,.021],[span*d*1.091,-.12,0,.001,.002]]
  path(spline(handle,4),(a,i)=>blend(old,high,.44+.28*cos(a*2)+.23*sin(i*.86)),10)
  for(let j=0;j<(short?2:3);j++){
   let x=d*(.057+.038*j),y=-.114-.007*j
   const ang=-d*(.875+j*.206)
   if(oak)orb([x,y,.011],[.024,.092,.021],j%2?metal:'cce765',[.16,0,ang],9,6)
   else gem([x,y,.006],[.027,.084-j*.012,.038],j===2?high:metal,[0,0,ang])
  }
  if(thorn)path([[.043*d,-.107,0,.024],[d*.163,-.218,-.01,.028],[d*.145,-.318,0,.001]],metal,6)
 }
 for(let d of sides){
  star([0,-.131,d*.036],short?.084:.118,metal,ice?6:4,[0,d<0?PI:0,0],.49)
  drop([0,-.142,d*.071],short?.034:.046,insert,[0,d<0?PI:0,0])
 }
}
export function flask(id,ink,cloth,col){
 // Distinct medicine bottles: gilded hearts, mushroom cap and ghost-stopper.
 for(let s of sides){
  let arc=[]
  for(let j=0;j<=16;j++){
   const a=j/16*PI
   arc.push([.183*s*sin(a)*.76,-.082+.184*cos(a),.008+.126*sin(a)])
  }
  line(arc,.009,high,7)
  if(id===3)line([[0,-.183,.158],[.096*s,-.091,.163],[.07*s,-.049,.181],[0,-.084,.191]],.009,high,6,4)
 }
 if(id===11){
  lathe([[.094,.046],[.107,.136],[.137,.145],[.174,.11],[.202,.056],[.211,.001]],'bd2726',20)
  for(let j=0;j<7;j++)orb([.132*sin(j*.8976),.155,.132*cos(j*.8976)],.018,'fff6e1',[],9,6)
  for(let i=0;i<3;i++)orb([-.052+i*.053,-.061+.044*sin(i*1.6),.172],.011+i*.002,'fbffb0',[],8,6)
 }else if(id===15){
  for(let i=-1;i<=1;i++)orb([.047*i,-.177,.158],[.027,.045,.023],'f3ddff',[],10,7)
  line([[-.089,-.011,.165],[0,.033,.153],[.084,-.013,.161]],.008,'fff0bf',6,3)
  drop([0,-.066,.188],.018,ink)
 }else{
  for(let k=0;k<5;k++){let a=k*1.257;orb([sin(a)*.138,-.143,.1*cos(a)+.016],.017,high,[],9,6)}
  drop([0,-.092,.195],.026,cloth)
 }
 gem([0,-.261,0],[.047,.049,.047],gold)
}
export function bowDetails(id,h,w,accent){
 const edge0=id===6?silver:high
 for(let d of sides){
  rod([0,.039*d,0],[.014,.106*d,0],.043,old)
  for(let k=0;k<4;k++){
   const y=(.112+.014*k)*d, x=.049*(.7+k*.1)
   rod([x,y,0],[x,y+d*.011,0],.042,k%2?edge0:old,9)
  }
  const v=[.049,h*.38*d,.039]
  drop(v,.028,accent)
  for(let k=0;k<3;k++){
   let y=(.58+k*.081)*d*h,x=-w*(.06+.265*k)
   gem([x,y,.029],[.022,h*.129,.022],k%2?edge0:id===2?'f16359':id===10?'d3ea49':'8ecfea',[0,0,.648*d])
  }
  line([[.052,.311*d*h,.042],[.019,h*.582*d,.042],[-.089,.742*h*d,.042],[-w,.876*h*d,.029]],.005,edge0,6,4)
 }
}
export function moonGold(arc,c){
 for(let side of sides){
  const trim=(k,factor)=>{
   const [x,y,z,r]=arc[k]
   return [x*(1+factor*r/.258),.861+(y-.861)*(1+factor*r/.258),.656*r+.008]
  }
  line(arc.map((_,k)=>trim(k,.719*side)),.0062,side>0?high:old,6)
  for(let i=5;i<22;i+=4){
   line([trim(i-2,.07),trim(i,.582*side),trim(i+2,.07)],.0055,edge,5,3)
   orb(trim(i,.592*side),.008,high,[],7,5)
  }
 }
 for(let s of sides){
  drop([s*.201,.458,.008],.039,c)
  loop([s*.201,.542,0],.024,.034,.006,high,[PI*.5,0,0],13)
 }
 for(let j=0;j<5;j++){
  const y=.348+j*.031,r=.052+.021*sin(j*.727)
  loop([0,y,0],r,r,.012,j%2?old:high,[0,0,j%2?.15:-.15],16)
 }
 for(let i=0;i<4;i++){
  let d=i*PI*.5
  local([0,.488,0],[0,d,0],()=>{
   path([[0,-.109,.037,.012],[0,-.023,.076,.022],[0,.014,.091,.014],[0,.064,.059,.002]],high,7)
  })
 }
}
export function tassel(at,scale,col){
 local(at,[],()=>{
  let k=scale
  rod([0,0,0],[0,-.068*k,0],.006*k,gold,7)
  orb([0,-.052*k,0],.018*k,high,[],10,6)
  drop([0,-.133*k,0],.042*k,col)
 })
}

// Stock and grip positions are measured from Lyra's two palm centres.
export function crossbow(ink,accent){
 const body=[[-.908,.043],[-.837,.091],[-.736,.078],[-.597,.057],[-.248,.062],[-.076,.074],[.099,.059],[.214,.038]]
 path(body.map(([x,r])=>[x,0,.061,r,.766*r]),ink,12)
 for(let x of [-.801,-.747,-.295,-.248,-.101,.079,.143]){
  let radius=x<-.72?.09:x>.116?.049:.077
  rod([x,0,.061],[x+.016,0,.061],radius,silver,12)
 }
 for(let x of [-.716,.019]){
  rod([x,0,.034],[x-.007,0,.189],.042,ink,12)
  rod([x-.007,0,.179],[x-.007,0,.201],.048,gold,12)
 }
 for(let d of sides){
  rod([-.293,d*.042,.004],[.227,d*.042,.004],.013,silver,7)
  line([[-.874,.065*d,.088],[-.757,.088*d,.069],[-.571,.056*d,.041],[-.378,.061*d,.074],[-.181,.068*d,.046]],.009,gold,6,4)
  local([-.48,.062*d,.061],[-d*PI/2,0,0],()=>{
   star([0,0,0],.079,silver,4,[0,0,0],.44)
   gem([0,0,.014],[.047,.034,.022],accent)
  })
  line([[-.096,.028*d,.014],[-.176,.165*d,.025],[-.094,.325*d,.031],[-.07,.361*d,.031]],.014,ink,7,4)
 }
 loop([-.207,0,-.061],.062,.064,.009,high,[0,0,PI*.5],19)
}

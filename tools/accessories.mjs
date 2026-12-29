// Original sculpted accessories. Coordinates in units of one head, +Z toward the viewer.
import {PI,TAU,sin,cos,abs,sqrt,min,max,pow,add,sub,mul,mix,blend,tint,rotate,bindTo,local,surface,lathe,orb,path,spline,rod,line,loop,panel,block,gem,star} from './shape.mjs'
import {ribbon} from './insignia.mjs'
import {drop} from './heirloom.mjs'
const cream='ffeecb',gold='e5a444',reflect='ffe3a3',old='894832',purple='bd53ef',ink='24152f',leather='482952',sides=[-1,1]
const arc=(fn,n=24)=>Array.from({length:n+1},(_,i)=>fn(i/n))
export function batwing(){
 // A continuous rib curves into the spine, with thin concave membranes between beams.
 local([-.345,.228,.365],[.051,-.19,-.33],()=>{
  const shoulder=[-.217,.386,.047]
  const rays=[[0,-.051,0],[-.237,-.028,.146],[-.491,-.048,.147],[-.804,.049,.081]]
  function rib(which,t){
   let p=mix(shoulder,rays[which],t)
   const f=sin(t*PI)
   return add(p,[-.061*f*(which>1?1:-1),[.005,.004,.039,.091][which]*f,.026*f])
  }
  for(let k=0;k<3;k++){
   function wing(u,t){
    let p=mix(rib(k,t),rib(k+1,t),u)
    const scallop=sin(PI*u)
    return add(p,[-.014*t*scallop,(.128-.012*k)*t**2*scallop,-.047*scallop*sin(t*PI*.77)])
   }
   surface(13,13,(u,t)=>{
    let c=.227+.644*sin(PI*u)*sin(t*2.31)
    return [wing(u,t),blend('361c50','e288e5',c)]
   },false,true)
   line(arc(u=>wing(u,1)),.013,'402546',7)
   line(arc(u=>wing(u,.942)),.006,'ca80d0',6)
  }
  for(let n=0;n<4;n++){
   path(arc(t=>[...rib(n,t),(.035-.023*t)*(n===0||n===3?1:.719)]),n===3?'372143':ink,10)
   if(n===3||n===0)line(arc(t=>add(rib(n,t),[0,.016,.012])),.006,'91659d',6)
  }
  orb(shoulder,.044,gold)
  gem(add(shoulder,[0,.018,.011]),[.039,.064,.037],reflect,[0,0,.12])
  const a=rays[2],b=add(a,[.005,-.229,.019])
  rod(a,b,.009,old)
  orb(a,.035,gold)
  local(b,[0,0,.33],()=>{
   for(let s of sides)path([[0,.19,0,.012],[s*.054,.112,0,.014],[0,.058,0,.008]],reflect,6)
   gem([0,.111,0],[.029,.047,.021],purple)
   orb([0,.066,0],.022,gold)
   drop([0,-.038,0],.091,'ca76ff')
  })
 })
}
export function grimoire(){
 // Double-sided raised covers, turned paper and bindings. The pages keep their
 // own moving pivot so that the book remains rigid while the leaf turns.
 local([.76,1.846,.479],[.855,.227,-.16],()=>{
  for(let j of sides){
   local([0,0,0],[0,j*.296,0],()=>{
    for(let k=0;k<5;k++){
     const thick=k*.014-.018
     block([j*(.162-.0006*k),.0006*k,thick],[.324-.004*k,.416-.003*k,.016],k%2?'d5a16b':'ffe1a7')
    }
    block([j*.174,0,.065],[.352,.452,.036],leather)
    block([j*.174,0,.083],[.297,.403,.009],'36203d')
    // Embossed border and brass corner clasps.
    for(let d of sides){
     rod([j*.029,d*.201,.09],[j*.332,d*.201,.09],.007,gold,7)
     const x=d===1?.331:.029
     rod([x*j,-.201,.09],[x*j,.201,.09],.007,gold,7)
     panel([[.35*j,.228*d,.096],[.264*j,.228*d,.096],[.35*j,.131*d,.096]],gold)
     panel([[.343*j,.219*d,.099],[.298*j,.219*d,.099],[.343*j,.174*d,.099]],old)
     orb([.328*j,d*.204,.101],.014,reflect,[],8,6)
     for(let k of sides){
      const pts=[[.175,.176],[.212,.104],[.269,.065],[.312,.0]]
      line(pts.map(([x,y])=>[(.175+(x-.175)*k)*j,y*d,.104]),.007,gold,7,3)
     }
    }
    star([j*.176,0,.103],.142,old,8,[],.49)
    star([j*.176,0,.112],.111,gold,4,[],.378)
    gem([j*.176,0,.132],[.054,.092,.036],purple)
    for(let k=0;k<4;k++){
     const turn=k*.086
     function leaf(u,v){
      const b=(k+1)*.022
      return [j*(.303*u*cos(turn)+.004),v*.402-.201,-.029-b*(1-cos(PI*u*.66))-.04*sin(PI*u)-.005*cos(v*3.+k)]
     }
     surface(12,5,(u,v)=>[leaf(u,v),blend('f2c791','fff7dc',u*.83+.1)],false,j<0)
     line(arc(u=>leaf(u,0)),.004,'c88f59',6)
     line(arc(u=>leaf(u,1)),.004,reflect,6)
     if(k===3)for(let i=0;i<10;i++){
      const v=.144+.064*i
      line(arc(u=>add(leaf(.128+.683*u,v),[0,0,-.0035]),8),.003,'c28462',4)
     }
    }
   })
  }
  bindTo('Page')
  function page(u,v){
   return [.306*u,v*.397-.198,-.038-.121*u-.049*sin(u*PI)+.008*cos(v*PI)]
  }
  surface(18,8,(u,v)=>[page(u,v),blend('e5bd99','fffbdf',v*.4+u*.6)],false)
  for(let i=0;i<9;i++)for(let s of sides){
   const v=.17+.072*i
   line(arc(u=>add(page(.125+.692*u,v),[0,0,.002*s]),10),.0028,'bc9474',4)
  }
  bindTo()
  rod([0,-.237,.071],[0,.237,.071],.04,'9b592d',10)
  for(let y of [-.214,-.178,0,.178,.214])loop([0,y,.071],.042,.042,.012,gold,[],12)
  gem([0,0,.119],[.035,.053,.026],purple)
  line([[.024,-.152,-.034],[.043,-.261,-.042],[.11,-.326,-.075],[.126,-.399,-.06]],.023,'ae3585',7,4)
  drop([.126,-.412,-.061],.041,gold)
 })
}

export function mushroom(){
 // The white spots follow an undulating surface. Sunken gills and a rolled cap
 // edge make the underside read correctly in both profile and the portrait.
 local([0,2.807,-.063],[-.222,.053,.286],()=>{
  function crown(a,t){
   let r=.914*sin(t*PI*.503)*(.987+.026*sin(3*a)*t+.023*cos(5*a+.3)*t*t)
   let y=.502-.597*(1-cos(t*PI*.5))**.82
   return [sin(a)*r-.077*(1-t),y+.037*sin(a*4+.36)*t*t,cos(a)*r*.899+.044*sin(t*PI)]
  }
  surface(96,24,(u,v)=>{
   const a=TAU*u,t=1-v
   const c=blend('9f1929','f13c2b',.909-.425*t+.08*cos(a*7+t))
   return [crown(a,t),v<.04?'e46942':c]
  })
  function gill(a,t){
   const edge=crown(a,1)
   return add(mix([.23*sin(a),-.017,.18*cos(a)],edge,t),[0,-.061*sin(PI*t),0])
  }
  surface(144,13,(u,v)=>{
   let a=u*TAU,p=gill(a,v)
   p[1]-=.013*cos(48*a)*sin(v*PI)
   return [p,blend('b26944',cream,.37+.15*cos(48*a)+.47*v)]
  })
  for(let j=0;j<44;j++){
   const a=j*TAU/44
   path(arc(t=>[...gill(a,.22+t*.765),.006+.009*sin(t*PI)],13),'f4cda1',7)
  }
  line(arc(t=>crown(TAU*t,1),100),.023,'ffca92',9)
  const spots=[]
  for(const [radius,count,drift] of [[.139,3,.9],[.323,6,.56],[.522,10,.15],[.727,12,.296],[.861,12,.012]]){
   for(let j=0;j<count;j++){
    let angle=j*TAU/count+drift+.046*sin(j*9)
    let t=radius+.035*cos(j*6.91),p=crown(angle,t)
    let r=(.082+.036*cos(j*4.39+drift*17))*(radius>.8?.589:1.)
    if(spots.some(([q,w])=>Math.hypot(...sub(p,q))<w+r+.046))continue
    spots.push([p,r])
    const normal=rotate([0,1,0],[t*PI*.49,angle,0])
    orb(add(p,mul(normal,.006)),[r,.021,r*.964],q=>blend('ffc088','fff7d7',.5+.5*q[1]),[t*PI*.49,angle,0],17,7)
   }
  }
  local([-.473,.224,.497],[-.036,-.26,.228],()=>{
   for(let k=0;k<5;k++){
    const a=k*1.11
    let pts=[[0,0,0,.023,.019],[.187*sin(a),.071,.176*cos(a),.084,.034],[.317*sin(a),.018,.318*cos(a),.003,.002]]
    path(spline(pts,6),(a,i)=>blend('346528','b4bd36',.49+.35*cos(a)),12,[0,1,0])
    line(spline(pts,4).map(p=>[p[0],p[1]+p[4],p[2]]),.007,'cbd848',5)
   }
   path([[0,0,0,.074],[-.035,.134,.012,.056],[-.012,.265,0,.04]],'ffdea7',16)
   orb([-.021,.244,0],[.19,.062,.185],cream)
   lathe([[.218,.168,.168,-.024],[.239,.192,.184,-.024],[.347,.121,.12,-.024],[.376,.051,.05,-.024],[.379,.002,.002,-.024]],'dc2f29',22)
   for(let k=0;k<6;k++){
    let a=k*PI/3
    orb([-.024+.147*sin(a),.301,.146*cos(a)],[.044,.016,.043],cream,[.98,a,0])
   }
   orb([-.02,.38,.019],[.058,.016,.053],cream)
  })
 })
}

// Fanned, folded cat ears with a return rim and pale, tufted lining.
export function alleyCat(){
 for(let s of sides){
  const outer=[[.227,2.898,.086],[.208,3.06,.041],[.336,3.216,.021],[.543,3.389,.003],[.605,3.294,.021],[.634,3.102,.044],[.57,2.863,.057],[.416,2.791,.069]]
  const center=[.453,3.071,.059]
  const curve=spline([outer.at(-1),...outer,outer[0],outer[1]],6).slice(6,-6)
  const ear=(i,v,front)=>{
   let b=curve[i]
   let d=front?(.029+.119*Math.exp(-(((v-.72)/.235)**2))):-.196*sqrt(max(0,1-v*v))
   return [s*(center[0]+(b[0]-center[0])*v),center[1]+(b[1]-center[1])*v,center[2]+(b[2]-center[2])*v+d]
  }
  for(let front of [true,false]){
   surface(curve.length-1,18,(u,v,i)=>{
    let c=blend('211321','55374d',.416+.21*cos(u*11+v*4)+.165*sin(u*48+2*v))
    if(v<.631&&front)c=blend('fba8a7','80394e',.087+v*.977)
    return [ear(i,v,front),c]
   },true,(s>0)===front)
  }
  surface(curve.length-1,4,(u,v,i)=>[mix(ear(i,1,false),ear(i,1,true),v),blend('392532','523545',v)],true,s<0)
  line(curve.map((_,i)=>ear(i,.79,true)),.019,'39263b',8)
  for(let k=0;k<5;k++){
   const a=-.68+.431*k
   const root=[s*(.351+.013*k),2.944+.007*k,.178]
   const dx=.153*cos(a),dy=.195*sin(a)
   path(spline([[...root,.041,.031],[root[0]+s*dx*.46,root[1]+.069+dy*.444,.206,.058,.028],[s*(.392+dx),3.05+dy,.176,.001,.001]],4),(a,i)=>blend('c0a1ae','fff0e8',.63+.27*cos(a)),10)
  }
 }
 ribbon([-.563,2.822,.272],.289,'953bac',[-.118,-.67,.146])
 local([-.569,2.789,.375],[.116,-.456,.219],()=>{
  orb([0,0,0],[.094,.097,.089],(n)=>blend('ae612e','ffdf7d',.582+.388*n[1]),[],22,14)
  loop([0,.008,0],.096,.091,.011,'ffd981',[],22)
  orb([.015,-.026,.087],[.025,.023,.008],ink)
  line([[.015,-.026,.086],[.014,-.064,.071],[.012,-.089,.021]],.008,ink,5,4)
  orb([-.031,.055,.068],[.02,.011,.012],'fff2b6')
 })
}

export function scarf(serial=14){
 // Distinct faction cloth and cut on the same two-bone streamer rig.
 const [low,high,edge,length,flare,offset]=({
  16:['801525','ff5427','f59735',1.074,.78,.11],
  17:['3152ac','bfe9ff','a5ffff',.81,.92,-.095],
  24:['05425b','16e8cc','46fff0',1.025,1.13,-.023],
  29:['911756','ffac53','ffda8c',.917,.91,.086]
 })[serial]||['431943','b249ad','632668',1,1,0]
 // Doubled collar and two broad, independently twisted ends. ScarfRoot and
 // ScarfTip are animated in the model, following changes of direction.
 for(let layer=0;layer<2;layer++){
  const track=[]
  for(let i=0;i<=64;i++){
   let a=TAU*i/64
   const x=.374*sin(a),z=.286*cos(a)
   track.push([x,1.914-.084*layer-.087*abs(cos(a))+.049*sin(2*a+layer*3.11),z,.073,.071])
  }
  path(track,(a,i)=>blend(low,high,.529+.24*sin(a+.297*i)+.11*cos(3*a)),11,[0,1,0])
 }
 for(let j of [0,1]){
  const tail=(t,w)=>{
   const flick=.125*(1-abs(w))*pow(t,12)
   const q=t-flick
   const swing=sin(q*PI)
   const x=-.228-q*(j?.738:.902)*length-.072*sin(q*5.11)-w*(.114+.043*t)*t
   const y=1.861-q*(j?.956:.681)+swing*.17+w*(.059+.069*q)*flare+offset*q-.055*sin(7.19*q+.261*j)
   const z=-.211-.514*q+(.194+w*.064)*sin(5.3*q+j*.842)-.123*j+.048*w*w
   return [x,y,z]
  }
  surface(12,38,(u,v)=>{
   const w=2*u-1
   let c=blend(serial===14?'481752':low,serial===14?'c166c0':high,.436+.286*sin(5.89*v+.229*j)+.221*w*w-.116*sin(4*w))
   return [tail(v,w),c]
  },false,j===1)
  for(let d of sides)line(arc(t=>tail(t,d),36),.008,edge,6)
  line(arc(t=>tail(.935,t*2-1),22),.009,gold,6)
  for(let k=0;k<3;k++){
   const t=.806-k*.046
   star(add(tail(t,0),[0,0,.012]),.043-k*.01,k?gold:reflect,4,[.086,-.516,.307])
  }
 }
}
export function featheredCap(id){
 const scarlet=id===2
 const top=scarlet?[.058,.186,.185]:[-.146,.168,.317]
 for(let j=0;j<3;j++){
  const a=scarlet?.712-j*.099:.674-j*.111
  const q=t=>[top[0]-a*t,top[1]+.269*sin(t*PI*.81)+.128*t-.142*t*j,top[2]+.166*t+.015*j]
  const c=scarlet?(j===1?'e14267':'9d153b'):'fff0cf'
  const dark=scarlet?'560e30':'9d693e'
  const feather=(t,w)=>{
   let p=q(t)
   const notch=abs(cos(t*26.4+.431*w))
   const width=(.101-j*.009)*sin(PI*t)**.693*(.6+.379*pow(notch,.21))
   return add(p,[.093*w*sin(PI*t),w*width,.015*(1-abs(w))])
  }
  surface(9,42,(u,v)=>[feather(v,u*2-1),blend(dark,c,.681+.209*sin(v*38+3*u)+.171*u)],false)
  line(arc(t=>add(q(t*.94),[0,0,.021])),.009,scarlet?'ec7a71':gold,6)
 }
 local(top,[0,.086,-.148],()=>{
  if(scarlet){
   for(let i=0;i<9;i++){
    let a=i*2.39,r=.098-i*.008
    orb([sin(a)*r,cos(a)*r,.039+i*.007],[.071-i*.004,.052-i*.002,.044],i%2?'ee4743':'a81829',[0,0,-a+.586],11,7)
   }
   gem([0,0,.154],.029,reflect)
  }else{
   gem([0,0,.055],[.087,.097,.033],gold)
   gem([0,0,.072],[.053,.065,.031],'9b5ddd')
  }
 })
}

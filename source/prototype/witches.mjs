// Sculptures for 魔女夜宴. Boots to crown = 3.0, chin to crown = 1.0.
// Coordinates are in head lengths; hats, ears, tufts and other extras are outside the measure.
import {PI,TAU,sin,cos,abs,sqrt,min,max,pow,add,sub,mul,mix,blend,tint,rotate,
 begin,group,local,surface,lathe,orb,path,spline,rod,line,loop,panel,block,gem,star,write} from './shape.mjs'
const styles=[
 // hair, shadow, cloth, dark trim, accent, eyes, highlight, hairstyle
 ['e04643','871336','b7253c','480f2c','ffb730','fb4833','ff9780','bob'],
 ['ff9040','b22b17','e5402a','711434','ffcc32','ff9724','ffdc70','curl'],
 ['f48ab0','a23164','cf2851','4c1539','ffbc42','eb4691','ffd5db','pony'],
 ['ffd572','b4642a','b21f41','64132d','ff931a','65bf6e','fff1b6','twirl'],
 ['b7e3ff','698ccb','377cd4','153265','66efff','338bff','ffffff','braid'],
 ['e8eaff','878cc5','394895','181840','39e0e8','ffab25','ffffff','wave'],
 ['425ca5','16153c','3150a5','101835','6bbfff','578cff','87aaf1','bob'],
 ['3cc9cf','126888','368cbe','193867','65f7ff','0aa4ae','aefffa','braids'],
 ['577e36','193537','418153','0d3940','ffbc41','9bcd53','beda61','braid'],
 ['78dfb3','29787b','218558','093b38','9ff13b','29b771','d5ffba','curl'],
 ['b16d48','582438','589633','153f38','c8e945','84bd38','ffbf70','pony'],
 ['f3eb83','a99836','5a9239','285633','ff5839','8abf25','fffbbc','wave'],
 ['9b4dc2','501977','73309c','291134','e976ff','cd57ee','e89cff','curl'],
 ['41395d','151127','7032a7','241738','c974ff','c07afa','9484be','wave'],
 ['f9edff','b199c7','803997','311b46','fa62c1','fc5598','fffefe','bob'],
 ['a44295','501a68','8248ac','321643','fb96ff','b24fed','ee97d3','buns']
]
const black='261b37',ivory='fff3d9',white='fffffb',gold='f3bb4f',warm='ffdf84',darkGold='ad5c26'
const sides=[-1,1]
let id,school,role,hair,shade,cloth,ink,accent,eyes,shine,cut,skin,flush,blush,metal
const faceRows=[
 [2,.012,.01,0,.175],[2.02,.11,.12,0,.132],[2.055,.21,.249,0,.07],
 [2.115,.318,.343,0,.033],[2.192,.412,.397,0,.021],[2.28,.473,.438,0,.006],
 [2.4,.492,.452],[2.56,.491,.447],[2.7,.456,.415],[2.82,.38,.36],[2.92,.29,.26],[2.98,.133,.137],[3,.01,.01]
]
function faceZ(x,y){
 const k=max(1,faceRows.findIndex(p=>p[0]>=y))
 const a=faceRows[k-1],b=faceRows[k],t=(y-a[0])/(b[0]-a[0])
 let rx=a[1]+(b[1]-a[1])*t,rz=a[2]+(b[2]-a[2])*t,dz=(a[4]||0)*(1-t)+(b[4]||0)*t
 return dz+rz*sqrt(max(.001,1-(x/rx)**2))
}
function faceDot(x,y,w,h,z,c,tilt=0,n=32,m=5){
 surface(n,m,(u,r)=>{
  const t=u*TAU,px=x+sin(t)*w*r,py=y+cos(t)*h*r+(px-x)*tilt
  return [[px,py,faceZ(px,py)+z],typeof c==='function'?c(cos(t)*r,r):c]
 })
}
function faceStroke(pts,z,c){
 path(spline(pts,4).map(([x,y,r])=>[x,y,faceZ(x,y)+z,max(r,.0001)]),c,7)
}
function face(){
 lathe(faceRows,skin,64,(p,c,t,j,v)=>{
  let k=min(1,max(0,(2.2-p[1])*1.5)+max(0,p[1]-2.47)*.85)
  return [p,blend(c,flush,k)]
 })
 for(let s of sides){
  orb([s*.454,2.308,.027],[.093,.119,.081],flush,[0,0,s*-.25])
  orb([s*.48,2.31,.075],[.05,.067,.045],blush)
  let x=.209*s,y=2.332+(id%3)*.007
  if([0,2,6,10,12,14].includes(id))y+=.008
  const tilt=s*([0,2,6,10,12,14].includes(id)?.215:.06)
  const rim=blend(shade,black,.41)
  if([5,10,12,13].includes(id)&&s===1)faceDot(.321,2.213,.009,.009,.012,black,0,10)
  if([2,8,11].includes(id))for(let j=0;j<3;j++)faceDot(s*(.166+.046*j),2.186+.018*(j%2),.006,.006,.009,'c58752',0,9)
  if(id===15&&s===-1)star([-.324,2.209,faceZ(-.324,2.209)+.021],.027,'8d399e',4,[0,-.52,0])
  faceDot(x+.057*s,2.19,.097,.038,.003,(v,r)=>blend(blush,skin,pow(r,1.65)))
  for(let i=-1;i<=1;i++)faceStroke([[s*(.275+i*.026),2.19,.002],[s*(.26+i*.026),2.174,.0025]],.006,blend(blush,flush,.3))
  faceDot(x,y,.131,.118,.006,(v,r)=>blend('fffbf8','b799b8',max(0,v-.19)*.8),tilt)
  faceDot(x-.006*s,y,.095,.124,.010,rim,tilt*.35)
  faceDot(x-.006*s,y-.004,.087,.114,.013,(v,r)=>blend(blend(eyes,'ffefb2',max(0,-v-.13)*.8),rim,min(1,max(0,v+.21)*1.17)),tilt*.35)
  faceDot(x-.013*s,y+.018,.053,.071,.016,blend(rim,'100e26',.55))
  faceDot(x-.013*s,y+.049,.077,.045,.017,blend(rim,'130d25',.25))
  faceDot(x+.011*s,y-.072,.039,.012,.019,blend(eyes,'fff3b4',.77),.24*s,16)
  faceDot(x-.042,y+.05,.029,.034,.023,white,0,16)
  faceDot(x+.036,y-.034,.012,.013,.023,white,0,12)
  faceDot(x+.024,y+.074,.012,.01,.023,white,0,12)
  let stroke=(pts,col,d)=>faceStroke(pts.map(([a,b,r])=>[x+s*a,y+b+a*tilt*s,r]),d,col)
  stroke([[-.135,.006,.001],[-.101,.081,.009],[-.041,.114,.017],[.043,.114,.021],[.109,.077,.022],[.133,.021,.01],[.126,-.02,.001]],black,.025)
  stroke([[.068,.095,.016],[.118,.083,.018],[.173,.116,.001]],black,.023)
  stroke([[.107,.066,.012],[.142,.05,.008],[.163,.068,.001]],black,.023)
  stroke([[.071,-.102,.001],[.105,-.074,.006],[.126,-.04,.001]],rim,.016)
  let a=[0,6,12,14].includes(id)?.042:0
  faceStroke([[.088*s,y+.183-a,.004],[.146*s,y+.204-a*.5,.012],[.213*s,y+.222,.011],[.308*s,y+.209,.002]],.01,rim)
  // Earrings with a short gold chain and cut stone.
  orb([s*.486,2.236,.095],.035,gold,[],9,6)
  line([[s*.486,2.22,.095],[s*.493,2.15,.101]],.009,warm)
  gem([s*.493,2.111,.101],[.035,.057,.03],accent)
 }
 faceDot(0,2.21,.014,.009,.005,flush,0,14)
 const smirk=[1,2,3,7,9,11,14,15].includes(id)
 if(smirk){
  faceDot(0,2.139,.044,.025,.008,'a24652')
  faceDot(0,2.13,.03,.014,.012,'ff9399')
 }
 faceStroke([[-.058,2.155,.001],[-.032,2.142,.005],[.008,2.14,.005],[.039,2.15,.004],[.057,2.161,.001]],.017,'844050')
}
function lock(pts,bias=0,axis=[0,0,1]){
 const arr=spline(pts,4)
 path(arr,(a,i)=>{
  let t=i/(arr.length-1),v=max(0,cos(a))
  let k=.32+v*.64+.08*sin(a*4+bias)-.21*t+.06*sin(t*10+bias)
  let c=blend(shade,hair,min(1,max(0,k)))
  let streak=pow(max(0,cos(a-.34)),19)
  let edge=pow(max(0,cos(a+.72)),28)
  return blend(c,shine,min(.82,streak*(.16+pow(max(0,cos(t*8+bias-3)),9)*.52)+edge*.13))
 },12,axis)
}
function bangs(){
 // Wavy skull cap, lowest in the back. The fringe is swept into asymmetric individual locks.
 surface(48,16,(u,v)=>{
  let a=u*TAU,top=(id===14?2.7:2.63),l=.48+.51*cos(a)
  let y=(2.03+(top-2.03)*pow(max(0,l),2.6))
  const f=(y-2.515)/.536,lat=Math.asin(max(-.966,f))*(1-v)+v*PI/2
  let r=cos(lat)
  return [[sin(a)*.546*r,2.515+.536*sin(lat),cos(a)*.508*r-.025],blend(shade,hair,.37+.39*v+.072*cos(14*a))]
 })
 let k=[0,3,6,7,12,13,14].includes(id)?-1:1
 function fringe(pts,off=0){lock(pts.map(([x,y,z,w,d])=>[k*x,y,z,w,d]),off)}
 const full=[0,6,11,13,15].includes(id)
 if(full){
  for(let j=-2;j<=2;j++){
   let a=j*.146,b=abs(j),tip=2.48+.02*b+.045*((j+2)%2)
   fringe([[a*.6-.04,2.995,.17,.075,.042],[a*.96-.035,2.822,.364-.023*b,.129,.072],[a,2.645,.445-.021*b*b,.113,.069],[a+.006,tip+.043,.471-.02*b*b,.084,.041],[a+.051,tip,.447-.022*b*b,.003,.003]],j*.16)
  }
 }else{
  fringe([[-.063,2.972,.161,.08,.044],[.054,2.867,.31,.168,.07],[.106,2.714,.426,.169,.078],[.227,2.59,.424,.118,.054],[.392,2.495,.329,.003,.003]],.25)
  fringe([[.019,2.963,.185,.084,.046],[-.103,2.821,.355,.147,.075],[-.159,2.676,.433,.164,.073],[-.301,2.547,.391,.113,.056],[-.416,2.47,.299,.003,.003]],.5)
  fringe([[.008,2.914,.254,.043,.044],[-.054,2.774,.409,.108,.058],[-.023,2.63,.485,.104,.054],[-.051,2.505,.486,.054,.039],[-.121,2.423,.467,.003,.003]])
 }
 for(let s of sides){
  let bob=cut==='bob'
  lock([[s*.165,2.949,.113,.119,.056],[s*.342,2.819,.267,.161,.096],[s*.412,2.622,.278,.124,.103],[s*.424,2.394,.246,.061,.077],[s*.448,2.23,.236,.057,.053],[s*(bob?.515:.379),bob?2.105:2.022,.262,.004,.004]],.2*s,[s*.53,0,.846])
  lock([[s*.209,2.923,.02,.137,.064],[s*.459,2.734,.103,.178,.09],[s*.514,2.48,.125,.106,.088],[s*.522,2.26,.073,.058,.076],[s*.566,2.163,.12,.002,.003]],.27*s,[s*.9,0,.43])
  if(['wave','curl','twirl'].includes(cut)){
   let angle=s*(cut==='wave'?1:.7)
   lock([[s*.459,2.48,.129,.087,.059],[s*.496,2.28,.202,.098,.067],[s*.453,2.058,.293,.088,.072],[s*.362,1.88,.307,.104,.076],[s*.353,1.735,.401,.059,.056],[s*.474,1.74,.427,.023,.02],[s*.451,1.787,.439,.003,.003]],angle)
  }
 }
}
function braid(x,y,z,r,l,s){
 let g=y
 for(let i=0;i<7;i++) {
  let j=s*(i%2?1:-1),v=i/7
  let point=x+s*sin(v*PI)*.109
  orb([point+j*r*.22,g,z-(cut==='braid'?.206*v:0)],[r*.8*(1-.33*v),r*1.19*(1-.27*v),r*(1-.36*v)],q=>blend(shade,hair,.33+.44*abs(q[2])+.18*q[1]),[0,0,-j*.64],14,10)
  g-=l/7*(1-.29*v)
 }
 if(cut==='braid')z-=.20
 loop([x+s*.046,g+.03,z],r*.68,r*.73,.022,gold)
 gem([x+s*.046,g+.023,z+.093],[.047,.074,.033],accent)
 lock([[x+s*.046,g,z,.079,.062],[x+s*.031,g-.122,z-.015,.109,.089],[x-s*.064,g-.254,z+.037,.002,.001]])
}
function backHair(){
 const long=['curl','twirl','wave'].includes(cut)
 const count=(id===3||id===7)?0:long?13:11
 if(id===3){
  for(let i=0;i<9;i++){
   let t=(i-4)*.17,v=sin(t),x=.63*v,z=-cos(t)*.412
   lock([[x*.71,2.17,z+.07,.082,.085],[x,2.01,z,.128,.106],[x*1.17,1.79,z-.04,.113,.125],[x*1.19,1.55,z-.179,.139,.131],[x*1.43,1.276,z-.255,.129,.11],[x*1.21,1.144+.085*cos(i*2.8),z-.221,.001,.001]],t,[v,0,-cos(t)])
  }
 }
 for(let i=0;i<count;i++){
  const a=(i/(count-1)-.5)*PI*.955
  const s=sin(a),t=-cos(a),b=abs(s),j=(i%3-1),bump=long?.092:.006
  let end=long?.81+.15*b+.17*sin(4*i+id):cut==='bob'?1.961+.081*sin(3.7*i):2.07
  let pts=[[s*.18,2.98,t*.21,.082,.061],[s*.416,2.849,t*.418-.018,.126,.117],[s*.478,2.56,t*.461-.071,.136,.12],[s*.487,2.293,t*.452-.061,.129,.117]]
  if(long){
   pts.push([s*.451,2.04,t*.414-.108,.157,.124],[s*(.55+j*.054),1.72,t*.416-.185,.162,.127],[s*.5+.023*j,1.395,t*.471-.202,.151,.12],[s*.605,end+.15,t*.527-.253,.093,.085],[s*(.47+j*bump),end,t*.502-.234,.003,.003])
  }else pts.push([s*.467,2.145,t*.411-.041,.112,.098],[s*(.387+.095*j),end,t*.399-.08,.003,.003])
  lock(pts,i*.117,[s,0,t])
 }
 if(cut==='braid')braid(0,2.172,-.49,.217,1.42,1)
 if(cut==='braids')for(let s of sides)braid(.454*s,2.104,.096,.146,.89,s)
 if(cut==='pony'){
  orb([-.104,2.855,-.436],.176,ink)
  loop([-.14,2.875,-.471],.173,.172,.035,gold,[PI/2,0,0])
  for(let i=-2;i<=2;i++){
   let x=-.142+i*.08
   lock([[-.114,2.84,-.478,.089,.08],[x,2.98,-.68,.137,.12],[x-.16,2.792,-.86,.147,.15],[x-.33,2.403,-.834,.17,.128],[x-.424,2.043,-.642,.154,.127],[x-.56,1.869,-.523,.088,.059],[x-.678,1.987+i*.053,-.444,.002,.003]],i*.132,[0,0,-1])
  }
 }
 if(id===9||id===11||id===5||id===1||id===12||id===13){
  for(let s of sides){
   let x=s*.371,z=-.633
   if(id===9||id===11){
    for(let i=0;i<4;i++)blossom([x*.94+.05*sin(i),1.53+i*.117,z-.023+i*.009],i%2?.062:.049,i%2?ivory:warm,[0,PI-s*.43,0])
   }else{
    let trail=[]
    for(let i=0;i<13;i++){
     const t=i/12
     trail.push([s*.52*t,1.31+.579*t*t,-.843+.289*t*t])
    }
    line(trail,.009,gold,6)
    star([s*.267,1.436,-.777],.052,warm,4,[0,PI-s*.425,0])
   }
  }
  if(id!==9&&id!==11)badge([0,1.287,-.84],.067,accent,[0,PI,0])
 }
 if(cut==='buns')for(let s of sides){
  orb([s*.468,2.713,-.243],[.258,.28,.25],hair,[],18)
  for(let i=-2;i<=2;i++)loop([s*.468,2.713+i*.068,-.243],.26-i*i*.01,.251-i*i*.012,.033,blend(shade,hair,.66-.12*i),[.2,.13,s*.45],24)
  lock([[s*.492,2.66,-.222,.076,.065],[s*.637,2.349,-.255,.142,.095],[s*.518,2.024,-.216,.134,.093],[s*.665,1.678,-.248,.085,.066],[s*.52,1.533,-.253,.003,.003]])
 }
}
function blossom(p,r,c=ivory,rot=[]){
 local(p,rot,()=>{
  for(let i=0;i<6;i++){
   let a=i*PI/3
   orb([r*.6*sin(a),r*.6*cos(a),0],[r*.36,r*.52,r*.27],c,[0,0,-a],8,5)
  }
  orb([0,0,r*.24],r*.41,gold,[],10,7)
 })
}
function bow(p,r,c,rot=[]){
 local(p,rot,()=>{
  for(let s of sides){
   orb([s*r*.62,r*.1,0],[r*.68,r*.489,r*.3],c,[0,0,s*.28],12,7)
   orb([s*r*.83,r*.13,r*.115],[r*.34,r*.331,r*.25],tint(c,.73),[0,0,s*.27],10,7)
   path([[s*r*.15,-.03,0,r*.16,r*.11],[s*r*.43,-r*.55,0,r*.28,r*.131],[s*r*.62,-r*1.26,r*.17,r*.31,r*.117]],c)
  }
  orb([0,0,r*.14],[r*.39,r*.41,r*.35],tint(c,1.16))
  star([0,0,r*.54],r*.44,warm,4)
 })
}
function plume(p,r,c,rot=[]){
 local(p,rot,()=>{
  path([[0,0,0,.008,.006],[.1*r,.21*r,0,.119*r,.043*r],[.22*r,.51*r,0,.134*r,.051*r],[.34*r,.8*r,0,.087*r,.044*r],[.3*r,r,0,.001,.001]],c,9)
  line([[0,0,.01],[r*.13,r*.268,r*.052],[r*.314,r*.792,r*.024]],.01,warm)
 })
}
function badge(p,r,c=accent,rot=[]){
 local(p,rot,()=>{
  orb([0,0,0],[r,r*1.23,r*.5],darkGold,[],14)
  orb([0,0,.009],[r*.92,r*1.18,r*.54],warm,[],14)
  gem([0,0,r*.51],[r*.715,r*.99,r*.584],c)
 })
}
function cap(){
 if(role===1){
  local([0,2.939,-.046],[-.122,.02,id===1?-.109:.105],()=>{
   let under=tint(cloth,.68)
   let change=([x,y,z],c,t,j)=>{
    let r=Math.hypot(x,z)
    return [[x,y+pow(r,2.4)*(.074*sin(t*3+1.31)+.025*cos(t*5)+.019*cos(t)),z],c]
   }
   lathe([[-.027,.36,.356,0,0,under],[-.073,.68,.635,0,0,tint(ink,1.51)],[-.085,.824,.774,0,0,cloth],[-.077,.888,.858,0,0,gold],[-.051,.91,.866,0,0,warm],[-.028,.886,.84,0,0,cloth],[-.012,.756,.72,0,0,cloth],[.019,.533,.51,0,0,cloth],[.048,.449,.43,0,0,ink]],cloth,64,change)
   lathe([[.001,.569,.574],[.14,.46,.455],[.293,.37,.35,.032,-.011],[.415,.316,.248,.012,-.046],[.519,.235,.198,-.065,-.062],[.616,.172,.141,-.206,-.057],[.681,.123,.126,-.352,-.074],[.687,.083,.083,-.477,-.083],[.641,.022,.022,-.663,-.091],[.619,.003,.003,-.686,-.084]],cloth,36,([x,y,z],c,t,j)=>[[x,y,z],blend(ink,cloth,.62+.14*cos(t*5+j*.57)+.112*sin(j))])
   lathe([[.035,.563,.57,0,0,gold],[.052,.552,.555],[.075,.537,.535,0,0,ink],[.193,.439,.435,0,0,ink],[.21,.43,.41,0,0,warm]],gold,48)
   for(let j=-4;j<5;j++){
    let a=j*.372
    star([sin(a)*.52,.12,cos(a)*.516],j%2?.045:.029,warm,4,[0,a,0])
   }
   local([-.686,.621,-.084],[0,0,-.087],()=>{
    line([[0,0,0],[0,-.173,0]],.012,gold)
    gem([0,-.224,0],[.059,.11,.061],accent)
   })
   if(id===9){
    for(let i=0;i<5;i++){const a=-1.14+i*.326;blossom([.466*sin(a),.144+(i%2)*.071,.454*cos(a)],i%2?.102:.083,i%2?ivory:'ffcc39',[0,a,0])}
   }else{
    const x=id===5?.171:-.16
    bow([x,.149,.474],.152,ink,[0,x,.12])
    badge([x,.17,.561],.124)
    for(let s of sides){
     line([[x,.116,.486],[x+s*.206,.006,.515],[x+s*.417,.026,.4]],.009,warm,6,4)
     star([x+s*.235,-.032,.53],.036,gold)
    }
    if(id===1)path([[-.145,.179,.587,.066],[-.164,.325,.568,.085],[-.108,.402,.561,.051],[-.114,.496,.546,0]],'ff9721',10)
    if(id===13)for(let s of sides) {
     local([s*.392,.21,0],[0,s*.04,s*-.13],()=>{
      let p=[[0,0,.02],[s*.19,.187,0],[s*.436,.229,0],[s*.375,.046,0],[s*.316,.12,.051],[s*.202,-.024,.077],[s*.116,.064,.078]]
      panel([p[0],p[1],p[2],p[4],p[6]],ink)
      panel([p[4],p[2],p[3]],'a05bcb')
      panel([p[1],p[4],p[5],p[6]],'a05bcb')
      line(p.slice(0,4),.014,black)
     })
    }
   }
  })
 } else if(id===3||id===7){
  let hood=id===3?cloth:ivory
  surface(48,18,(u,v)=>{
   let a=u*TAU,b=(.502+v*.498)*PI
   let x=.656*sin(a)*pow(sin(b),.79),y=2.477+.688*cos(a)*pow(sin(b),.86),z=.236+1.03*cos(b)
   return [[x,y,z],blend(hood,id===3?ink:'b7c6ed',min(1,.52*v+.13*cos(a*8)*v))]
  })
  loop([0,2.465,.238],.652,.688,.032,gold,[PI/2,0,0],52)
  loop([0,2.465,.258],.631,.668,.022,ink,[PI/2,0,0],52)
  for(let i=-5;i<=5;i++)star([.651*sin(i*.23),2.47+.686*cos(i*.23),.276],.028,i%2?warm:accent)
  bow([-.55,2.174,.319],.112,cloth)
  badge([-.55,2.181,.381],.063)
 } else if(id===11){
  local([0,2.745,-.043],[-.19,.07,.117],()=>{
   lathe([[-.074,.402,.385],[-.055,.732,.666],[.003,.814,.787],[.078,.765,.742],[.18,.617,.596],[.312,.487,.472],[.403,.274,.267],[.423,.002,.002]],'d52c29',48,(p,c,t,j)=>[p,j<3?ivory:c])
   for(let i=0;i<10;i++){
    let a=TAU*i/10
    orb([.678*sin(a),.149,.649*cos(a)],[.082,.055,.048],ivory,[-.87,a,0])
    if(!(i%2))orb([.49*sin(a+.341),.328,.474*cos(a+.341)],[.093,.061,.06],ivory,[-1,a+.341,0])
   }
   for(let i=0;i<4;i++)blossom([-.488+.093*i,.061+i*.042,.55+.026*i],.071,ivory)
  })
 }else if(id===0||id===2||id===10||id===15){
  let dir=id===0?-1:1,col=id===10?cloth:ink
  local([dir*.251,2.964,.115],[-.18,dir*.24,-dir*.355],()=>{
   if(id===15){
    lathe([[-.031,.01],[-.022,.292],[.032,.287],[.043,.186],[.304,.209],[.317,.004]],black)
    loop([0,.093,0],.19,.19,.031,accent)
    orb([0,.142,.185],[.102,.1,.054],white)
    block([0,.064,.204],[.102,.047,.045],white)
    for(let s of sides)orb([s*.04,.137,.237],.026,black)
   }else{
    let r=id===0?.43:id===10?.526:.272
    lathe([[-.02,.071,.068],[.023,r*.858,r*.8],[.088,r,r*.958],[.135,r*.914,r*.9],[.193,r*.672,r*.69],[.225,.018,.022]],col,32)
    loop([0,.052,0],r*.921,r*.878,.017,gold)
    for(let i=0;i<3;i++)plume([0,.12,r*.748],.402-i*.049,id===10||!i?ivory:cloth,[.04,dir*.64,dir*(i*.28-.195)])
    bow([0,.069,r*.835],.116,cloth)
    badge([0,.125,r*.9],.073)
   }
  })
 }else if(id===14){
  for(let s of sides){
   path([[s*.364,2.68,0,.205,.161],[s*.413,2.876,-.032,.133,.124],[s*.526,3.213,-.016,.008,.012]],black)
   path([[s*.374,2.825,.114,.1,.039],[s*.434,2.898,.091,.071,.039],[s*.509,3.133,.002,.003,.003]],'f493ad')
  }
  bow([-.443,2.755,.373],.151,cloth,[0,0,.278])
  badge([-.443,2.753,.43],.064)
 }else{
  loop([0,2.704,0],.576,.548,.022,gold,[.023,0,0])
  for(let i=-3;i<=3;i++){
   let a=i*.258
   gem([.576*sin(a),2.73-.022*cos(a),.549*cos(a)],[.048,i%2?.058:.093,.044],i%2?gold:metal)
  }
  badge([0,2.702,.55],.091)
  for(let s of sides){
   if(id===8){
    line([[s*.322,2.716,.127],[s*.49,2.889,.204],[s*.614,3.157,.162],[s*.574,3.379,.059]],.041,'8e5329',8,3)
    line([[s*.589,3.099,.16],[s*.772,3.198,.081],[s*.811,3.336,.022]],.029,'996639',8,3)
    line([[s*.606,3.144,.153],[s*.48,3.209,.133],[s*.46,3.267,.099]],.024,'81522b',8,3)
    for(let i=0;i<4;i++)blossom([s*(.45+.061*i),2.794+i*.059,.221],.071,i%2?ivory:'cbe862')
   }else if(id===12){
    path([[s*.393,2.674,.034,.172],[s*.565,2.818,.042,.143],[s*.604,2.98,.092,.132],[s*.547,3.112,.165,.092],[s*.419,3.175,.23,.015]],ink,13)
    for(let i=0;i<3;i++)loop([s*(.553+.023*i),2.81+.064*i,.04+.02*i],.145,.155,.017,i?cloth:gold,[.231,0,-s*.41],20)
   }else{
    for(let i=0;i<4;i++)plume([s*.414,2.744,.337],(id===4?.451:.338)-i*.04,id===4?'f1f8ff':cloth,[0,s*.413,-s*(.24+i*.4)])
    star([s*.451,2.722,.367],.104,warm)
   }
  }
 }
}
function leg(s){
 group(s>0?'LegL':'LegR',[.146*s,1.202,0],'Body')
 let x=.165*s,armor=role===0,shoe=id===4?metal:ink
 let sock=id===3||id===7||id===11?ivory:blend(ink,'232237',.45)
 local([x,0,0],[0,s*.137,0],()=>{
  lathe([[.078,.063,.133],[.19,.086,.092],[.361,.089,.086],[.6,.101,.105],[.704,.098,.092],[.92,.113,.113],[1.136,.124,.124],[1.293,.113,.111]],sock,18)
  orb([0,.124,.065],[.119,.123,.198],shoe,[.024,0,0],16)
  orb([0,.051,.067],[.128,.047,.205],black,[0,0,0],16)
  loop([0,.067,.064],.121,.191,.013,metal)
  let h=role===3?.333:armor?.63:.502
  lathe([[.078,.112,.128],[.208,.106,.119],[.28,.098,.096],[h*.87,.112,.112],[h,.128,.121]],shoe,16)
  loop([0,h,0],.122,.12,.022,metal)
  loop([0,.217,0],.109,.117,.016,cloth)
  if(armor){
   gem([0,.434,.102],[.099,.219,.043],metal)
   gem([0,.603,.099],[.122,.144,.056],cloth)
   star([0,.593,.161],.062,warm)
  }else{
   for(let i=0;i<2;i++){
    line([[-.051,.204+i*.034,.111],[.044,.246+i*.034,.107]],.009,gold)
    line([[.051,.204+i*.034,.111],[-.044,.246+i*.034,.107]],.009,gold)
   }
   star([s*.094,h-.067,.069],.052,warm,4,[0,.72*s,.15])
  }
  loop([0,.82,0],.11,.108,.019,cloth)
  loop([0,.852,0],.114,.111,.012,metal)
 })
}
function mantle(){
 // Three independent layers of trim, a short traveling cape and an embroidered over-skirt.
 group('Cape',[0,1.845,-.19],'Body')
 let len=role===2?.741:role===3?1.12:1.32
 const hem=1.88-len
 surface(40,12,(u,v)=>{
  const a=(u-.5)*2.476,d=1-v,flute=.035*cos(u*10*PI)
  const y=1.876-d*(len+(u-.5)**2*.186+.074*sin(10*PI*u))
  let x=sin(a)*(.262+(.395+flute)*pow(d,.65)),z=-cos(a)*(.156+(.245+flute)*d)-.028-.272*d
  return [[x,y,z],!!(u<.03||u>.97)?gold:blend(ink,cloth,.46+.19*cos(u*10*PI)+.22*d)]
 },false,true)
 let pts=[]
 for(let i=0;i<=60;i++){
  let u=i/60,a=(u-.5)*2.476,f=.035*cos(u*10*PI)
  pts.push([sin(a)*(.657+f),hem-(u-.5)**2*.186-.074*sin(10*PI*u),-cos(a)*(.401+f)-.30])
 }
 line(pts,.013,metal,6)
 const lace=pts.map(([x,y,z])=>[x*.978,y+.057,z+.022])
 line(lace,.008,warm,6)
 for(let i=1;i<6;i++){
  let u=i/6,a=(u-.5)*2.476,d=.72,f=.035*cos(u*10*PI)
  let z=-cos(a)*(.156+(.245+f)*d)-.028-.272*d
  let x=sin(a)*(.262+(.395+f)*pow(d,.65))
  let y=1.876-d*(len+(u-.5)**2*.186+.074*sin(10*PI*u))
  star([x*1.02,y,z-.033],i===3?.083:.038,metal,4,[-.37,PI-a,0])
 }
}
function dress(){
 group('Body',[0,1.22,0])
 // Neck, puffed blouse and corset.
 orb([0,1.976,0],[.142,.183,.128],skin)
 const knight=role===0,mage=role===1,medic=role===3,hunt=role===2
 let light=medic||id===4||id===9?ivory:tint(cloth,1.16)
 let brocade=knight?metal:ink
 lathe([[1.103,.252,.168],[1.264,.271,.199],[1.406,.224,.178],[1.504,.237,.188],[1.647,.297,.211],[1.743,.312,.21],[1.826,.292,.173],[1.89,.146,.139],[1.94,.12,.119]],light,28,([x,y,z],c,t,i)=>[[x,y,z],blend(c,ink,.13+.074*cos(12*t))])
 lathe([[1.27,.278,.203,0,0,metal],[1.317,.26,.203],[1.432,.236,.19],[1.54,.254,.205],[1.614,.282,.213,0,0,gold]],ink,24)
 for(let s of sides){
  line([[.158*s,1.629,.186],[.128*s,1.478,.169],[.15*s,1.265,.173]],.013,metal,6,3)
  for(let i=0;i<3;i++){
   let y=1.345+.078*i
   line([[s*.061,y,.2],[-s*.061,y+.069,.211]],.008,warm,6)
   orb([s*.069,y,.197],.017,gold,[],7,5)
  }
  line([[.264*s,1.81,.091],[.166*s,1.764,.186],[0,1.628,.229]],.022,metal)
  if(knight){
   gem([s*.182,1.715,.157],[.128,.136,.063],metal,[0,.265*s,0])
   gem([s*.182,1.724,.19],[.089,.094,.048],cloth,[0,.265*s,0])
  }
 }
 loop([0,1.303,0],.268,.201,.034,'613636')
 badge([0,1.298,.216],.069)
 // Cloak collar, cameo and ribbon tails.
 lathe([[1.723,.373,.229,0,0,metal],[1.749,.377,.232],[1.842,.31,.207],[1.917,.216,.179],[1.977,.188,.178]],hunt?cloth:ink,28,([x,y,z],c,a,i)=>[[x,y+.064*(1-cos(a)),z],c])
 bow([0,1.816,.218],.123,hunt?ink:cloth)
 badge([0,1.8,.289],.075)
 if(id===14){
  // Long flowing scarf with twin tails.
  for(let s of sides)path([[s*.153,1.913,-.136,.086,.031],[s*.278,1.831,-.353,.13,.042],
  [s*.531,1.603,-.446,.111,.037],[s*.7,1.409,-.477,.129,.025],[s*.768,1.47,-.557,.021,.01]],cloth,8)
 }
 let end=hunt?.922:knight?.816:medic?.654:.72
 let width=hunt?.391:knight?.468:medic?.558:.519
 // Layered bell skirt. Two flounced petticoats with a scalloped edge and an open overdress.
 const trim=id===12||id===13||id===14?'c3a3e6':ivory
 function dressLayer(top,bottom,radius,c,col2,freq,open=0,accented=false){
  const ht=top-bottom
  const rows=[[bottom-.012,radius*.942,radius*.744,0,0,tint(col2,.69)],[bottom,radius,radius*.78,0,0,col2],[bottom+.036,radius*1.004,radius*.787,0,0,col2],[bottom+.054,radius*.977,radius*.769],[bottom+ht*.28,radius*.913,radius*.736],[bottom+ht*.54,radius*.758,radius*.619],[top,.269,.205]]
  lathe(rows,c,72,([x,y,z],color,a,i,v)=>{
   let t=(y-bottom)/ht,fold=cos(a*freq),sm=.036*(1-t)
   let h=(accented?.045:.012)*(1-t)*cos(a*3)+sm*fold*.2
   return [[x*(1+sm*fold),y+h,z*(1+sm*fold)],tint(color,.902+.115*fold+.04*cos(a*3))]
  },[open,TAU-open])
 }
 dressLayer(1.263,end-.049,width*.901,trim,trim,18)
 dressLayer(1.312,end+.029,width,medic?ivory:cloth,medic?metal:trim,16)
 dressLayer(1.307,end+.125,width*1.053,knight?ink:cloth,metal,12,medic?.735:knight?.514:hunt?.34:.462,true)
 for(let s of sides){
  line([[s*.128,1.318,.199],[s*width*.389,(end+1.4)*.5,width*.654],[s*width*.544,end+.128,width*.694]],.014,gold,7,4)
  star([s*width*.578,end+.14,width*.719],.059,warm,4,[0,s*.48,0])
 }
 if(knight||medic){
  let apron=medic?ivory:cloth
  surface(12,7,(u,v)=>{
   let d=1-v,a=(u-.5)*(medic?1.34:.79),r=.29+(width-.222)*pow(d,.726)
   return [[r*sin(a),1.317-d*(1.293-end+.095*cos(a*2)),(r*.794+.017)*cos(a)],(u<.084||u>.916||v<.067)?gold:apron]
  },false)
  const ay=end+.225,ad=(1.317-ay)/(1.388-end)
  const az=(.29+(width-.222)*pow(ad,.726))*.794+.024
  star([0,ay,az],.092,medic?cloth:metal,medic?6:4,[-.344,0,0])
  if(medic){
   for(let x of [-.127,.127])star([x,ay+.016,az-.012],.031,metal,4,[-.35,x*2,0])
   if(id===11)blossom([0,ay,az+.024],.056,'f04930',[-.328,0,0])
  }
 }
 if(hunt||mage){
  block([-.317,1.226,.217],[.226,.188,.111],'743d23',[0,-.49,.167])
  block([-.322,1.262,.263],[.24,.106,.037],'a5673e',[0,-.51,.167])
  gem([-.34,1.245,.291],.043,gold)
 }
}
function arms(s){
 const x=s*.286,r=s>0?'ArmL':'ArmR'
 group(r,[x,1.773,0],'Body')
 const hold=s===1||id===14,knight=role===0
 const p=[x,1.779,0],el=[s*.422,1.496,.049],hand=[s*(hold?.558:.484),hold?1.442:1.197,hold?.302:.158]
 const glove=role===3?skin:ink
 path([[...p,.104],[...el,.089],[...hand,.07]],role===3?ivory:cloth,12)
 orb(el,.094,cloth)
 if(knight){
  orb([s*.339,1.736,0],[.169,.149,.194],metal,[0,0,-s*.317])
  orb([s*.341,1.774,0],[.155,.129,.181],cloth,[0,0,-s*.317])
  star([s*.403,1.766,.161],.067,warm,4,[0,s*.47,0])
  path([[...el,.107],[...mix(el,hand,.74),.094],[...mix(el,hand,.823),.099]],metal,12)
 }else{
  if(role!==2){
   orb([s*.338,1.704,0],[.144,.171,.154],role===3?ivory:cloth,[0,0,s*.34])
   loop([s*.381,1.614,.02],.118,.127,.022,metal,[0,0,s*.382])
  }
  let c0=mix(el,hand,.69)
  let c1=mix(el,hand,.811)
  let w=role===2?.088:.169
  path([[...el,.092],[...c0,w],[...c1,w*1.05]],role===2?ink:cloth,14)
  path([[...c0,w+.004],[...c1,w*1.083]],metal,14)
  path([[...c1,w],[...mix(el,hand,.933),w*.917]],role===2?cloth:ivory,14)
 }
 orb(hand,[.089,.097,.081],glove)
 orb(add(hand,[-s*.045,.038,.054]),.045,glove,[],9,6)
 return hand
}
function weapon(p,s){
 group(s===1?'Focus':'Blade',p,s===1?'ArmL':'ArmR')
 if(role===0&&s===1){
  local([p[0]-.063,p[1]-.119,p[2]+.101],[.083,.26,-.096],()=>{
   const shape=id===4?.001:id===8?.226:id===12?.279:.075
   lathe([[-.574,.001,.001],[-.376,.231,.066],[-.167,.355,.085],[.201,.405,.092],[.332,.332,.076],[.452,shape,.051],[.524,.011,.008]],metal,16)
   let shape2=[[0,-.513,.056],[.28,-.25,.083],[.357,.104,.082],[.32,.313,.071],[0,.462,.033],[-.32,.313,.071],[-.357,.104,.082],[-.28,-.25,.083]]
   for(let i=0;i<8;i++){
    const a=shape2[i],b=shape2[(i+1)%8]
    panel([a,b,[0,0,.149]],i%2?cloth:ink)
    rod(a,b,.028,metal)
    if(id===12)path([[...a,.031],[...mul(a,1.33),0]],warm,7)
   }
   if(id===0){
    star([0,.004,.155],.291,gold,9,[],.713)
    orb([0,.006,.174],[.132,.162,.081],warm)
    for(let i of sides){
     orb([.121*i,.115,.166],.061,warm)
     orb([.058*i,.043,.248],[.033,.018,.013],ink,[0,0,i*.41],9,6)
    }
    gem([0,-.047,.251],[.039,.028,.02],darkGold)
   }else if(id===8){
    for(let i of sides)for(let j=0;j<3;j++)orb([i*(.132-.016*j),j*.15-.183,.156],[.055,.168,.022],warm,[0,0,-i*.716])
    rod([0,-.313,.177],[0,.32,.177],.021,metal)
   }else {
    star([0,.013,.135],.342,metal,id===4?6:4,[],.41)
    gem([0,.019,.215],[.116,.222,.097],accent)
   }
  })
 }else if(s===-1||id===14){
  local(p,[-.27,0,s*.421],()=>{
   rod([0,.17,0],[0,-.1,0],.047,ink)
   orb([0,.178,0],.064,gold)
   rod([-.219,-.106,0],[.219,-.106,0],.043,gold)
   badge([0,-.116,.041],.059)
   let end=id===14?-.67:-.968
   path([[0,-.113,0,.12,.051],[0,-.264,0,.102,.046],[0,end+.2,0,.082,.036],[0,end,0,0,0]],id===14?accent:'d2ebff',4)
   line([[0,-.17,.053],[0,end+.257,.049]],.009,warm)
  })
 }else if(id===1){
  orb([.628,1.717,.378],.186,'ff8e18')
  local([.636,1.689,.382],[],()=>{
   for(let i=0;i<6;i++){
    let x=sin(i*TAU/6)*.138,z=cos(i*TAU/6)*.138
    path([[x*.62,-.125,z*.62,.047],[x,-.009,z,.09],[x*.941,.137,z*.958,.063],[x-.078,.26+i%3*.054,z,.001]],i%2?'ffda39':'ff5d16',9)
   }
  })
 }else if(id===5||id===9){
  local(p,[.054,0,-.14],()=>{
   rod([0,-1.258,0],[0,.69,0],.041,id===5?gold:'8b4c2e',12)
   rod([0,-1.17,0],[0,.413,0],.043,ink)
   for(let y of [-1.17,-1.11,-.191,.179,.383,.496,.612])loop([0,y,0],.052,.052,.016,warm)
   gem([0,-1.259,0],[.048,.147,.048],accent)
   gem([0,.514,0],[.074,.123,.085],accent)
   if(id===5){
    let arc=[]
    for(let i=0;i<=24;i++){
     let a=-.66+4.493*i/24
     arc.push([.258*cos(a),.861-.258*sin(a),0,.004+.06*sin(i/24*PI)])
    }
    path(arc,metal,12)
    star([0,.912,.02],.188,warm,8,[0,0,.128],.416)
    gem([0,.912,.062],[.072,.104,.065],accent)
    for(let i of sides){
     line([[i*.202,.669,0],[i*.201,.502,0]],.011,gold)
     gem([i*.201,.458,0],[.047,.092,.053],accent)
    }
   }else{
    loop([0,.823,0],.209,.239,.046,'84472e',[PI/2,0,0])
    gem([0,.849,0],[.115,.186,.138],accent)
    for(let i=-2;i<=2;i++){
     let a=i*.61
     orb([.216*sin(a),.831+.232*cos(a),0],[.044,.118,.055],cloth,[0,0,-a+.176])
    }
    blossom([.169,.995,.051],.099)
   }
  })
 }else if(id===13){
  local([.67,1.807,.438],[.84,.32,-.193],()=>{
   for(let j of sides){
    block([j*.172,0,0],[.332,.423,.091],ivory,[0,j*.186,0])
    block([j*.182,0,.054],[.359,.456,.027],ink,[0,j*.189,0])
    star([j*.172,0,.089],.171,gold,4)
    gem([j*.182,0,.105],[.046,.096,.05],accent)
   }
   rod([0,-.243,.092],[0,.241,.092],.035,gold)
  })
 }else if(role===2){
  local(add(p,[.028,-.063,.046]),[.11,.332,id===6?1.23:-.163],()=>{
   let h=id===6?.428:.712,w=id===6?.14:.216
   let v=[[0,0,0],[.057,h*.31,0],[0,h*.593,0],[-w,h*.882,0],[-w*.82,h,0]]
   for(let i of sides){
    let pts=v.map(([x,y,z])=>[x,i*y,z])
    line(pts,.038,id===6?'cbe8ff':metal,9,5)
    rod(pts.at(-1),[-w*.632,0,0],.008,ivory,6)
    gem(pts[2],[.075,.174,.053],cloth,[0,0,i*.52])
    star(pts[4],.075,warm)
   }
   rod([-.327,0,0],[.454,0,0],.023,ink)
   gem([.461,0,0],[.06,.149,.061],accent,[0,0,PI/2])
   if(id===6)block([.036,0,0],[.728,.097,.095],ink)
  })
 }else if(id===7){
  local(p,[],()=>{
   loop([0,-.106,0],.111,.141,.017,gold,[PI/2,0,0])
   lathe([[-.712,.016],[-.601,.173],[-.558,.18],[-.288,.176],[-.253,.224],[-.232,.191],[-.146,.054]],gold,6,(q,c,a,j)=>[q,j===2||j===3?accent:c])
   for(let i=0;i<6;i++){
    let a=TAU*i/6
    rod([sin(a)*.175,-.56,cos(a)*.175],[sin(a)*.175,-.272,cos(a)*.175],.021,gold)
   }
   star([.078,-.417,.151],.117,white,4,[0,.51,0])
   gem([0,-.709,0],[.058,.113,.052],accent)
  })
 }else{
  local(add(p,[.079,-.19,.032]),[.02,.035,.196],()=>{
   let potion=['ff9921','49c8ff','93e816','dd81ff'][school]
   orb([0,-.083,0],[.183,.185,.182],q=>blend(potion,'fffcf1',pow(max(0,q[1]),3)),[],20,13)
   rod([0,.034,0],[0,.187,0],.063,ivory)
   loop([0,.087,0],.091,.082,.027,gold)
   loop([0,.145,0],.079,.079,.018,gold)
   rod([0,.148,0],[0,.219,0],.06,'ad602e')
   orb([-.072,-.002,.151],[.024,.049,.011],white,[0,-.164,-.532])
   star([.056,-.127,.171],.061,ivory)
   if(id===15)for(let i of sides)orb([i*.069,-.054,.164],[.023,.036,.016],ink)
  })
 }
}
function witch(index){
 id=index;school=id>>2;role=id%4
 ;[hair,shade,cloth,ink,accent,eyes,shine,cut]=styles[id]
 skin=id===12?'ce8462':'ffdfc8';flush=id===12?'a04a44':'ffad9c';blush=id===12?'c5474c':'fc8385'
 metal=[4,6,7].includes(id)?'deeaff':gold
 begin()
 dress()
 mantle()
 for(let s of sides)leg(s)
 group('Head',[0,2.012,0],'Body')
 face()
 bangs()
 group('Tresses',[0,2.4,-.19],'Head')
 backHair()
 group('Headdress',[0,2.73,0],'Head')
 cap()
 for(let s of sides){
  let hand=arms(s)
  if(s===1||role===0||id===14)weapon(hand,s)
 }
 write('game/models/witch_'+String(id).padStart(2,'0')+'.glb')
}
let ids=process.argv.slice(2).map(Number)
for(let i of ids.length?ids:styles.keys())witch(i)

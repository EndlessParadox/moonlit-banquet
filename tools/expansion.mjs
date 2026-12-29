import {PI,TAU,sin,cos,tint,blend,local,orb,path,line,gem,star,loop,lathe,rod,panel,add} from './shape.mjs'
// Grip / rig pattern, facial proportions, hair, lowlight, outfit, trim, jewel, iris, highlight, hairstyle.
export const patterns=[
  [14,2,"d62934","50132f","b5152e","321329","ff8b30","ff9f38","ff9475","pony"], // 茜拉
  [14,5,"c3c8ff","564585","4b68be","20244e","9bfcff","4eb4ff","fffafd","braids"], // 朔音
  [8,11,"ffaf64","862d35","669552","274330","ffd694","a3d241","ffe4a1","buns"], // 刺梨
  [2,13,"392a61","1b1228","633061","170e30","ff7ea7","c784fc","a577ce","wave"], // 维拉
  [4,7,"5be6cf","15728d","087887","12395c","ffb7ab","ff8299","d6fff0","twirl"], // 澜珂
  [9,1,"ff958d","912653","279da2","28365f","8ff1ff","18cdc2","ffe3b5","braid"], // 珊雅
  [6,3,"affdfe","2899b0","16a8ac","084656","ffd874","2cd59b","fffffd","buns"], // 沫沫
  [7,9,"fbe9c1","a99192","388b9b","25446a","ffbece","2eafb6","fffef9","wave"], // 汐歌
  [14,6,"122b4e","0a172e","158794","12274b","4ae6e2","00ddeb","4aa7b9","pony"], // 鲛月
  [12,12,"f1bd81","9d573c","a85822","482b47","47dfdc","ffaf32","ffebc7","braids"], // 图兰
  [5,4,"402956","181135","d98438","422247","ffde6e","f99226","b277b8","curl"], // 弥砂
  [10,8,"ba522f","58232f","d58332","482834","58ebd0","50c9ae","ffc16d","braid"], // 塔娅
  [3,15,"5f2b32","2d1324","d46131","63293a","ffe98c","95d278","ca6745","twirl"], // 枣蜜
  [14,10,"f5d1ed","b16a9e","674269","291d47","ffbb39","ed589a","fff4fa","bob"] // 莎莉
]
const gild='edb955',ivory='fff4ce',pearl='e5fbff'
const sides=[-1,1]
function looplet(p,r,c,rx=0){loop(p,r,r,.012,c,[PI/2,0,rx],30)}
function lantern(center,r,col){
 local(center,[],()=>{
  gem([0,0,0],[r,r*1.47,r],col)
  for(let s of sides){
   loop([0,s*r*.78,0],r*.69,r*.69,r*.12,gild)
   orb([0,s*r*1.38,0],r*.23,ivory)
  }
 })
}
function wing(p,s,r,base,tip,n=5){
 local(p,[0,.18*s,s*.15],()=>{
  for(let j=0;j<n;j++){
   let a=.36+j*.32,k=r*(1-j/(n*1.5))
   local([.024*s*j,0,-.028*j],[.11,0,-s*a],()=>{
    path([[0,0,0,.038,.04],[0,k*.46,0,k*.181,.055],[k*.12*s,k*.79,0,k*.088,.026],[k*.21*s,k,0,.001,.001]],blend(base,tip,j/n),12)
    line([[0,0,.028],[0,k*.46,.057],[k*.184*s,k*.91,.021]],.008,ivory,6)
   })
  }
  lantern([0,.012,.04],.056,tip)
 })
}
function shell(p,r,c,shade,s){
 local(p,[-.39,s*.29,-s*.69],()=>{
  for(let j=-4;j<=4;j++){
   let a=j*.278,t=1-Math.abs(j)*.061
   orb([r*.47*sin(a)*t,r*.47*cos(a)*t,0],[r*.156,r*.53*t,r*.151],j%2?c:shade,[0,0,-a],12,7)
   orb([r*.956*sin(a)*t,r*.956*cos(a)*t,.007],.014,gild,[],8)
  }
  orb([0,0,.036],r*.237,pearl)
 })
}
function veil(col,inner,r=1){
 local([0,2.985,-.094],[-.04,.1,.04],()=>{
  lathe([[-.058,.633*r,.577],[.012,.779*r,.68],[.038,.777*r,.677],[.078,.523,.479],[.241,.413,.345],[.403,.267,.219,-.029],[.577,.151,.164,-.112],[.663,.082,.083,-.281],[.61,.003,.003,-.436]],col,42)
  loop([0,.032,0],.784*r,.672,.02,gild,[],48)
  loop([0,.15,0],.489,.424,.057,inner,[],42)
  loop([0,.207,0],.463,.373,.012,ivory,[],42)
  star([.037,.152,.458],.119,gild,6)
  lantern([-.436,.562,.017],.054,inner)
 })
}
function solar(p,r,c,n){
 local(p,[],()=>{
  looplet([0,0,0],r,gild)
  looplet([0,0,.02],r*.81,c)
  for(let i=0;i<n;i++){
   let a=i*TAU/n
   gem([r*sin(a),r*cos(a),.01],[.035,i%2?.081:.135,.036],i%2?gild:c,[0,0,-a])
  }
  star([0,0,0],r*.739,ivory,4)
  gem([0,0,.03],[r*.22,r*.356,.054],c)
 })
}
export function crest(i,cloth,dark,jewel,metal,atelier){
 if(i===21||i===26||i===28)veil(i===21?cloth:dark,jewel,i===26?1.19:.96)
 if(i===16||i===19||i===27){
  local([-.196,2.965,.101],[-.27,-.11,.215],()=>{
   lathe([[-.064,.23,.237],[.021,.486,.453],[.134,.52,.48],[.255,.341,.356],[.291,.038,.03]],dark,38)
   loop([0,.068,0],.503,.479,.021,gild,[],38)
   loop([0,.017,0],.469,.448,.048,cloth,[],38)
  })
  wing([-.503,2.92,.38],-1,i===19?.583:.476,i===16?'ff4829':dark,jewel,i===19?7:4)
 }else if(i!==21&&i!==26&&i!==28)atelier.circlet()
 for(let s of sides){
  let x=.531*s
  if(i===17){
   looplet([.554*s,2.76,.207],.167,metal)
   looplet([.554*s,2.76,.212],.124,jewel)
   star([.554*s,2.76,.236],.103,ivory)
   wing([.479*s,2.856,.142],s,.48,pearl,jewel,3)
  }
  if(i===18){
   for(let k=0;k<4;k++){
    let a=s*(.7-.39*k)
    orb([x+.083*sin(a),2.85+.211*cos(a),.112-.067*k],[.088,.248-.02*k,.067],k%2?'428353':'88b550',[0,0,-a])
   }
   for(let j=0;j<3;j++)orb([x+.093*s*(j-1),2.842+.093*(j%2),.218],.086,j%2?'ff9836':'db3b40')
  }
  if(i===20||i===23)shell([x,i===20?2.783:2.804,.252],i===20?.404:.29,i===20?'ffc4b0':'c0eeee',pearl,s)
  if(i===21){
   let root=[s*.549,3.013,.227]
   for(let q=0;q<3;q++){
    let end=add(root,[s*(.066+.094*q),.338-.077*q,.013])
    let fork=add(root,[s*.079,.127,0])
    path([[...root,.044],[...fork,.047],[...end,.024]],'ff8776',9)
    orb(end,.046,'ffce9c')
   }
  }
  if(i===22){
   for(let j=0;j<5;j++){
    let p=[x+s*.086*sin(j*2.4),2.769+.077*j,.184+.061*cos(j*2)]
    orb(p,.087-j*.008,j%2?'96fded':pearl)
    orb(add(p,[.01,.025,.065]),.015,ivory)
   }
   star([x,2.837,.291],.138,jewel,5,[0,0,s*.187],.47)
  }
  if(i===24){
   wing([x,2.582,.121],s,.557,cloth,jewel,5)
   path([[s*.309,2.839,-.045,.083],[s*.426,3.147,-.147,.123],[s*.632,3.371,-.223,.002]],dark,10)
   orb([s*.473,3.193,-.153],[.098,.043,.101],metal,[0,0,-s*.64])
  }
  if(i===25){
   solar([x,2.737,.228],.181,jewel,8)
   wing([x,2.898,.116],s,.426,metal,ivory,4)
  }
  if(i===26){
   let chain=Array.from({length:19},(_,k)=>[s*(.12+.042*k),3.012-.224*sin(k*PI/18),.612-.011*k])
   line(chain,.009,gild,5)
   for(let k=1;k<=17;k+=4)star(chain[k],k===9?.091:.051,ivory,4)
  }
  if(i===27||i===28){
   for(let j=0;j<3;j++){
    let p=[x+s*.056*j,2.766+.086*j,.233-j*.045]
    gem(p,[.045,.106,.041],j===1?jewel:metal,[0,0,-s*.64])
   }
  }
  if(i===29){
   let p=[s*.514,2.812,.226]
   for(let j=0;j<7;j++){
    let a=j*TAU/7
    gem(add(p,[.1*sin(a),.1*cos(a),0]),[.046,.099,.042],j%2?dark:cloth,[0,0,-a])
   }
   lantern(add(p,[0,0,.06]),.061,jewel)
  }
  if(i!==18&&i!==22){
   const len=.23+.07*((i+s)%4)
   line([[s*.612,2.759,.217],[s*.641,2.641,.205],[s*.64,2.753-len,.211]],.009,gild,5)
   lantern([s*.64,2.738-len,.221],.042,jewel)
  }
 }
 if(i===23||i===25||i===29){
  solar([0,3.009,-.371],i===23?.39:.453,i===23?pearl:gild,i===29?14:10)
 }
}
// Two crescent-edge chakrams with a suspended hourglass in each hub.
export function ringBlade(s,ink,jewel){
 rod([0,.182,0],[0,-.262,0],.043,ink,12)
 for(let j=0;j<8;j++)loop([0,.119-.042*j,0],.049,.049,.008,gild,[],14)
 const c=[0,-.425,0]
 looplet(c,.244,gild)
 looplet(c,.177,'ffac4d')
 for(let n=0;n<36;n++){
  const on=(j,r,z)=>[r*sin(TAU*j/36),-.425+r*cos(TAU*j/36),z]
  for(let d of sides){
   const pts=[on(n,.177,.031*d),on(n+1,.177,.031*d),on(n+1,.266,0),on(n,.266,0)]
   panel(d<0?pts.reverse():pts,n%6===0?'eda34b':n%3===0?'ffffdf':'ffdb93')
  }
  if(n%6===0){
   const a=n*TAU/36
   gem(on(n,.245,0),[.043,.094,.043],n%12===0?gild:jewel,[0,0,-a])
  }
 }
 for(let d of sides){
  rod([-.114,-.425+.118*d,.013],[.114,-.425+.118*d,.013],.016,gild)
  path([[-.091,-.425+.118*d,.01,.013],[.077,-.425-.118*d,.01,.014]],gild,7)
  gem([0,-.425+.064*d,.02],[.059,.066,.031],jewel)
 }
}
export function berryShield(ink,accent){
 for(const s of sides){
  const pts=[[0,-.347,.18],[.143*s,-.17,.165],[.244*s,.009,.135],[.196*s,.213,.142],[.087*s,.293,.127]]
  line(pts,.023,gild,9,4)
  for(let j=1;j<4;j++)orb(pts[j],[.048,.096,.029],j===1?'85c642':'aed957',[0,0,-s*(.85-j*.315)])
  for(let j=0;j<4;j++)gem([s*(.22+.055*sin(j*.917)),-.154+.138*j,.086],[.032,.115,.04],gild,[0,0,-s*1.14])
 }
 for(let k=0;k<7;k++){
  const a=k*TAU/7
  orb([.096*sin(a),.063+.096*cos(a),.179],[.063,.072,.053],k%2?'db2138':'ff6733')
 }
 star([0,.065,.253],.122,gild,6)
 gem([0,.065,.281],[.038,.068,.029],accent)
}
export function weaponCharm(i,hand,s,jewel,cloth){
 if(i===29)return
 if([16,17,24].includes(i)){
  local(hand,[0,0,.42*s],()=>{
   if(i===17){
    looplet([0,.124,.037],.145,gild)
    star([0,.141,.059],.085,jewel,4)
   }else{
    for(let j=0;j<3;j++)gem([s*(.085+j*.023),.109+j*.045,.035],[.037,.084,.039],j===1?jewel:gild,[0,0,-s*.90])
   }
   line([[0,-.123,0],[s*.106,-.205,.05],[s*.158,-.296,.007]],.014,cloth)
   lantern([s*.158,-.314,.01],.039,jewel)
  })
 }else if(s===1){
  if(i===20)shell(add(hand,[-.046,-.12,.43]),.267,pearl,'ffb7a5',0)
  if(i===25)solar(add(hand,[-.018,-.121,.441]),.21,jewel,10)
  if(i===21||i===26)for(let d of sides)wing(add(hand,[.137*d,.683,-.18]),d,.296,cloth,jewel,3)
  if(i===19||i===27)wing(add(hand,[.075,.293,-.028]),1,.292,cloth,jewel,3)
 }
}

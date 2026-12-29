// Hand-keyed, sampled at 30 fps. Each pose is in model space. IK is evaluated
// offline so engines, DCC packages and the archive all play the same motions.
import {zero,I,add,sub,mul,dot,mix,abs,hypot,min,max,sin,cos,PI,TAU,sqrt,ramp,sat,smooth,
 qmul,qrot,inv,euler,nlerp,solve,curve} from './solvers.mjs'
export const clips=[
 ['Idle',96,null,1],['Run',20,null,1],['Attack',24,9],['Cast',42,18],
 ['Hit',15,4],['Defeat',36,17],['Victory',60,27],['Entry',30,12]
]
function controls(actor,clip,t){
 const {id,school,role,archer,crossbow}=actor
 const knight=role===0,mage=role===1,med=role===3,cat=id===14,staff=id===5||id===9
 const c={body:[0,-.006,0],hip:[0,0,0],chest:[0,0,0],head:[0,0,0],hair:[0,0,0],
  hat:[0,0,0],cape:[0,0,0],L:[0,0,0],R:[0,0,0],l:[0,0,0],r:[0,0,0],
  footL:[0,0,0],footR:[0,0,0],shoeL:[0,0,0],shoeR:[0,0,0],
  float:0,draw:0,fingers:0,bowAim:0,bowTilt:0,bowRoll:0,pinch:0,flight:0,vanish:0,
  helper:0,twirl:0,curl:0,flare:0}
 const layer=(k,values)=>{
  if(abs(k)<1e-9)return
  for(const [key,v] of Object.entries(values)){
   if(!(key in c))throw Error(key)
   if(typeof v==='number')c[key]+=v*k
   else c[key]=add(c[key],mul(v,k))
  }
 }
 const ease=(a,b)=>ramp(a,b,t),pulse=(a,b,d)=>ease(a,b)*(1-ease(b,d))
 const H=(...keys)=>curve(t,keys)
 const f=t*TAU,s=sin(f),v=cos(f),g=sin(f-.92)
 const attitude=[1,-1,-1,1,1,1,-1,-1,1,-1,1,1,-1,1,-1,-1][id]
 const pep=[1,1.25,1.12,1.19,.81,.89,.99,.91,.74,.96,1.23,1.26,.91,.84,1.29,1.15][id]
 if(clip==='Idle'){
  const look=pulse(.153,.326,.705),blink=sin(2*f-.31)
  layer(1,{body:[s*.038*pep,-.017+v*.018,.007*g],hip:[0,1.8*s,1.4*g],
   chest:[1.79*g,3.3*s,-1.65*s],head:[1.78*v+.87*blink,-s*2.34,attitude*g*2.2],
   hair:[2*v,2*g,-2.14*s],hat:[1.58*g,0,-1.1*s],cape:[1.7+1.6*g,2*v,1.5*s],
   L:[.026*v,.047*s+.026,.028*g],R:[-.034*s,.042*g+.014,.045*v],
   l:[2.34*v,4.33*g,-3.0*s],r:[-4.5*g,2*s,3.2*v],curl:3*sin(f+.43),flare:1.5+1.5*v})
  layer(look,{head:[-3.6,attitude*10.4,attitude*3.4],chest:[-.8,attitude*3.2,0]})
  if(mage||med)layer(look,{L:[-.032,.066,.032],l:[-3,-4,staff?2:9],twirl:id===1?81:0})
  if(cat)layer(blink,{head:[1.9,0,-1.85],R:[-.016,.026,0]})
 }else if(clip==='Run'){
  // Heel strike, loading, toe off, swing. The two contacts are half a cycle apart.
  const u=cos(2*f),fast=cat||archer,arm=fast?.31:.245
  layer(1,{body:[.046*s,-.050+.048*u,.025*v],hip:[2,-14*v,3.5*s],
   chest:[fast?20:14,13*v,-4.6*s],head:[fast?5:2,3*v,2.8*s],
   hair:[13+5*cos(2*f-1.25),-6*g,3.4*s],hat:[-6+4.5*sin(2*f),0,3*g],
   cape:[15+3.5*sin(2*f-.6),-4*v,5*g],curl:5*g,flare:4+s*2})
  for(const d of [1,-1]){
   const a=d===1?'L':'R',p=(t+(d>0?0:.5))%1
   const up=curve(p,[[0,.01],[.07,0],[.32,0],[.43,.096],[.635,.304],[.843,.179],[1,.01]])
   const z=curve(p,[[0,.34],[.09,.228],[.36,-.269],[.493,-.406],[.646,-.365],[.854,.203],[.969,.346],[1,.34]])
   const pitch=curve(p,[[0,-5],[.075,0],[.325,0],[.529,45],[.676,56],[.828,23],[.96,-5],[1,-5]])
   c['foot'+a]=[d*(.023*s-.029),up+.005,z+(d>0?.039:-.077)]
   c['shoe'+a]=[pitch,2*d,0]
   const w=-d*v,k=abs(w)
   c[a]=[d*(.064+.052*k),.087+.126*k+.045*w,.114+w*arm]
   c[a.toLowerCase()]=[-w*31,6*d*s,7*d]
  }
  if(knight||cat)layer(1,{R:[-.114,.101,-.138],r:[34,-21,-15]})
  if(knight)layer(1,{L:[.019,.042,.086],l:[-5,2,-8]})
  if(cat)layer(1,{L:[.078,.11,-.156],l:[26,21,12]})
  if(staff){c.l=[-7-v*6,8,-6+1.9*v];c.L=[.014,.103+.071*u,.042-.116*v]}
  if(archer){c.l=[3*v,-9,9*v+5];c.L=[.032,.048+.053*u,.046-.154*v]}
  if(med||id===1||id===13){c.l=[-9*v,3,6*g];c.L=[-.038,.051+.067*u,.057-.124*v]}
 }else if(clip==='Hit'){
  const k=pulse(0,.267,.81),back=pulse(.19,.48,1)
  layer(k,{body:[-.062,-.094,-.156],hip:[-7,-8,5],chest:[-24,14,7],head:[-18,-11,10],
    L:[.119,.148,-.108],R:[-.159,.12,-.154],l:[19,6,8],r:[18,11,-10],hair:[-7,6,1],cape:[-4,2,0]})
  layer(back,{body:[.039,-.066,.035],chest:[13,-8,-4],head:[14,1,-6],hair:[12,0,0],
    hat:[12,2,-7],L:[.014,.014,.114],R:[-.012,.023,.126],cape:[9,0,-1]})
 }else if(clip==='Defeat'){
  const stun=pulse(0,.154,.448),drop=ease(.128,.475),bow=ease(.26,.784)
  layer(stun,{chest:[-22,-12,-6],head:[-21,5,6],R:[-.125,.137,-.11],L:[.124,.138,0],
   r:[-32,-3,-21],l:[11,0,11],body:[-.021,-.053,-.11],hair:[-12,0,0]})
  layer(drop,{body:[.064,-.46,-.162],hip:[8,15,-7],chest:[26,22,-12],
   footL:[.063,.192,-.394],shoeL:[56,17,-4],footR:[-.069,.025,.191],
   R:[-.174,.067,.218],L:[.102,staff?.123:.075,.161],l:[staff?84:cat?-55:archer?38:12,15,5],r:[-62,6,-23],
   cape:[-13,1,0],flare:18})
  layer(bow,{chest:[13,-9,3],head:[46,-14,-12],hair:[-19,6,9],hat:[8,0,-4],L:[-.104,-.069,.183],
   R:[.073,-.093,.128],r:[-7,-14,4],cape:[1,-6,4]})
  layer(pulse(.332,.479,.666),{body:[0,-.086,.023],head:[11,6,0],hair:[17,7,6],hat:[12,0,0]})
 }else if(clip==='Entry'||clip==='Victory'){
  const win=clip==='Victory'
  const crouch=win?pulse(0,.124,.294):0,land=win?pulse(.403,.534,.74):pulse(.232,.402,.716)
  const jump=win?pulse(.175,.319,.498):1-ease(.04,.35)
  const salute=win?pulse(.195,.421,.955):pulse(.17,.594,1)
  layer(crouch+land,{body:[0,-.183,.093],hip:[9,-3,0],chest:[20,-11,1],head:[9,4,3],
   L:[.096,.052,-.051],R:[-.089,.034,-.079],l:[staff?-14:18,0,-3],r:[21,13,-7],hair:[9,2,3],cape:[9,0,0]})
  layer(jump,{body:[.037,0,0],float:(win?.237:.293)*pep,hip:[-4,11,-8],chest:[-8,15,-4],head:[-8,-7,5],
   footL:[.073,.083,-.136],footR:[-.105,.183,-.282],shoeL:[21,6,0],shoeR:[39,0,0],hat:[-5,6,-7],
   cape:[8,-7,-2],hair:[-6,-9,6],flare:9,L:[.187,.103,.064],R:[-.124,.212,-.108],l:[-8,-14,-12],r:[-23,-7,-19]})
  layer(salute,{body:[.053,-.042,.009],hip:[0,10,-4],chest:[-6,16,-8],head:[-5,-9,-8*attitude],
   cape:[2.9,-4,5],hair:[7,3,-4],curl:-4,hat:[3,-6,2],R:[-.009,.198,.186],r:[-32,-9,15]})
  if(knight||cat){
   layer(salute,{R:[-.228,win?.72:.356,.012],r:[win?-143:-101,-37,-12],
     L:[.078,.091,.132],l:cat?[-94,34,4]:[-5,9,3]})
  }else{
   layer(salute,{L:[.038,win?.438:.176,.059],l:[staff?6:-15,5,staff?-11:12],
    R:[-.221,win?.464:.164,.033],r:[-72,3,-18],twirl:id===1?142:0})
  }
  if(win)layer(pulse(.531,.684,.881),{head:[4,-7,8*attitude],chest:[3,-6,0],r:[0,17,14],R:[.052,-.087,.041]})
 }else attack(actor,clip,t,c,layer,ease,pulse,H)
 // The guard stance makes each prop readable in silhouette. The same offsets
 // taper into the first and last keys of a strike, without changing its aim.
 const posed=clip==='Idle'?1:clip==='Entry'?ease(.662,1):clip==='Victory'?(1.-ease(.01,.21))+ease(.813,1):
   clip==='Attack'||clip==='Cast'||clip==='Hit'?(1.-ease(0,.182))+ease(.764,1):clip==='Defeat'?1-ease(0,.156):0
 if(posed){
  if(knight){
   const high=[.164,.189,.116,.191][school]
   layer(posed,{chest:[2.2,6.5,1.6],R:[-.127,high,-.016],r:[-7,-10,-17-school*3],
    L:[.138,.014,.022],l:[-10,2,2],hip:[0,3.99,0],head:[0,-3,-1.5]})
  }else if(cat){
   layer(posed,{chest:[7,-12,1.5],R:[-.137,.149,-.116],r:[16,6,-19],
    L:[.143,.178,.029],l:[-24,3,18],head:[0,5,4]})
  }else if(crossbow){
   layer(posed,{chest:[3,-8,1.7],L:[.078,.08,.081],l:[-13,-21,5],head:[0,4,3]})
  }else if(archer){
   layer(posed,{chest:[2,-8,1.9],L:[.166,.03,.032],l:[-6,-26,-11],R:[-.086,.128,.036],r:[0,13,-8]})
  }else if(med){
   layer(posed,{L:[.145,.055,-.081],l:[-4,10,6],R:[-.107,.091,.075],r:[-11,23,-8],chest:[1,-7,1],head:[2,4,4*attitude]})
  }else if(id===1){
   layer(posed,{L:[.176,.132,.009],l:[-2,-4,9],chest:[.5,-7,2],head:[-2,3,-1],R:[-.175,.06,.061],r:[-23,6,4]})
  }else if(id===13){
   layer(posed,{L:[.132,.07,-.053],l:[-14,-12,1],R:[-.088,.164,.129],r:[-16,22,10],head:[3,6,2]})
  }else{
   layer(posed,{L:[.111,.062,.011],l:[-3,7,-8],R:[-.124,.107,.075],r:[-16,-6,-8]})
  }
 }
 if(clip==='Idle'){
  const attend=pulse(.214,.351,.65),settle=pulse(.51,.696,.878)
  if(id===13)layer(attend,{head:[13,21,1.3],chest:[6,15,-4],L:[-.243,.046,.157],R:[.38,.257,.269],l:[-21,7,8],r:[-54,-41,19]})
  else if(med)layer(attend,{head:[8,22,4*attitude],chest:[0,7,-4],L:[-.191,.208,.034],l:[-8,-8,12*sin(3*f)],R:[.063,.014,.049]})
  else if(knight)layer(attend,{chest:[3,-8,3],head:[-1,10,0],R:[-.056,.127,.141],r:[-12,-4,-7],L:[-.01,.128,.092],l:[-11,-6,2]})
  else if(cat)layer(attend,{chest:[-3,14,-5],head:[-6,16,-8],R:[-.052,.221,.191],r:[-41,4,-12],L:[.046,.144,-.045],l:[31,-7,-11]})
  else if(archer)layer(attend,{head:[6,11,4],chest:[-6,8,-4],L:[-.08,.136,.045],l:[-5,7,5]})
  else if(id===1)layer(attend,{chest:[2,9,-5],head:[-9,18,3],L:[-.028,.181,.066],l:[-11,4,2]})
  else layer(attend,{R:[-.101,.263,.192],r:[-26,-16,-11],l:[0,0,-3],head:[-3,6,3]})
  layer(settle,{chest:[-1,3,-1],head:[2,-3,1],hair:[-1,5,2],cape:[3,2,0],flare:2.4})
 }
 return c
}
function attack(actor,clip,t,c,layer,ease,pulse,H){
 const {id,school,role,archer,crossbow}=actor
 const cast=clip==='Cast',beat=cast?18/42:9/24
 const take=pulse(0,beat*.57,beat+.016),hit=pulse(beat*.61,beat,.896),
  recoil=pulse(beat,beat+.119,.911),back=pulse(beat+.113,.738,1)
 const shift=cast?1.28:1
 layer(take,{body:[.043,-.111*shift,-.102],hip:[-4,-16,5],chest:[-8,-22,8],
  head:[4,8,4],hat:[4,0,-1],hair:[-4,8,5],cape:[-3,6,0]})
 layer(hit,{body:[-.046,-.069,.151*shift],hip:[7,15,-5],chest:[13,27,-7],
  head:[-1,1,-5],hair:[6,1,5],hat:[-4,6,0],cape:[8,-7,2],flare:6})
 layer(recoil,{body:[.013,-.049,.019],chest:[-6,3,5],head:[-6,4,1],hair:[6,-9,0],hat:[6,-5,-5],cape:[4,-7,-4],curl:5})
 layer(back,{body:[.007,-.023,-.021],head:[5,-5,3],cape:[0,3,-2],hat:[-3,0,4],hair:[-7,4,5]})
 if(!role){
  if(!cast){
   // A leading step, backhand wind-up and a downhill diagonal cut.
   const swing=H([0,0],[.17,.89],[.235,1],[.346,.29],[.476,0])
   const lead=pulse(.112,.357,.866)
   layer(lead,{footR:[-.142,.009,.295],hip:[2,4,-2],chest:[5,8,2],head:[2,6,1]})
   layer(pulse(.012,.165,.311)+pulse(.596,.733,.887),{footR:[0,.109,0],shoeR:[-14,0,0]})
   layer(swing,{R:[-.176,.732,-.005],r:[-125,-39,-24],
    L:[-.107,.088,.255],l:[3,-16,-5]})
   layer(hit,{R:[.563,.457,.473],r:[-74,33+school*7,13],L:[.217,.144,-.095],l:[0,39,9]})
   layer(recoil,{R:[.144,-.145,-.013],r:[-5,43,1],L:[.033,-.107,-.126]})
   layer(back,{R:[.069,.008,.095],r:[-18,9,-7]})
  }else{
   const plant=pulse(.092,.381,.933),lift=pulse(.09,.254,.532)
   layer(take,{chest:[-5,44,-11],hip:[0,25,0],head:[0,-18,0],L:[.19,.258,-.174],
    R:[-.193,.232,.067],l:[-15,16,19],r:[-65,-35,-16]})
   layer(plant,{footL:[.082,0,.267],footR:[-.094,0,-.104],body:[.052,-.078,-.022]})
   layer(lift,{footL:[.037,.226,.094],shoeL:[14,5,0]})
   layer(hit,{chest:[-9,-57,10],hip:[-3,-35,3],head:[2,-14,5],body:[.021,-.037,.093],
    L:[-.325,.221,.517],l:[-11,-27,4],R:[-.331,.312,.019],r:[-33,-29,-36]})
   layer(recoil,{L:[.046,.026,.027],l:[5,17,-4],R:[-.062,-.048,-.167],r:[-27,3,-2]})
   layer(back,{L:[-.176,.074,.061],l:[0,-12,0],footL:[0,.092,0]})
   if(id===4)layer(plant,{R:[0,.237,.117],r:[-68,-3,-9],l:[0,0,9]})
   if(id===8)layer(plant,{R:[.135,-.112,.125],r:[-17,17,-9],head:[8,0,0]})
   if(id===12)layer(lift,{R:[-.024,.433,-.211],r:[-92,-13,-21],chest:[-10,12,7]})
  }
 }else if(archer){
  const multiple=cast&&id===2,peak=pulse(.009,beat-.049,multiple?.94:.861)
  const hold=ease(.005,.269)*(1-ease(multiple?.78:.573,.959))
  // Neutralize the sword twist. Left shoulder faces the target during the draw.
  layer(take,{chest:[8,16,-6],hip:[4,11,-3],head:[-6,-4,-3],body:[-.024,.049,.042]})
  layer(hit,{chest:[-12,-26,6],hip:[-7,-14,6],head:[-1,-2,5],body:[.038,.022,-.132*shift]})
  layer(hold,{chest:[4,-37,3],hip:[1,-19,-2],head:[1,6,2],hat:[-4,3,0],
    footL:[.026,.009,.203],footR:[-.112,0,-.113],bowAim:1,bowTilt:cast?(id===10?-13:-4):1,
    bowRoll:crossbow?86:(cast&&id===10?24:-7),curl:-4})
  layer(peak,{body:[.034,-.037,.03],cape:[2,12,1],hair:[2,4,5],L:[-.493,.304,.46],R:[.424,.39,.192],r:[-59,15,5]})
  layer(recoil,{body:[-.037,.015,-.112],head:[-5,0,-3],chest:[-8,8,0],R:[-.184,.03,-.198]})
  layer(hold-peak,{L:[-.419,.315,.385],R:[.251,.369,-.024],r:[-45,0,-4]})
  layer(pulse(0,.186,.304)+pulse(.661,.815,1),{footL:[0,.085,0],shoeL:[-14,0,0]})
  const shots=multiple?[beat,25/42,32/42]:[beat]
  const interval=multiple?.166:.39
  for(let i=0;i<shots.length;i++){
   const p=shots[i],first=i===0,last=i===shots.length-1
   const draw=ease(first?.105:p-.105,p-.036)*(1-ease(p-.019,p+.015))
   const snap=pulse(p-.019,p+.049,p+(last?.241:.109))
   c.draw+=draw*(crossbow?.245:cast?.544:.46)
   c.pinch+=ease(first?.079:p-.11,p-.052)*(1-ease(p+.009,p+(last?.147:.081)))
   // The fingers continue backwards after release. Following the string
   // forward for a single frame makes the elbow snap straight.
   c.fingers+=ease(first?.105:p-.105,p-.036)*(1-ease(p+.046,p+(last?.165:.094)))*(cast?.544:.46)
   c.flight+=pulse(p-.016,p+.048,p+.109)*.547
   c.vanish+=ease(p+.033,p+.062)*(1-ease(p+(last?.218:.065),p+(last?.318:.096)))
   layer(snap,{L:[-.017,.033,-.078],R:[-.281,.082,-.218],chest:[-3,3,-2],bowTilt:-5})
  }
  if(crossbow)c.pinch=hold
  else if(multiple){c.pinch=hold;c.fingers=H([0,0],[.142,.047],[.38,.544],[.44,.566],[.514,.313],[.575,.54],[.61,.558],[.67,.326],[.742,.544],[.854,.56],[1,0])}
  if(cast&&id===10)layer(peak,{float:.138,footL:[0,.052,0],footR:[-.046,.124,-.186],shoeR:[30,0,0]})
 }else if(id===14){
  // Inverse grips, low pounce and two crossing cuts.
  const second=pulse(beat+.031,beat+.193,.879)
  layer(take,{body:[0,-.131,-.037],chest:[26,-6,4],head:[-6,0,8],
    R:[-.139,.621,-.043],r:[-114,-56,-31],L:[.187,.508,-.091],l:[-83,45,35]})
  layer(hit,{body:[-.042,-.087,.174],footR:[-.114,.011,.451],footL:[.106,.126,-.106],shoeL:[34,12,0],
    chest:[12,12,-7],R:[.696,.346,.365],r:[-72,67,14],L:[.241,.67,-.112],l:[-81,59,42]})
  layer(second,{hip:[-4,-23,7],chest:[-3,-49,18],head:[3,-12,13],L:[-.765,.127,.611],
    l:[-48,-89,-6],R:[-.648,.16,-.301],r:[-26,-69,-15],footL:[.096,.042,.318]})
  if(cast){
   layer(pulse(.14,.343,.566),{float:.253,shoeR:[-12,0,0],footL:[0,.108,-.153],chest:[-8,-6,12],cape:[12,-18,1]})
   layer(back,{L:[-.108,.282,.117],R:[-.17,.28,.134],l:[-34,57,-9],r:[-37,-45,13]})
  }
 }else magic(actor,cast,t,c,layer,ease,pulse,H,take,hit,recoil,back)
}
function magic({id,role,school},cast,t,c,layer,ease,pulse,H,take,hit,recoil,back){
 const staff=id===5||id===9,book=id===13,fire=id===1,lamp=id===7,med=role===3
 const gather=pulse(.012,cast?.314:.209,cast?.638:.53)
 const lift=cast?pulse(.094,.397,.821):pulse(.047,.318,.726)
 const point=cast?pulse(.273,.507,.845):pulse(.16,.385,.767)
 // Palm strike for alchemists, spell focus sweeps for casters.
 layer(take,{L:[.034,.198,-.173],l:[-12,26,-16],R:[.214,.32,.158],r:[-88,17,32],
   footL:[.026,.079,.018],shoeL:[12,2,-5]})
 layer(hit,{chest:[-9,-40,9],hip:[-4,-24,6],head:[-2,-6,0],footL:[.077,.006,.243],
   footR:[-.046,.022,-.067],L:[-.082,.093,.163],R:[-.071,.155,.039],r:[-29,4,-22]})
 layer(back,{footL:[.048,.068,.095],L:[.035,.066,.07],R:[.051,.05,.021],l:[11,6,-6]})
 if(staff){
  layer(gather,{L:[.012,cast?.427:.097,.105],l:[-11,-12,-23],R:[.116,.109,.101]})
  layer(point,{L:[-.216,-.036,.28],l:[cast?53:72,-19,6],R:[-.177,.253,.293],r:[-66,9,7]})
  layer(recoil,{l:[9,8,6],L:[-.044,-.061,.024],R:[-.031,-.138,-.032]})
  if(id===5&&cast){
   // Suspend, raise the lunar focus, send the other hand forward.
   layer(lift,{float:.286,footL:[.013,.031,-.066],footR:[-.06,.147,-.198],shoeL:[9,0,0],shoeR:[27,-7,-4],
     chest:[-14,4,-6],head:[-14,11,4],hat:[-4,9,0],cape:[6,13,3],hair:[16,0,-7],
     L:[.142,.234,.037],R:[.131,.197,.064],l:[-36,17,5],r:[-36,0,-14],flare:6})
   layer(pulse(.434,.623,.876),{head:[17,-14,-6],chest:[18,2,2],L:[-.119,-.084,0],l:[34,-17,-8]})
  }else if(cast){
   layer(gather,{head:[-11,17,6],chest:[-6,9,0],L:[.09,.111,.008]})
   layer(point,{body:[0,-.19,.113],chest:[12,-13,8],L:[.014,-.181,.203],l:[8,-12,0],R:[.03,-.126,-.021]})
  }
 }else if(fire||book){
  layer(gather,{L:[-.162,.057,.206],l:[-14,-35,8],R:[.127,.187,.045],r:[-34,1,0],twirl:fire?138:0})
  layer(point,{L:[-.176,.177,.204],l:[4,22,6],R:[-.083,.232,.461],r:[-74,-27,31]})
  layer(recoil,{R:[.14,-.072,.021],r:[10,11,17],L:[.031,-.092,-.121],twirl:fire?154:0})
  if(book){
   layer(gather,{head:[15,14,-6],L:[.042,-.108,.069],l:[8,16,-6]})
   layer(point,{L:[.071,-.103,-.118],l:[12,-23,1],R:[.065,.19,.013]})
  }
  if(cast){
   layer(lift,{float:fire?.176:.229,footR:[-.08,.122,-.186],shoeR:[27,3,-4],L:[.035,fire?.345:.137,.04],
    head:[-13,9,2],chest:[-11,21,2],hair:[14,6,2],flare:5})
   layer(point,{R:[.215,.038,.088],L:[.029,.086,.046],l:[4,-19,-6],head:[12,-6,-3]})
  }
 }else if(med){
  layer(take,{chest:[0,12,-6],L:[-.126,-.073,.037],l:[11,-14,18]})
  layer(hit,{chest:[-3,27,-8],head:[3,-6,-3]})
  layer(point,{L:[.09,.015,-.146],l:[12,9,14],R:[.154,.417,.444],r:[-72,30,-3]})
  layer(recoil,{R:[-.137,-.141,-.026],l:[-21,4,-11]})
  if(cast){
   layer(gather,{L:[-.192,.007,.117],l:[8,-9,15],head:[9,13,-6],R:[.191,.096,.038]})
   layer(lift,{head:[-18,12,5],chest:[-11,-19,6],L:[-.095,lamp?.571:.454,.032],l:[-15,6,-14],
    R:[-.154,.161,-.154],r:[-18,-35,-17],hat:[6,3,2],hair:[8,10,-6],cape:[6,6,0],flare:5})
   if(lamp)layer(lift,{float:.146,shoeR:[22,0,0],footR:[-.047,.114,-.105],l:[-5,0,-3]})
   if(id===11)layer(pulse(.267,.404,.603),{float:.228,footR:[-.077,.178,-.19],footL:[.078,.085,-.044],
    shoeR:[28,-8,0],R:[-.114,.107,-.014],hat:[-13,0,8]})
   if(id===15)layer(point,{chest:[8,14,-12],head:[12,-22,-9],L:[-.167,-.158,.176],l:[-27,-28,11]})
  }
 }
}
export function pose(actor,clip,t){
 const {id,role,hands,B,bow,crossbow}=actor,c=controls(actor,clip,t)
 const out={},p={},q={}
 // Author absolute directions, store rotations relative to the parent.
 function set(key,angle=I,world=false,travel=null){
  const b=B[key],par=b.parent,base=q[par]||I
  const r=world?qmul(inv(base),angle):angle,l=travel||b.local
  out[key]={r,t:l};q[key]=qmul(base,r);p[key]=add(p[par]||zero,qrot(base,l))
 }
 const hip=euler(c.hip),chest=euler(c.chest),head=euler(c.head)
 // Keep the support foot on its mark. Lower the pelvis if its projected reach
 // would force either knee to hyperextend. Add a shared offset during jumps.
 const targets={}
 for(const a of Object.values(hands)){
  const {hip:h,knee:k,ankle:u,f}=a
  const l=hypot(...sub(h,k))+hypot(...sub(k,u))-.00053
  const v=add(u,c['foot'+f])
  const diff=sub(add(B.Hips.p,qrot(hip,sub(h,B.Hips.p))),v)
  const height=sqrt(max(.006,l*l-(diff[0]+c.body[0])**2-(diff[2]+c.body[2])**2))
  c.body[1]=min(c.body[1],height-diff[1])
  targets[f]=add(v,[0,c.float,0])
 }
 c.body[1]+=c.float
 set('Rig')
 set('Hips',hip,true,add(B.Hips.p,c.body))
 set('Spine',nlerp(hip,chest,.55),true)
 set('Chest',chest,true)
 set('Neck',head,true)
 set('HairRoot',euler(c.hair))
 set('Brim',euler(mul(c.hat,.36)))
 set('HatTip',euler(mul(c.hat,.82)))
 set('Coat',euler(c.cape))
 const lean=add(c.body,mul(sub(sub(p.Chest,B.Chest.p),c.body),.75))
 for(const a of Object.values(hands)){
  const {hip:h,knee:k,ankle:u,f,s}=a
  const upper=add(p.Hips,qrot(hip,sub(h,B.Hips.p)))
  const knee=solve(h,k,u,upper,targets[f],[s*.108,0,1])
  set('Thigh_'+f,knee.upper,true)
  set('Shin_'+f,knee.lower,true)
  set('Foot_'+f,euler(c['shoe'+f]),true)
  const femur=qrot(inv(hip),sub(knee.joint,upper))
  const advance=max(0,femur[2]-.041)
  const angle=max(0,Math.atan2(advance,-femur[1]))*180/PI
  const skirt=min(68,angle*(role===3?.48:.906))
  const flared=min(21,c.flare+advance*12)
  set('Skirt_'+f,euler([-skirt,0,s*flared]),false,add(B['Skirt_'+f].local,[s*(.023*flared/10),0,.142*advance]))
  set('Hem_'+f,euler([c.cape[0]*.31-advance*10,c.cape[1]*.46+s*c.flare,s*c.flare+c.cape[2]*.36]))
  set('Curl_'+f,euler([c.hair[0]*.39+s*c.curl,.53*c.hair[1],c.hair[2]*.5+s*c.flare*.77+c.curl]))
  const shoulder=add(p.Chest,qrot(chest,sub(a.p,B.Chest.p)))
  let target=add(a.hand,add(lean,c[f]))
  let wrist=euler(c[f.toLowerCase()])
  if(bow){
   if(f==='L'){
    const goal=qmul(qmul(euler([0,-68,-c.bowTilt]),euler([c.bowRoll,0,0])),inv(bow.q))
    wrist=nlerp(wrist,goal,sat(c.bowAim))
   }else{
    let pinch=crossbow?add(p.Grip_L,qrot(q.Grip_L,sub(hands.R.hand,hands.L.hand))):add(p.String_L,qrot(q.Grip_L,mul(bow.axis,c.draw-c.fingers)))
    target=mix(target,pinch,crossbow?1:sat(c.pinch))
    if(crossbow)wrist=q.Grip_L
   }
  }
  const arm=solve(a.p,a.elbow,a.hand,shoulder,target)
  set('UpperArm_'+f,arm.upper,true)
  set('Forearm_'+f,arm.lower,true)
  set('Hand_'+f,wrist,true)
  if(B['Grip_'+f])set('Grip_'+f,euler([0,f==='L'?c.twirl:0,0]))
  if(bow&&f==='L'){
   set('String_L',I,false,add(B.String_L.local,mul(bow.axis,-c.draw)))
   set('Arrow_L',I,false,mul(bow.axis,c.flight))
   out.Arrow_L.s=Array(3).fill(1-.999*sat(c.vanish))
  }
 }
 if(id===14){
  const beat=t*TAU
  const wind=clip==='Run'?1:clip==='Cast'?1.24*sin(PI*t):clip==='Attack'?.8*sin(t*PI):0
  const swept=clip==='Defeat'?smooth((t-.12)/.416):0
  set('ScarfRoot',euler([5+3*sin(beat)+18*wind+24*swept,-3.2*cos(beat)-9*wind,-4*sin(beat+.38)-6*wind-22*swept]))
  set('ScarfTip',euler([9*cos(beat-1.04)+10*wind,6*sin(2*beat-1.86)+13*wind,7*sin(beat+1.7)-7*wind-13*swept]))
 }
 if(id===13){
  const plane=euler([.855,.227,-.16].map(n=>n*180/PI))
  const span=clip==='Idle'?ramp(.247,.461,t)*(1-ramp(.612,.86,t)):clip==='Cast'?ramp(.081,.342,t)*(1-ramp(.587,.95,t)):0
  const alpha=4+122*span+3*sin(4*PI*t)
  set('Page',qmul(qmul(plane,euler([0,alpha,0])),inv(plane)))
 }
 return out
}

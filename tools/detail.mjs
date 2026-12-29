import {batwing,scarf} from './accessories.mjs'
import {beret,ribbon} from './insignia.mjs'
import {cabochon,drop,tassel} from './heirloom.mjs'
import {sculptFace} from './face.mjs'
// Layered garments and shaped hair, with one embedded facial texture per character.
import {PI,TAU,sin,cos,abs,sqrt,min,max,pow,add,sub,mul,mix,blend,tint,rotate,begin,group,bindTo,local,surface,lathe,orb,path,spline,rod,line,loop,panel,block,gem,star,hairShape} from './shape.mjs'
const sides=[-1,1],black='211424',ivory='fff3e1',white='fffeff',gold='e5a444',warm='ffdf89',oldgold='a5642a',silver='cadffb'
let serial,faceId,id,school,role,hair,shade,cloth,ink,accent,eyes,shine,cut,skin,flush,blush,metal,trim,edge,brown,pal
export function prepare(styles){
 ;({serial,faceId,id,school,role,hair,shade,cloth,ink,accent,eyes,shine,cut}=styles)
 skin=id===12?'ce8d70':'ffebd9'
 flush=id===12?'ae5f53':'ffc1aa'
 blush=id===12?'cc685b':'ffb8aa'
 metal=id===6?'d2e2ff':gold
 trim=role===3||id===4?ivory:ink
 edge=id===6?'eff7ff':warm
 brown='633531'
 pal=blend(ink,cloth,.4)
}
export function portrait(){
 sculptFace(faceId??id,serial??id)
 // A rolled helix, concha and tragus are visible below the side sweep.
 for(let s of sides){
  if(id===8||id===10||id===12){
   const length=id===8?.726:id===12?.681:.65
   const at=(x,y,z)=>[s*x,y,z]
   const tip=at(length,2.456,.024)
   const top=at(.447,2.407,.119),bottom=at(.469,2.205,.128)
   const body=(u,v)=>{
    let p=mix(mix(top,bottom,u),tip,v)
    p[2]+=.059*(1-v)+.031*sin(PI*v)
    p[1]-=.023*sin(PI*u)*v
    return p
   }
   surface(18,15,(u,v)=>[body(u,v),blend(skin,flush,sin(u*PI)*.85)],false,s>0)
   for(let a of [.038,.944]){
    const pts=[]
    for(let k=0;k<=15;k++)pts.push([...body(a,k/15),.021*(1-k/16)])
    path(pts,skin,7)
   }
   line([body(.58,.22),body(.488,.42),body(.326,.776)],.007,flush,6,4)
  }
  const sideTone=blend(skin,flush,.38)
  const dark=blend(flush,id===12?'833743':'b95743',.24)
  local([s*.457,2.309,.061],[-.087,s*1.263,s*.115],()=>{
   orb([0,0,0],[.096,.115,.055],sideTone,[],23,15)
   orb([0,.01,.037],[.073,.082,.025],q=>blend(dark,flush,q[1]*-.41+.58),[],21,12)
   const tip=(x,y,z,r)=>[s*x,y,z+.009,r]
   path(spline([tip(-.058,.034,.043,.003),tip(-.034,.077,.047,.015),tip(.005,.103,.039,.018),tip(.066,.086,.031,.021),tip(.084,.033,.024,.022),tip(.071,-.028,.025,.019),tip(.034,-.082,.027,.022),tip(-.008,-.098,.032,.024),tip(-.052,-.073,.04,.016),tip(-.079,-.032,.03,.002)],5),sideTone,12)
   path(spline([tip(-.019,.048,.044,.003),tip(.016,.061,.047,.009),tip(.041,.025,.045,.011),tip(.011,-.019,.047,.01),tip(.017,-.06,.041,.002)],5),blend(skin,flush,.48),9)
   orb([s*-.029,-.037,.053],[.024,.034,.011],sideTone)
   orb([-.006*s,-.081,.029],[.045,.034,.034],sideTone,[],18,12)
  })
 }
}
function curl(arr,faceDir=[0,0,1],delta=0,c=hair,b=shade,n=12,steps=4){
 if(arr[0][1]>2.73 && arr[0][2]>.1)steps=max(6,steps)
 const extend=[2,4,6,8,10,12,14,15].includes(id)&&arr[0][1]>2.887&&arr[0][2]>.122
 if(extend){
  faceDir=[0,1,0]
  const [x,y,z,w,h]=arr[0]
  arr=[[x*.65,2.948,-.124,w*.21,.016],[x*.83,2.965,-.021,w*.655,h*.941],[x,2.955,z*.564,w*.979,h*1.143],[x,min(y,2.939),z,w,h],...arr.slice(1)]
 }
 let pts=spline(arr,steps)
 // Close each lock at a slender root inside the layer beneath it.
 const rootPoint=pts[0]
 if(rootPoint[1]<2.87){
  let w=min(1.,rootPoint[3]/.09)
  let push=.041*w
  let [x,y,z,rx,rz]=rootPoint
  for(let j=0;j<min(steps,pts.length);j++){
   let t=j/steps,fade=(1-t)**2
   pts[j][0]-=faceDir[0]*push*fade
   pts[j][2]-=faceDir[2]*push*fade
   pts[j][3]*=1.-.17*fade
   pts[j][4]*=1.-.17*fade
  }
  pts.unshift([x-faceDir[0]*push*1.8,y+.043,z-faceDir[2]*push*1.8,rx*.51,rz*.48])
  pts.unshift([x-faceDir[0]*push*2.0,y+.065,z-faceDir[2]*push*2.,.002,.001])
 }
 n=max(n,rootPoint[1]>=2.1?23:14)
 path(pts,(a,i)=>{
  let t=i/(pts.length-1),f=max(0,cos(a)),lat=sin(a)
  let light=min(1,max(0,.139+.693*f+.055*sin(6*a+delta)+.064*cos(8*a)+.079*sin(13*t+delta)-.12*t))
  const root=max(0,1-abs(t-.52)*2.1)
  const brush=pow(max(0,cos(a-.687)),61)
  const brush2=pow(max(0,cos(a+.366)),67)
  const glow=pow(max(0,cos(6*t+delta*.02+lat*.348-1.963)),58)
  let out=blend(b,c,light+.047*root)
  const y=pts[i][1]
  const forehead=extend||(arr[0][1]>2.72&&arr[0][2]>.1)
  // A hairline highlight should follow the curvature of a lock.
  const streak=pow(.5+.5*cos(8*a+delta+.831*t),4)
  const trace=pow(.5+.5*cos(13*a-delta*.411+1.117*t),4)
  let band=(y-2.725-.019*sin(4*a+delta)-.021*cos(13*a+.296))/ (forehead?.067:.073)
  let glint=Math.exp(-band*band)*(.27+.63*streak+.28*trace)*f
  const filaments=pow(.5+.5*cos(9*a+2.6*t+delta*2.12),8)
  const pearl=(.47+.53*cos(7.3*t-2.3+lat*.49))**2
  let bright=.249*brush+.151*brush2+(brush*.52+brush2*.46+.153*f)*glow+.69*glint+filaments*(.059+.127*pearl)
  if(forehead)bright+=(.039+.18*streak+.06*trace)*f
  return blend(out,shine,min(.86,bright))
 },n,faceDir)
}
// Surface details that follow the cut of the fabric. All panel seams share the
// same bone weights as their fabric so a posed trim cannot detach from it.
function sash(){
 const hunter=role===2,med=role===3,mage=role===1
 const icon=id===4?'3384fa':id===0?'ff5b29':id===3?'ffac39':accent
 if(mage||med){
  for(let d of sides){
   const seam=[]
   for(let j=0;j<18;j++){
    let t=j/17,theta=d*(1.55*t)
    let p=[.296*sin(theta),1.225-.092*sin(t*PI)+.069*t,.236*cos(theta)+.023]
    seam.push(p)
    if(j%3===0&&j>0&&j<15)orb(p,j===6?.019:.012,j===6?metal:edge,[],9,6)
   }
   line(seam,.0058,gold,6)
  }
  if(mage){
   drop([0,1.221,.254],.054,icon)
   for(let i=0;i<2;i++){
    const x=-.068-i*.034,y=1.066-.112*i
    const p=[x,y,.34+i*.049]
    const prev=i?[-.068,1.066,.34]:[0,1.221,.254]
    line([prev,mix(prev,p,.486),p],.008,metal,7)
    orb(mix(prev,p,.544),.016,edge,[],8,5)
    drop(p,.039-.006*i,icon,[.019,0,-.211])
   }
  }
 }else{
  const p=[.227,1.221,.162]
  local(p,[.067,.639,-.197],()=>{
   block([0,-.032,0],[.15,.136,.074],brown)
   block([0,-.004,.039],[.139,.076,.033],ink)
   line([[-.071,.038,.049],[-.069,-.021,.057],[0,-.065,.058],[.069,-.021,.057],[.071,.038,.049]],.008,metal,6,2)
   orb([0,-.031,.063],.018,edge,[],9,6)
  })
  if(hunter){
   for(let k=0;k<=3;k++)orb([-.259+.056*k,1.235+.017*k,.185+.021*k],.017,k===1?accent:metal,[],8,5)
  }else for(let d of sides){
   local([.106*d,1.623,.216],[0,.185*d,0],()=>{
    for(let j=0;j<3;j++){
     const b=.002+.045*j
     gem([b*d,.022*j,.005-.022*j],[.016,.057,.012],metal,[0,0,-d*(.572+j*.164)])
    }
   })
  }
 }
 // A small clasp at the back reads when the silhouette is facing the opponent.
 if(role!==2&&cut!=='curl'&&cut!=='wave'){
  local([0,1.329,-.201],[.143,PI,0],()=>{
   for(let d of sides){
    line([[0,0,0],[d*.091,-.034,-.006],[d*.146,.002,-.024],[d*.239,.044,-.097]],.008,metal,6,4)
   }
   star([0,0,.004],.091,metal,school===1?6:4)
   drop([0,-.013,.022],.036,icon)
  })
 }
}
function wisps(){
 // Tapered parting strands soften the mathematical sweep of the heavy fringe.
 let k=[3,6,10,12,14].includes(id)?-1:1
 const reflect=(s,path)=>path.map(([x,...v])=>[s*x,...v])
 const long=cut==='wave'||cut==='curl'
 for(let d of sides){
  const side=[d*.82,0,.572],f=.009*sin(8*id)
  curl(reflect(d,[[.372,2.729,.265,.009,.008],[.449,2.62,.297,.024,.017],[.483,2.458,.247,.017,.013],[.454,2.321,.267,.014,.008],[.472,2.214+f,.249,.009,.008],[.536,2.186+f,.233,.002,.001]]),side,.62*d,blend(hair,shine,.142),shade,10,4)
  if(!long&&cut!=='twirl'){
   curl(reflect(d,[[.414,2.684,.181,.007,.007],[.497,2.556,.209,.023,.019],[.567,2.447,.132,.026,.019],[.608,2.383,.155,.011,.009],[.629,2.395,.197,.002,.002]]),side,-.973*d,hair,shade,11,4)
  }
 }
 if(![11,15].includes(id))curl(reflect(k,[[.056,2.904,.33,.004,.003],[.088,2.827,.439,.022,.011],[.119,2.721,.503,.018,.014],[.094,2.613,.529,.013,.009],[.031,2.535,.532,.002,.001]]),[0,0,1],.691,blend(hair,shine,.08),shade,9,4)
}
function looseEnds(){
 if(!['curl','wave'].includes(cut))return
 for(let d of sides){
  for(let i=0;i<3;i++){
   let dz=.14-.085*i,radius=i===0?.046:i===1?.061:.038
   let pts=[]
   for(let k=0;k<=32;k++){
    const t=k/32,angle=TAU*t*(1.48+.079*i)+d*.215+.611*i
    const x=.45+.373*Math.pow(t,.618)+(.083+.046*t)*sin(angle)
    const y=2.297-t*(1.059+.073*i)+.096*Math.pow(t,13)
    const z=dz+.071*cos(angle)-.033*t
    let r=radius*Math.pow(sin(PI*(.028+.969*t)),.59)
    pts.push([x*d,y,z,r,r*.726])
   }
   curl(pts,[d*.761,0,.649],i*.257+d,blend(hair,shine,.103),shade,12,1)
  }
 }
}
function goldCords(brim,tone){
 // Two twisted strands sit above the broad ribbon. Small four-prong settings
 // repeat around the crown and on the hat's flexible tip.
 for(let row=0;row<2;row++){
  const y=row===0?.048:.179
  for(let side of sides){
   const spiral=[]
   for(let i=0;i<=217;i++){
    const a=i*TAU/217,t=30*a,r=.631-.296*y+.011*cos(t)*side
    spiral.push([r*sin(a)+.011,y+.011*sin(t)*side,r*.948*cos(a)-.016])
   }
   line(spiral,.011,side===1?gold:edge,5)
  }
 }
 for(let j=0;j<10;j++){
  const a=j*TAU/10-.113
  const p=[.429*sin(a)+.031,.361,.395*cos(a)-.057]
  star(p,.049+(j%2)*.012,highGold(),4,[-.433,a,.069],.297)
  for(let i=0;i<2;i++){
   const t=a+.11+i*.123
   orb([.414*sin(t)+.031,.38,.382*cos(t)-.066],i?.008:.014,edge,[],8,5)
  }
 }
 for(let j=0;j<18;j++){
  const a=j*TAU/18
  let wire=[]
  for(let k=0;k<=12;k++){
   let q=k/12,pt=brim(a+(q-.5)*TAU/18,.826+.09*cos(q*PI*2.))
   wire.push(add(pt,[0,.014,0]))
  }
  line(wire,.0054,gold,5)
  const mark=add(brim(a,.714),[0,.014,0])
  star(mark,.035,edge,4,[-PI*.5,-a,0],.36)
 }
}
function highGold(){return 'ffd379'}
function cuffStitches(s,fn){
 // Double scallops, alternating star stitches and a contrasting lining.
 const outside=(a,v)=>{
  const p=fn(a,v)
  return add(p,[s*.0085*sin(a),-.0043*abs(sin(a)),.009*cos(a)])
 }
 for(let i=0;i<9;i++){
  const a=i*TAU/9
  let trim=[]
  for(let j=0;j<=7;j++){
   let t=j/7
   trim.push(outside(a+(t-.5)*TAU/9,.139+.105*sin(t*PI)))
  }
  line(trim,.005,gold,5)
  const starAt=outside(a,.16)
  orb(starAt,.0095,edge,[],7,5)
  if(role===1){
   let p=outside(a,.319),turn=Math.atan2(s*sin(a),cos(a))
   star(p,.022,warm,4,[0,turn,0],.39)
  }
 }
}

export function fringe(){
 wisps()
 surface(48,15,(u,v)=>{
  let a=u*TAU,top=.41+.526*cos(a),low=2.091+.714*pow(max(0,top),1.68)
  const f=(low-2.51)/.526,lat=Math.asin(max(-.964,f))*(1-v)+v*PI/2
  let r=cos(lat)
  return [[sin(a)*.506*r,2.51+.527*sin(lat),cos(a)*.484*r-.036],blend(shade,hair,.35+.42*v+.08*cos(15*a))]
 })
 let k=[3,6,10,12,14].includes(id)?-1:1
 let full=id===15
 let flowing=[1,3,4,5,7,8,9,11,12,13].includes(id)
 const sign=(a,s)=>a.map(([x,...v])=>[x*s,...v])
 for(let s of sides){
  const axis=[s*.766,0,.643]
  const toFront=[s*.46,0,.888]
  const side=[s*.964,0,.256]
  // Behind the helix. Two overlapping locks and a high, swept ribbon shape.
  curl(sign([[.191,2.956,-.013,.103,.073],[.386,2.765,.023,.145,.092],[.493,2.596,.099,.156,.105],[.487,2.434,.01,.126,.087],[.516,2.282,-.04,.111,.073],[.473,2.146,-.071,.089,.052],[.401,2.071,-.066,.025,.017],[.361,2.062,-.004,.001,.001]],s),side,.224*s)
  curl(sign([[.317,2.844,.15,.08,.03],[.45,2.695,.194,.11,.073],[.539,2.536,.112,.12,.063],[.582,2.431,.003,.071,.058],[.592,2.354,-.056,.04,.03],[.549,2.273,-.066,.002,.002]],s),side,.28*s)
  // Face framing lock. The points nearest the iris sit outside the cheek.
  curl(sign([[.233,2.881,.208,.116,.062],[.393,2.725,.274,.13,.08],[.436,2.543,.224,.098,.072],[.439,2.399,.197,.089,.059],[.42,2.265,.191,.09,.06],[.382,2.133,.185,.084,.054],[.347,2.064,.181,.042,.026],[.305,2.022,.168,.002,.002]],s),axis,.47*s)
  curl(sign([[.305,2.807,.178,.063,.051],[.38,2.638,.31,.108,.083],[.413,2.49,.294,.094,.063],[.398,2.379,.218,.06,.045],[.394,2.279,.239,.064,.043],[.353,2.224,.26,.026,.028],[.285,2.2,.277,.001,.001]],s),axis,.696*s)
  curl(sign([[.418,2.626,.175,.03,.048],[.457,2.516,.222,.064,.052],[.455,2.378,.184,.053,.039],[.443,2.267,.18,.056,.047],[.389,2.159,.233,.049,.032],[.333,2.118,.271,.024,.021],[.283,2.114,.289,.001,.001]],s),axis,.381*s)
  // Swept temple and layered side flick. Most of the ear remains visible in profile.
  curl(sign([[.182,2.953,.103,.081,.055],[.327,2.801,.31,.136,.072],[.407,2.653,.329,.125,.088],[.481,2.534,.233,.092,.072],[.563,2.493,.132,.056,.048],[.639,2.522,.054,.025,.021],[.663,2.565,.019,.001,.001]],s),axis,1.274*s)
  if(!full)curl(sign([[.125,2.897,.262,.061,.048],[.299,2.789,.363,.114,.065],[.378,2.635,.366,.092,.071],[.441,2.55,.338,.063,.043],[.503,2.491,.276,.034,.033],[.579,2.466,.191,.001,.002]],s),toFront,.49*s)
  if(flowing){
   hairShape(false)
   curl(sign([[.415,2.498,.239,.062,.051],[.461,2.392,.202,.067,.043],[.479,2.271,.187,.067,.05],[.453,2.158,.178,.072,.047],[.432,2.068,.193,.058,.054],[.405,1.977,.212,.047,.035],[.427,1.891,.22,.033,.019],[.476,1.874,.233,.016,.009],[.518,1.899,.247,.001,.001]],s),axis,.37*s)
   hairShape('fringe')
  }

 }
 hairShape(false)
 if([1,3,5,7,9,12,13].includes(id))for(let s of sides){
  const dx=.516*s
  let jewel=id===5?'39caef':accent
  orb([dx,2.221,.105],.031,metal,[],12,8)
  line([[dx,2.21,.105],[dx+s*.039,2.152,.139],[dx+s*.039,2.109,.166]],.007,edge,7,3)
  local([dx+s*.039,2.062,.166],[0,s*.315,-s*.056],()=>{
   gem([0,0,0],[.043,.074,.022],metal)
   gem([0,.002,.011],[.031,.057,.024],jewel)
   orb([-.009,.02,.031],.007,white,[],8,4)
  })
 }
 if(!full){
  const sideBang=[2,4,5,8,10,14].includes(id)
  const sweep=[[-.018,2.948,.191,.119,.065],[.146,2.818,.372,.169,.077],[.251,2.667,.426,.13,.071],[.328,2.539,.406,.095,.066],[.352,2.426,.371,.052,.039],[.358,2.343,.316,.024,.019],[.317,2.293,.298,.002,.002]]
  const drift=[[.011,2.961,.182,.11,.052],[.137,2.826,.392,.165,.085],[.208,2.701,.456,.141,.083],[.285,2.577,.424,.089,.066],[.369,2.496,.372,.072,.051],[.469,2.47,.296,.043,.026],[.544,2.516,.228,.001,.001]]
  curl(sign(sideBang?drift:sweep,k),[0,0,1],.397)
  curl(sign([[.059,2.99,.18,.128,.086],[-.086,2.846,.389,.185,.086],[-.168,2.698,.456,.166,.083],[-.265,2.583,.441,.124,.072],[-.37,2.504,.37,.091,.064],[-.463,2.464,.297,.063,.043],[-.527,2.455,.226,.032,.024],[-.591,2.481,.135,.001,.002]],k),[0,0,1],1)
  curl(sign([[-.062,2.934,.235,.049,.043],[-.161,2.827,.397,.119,.079],[-.25,2.676,.445,.099,.062],[-.359,2.559,.403,.074,.048],[-.443,2.522,.348,.044,.036],[-.516,2.511,.291,.002,.001]],k),[0,0,1],.877)
  let dx=[-.001,.019,-.071,.022,-.045,-.032,.019,-.054,-.065,.026,-.058,.029,.034,.035,-.067,0][id]
  let lift=[.001,.029,.054,.066,.066,.036,-.014,.042,-.004,.044,.029,.051,-.038,-.015,.027,0][id]
  curl(sign([[.068,2.975,.203,.101,.058],[.083,2.84,.408,.129,.076],[.086,2.693,.49,.111,.066],[.067+dx*.4,2.568+lift*.25,.515,.088,.056],[.019+dx*.79,2.462+lift*.58,.499,.053,.036],[-.078+dx,2.372+lift,.458,.001,.001]],k),[0,0,1],.132)
  curl(sign([[.15,2.911,.275,.047,.045],[.177,2.794,.437,.053,.053],[.164,2.655,.498,.047,.049],[.118+dx*.44,2.523+lift*.34,.488,.035,.027],[.055+dx,2.429+lift,.468,.001,.001]],k))
  curl(sign([[-.026,2.894,.32,.036,.032],[-.023,2.771,.465,.051,.048],[-.056,2.644,.501,.044,.039],[-.096,2.551,.479,.023,.02],[-.14,2.496,.462,.001,.001]],k),[0,0,1],1.312)
 }else{
  for(let i=-2;i<=2;i++){
   let x=i*.145,d=abs(i)*.012
   curl([[x*.41-.007,2.996,.145,.11,.079],[x*.754+.031,2.858,.355-.024*abs(i),.148,.097],[x+.057,2.696,.442-.03*i*i,.119,.078],[x+.044,2.571,.474-.022*i*i,.093,.064],[x+.003,2.489+d,.47-.019*i*i,.069,.051],[x-.064,2.437+d+.019*cos(4*i),.453-.019*i*i,.024,.016],[x-.11,2.424+d+.03*cos(4*i),.433-.021*i*i,.002,.001]],[0,0,1],.413*i)
  }
 }
}
function shortHair(){
 // Ribbon-like sections fan from a side part and curl back into the nape.
 const p=id===14?.018:0
 for(let j=0;j<11;j++){
  let a=-1.49+j*.299
  let x=sin(a),z=-cos(a),ax=cos(a),az=sin(a)
  let make=(r,y,d,w,h)=>[r*x+d*ax,y,z*r-.045+d*az,w,h]
  let f=.047*cos(73*j)+.034*sin(id*.5+j*1.314)
  curl([make(.15,2.953,.024,.139,.102),make(.346,2.813,.033,.184,.139),make(.432,2.533,.056,.163,.144),make(.436,2.311,.004,.171,.13),make(.462,2.185,-.077,.158,.119),make(.435,2.069+f,-.039,.121,.097),make(.397,1.987+f,.032,.061,.054),make(.312,1.966+f,.116,.002,.001)],[x,0,z],.37*j,hair,shade,14,5)
 }
 for(let j=0;j<10;j++){
  let a=-1.436+j*.313
  let x=sin(a),z=-cos(a),ax=cos(a),az=sin(a)
  let make=(r,y,d,w,h)=>[r*x+d*ax,y,z*r-.051+d*az,w,h]
  let f=.064*cos(18*j)+.027*sin(id*.841+j*1.655),s=j<5?-1:1
  let pts=[make(.14,2.965,.024,.091,.091),make(.351,2.878,.101*s,.177,.104),make(.496,2.625,.092*s,.158,.109),make(.519,2.438,.013*s,.128,.1),make(.553,2.332+f,-.066*s,.119,.081),make(.548,2.232+f,-.014*s,.079,.057),make(.527,2.206+f,.107*s,.024,.023),make(.494,2.241+f,.166*s,.002,.001)]
  curl(pts,[x,0,z],.69*j,hair,shade,14,5)
  if(j%2===0){
   curl([make(.454,2.826,.015,.012,.009),make(.594,2.564,-.053,.058,.051),make(.581,2.372,-.092,.054,.033),make(.643,2.282+f,-.116,.038,.021),make(.651,2.163+f,-.025,.021,.015),make(.594,2.147+f,.052,.001,.001)],[x,0,z],.8*j,hair,shade,11,5)
  }
 }
 for(let s of sides){
  const ax=[s*.92,0,.39]
  const sign=arr=>arr.map(([x,...v])=>[s*x,...v])
  curl(sign([[.282,2.881,.061,.082,.057],[.436,2.765,.081,.164,.147],[.515,2.607,.079,.131,.116],[.561,2.385,.012,.136,.097],[.599,2.248,.096,.093,.083],[.561,2.116,.184,.062,.039],[.47,2.09,.232,.015,.019],[.453,2.107,.245,.002,.001]]),ax,.361*s)
  curl(sign([[.469,2.756,.181,.044,.047],[.597,2.595,.139,.063,.055],[.657,2.447,.151,.042,.024],[.63,2.392,.209,.021,.022],[.548,2.38,.232,.001,.001]]),ax,.861*s)
  curl(sign([[.485,2.341,.053,.074,.085],[.514,2.195,.125,.091,.106],[.478,2.093,.147,.071,.052],[.421,2.01,.146,.039,.031],[.344,1.975,.195,.003,.002]]),ax,.37*s)
 }
}
function cascades(){
 const wave=cut==='wave'
 // Sculpt the underlayer around the skull, then sweep continuous S-shaped locks over the mantle.
 const waves=id===13?1.091:id===11?1.674:id===1?1.792:id===9?1.372:wave?1.394:1.593
 const length=id===5?1.99:id===13?2.09:id===12?1.74:1.89
 const rise=[
  [0.,.267,.246,-.038],[.12,.462,.407,-.046],[.236,.505,.473,-.051],
  [.33,.478,.423,-.06],[.47,.541,.408,-.148],[.57,.632,.403,-.211],
  [.716,.701,.433,-.25],[.88,.633,.495,-.253],[1.,.569,.462,-.26],[1.12,.582,.438,-.243]
 ]
 const shape=spline(rise,13)
 function section(t){
  const i=shape.findIndex(row=>row[0]>=t)
  if(i<1)return i===0?shape[0]:shape.at(-1)
  return mix(shape[i-1],shape[i],(t-shape[i-1][0])/(shape[i][0]-shape[i-1][0]))
 }
 function lock(u,j,layer,n){
  let a=PI*.5*u
  const x=sin(a),z=-cos(a),facing=[x,0,z]
  const phase=.47*sin(j*6.77+1.86*layer+id*.8)+.43*sin(4*u+.366*id)
  const stop=(layer===0?.91:layer===1?.991:.928)-.084*abs(u)+.099*cos(j*2.32+id*1.26+layer*.41)
  const thick=(layer===0?.136:layer===1?.1:.058)
  const w=(layer===0?.194:layer===1?.146:.087)*(1.+.066*cos(17*j))
  let points=[]
  for(let k=0;k<=29;k++){
   const ratio=k/29
   const t=stop*ratio
   const [,rx,rz,pivot]=section(t)
   const offset=(layer===0?-.079:layer===1?.018:.094)
   const strength=min(1,t*2.66)
   const bend=(waves*t+.154*u+.027*id)*TAU+phase
   const spread=(.044+.086*strength)*sin(bend)+.024*sin(1.99*bend-.41)
   const turn=spread*strength
   const r=offset+.033*cos(bend-.49)*strength+.012*sin(4*j+t*8)
   const down=t*length
   const gather=Math.max(0,(ratio-.765)/.235)
   const shrink=1.-pow(gather,1.61)
   const loc=[
    (rx+r)*x+turn*cos(a)+.018*sin(11*t+id)-(.087+.094*Math.sin(j*2.241))*x*gather*gather,
    2.95-down,
    pivot+(rz+r)*z+turn*sin(a)+.012*sin(bend+id)
   ]
   const radii=.79+.254*sin(PI*min(1.,ratio*1.12))
   points.push([...loc,w*shrink*radii+.001,thick*shrink+.001])
  }
  // Turn the tip away from the neighboring lock, ending in a small tapered flick.
  let s=sin(j*7.27+.65*id)>.0?1:-1
  const flick=layer===2?.072:.103
  for(let i=0;i<5;i++){
   const t=i/4,pt=points[25+i],q=pow(t,1.62)
   pt[0]+=s*cos(a)*flick*q-.019*x*q
   pt[1]+=.098*pow(t,3)
   pt[2]+=s*sin(a)*flick*q-.038*q
  }
  curl(points,facing,j*.46+layer*1.51,layer===0?blend(shade,hair,.81):hair,shade,14,1)
 }
 for(let layer=0;layer<3;layer++){
  let n=[10,10,5][layer]
  for(let j=0;j<n;j++){
   let u=((j/(n-1))-.5)*2.
   if(layer===1)u*=.967
   if(layer===2)u=u*.902+.056
   lock(u,j,layer,n)
  }
 }
 // Side locks sweep behind the ears, with one open curl visible in front of each shoulder.
 for(let s of sides){
  const mirror=pts=>pts.map(([x,...v])=>[x*s,...v])
  const axis=[s*.78,0,.614]
  curl(mirror([[.324,2.689,.016,.054,.065],[.432,2.423,.053,.102,.079],[.458,2.136,.052,.114,.087],[.546,1.995,.068,.115,.082],[.692,1.924,.065,.119,.077],[.749,1.818,.002,.1,.073],[.727,1.731,-.011,.061,.051],[.644,1.698,-.039,.034,.021],[.601,1.74,-.027,.002,.001]]),axis,-.3*s)
  curl(mirror([[.289,2.805,-.141,.087,.091],[.427,2.433,-.153,.135,.087],[.472,2.217,-.126,.133,.098],[.627,2.062,-.062,.159,.126],[.682,1.883,-.082,.137,.114],[.58,1.706,-.057,.128,.1],[.591,1.583,.003,.138,.11],[.79,1.466,.068,.11,.087],[.884,1.341,.024,.096,.063],[.831,1.226,-.011,.069,.05],[.727,1.226,-.014,.038,.028],[.711,1.296,.021,.016,.013],[.764,1.324,.038,.001,.001]]),axis,.043,undefined,undefined,14,5)
  curl(mirror([[.414,2.565,-.26,.089,.069],[.489,2.34,-.286,.121,.112],[.622,2.14,-.295,.128,.115],[.681,1.952,-.32,.123,.102],[.57,1.748,-.251,.131,.086],[.711,1.537,-.198,.137,.096],[.694,1.36,-.253,.118,.09],[.601,1.19,-.275,.087,.063],[.677,1.073,-.365,.049,.042],[.785,1.092,-.313,.033,.022],[.782,1.132,-.282,.002,.001]]),[s,0,0],s*.11)
 }
}

// Three independently swept locks make an alternating over-under plait.
// Their width contracts at the binding and the loose ends flare below it.
function plait(s,twin){
 const at=(t)=>{
  if(twin)return [s*(.462+.258*t+.063*sin(PI*t)),2.248-.934*t,.154-.139*t+.074*sin(PI*t)]
  let a=.182+1.49*(1.-pow(1.-t,1.73))
  let r=.409+.503*sin(PI*.53*t)
  return [s*r*sin(a),2.279-1.197*t,-r*cos(a)-.047]
 }
 let size=twin?.128:.188
 for(let j=0;j<3;j++){
  let points=[]
  for(let n=0;n<=92;n++){
   let t=n/92
   let k=(t*(twin?1.46:1.65)+j/3.)*TAU+.316
   let r=size*(1.-.33*t)*(.97-.41*pow(t,12))
   let p=at(t)
   let blendZ=twin?0.:.47*(1.-t)
   let dx=.588*sin(k)*r, dz=.282*sin(2*k)*r
   points.push([p[0]+s*dx,p[1]+dx*blendZ,p[2]+dz, r*.585, r*.479])
  }
  curl(points,[.22*s,0,.98],j*.407,hair,shade,14,1)
 }
 let p=at(1.)
 let radius=twin?.08:.109
 local(p,[0,0,-s*.05],()=>{
  loop([0,-.003,0],radius,radius*.79,.014,gold)
  loop([0,.019,0],radius,radius*.79,.013,ink)
  const f=twin?.84:1.
  for(let j of [-1,0,1]){
   let xx=s*(.019-.052*j),d=.073*j
   curl([[0,0,0,.03,.031],[xx,-.094*f,d,.07,.048],[s*.068+xx,-.205*f,d+.03,.058,.053],[s*.042+xx,-.302*f,d+.007,.052,.038],[xx-s*.038,-.354*f,d+.012,.028,.024],[xx-s*.09,-.326*f,d+.026,.001,.001]],[0,0,1],.16*j,hair,shade,13,4)
  }
  for(let side of sides){
   local([0,.024,radius*.79],[0,0,side*.18],()=>{
    orb([side*.069,0,0],[.078,.051,.024],ink,[0,0,.04])
    orb([side*.075,0,.018],[.062,.031,.016],cloth)
    path([[side*.032,0,.024,.018,.011],[side*.05,-.058,.025,.029,.01],[side*.086,-.101,.032,.04,.012]],ink,8)
   })
  }
  jewel([0,.014,radius+.01],.041,accent)
 })
}
function wovenHair(){
 if(cut==='braid'){
  for(let i=0;i<=12;i++){
   let a=(i/12-.5)*PI*.976
   let x=sin(a),z=-cos(a)
   let p=(r,y,d,w,depth)=>[x*r+cos(a)*d,y,z*r-.055+sin(a)*d,w,depth]
   curl([p(.144,2.937,.055,.097,.082),p(.388,2.801,.036,.138,.095),p(.479,2.6,.038,.141,.112),p(.481,2.42,-.035,.127,.103),p(.447,2.278,-.111,.112,.088),p(.398,2.166,-.144,.079,.063),p(.289,2.071,-.178,.003,.003)],[x,0,z],.241*i)
  }
  plait(-1,false)
  local([-.172,2.245,-.605],[0,PI+.24,.142],()=>{
   for(let s of sides){
    orb([s*.098,.01,0],[.119,.067,.049],cloth,[0,0,s*.32])
    orb([s*.108,.019,.024],[.101,.043,.042],ink,[0,0,s*.324])
    path([[s*.035,-.023,.013,.023,.017],[s*.049,-.088,.06,.046,.021],[s*.088,-.149,.097,.052,.013]],cloth,9)
   }
   jewel([0,0,.052],.071)
  })
 }else{
  for(let s of sides)plait(s,true)
 }
}
function ringlets(){
 for(let i=0;i<11;i++){
  let a=(i/10-.5)*PI*.81,x=sin(a),z=-cos(a)
  let off=.11*cos(i*1.8)
  curl([[x*.51,2.336,.438*z-.076,.087,.082],[x*.518,2.128,.435*z-.156,.124,.124],[x*.532,1.932,.492*z-.183,.106,.082],[x*.632,1.722+off*.36,.487*z-.185,.137,.106],[x*.57,1.491+off,.593*z-.094,.129,.101],[x*.632,1.33+off,.461*z-.133,.087,.057],[x*.661,1.227+off,.453*z-.185,.001,.001]],[x,0,z],i*.1)
 }
 for(let s of sides){
  for(let layer=0;layer<2;layer++){
   let p=[]
   for(let n=0;n<=84;n++){
    let t=n/84,a=TAU*(t*2.82+.49*layer)
    let r=.087+.044*sin(PI*t),scale=1.-.86*pow(t,6)
    let x=.424+.469*(1.-pow(1.-t,2.))
    let y=2.246-1.053*t+.021*cos(a)
    let z=.072-.33*t
    if(t>.82){
     y+=.16*pow((t-.82)/.18,1.73)
     x-=.093*pow((t-.82)/.18,1.24)
    }
    p.push([s*(x+r*cos(a)),y,z+r*sin(a),.069*scale,.089*scale])
   }
   curl(p,[s*.57,0,.822],.34*layer,shine,blend(hair,shade,.288),14,1)
  }
 }
}
export function circlet(){
 const midnight=id===6
 const radius=midnight?.677:.668
 const crown=id===4
 const diadem=id===12
 function track(a,h=0.,lift=0.){
  lift-=.13*max(0.,abs(a)-1.05)*1.524
  return [(radius+lift)*sin(a),2.718+(crown?.069:midnight?.192:.078)*cos(a*1.32)+h,((midnight?.553:.608)+lift)*cos(a)-.001]
 }
 let limit=midnight?1.429:1.566
 for(let side of sides){
  let band=[],rim=[]
  for(let i=0;i<=39;i++){
   const a=limit*i/39
   let lift=.008*sin(7*a)
   band.push(track(a*side,-.032*sin(a*4),lift))
   rim.push(track(a*side,.027+.013*sin(7*a),lift))
  }
  line(band,.014,gold,7)
  line(rim,.008,edge,6)
  for(let j=1;j<10;j++){
   let a=side*j*.123
   let loc=track(a,.016-.016*sin(abs(a)*4),.012)
   orb(loc,j%2?.014:.018,j%2?warm:metal,[],8,5)
   if(j%3===0){
    star(add(loc,[0,0,.008]),.041,metal,4,[0,a,0])
   }
  }
  if(crown){
   local(track(side*.839,.015,.019),[0,side*.685,-side*.139],()=>{
    for(let j=0;j<5;j++){
     let a=side*(.648+.232*j),r=.485-.033*j
     local([0,0,-.014*j],[.097*j,0,-a],()=>{
      let pts=[[0,0,0,.032,.019],[.012*side,.169,0,.064,.029],[-.022*side,.816*r,0,.037,.02],[-.067*side,r,0,.001,.001]]
      path(spline(pts,4),(angle,k)=>blend('98b0de','fffefa',.48+.35*cos(angle)+.18*sin(.116*k)),11)
      line([[0,0,.021],[.012*side,.12,.021],[-.033*side,.89*r,.012]],.0039,'fcf7f0',5,3)
     })
    }
    star([0,.011,.037],.109,oldgold,6,[],.497)
    star([0,.011,.046],.095,warm,6,[],.462)
    jewel([0,.012,.046],.065,'2386f2')
   })
  }
 }
 if(!midnight){
  let loc=track(0,.019,.021)
  local(loc,[],()=>{
   star([0,0,0],diadem?.161:.151,oldgold,4,[],.569)
   star([0,0,.006],.139,gold,4,[],.53)
   star([0,0,.011],.135,warm,4,[],.409)
   for(let s of sides){
    line([[0,-.078,.011],[s*.094,-.01,.014],[s*.194,-.007,-.004],[s*.255,.023,-.037]],.008,warm,6,4)
    line([[s*.007,.068,.014],[s*.104,.034,.005],[s*.195,.047,-.011]],.008,gold,6,4)
   }
   jewel([0,0,.032],.077,id===4?'307bef':accent)
  })
 }else{
  let loc=track(-.81,0,.012)
  local(loc,[0,-.722,-.191],()=>{
   for(let j=0;j<3;j++){
    let d=.033*j
    line([[-.038,d,.009],[-.118,d*.8+.026,.006],[-.191-d,d*.52+.124,-.028]],.009,gold,6,4)
   }
   star([0,0,0],.141,oldgold,8,[0,0,.165],.49)
   star([0,0,.012],.128,warm,8,[0,0,.165],.527)
   jewel([0,0,.031],.083,'3e95f1')
  })
 }
}
export function tresses(){
 looseEnds()
 if(cut==='bob'){shortHair();return true}
 if(cut==='twirl'){ringlets();return true}
 if(cut==='braid'||cut==='braids'){wovenHair();return true}
 if(cut==='buns')return false
 if(['wave','curl'].includes(cut)){cascades();return true}
 const count=14
 for(let j=0;j<count;j++){
  let u=j/(count-1),a=PI*(u-.5)*.998,x=sin(a),z=-cos(a)
  let k=cos(j*11.5),flow=.071*sin(8*j+id)
  let arr=[[x*.166,2.987,z*.139-.041,.091,.051],[x*.359+.021,2.891,z*.321-.062,.133,.106],[x*.461,2.661,z*.402-.082,.14,.118],[x*.463,2.393,z*.394-.061,.116,.099]]
  const dy=2.112
  arr.push([x*.47-.024,2.221,z*.436-.038,.154,.11],[x*.417+flow*.28,dy+.052+k*.03,z*.34-.038,.11,.074],[x*.349+flow,dy+.063*k,z*.295-.023,.002,.001])
  curl(arr,[x,0,z],a)
 }
 if(cut==='pony'){
  orb([-.209,2.85,-.381],.176,ink)
  loop([-.243,2.87,-.458],.165,.17,.036,gold,[PI/2,.1,0])
  for(let i=-2;i<=2;i++){
   let x=i*.073,k=cos(i*5)*.113
   curl([[-.19,2.832,-.427,.106,.083],[-.349+x,3.014,-.595,.129,.105],[-.551+x,2.925,-.741,.142,.112],[-.701+x,2.685,-.713,.162,.143],[-.695+x,2.483,-.66,.158,.137],[-.556+x,2.261,-.611,.154,.12],[-.572+x,2.126,-.542,.153,.115],[-.772+x,1.938+k,-.457,.136,.091],[-.808+x,1.753+k,-.388,.113,.078],[-.676+x,1.692+k,-.351,.066,.054],[-.581+x,1.763+k,-.334,.026,.025],[-.618+x,1.82+k,-.322,.002,.001]],[-.615,0,-.79],i*.091)
  }
  curl([[-.414,2.817,-.38,.049,.041],[-.533,2.766,-.441,.112,.085],[-.618,2.512,-.409,.135,.102],[-.77,2.285,-.387,.117,.091],[-.958,2.273,-.342,.101,.074],[-1.034,2.416,-.294,.053,.047],[-.934,2.483,-.211,.024,.019],[-.904,2.452,-.188,.002,.001]])
 }
 return true
}
// Decorative lines follow the same parametric surfaces as the embroidered fabric.
function jewel(p,r,col=accent,rot=[]){
 local(p,rot,()=>{
  gem([0,0,-.004],[r,r*1.25,r*.462],oldgold)
  gem([0,0,.012],[r*.932,r*1.17,r*.49],edge)
  gem([0,0,r*.342],[r*.718,r*.926,r*.531],col,[],8)
  star([0,r*.334,r*.792],r*.189,'fff9e7')
 })
}
function ornament(p,r,rot=[],arms=8){
 local(p,rot,()=>{
  star([0,0,0],r,oldgold,arms,[0,0,PI/arms])
  star([0,0,.004],r*.961,metal,arms,[],.614)
  orb([0,0,.024],[r*.592,r*.59,r*.321],edge,[],12,6)
  orb([0,0,r*.271],[r*.491,r*.489,r*.332],q=>blend(tint(accent,.6),accent,q[1]*.52+.58),[],16,9)
  orb([r*-.153,r*.169,r*.573],[r*.12,r*.082,r*.076],white,[],8,5)
 })
}
function trimLine(fn,u0,u1,t0,t1,col,r,steps=20){
 let pts=[]
 for(let j=0;j<=steps;j++){
  let p=fn(u0+(u1-u0)*j/steps,t0+(t1-t0)*j/steps)
  pts.push(p)
 }
 line(pts,r,col,5)
}
function embroider(fn,a,t,d,h,col,scale=1){
 // Small pressed gold twig and split leaves, curving with the fabric.
 trimLine(fn,a,a,t,t+h,col,.006*scale,5)
 for(let j=0;j<2;j++)for(let s of sides){
  let q=t+h*j*.33
  let xx=d*s*(1-j*.25)
  let root=fn(a,q+.12*h)
  let branch=fn(a+xx*.57,q+.21*h)
  let tip=fn(a+xx,q+.5*h)
  path([[...root,.004*scale],[...branch,.014*scale],[...tip,.0001]],j?edge:col,5)
 }
 gem(fn(a,t+h),[.013*scale,.023*scale,.014*scale],edge,[],4)
}
function train(){
 group('Cape',[0,1.69,-.042],'Body')
 let hunter=role===2,med=role===3,knight=role===0
 let tint0=serial>=16?cloth:id===4?'466ac1':id===7?'f7edd8':id===14?'542759':cloth
 let tStart=hunter?1.812:1.328
 // Individual cuts for the four orders. "a" is measured around the body from
 // front center, "q" from edge to belt. The lining and trim share this map.
 const [rEnd,yEnd,open,wave]=[
  [.757,.132,.992,6],[.885,.243,.865,7],[.811,.557,1.52,5],[.845,.479,.827,8],
  [.841,.26,.846,7],[.965,.185,.818,7],[.799,.801,1.448,4],[.899,.405,.794,10],
  [.813,.298,.985,5],[.89,.249,.825,6],[.863,.635,1.645,5],[.827,.574,.788,9],
  [.91,.209,1.154,6],[.922,.192,.778,6],[.626,.535,1.616,5],[.863,.451,.917,7]
 ][id]
 let rTop=hunter?.191:.243
 function hemProfile(a){
  const o=Math.atan2(sin(a-PI),cos(a-PI)),d=abs(o),side=sin(o)
  const peak=(x,w)=>Math.max(0,1-abs(x)/w)**1.46
  const dart=(n)=>pow(abs(sin(o*n)),.97)
  switch(id){
   case 0: return .388*d/PI+.103*dart(3)-.09*peak(d,1.42)
   case 1: return .122*dart(4)+.114*side+.163*peak(o-.42,.34)
   case 2: return .489*peak(o,.657)-.224*side+.12*dart(5)
   case 3: return .155*pow(.5+.5*cos(a*8.),2.)
   case 4: return .414*peak(o,.92)+.18*dart(4.)+.135*d/PI
   case 5: return .063*cos(6*a+.54)+.205*peak(o,.123)+.07*side
   case 6: return .46*peak(o,.71)-.234*peak(d-.82,.667)+.088*side
   case 7: return .103*cos(o*5.)+.101*pow(cos(5.*o),2.)
   case 8: return .29*dart(3.)+.058*cos(6*a)
   case 9: return .205*dart(4.)+.083*side
   case 10: return .256*dart(4.)+.175*side-.188*peak(o+.93,.46)
   case 11: return .22*pow(.5+.5*cos(a*9.),1.221)
   case 12: return .351*(1.-pow(abs(sin(3.*o)),.61))+.049*d
   case 13: return .225*dart(2.)+.072*side+.089*cos(6*o)
   case 14: return .209*peak(o,.76)-.205*peak(d-.621,.636)+.22*peak(d-1.33,.36)
   default: return .207*pow(.5+.5*cos(a*6.),2.)+.036*side
  }
 }
 function clothPoint(a,q){
  let t=1-q
  let f=(1.0-.142*t)*t+.142*pow(t,5)
  let r=rTop+(rEnd-rTop)*pow(f,.866)+(.118*sin(t*PI)),fold=(sin(a*wave+q*.52)+.27*sin(2*a*wave+q))*.086
  let y=tStart-(tStart-yEnd)*t+pow(t,2.375)*(hemProfile(a)+.042*cos(wave*a+.825))
  if(!hunter)y+=pow(t,3)*.132*abs(cos(a*.5))
  const close=hunter?-.24:.04
  let x=sin(a)*r*(1+fold*t)+close*sin(.65*id)*t*t
  let z=cos(a)*r*(.811+fold*t)-.086*t
  if(hunter)z-=.162*t+.056
  return [x,y,z]
 }
 function point(a,q){
  let p=clothPoint(a,q)
  return add(p,[.009*sin(a),0,.009*cos(a)])
 }
 // Satin lining on the inside and an irregular fluted train.
 surface(104,16,(u,v)=>{
  let a=open+u*(TAU-2*open),f=.603+.244*sin(a*wave+v*.52)+.111*cos(a*wave*2-v)+.092*v
  let c=blend(ink,tint(tint0,1.157),min(1,max(.097,f)))
  if(v<.042)c=metal
  return [clothPoint(a,v),c]
 },false)
 surface(104,9,(u,v)=>{
  let a=open+u*(TAU-2*open),p=clothPoint(a,v)
  let c=blend(ink,tint0,.178+.1*sin(a*wave))
  return [[p[0]*.98,p[1]+.003,p[2]*.98],c]
 },false,true)
 trimLine(point,open,TAU-open,.004,.004,edge,.016,128)
 trimLine(point,open,TAU-open,.054,.054,metal,.008,114)
 for(let s of sides){
  let a=s===-1?TAU-open:open
  trimLine(point,a,a,0,1,metal,.014,23)
  trimLine(point,a+s*.052,a+s*.052,.04,.925,edge,.0065,18)
 }
 // A border of intertwined thread and tiny cabochons follows the folds of the cape.
 for(let side of sides){
  for(let row=0;row<4;row++){
   let band=[]
   for(let j=0;j<=12;j++){
    let r=j/12
    let a=side*(open+.066+.121*sin(PI*r))
    band.push(point(a,.184+row*.142+.142*r))
   }
   line(band,.0044,edge,5)
   if(row%2===0){
    let center=point(side*(open+.109),.25+row*.142)
    star(center,.032,warm,4,[0,side*(open+.086),.087])
   }
  }
 }
 for(let i=-2;i<=2;i++){
  let a=PI+i*.269,t=.396-.081*abs(i)
  let p=point(a,t)
  let r=i===0?.073:.036
  local(p,[0,a,0],()=>{
   star([0,0,.006],r,metal,4,[],.41)
   if(i===0)jewel([0,0,.016],.033,accent)
  })
  if(i!==2){
   let thread=[]
   for(let j=0;j<=12;j++){
    let f=j/12.
    thread.push(point(a+f*.269,t+.081*(abs(i)-abs(i+1))*f-.035*sin(PI*f)))
   }
   line(thread,.0042,metal,5)
  }
 }
 // A distinct woven pattern large enough to resolve at board size.
 if(id===13||id===5||id===9||id===1){
  // An overgown falls away from the center, clearing the boots.
  const layers=id===13?2:1
  for(let k=0;k<layers;k++){
   const frill=(a,v)=>{
    const u=Math.abs(Math.atan2(sin(a-PI),cos(a-PI)))
    const amount=(id===13?.159:.27)+k*.195
    const q=amount+(1.-amount)*v+.272*(1.-v)*pow(min(1,u/(PI-open+.092)),2.56)
    let wavelet=sin(15*a+k)*.5+.5
    let p=point(a,q+.029*wavelet*(1.-v))
    let r=(.068+.021*k+.029*wavelet)*(1.-.877*v)
    return add(p,[r*sin(a),.032*cos(7*a)*pow(1-v,2),r*cos(a)])
   }
   const l=open-.097-k*.057,r=TAU-l
   surface(128,12,(u,v)=>{
    let a=l+(r-l)*u
    let c=blend(ink,k||id===13?'bb70c6':tint(cloth,1.26),.476+.18*sin(14*a+v)+.212*v)
    return [frill(a,v),v<.024?edge:c]
   },false)
   trimLine(frill,l,r,.008,.008,metal,.012,152)
   trimLine(frill,l,r,.061,.061,k===0?edge:ink,.008,141)
   for(let a of [l,r])trimLine(frill,a,a,0.,.99,metal,.014,24)
   for(let j=0;j<14;j++){
    const a=l+(j+.5)*(r-l)/14
    star(frill(a,.097),j%2?.033:.048,j%2?accent:edge,4,[0,a,0])
   }
  }
 }
 const repeats=hunter?6:knight?8:med?10:12
 for(let j=0;j<repeats;j++){
  let a=open+(j+.5)*(TAU-2*open)/repeats
  let lift=.073,h=.105+(j%2?.086:.008)
  if(school===2){
   embroider(point,a,lift,.123,h+.074,j%2?metal:edge,1.199)
  }else if(school===0){
   const flame=side=>[[0,0],[-.098*side,.068],[-.033*side,.133],[0,.177]].map(([da,dq],t)=>[...point(a+da,lift+dq),[.004,.022,.012,.001][t]])
   for(let s of sides)path(spline(flame(s),4),s>0?metal:edge,7)
   gem(point(a,.144),[.022,.048,.022],accent,[0,a,0])
  }else if(school===1){
   star(point(a,lift+.047),j%2?.059:.032,j%2?edge:metal,4,[0,a,.035],.343)
   if(j%2){
    trimLine(point,a-.141,a,lift+.222,lift+.127,metal,.008,13)
    trimLine(point,a+.141,a,lift+.222,lift+.127,metal,.008,13)
   }
  }else{
   for(let s of sides){
    trimLine(point,a,a+s*.121,lift+.011,lift+h,edge,.008)
    trimLine(point,a+s*.121,a,lift+h,lift+1.44*h,metal,.008)
   }
   gem(point(a,lift+.77*h),[.026,.058,.018],accent,[0,a,0])
  }
 }
 if(!hunter){
  for(let j of sides){
   const panelFn=(a,v)=>{
    let f=1-v,theta=j*(.143+.18*f+a*.774)
    let x=(.288+f*.365)*sin(theta)
    let z=(.232+f*.246)*cos(theta)-.042*f
    let y=1.344-f*(.255+.196*a+.192*sin(PI*.76*a))
    return [x,y,z]
   }
   surface(20,6,(u,v)=>{
    let c=blend(tint0,ink,.26+.129*sin(u*14))
    return [panelFn(u,v),v<.05?metal:c]
   },false,j<0)
   trimLine(panelFn,0,1,0,0,metal,.012)
   trimLine(panelFn,0,1,.078,.078,edge,.005)
   trimLine(panelFn,.001,.001,0,1,metal,.011)
   trimLine(panelFn,1,1,0,1,metal,.012)
  }
 }
}
function hem(bottom,width,fill,trim0,pleats,q0){
 const fn=(a,q)=>{
  let t=1-q,b=sin(a*pleats+.101),f=.053*b*t*t,sy=.027*cos(a*pleats)*t
  let r=(.236+(width-.236)*pow(t,.816))*(1+f)
  let y=bottom+q*(1.299-bottom)+sy
  return [r*sin(a),y,r*.819*cos(a)]
 }
 surface(pleats*6,9,(u,v)=>{
  let a=u*TAU,p=fn(a,v),b=sin(a*pleats)
  let c=tint(fill,.797+.162*b+.063*cos(a*3))
  return [p,v<.02?trim0:c]
 })
 trimLine(fn,0,TAU,0,0,trim0,.014,pleats*7)
 if(q0)trimLine(fn,0,TAU,.117,.117,edge,.0054,pleats*6)
}
function torso(){
 group('Body',[0,1.219,0])
 const mail=role===0,med=role===3,hunter=role===2,mage=role===1
 const dress=serial===20?'d8fff7':serial===22?'0d697c':serial===28?'ffe2ac':serial===23?'edefff':id===4?'d4e2ff':id===6?'334588':id===2||id===10||med?ivory:cloth
 let neck=[1.973,.117,.102]
 lathe([[1.745,.161,.122],[1.881,.129,.101],neck,[2.109,.119,.103]],skin,20)
 // Long sculpted doublet, separate under-bust band and braided piping.
 const t=[[1.103,.252,.172],[1.254,.244,.176],[1.36,.206,.156],[1.449,.191,.15],[1.542,.215,.178],[1.643,.251,.219],[1.716,.266,.21],[1.788,.242,.167],[1.846,.198,.134],[1.887,.127,.106]]
 lathe(t,dress,36,([x,y,z],c,a,j)=>{
  const f=cos(a)
  z+=.025*max(0,1-abs(y-1.705)/.167)*pow(abs(sin(2*a)),1.4)
  let v=blend(dress,trim,.163+.082*sin(a*14))
  let col=(j<=4&&j>=2)?pal:v
  if(j===9||j===0)col=ink
  return [[x,y,z],col]
 })
 const corset=serial===20?'2c9196':id===4?silver:pal
 lathe([[1.228,.267,.191],[1.319,.237,.176],[1.39,.215,.165],[1.454,.209,.161],[1.529,.233,.191],[1.597,.261,.224]],corset,32,([x,y,z],c,a,j)=>{
  return [[x,y-(j===0?.076:j===5?.041:0)*pow(abs(cos(a)),7),z],j===5||j===0?metal:blend(ink,corset,.699+.23*sin(a*7.65))]
 })
 for(let s of sides){
  line([[s*.207,1.824,.09],[s*.242,1.712,.145],[s*.189,1.622,.186],[s*.128,1.53,.175],[s*.112,1.373,.158],[s*.171,1.23,.158]],.0092,metal,6,4)
  line([[0,1.548,.221],[s*.087,1.593,.214],[s*.19,1.609,.17],[s*.255,1.627,.083]],.013,edge,7,3)
  line([[0,1.718,.217],[s*.079,1.793,.179],[s*.171,1.784,.167],[s*.241,1.76,.094]],.015,metal,7,5)
  line([[0,1.682,.236],[s*.079,1.763,.201],[s*.171,1.759,.179],[s*.247,1.72,.11]],.0065,edge,6,5)
  line([[0,1.885,.144],[s*.103,1.849,.131],[s*.207,1.803,.133],[s*.285,1.731,.081]],.018,ink,7,3)
  line([[0,1.877,.154],[s*.103,1.841,.145],[s*.207,1.794,.149],[s*.285,1.72,.09]],.008,edge,6,3)
  for(let j=0;j<3;j++){
   let y=1.293+.074*j,z=.184+.027*(j/2)**2
   let x=j===0?.069:.056
   rod([s*x,y,z],[-s*.06,y+.07,z+.009],.007,metal,6)
   orb([s*x,y,z+.007],.014,edge,[],7,5)
  }
 }
 lathe([[1.865,.157,.139],[1.889,.164,.139],[1.947,.145,.128],[1.962,.139,.123]],ink,25)
 for(let y of [1.879,1.957])loop([0,y,0],y>1.92?.144:.161,y>1.92?.127:.139,.009,metal)
 jewel([0,1.893,.146],.058)
 jewel([0,1.592,.225],.042)
 loop([0,1.283,0],.254,.18,.038,brown,[.05,0,.132])
 for(let off of [-.035,.035])loop([0,1.283+off,0],.259,.187,.009,metal,[.05,0,.132])
 for(let j=-3;j<=3;j++)orb([.265*sin(.46*j),1.275+.023*sin(j*.46),.212*cos(j*.46)],.016,metal,[],8,5)
 jewel([0,1.254,.204],.073)
 if(hunter){
  loop([0,1.237,0],.278,.22,.03,brown,[0,0,-.206])
  loop([0,1.264,0],.285,.226,.008,gold,[0,0,-.206])
  jewel([.104,1.231,.212],.045,metal)
 }
 if(med){
  hem(.288,.69,id===15?'7e4869':'d0bcab',id===15?'dda3c7':ivory,23,false)
  hem(.416,.682,id===15?'d991b5':id===7?'2693a2':ivory,id===15?'ffe6f2':ivory,18,true)
  hem(.552,.66,id===15?'f4c6df':id===7?'329eaf':ivory,gold,16,true)
  const fn=(a,v)=>{
   let d=1-v,rad=.264+d*.433
   return [rad*sin(a),1.244-(.655-.16*abs(a))*d,.023+rad*.846*cos(a)+.077*sin(PI*v)]
  }
  if(id!==15)surface(20,14,(u,v)=>[fn((u-.5)*.91,v),u<.095||u>.905||v<.02?edge:ivory],false)
  if(id!==15){
  for(let j of sides)trimLine(fn,.408*j,.408*j,0,1,metal,.0092)
  trimLine(fn,-.433,.433,.042,.042,metal,.01)
  embroider(fn,0,.07,.162,.269,gold)
  for(let j of sides)embroider(fn,.249*j,.075,.107,.168,gold,.775)
  }else{
   hem(.722,.594,'e0a1ce','fff0ef',14,true)
   hem(.889,.493,'ad68aa','ffe6e0',12,true)
   ribbon([0,1.207,.312],.223,'842f71',[0,0,.049])
   jewel([0,1.217,.416],.059,accent)
  }
 }else{
  let bottom=hunter?.972:mail?.917:.928
  hem(bottom-.064,.366,mail?ivory:ink,mail?ivory:oldgold,24,false)
  hem(bottom,.392,dress===ivory?cloth:dress,metal,16,true)
 }
 if(id===4||id===8){
  let len=id===8?.561:.886
  const tab=(a,v)=>{
   let d=1-v,r=.263+.061*d+.179*sin(min(1,d*2)*.5*PI)
   return [a*(.102+d*.041),1.208-d*(len-.125*abs(a)),r+.036-.074*d]
  }
  surface(14,15,(u,v)=>[tab(2*u-1,v),u<.06||u>.94||v<.03?gold:id===4||id===8?ivory:cloth],false)
  trimLine(tab,-1,1,.01,.01,metal,.012)
  embroider(tab,0,.087,.61,.284,metal,.832)
  jewel(tab(0,.404),.066)
 }
 if(mail){
  for(let s of sides){
   for(let j=0;j<2;j++){
    local([s*(.332+.07*j),1.144-.102*j,0],[0,0,s*.411],()=>{
     let r=.16+.03*j
     lathe([[-.097,r,.212,0,0,gold],[-.072,r,.211],[-.012,r*.926,.195],[.087,r*.39,.086]],id===4?silver:cloth,16)
     loop([0,-.097,0],r,.211,.012,edge)
     star([s*.044,-.021,.199],.062,metal)
    })
   }
  }
 }
}
export function apparel(){
 torso()
 sash()
 train()
}
// Asymmetric weight shift, fitted boots with sculpted toe caps, straps and laces.
export function boots(s){
 let pivot=[s*.136,1.204,0]
 group(s>0?'LegL':'LegR',pivot,'Body')
 let armored=role===0,high=role===2||id===5,laced=role===3||role===2||id===5
 let x=s*(role===3?.19:role===0?.219:role===2?.219:.205),z=s===-1?.086:-.044
 let leather=id===5?ink:role===1?pal:id===14?(serial>=16?ink:'301a43'):brown
 let shoe=armored?(id===12?'523f67':silver):leather
 let sock=id===5||id===1||id===10||id===2?'ffeee0':id===14?(serial===17||serial===29?'fff3ec':serial>=16?pal:'483955'):id===3||id===7||id===11?'fff3ea':'372338'
 const h=armored?.612:role===3?.38:id===14?.55:.537
 let q=(t,d=0)=>[x*(1-t)+pivot[0]*t,t*1.2,z*(1-t)+d]
 // The stockings taper around the knee, then rise under the hem.
 path([[...q(h/1.2-.117,.012),.058,.054],[...q(h/1.2-.05,.018),.071,.075],[...q(h/1.2+.011,.028),.074,.078],[...q(.554,.038),.086,.087],[...q(.653,.021),.098,.099],[...q(.851),.123,.116],[...q(1),.117,.124]],sock,18)
 if(role!==3){
  loop(q(.675,.019),.103,.099,.014,oldgold,[0,0,s*.094])
  loop(q(.7,.012),.109,.109,.017,leather,[0,0,s*.094])
  star(add(q(.686),[0,0,.127]),.034,edge)
 }
 local([x,0,z],[0,s*(s>0?.105:.215),s*(role===3?.024:.076)],()=>{
  orb([0,.101,.078],[.103,.083,.157],shoe,[.19,0,0],18,10)
  lathe([[.014,.064,.105,0,.134],[.023,.092,.122,0,.134],[.042,.101,.127,0,.132],[.071,.094,.124,0,.126]],tint(shoe,.625),20)
  orb([0,.078,.179],[.101,.06,.097],(q)=>blend(tint(shoe,.61),shoe,.596+.436*q[1]),[0,0,0],19,9)
  line([[-.086,.09,.146],[-.06,.127,.174],[0,.148,.18],[.06,.126,.174],[.086,.09,.146]],.009,armored?gold:oldgold,7,4)
  orb([0,.049,.149],[.102,.046,.118],tint(shoe,.43),[0,0,0],16,8)
  loop([0,.049,.137],.099,.122,.009,metal,[.096,0,0],22)
  lathe([[.008,.041,.044,0,-.037],[.059,.044,.051,0,-.037],[.117,.072,.084,0,-.022],[.181,.074,.098,0,0]],leather,14)
  loop([0,.014,-.044],.042,.042,.008,metal,[],16)
  lathe([[.077,.09,.112,0,.044],[.148,.085,.115,0,.026],[.233,.075,.077],[.283,.076,.077],[h*.842,.1,.096],[h,.099,.11]],shoe,18,([xx,y,zz],c,a,j)=>{
   let top=j===5
   return [[xx,y+(top?.082*pow(max(0,cos(a)),5):0),zz+max(0,y-.288)*.109],blend(c,ink,.112+.074*sin(7*a))]
  })
  for(let j=0;j<2;j++){
   let pts=[]
   for(let i=0;i<=28;i++){
    let a=i/28*TAU
    pts.push([.104*sin(a),h+.082*(pow(max(0,cos(a)),5))-.036*j,.112*cos(a)+(h-.288)*.1])
   }
   line(pts,j?.007:.013,j?oldgold:edge,6)
  }
  if(laced){
   let times=h>.45?5:3
   for(let i=0;i<times;i++){
    let y=.195+i*(h-.201)/times,d=.088+.048*i/times
    for(let j of sides)line([[j*.042,y,d],[.003,y+.025,d+.009],[-j*.042,y+.057,d+.009]],.0055,edge,5)
   }
  }
  if(armored){
   gem([0,.408,.108],[.091,.22,.064],tint(silver,.879))
   gem([0,.577,.118],[.127,.178,.081],metal)
   gem([0,.579,.153],[.102,.142,.07],shoe)
   star([0,.584,.214],.079,edge)
   jewel([0,.585,.226],.033,accent)
   for(let o of sides){
    line([[o*.011,.529,.175],[o*.051,.44,.154],[o*.025,.372,.158],[0,.274,.137]],.0075,gold,6,5)
    rod([o*.027,.394,.156],[o*.063,.42,.144],.005,edge,6)
   }
  }else jewel([0,h-.024,.126],.056)
  loop([0,.195,.009],.086,.096,.017,metal)
  jewel([0,.193,.104],.045)
  line([[-.083,.092,.123],[0,.118,.202],[.079,.09,.139]],.007,gold,5,3)
 })
}
function capelet(){
 let mat=id===7?'f1ebd6':id===6?'26203b':cloth
 function cape(a,u){
  let t=1-u
  let w=.181+pow(t,.764)*.329
  let d=.204+.197*pow(t,.884)
  let y=1.981-(.293-.162*cos(a))*t+.027*t*cos(5*a)
  return [sin(a)*w,y,cos(a)*d-.026*t]
 }
 surface(48,10,(u,v)=>{
  let a=u*TAU,w=.91+.076*cos(a*7)+.04*cos(v*19)
  return [cape(a,v),tint(mat,w)]
 })
 trimLine(cape,0,TAU,.02,.02,metal,.011,49)
 trimLine(cape,0,TAU,.119,.119,edge,.006,49)
 for(let a of [-.66,.66])ornament(cape(a,.311),.061,[0,a*.5,0],6)
 jewel([0,1.833,.36],.079,accent,[0,0,.06])
}
function palm(p,s,open,bare){
 const skin0=bare?skin:ink
 local(p,open?[.38,-.33*s,.24*s]:[.26,.092*s,.192*s],()=>{
  orb([0,0,0],[.078,.089,.062],skin0,[],13,7)
  for(let j=-1.5;j<2;j+=1){
   let q=j*.033
   if(open){
    path([[q,-.027,.008,.018],[q*1.125,-.064,.019,.018],[q*1.33,-.129+.019*abs(j),.007,.012],[q*1.43,-.165+abs(j)*.019,.001,.004]],bare?skin:flush,7)
   }else{
    path([[-s*.009,q,-.042,.022],[s*.045,q,-.047,.021],[s*.078,q,-.003,.024],[s*.064,q,.053,.024],[s*.006,q,.076,.018]],skin0,8)
   }
  }
  let top=open?-.082:.009
  path([[-s*.044,.03,.02,.023],[-s*.071,.009,.034,.025],[-s*.085,top,.038,.016]],skin0,7)
 })
}
export function arm(s,arms){
 const l=s>0,knight=role===0,hunter=role===2,med=role===3,mage=role===1
 const name=l?'ArmL':'ArmR',hold=l||id===14
 const p=[s*.254,1.792,.018]
 let elbow=[s*.414,1.513,.055],hand=[s*.552,1.259,.239]
 if(l){
  if(med)hand=[.71,1.678,.479]
  else if(knight)hand=[.491,1.51,.334]
  else if(mage)hand=[id===1?.677:.763,1.533,.432]
  else hand=[.619,1.416,.371]
 }
 if(id===14||(!l&&knight))hand=[s*.543,1.169,.282]
 if(id===6&&!l)hand=[-.115,1.463,.389]
 if(id===1&&!l){elbow=[-.508,1.513,.069];hand=[-.287,1.337,.236]}
 const side=l?'L':'R'
 arms[side]={p,elbow,hand}
 group(name,p,'Body')
 const q=mix(p,elbow,.475),a=mix(elbow,hand,.65),b=mix(elbow,hand,.904)
 let base=id===14?(serial>=16?cloth:'512843'):id===15?'926386':med||hunter?ivory:mage?pal:ink
 let under=mage?pal:base
 orb(p,.092,mage?skin:under)
 path([[...p,.081],[...q,.081],[...elbow,.072],[...mix(elbow,hand,.37),.068],[...hand,.043]],under,12)
 bindTo('UpperArm_'+side)
 orb(elbow,.072,base)
 if(knight){
  // Three overlapping curved pauldrons and articulated gauntlets.
  let plate=id===4?silver:pal
  for(let i=0;i<3;i++){
   let r=.16-.011*i
   local(add(mix(p,elbow,.157+i*.166),[s*.021,.017,-.004]),[0,0,.428*s],()=>{
    lathe([[-.071,r,.142],[-.049,r*.972,.14],[.013,r*.967,.131],[.075,r*.676,.097],[.117,.011,.016]],plate,18)
    loop([0,-.068,0],r,.145,.012,gold,[],20)
   })
  }
  jewel([s*.346,1.759,.162],.059,accent,[0,.234*s,0])
  for(let j of [0,1]){
   let yy=1.79-j*.059
   line([[s*.224,yy+.01,.095],[s*.296,yy,.147],[s*.404,yy-.052,.152],[s*.467,yy-.028,.044]],.007,edge,6,4)
  }
  for(let j=0;j<3;j++)orb([s*(.327+j*.048),1.666-.014*j,.159],.014,gold,[],8,5)
  bindTo('Forearm_'+side)
  path([[...elbow,.114],[...mix(elbow,hand,.24),.101],[...a,.061],[...b,.087]],id===12?pal:silver,12)
  for(let t of [.07,.208,.79,.893]){
   let radius=t<.5?.114:.088
   rod(mix(elbow,hand,t),mix(elbow,hand,t+.06),radius,metal,14)
  }
 }else{
  if(!mage){
   let radius=hunter?.112:.129
   orb(q,[radius,.151,radius],(dir,a,v)=>blend(tint(base,.707),base,.626+.225*v+.157*cos(9*a)),[0,0,s*.435],20)
   loop(mix(p,q,.876),radius*.959,radius*.981,.014,hunter?ink:cloth,[0,0,s*.428])
   loop(mix(q,elbow,.571),radius*.83,radius*.84,.016,gold,[0,0,s*.428])
  }else{
   rod(p,mix(p,elbow,.39),.083,skin,16)
   rod(mix(p,elbow,.245),mix(p,elbow,.59),.105,cloth,16)
   rod(mix(p,elbow,.253),mix(p,elbow,.308),.112,metal,18)
   rod(mix(p,elbow,.568),mix(p,elbow,.612),.111,edge,14)
   rod(mix(p,elbow,.35),mix(p,elbow,.396),.099,metal,14)
   star(add(q,[0,0,.104]),.041,edge)
  }
  bindTo('Forearm_'+side)
  if(hunter){
   orb(elbow,.081,brown,[],12,8)
   path([[...elbow,.081],[...a,.067],[...b,.079]],id===14?ink:brown)
   rod(a,b,.078,pal)
   rod(mix(elbow,hand,.796),b,.08,metal)
   jewel(add(a,[0,0,.062]),.035)
  }else{
   let lower=med&&id!==7?ivory:id===7?'f5faff':cloth
   const end=mix(elbow,hand,.823)
   orb(elbow,.091,lower,[],14,9)
   rod(elbow,mix(elbow,hand,.818),.084,lower,16)
   const sleeve=(t,v)=>{
    let f=1-v,w=.107+.074*f*f,fl=.014*sin(9*t)*f
    let center=mix(q,end,f)
    let hang=f**2*max(0,-sin(t))*(mage?.218:.127)
    const lift=med&&s>0?.157*f:.038*f
    return add(center,[s*(w*.724+fl-lift*.312)*sin(t),-hang+(.033+lift*.639)*sin(t),(w+fl)*cos(t)])
   }
   // Keep the shoulder seam with the upper arm, even as a wide bell sleeve turns.
   surface(42,14,(u,v)=>{bindTo('sleeve:'+v);return [sleeve(u*TAU,v),tint(lower,.836+.157*sin(u*TAU*9))]},true,s<0)
   bindTo('Forearm_'+side)
   cuffStitches(s,sleeve)
   trimLine(sleeve,0,TAU,.02,.02,gold,.013,56)
   trimLine(sleeve,0,TAU,.088,.088,edge,.007,56)
   if(mage)jewel(sleeve(1.5*PI,0),.041)
   rod(mix(elbow,hand,.857),mix(elbow,hand,.939),.069,metal,12)
  }
 }
 bindTo('Hand_'+side)
 const open=!hold&&!knight&&id!==6
 palm(hand,s,open,!knight&&id!==14)
 return hand
}
export function finishApparel(){
 group('Body')
 if((role===2||role===3)&&id!==14)capelet()
 if(id===14){
  group('Streamers',[0,1.885,-.051],'Body')
  scarf(serial)
  group('Body')
 }
 if(role===2&&id!==14){
  // Pocket quiver and fletching.
  local([-.38,1.006,.101],[0,.252,-.147],()=>{
   lathe([[-.219,.076],[-.186,.087],[.102,.104],[.137,.114]],brown,14)
   for(let y of [-.172,.075,.136])loop([0,y,0],.103,.102,.012,gold)
   for(let j=-1;j<=1;j++){
    rod([j*.037,0,0],[j*.071,.317,.004],.009,gold)
    path([[j*.057,.203,.003,.02],[j*.074,.316,.004,.035],[j*.084,.359,.005,.003]],cloth,6)
   }
  })
 }
}
function flower(p,r,c,rot=[]){
 local(p,rot,()=>{
  for(let i=0;i<8;i++){
   let a=i*PI/4
   orb([r*.66*sin(a),r*.66*cos(a),0],[r*.246,r*.553,r*.204],c,[0,0,-a],8,5)
  }
  orb([0,0,r*.162],r*.39,gold,[],10,6)
 })
}
function bonnet(){
 const c=id===3?'a11b38':'f3eee6'
 // Open hood over a shaped, hanging cowl. It frames the temples and closes behind the neck.
 function drape(t,v){
  let x=(.678+.048*sin(v*PI))*sin(t)*pow(cos(v*1.567),.889)
  let y=2.514+(.663+.063*sin(v*PI))*cos(t)*pow(cos(v*1.568),.832)
  let z=.268+.141*cos(t)*cos(v*1.568)-1.055*sin(v*1.568)
  let f=.019*sin(t*7)*sin(v*PI)
  return [x+f,y+f,z-.022*abs(cos(t))*sin(v*PI)]
 }
 surface(64,24,(u,v)=>{
  let a=u*TAU-PI
  return [drape(a,v),tint(c,.882+.078*cos(a*9)*sin(PI*v)+.041*cos(PI*v))]
 })
 const band=(a,t)=>{
  let p=drape(a,t)
  return [p[0]*1.01,p[1]+.008*cos(a),p[2]+.003]
 }
 trimLine(band,-2.338,2.338,0,0,metal,.013,58)
 trimLine(band,-2.308,2.308,.092,.092,metal,.009,58)
 for(let j=-10;j<=10;j++)embroider(band,j*.194,.013,.082,.061,metal,.662)
 for(let j=-6;j<=6;j++){
  const a=j*.265
  const p=band(a,.125)
  star(p,.028,edge,4,[-.51,0,-a],.384)
  for(let s of sides){
   const sew=[]
   for(let k=0;k<=7;k++){
    let t=k/7
    sew.push(band(a+s*t*.132,.13+.043*sin(PI*t)))
   }
   line(sew,.0046,metal,6)
  }
 }
 for(let s of sides){
  const anchor=band(s*1.36,.009)
  tassel(add(anchor,[.008*s,.025,.038]),.956,accent)
 }
 for(let j=-16;j<=16;j++){
  let a=j*.127,p=band(a,.008)
  orb(add(p,[-.017*sin(a),-.015*cos(a),-.013]),[.039,.029,.018],ivory,[0,0,-a],8,5)
 }
 for(let s of sides){
  let p=band(s*1.937,.014)
  ornament(p,.074,[0,.406*s,0])
 }
 if(id===7){
  path(spline([[.109,2.843,-.351,.15,.131],[-.303,2.959,-.347,.193,.167],[-.578,2.823,-.338,.115,.13],[-.715,2.529,-.275,.064,.054],[-.761,2.243,-.213,.028,.027]],5),c,15)
  orb([-.762,2.241,-.211],.117,ivory)
 }
 local([0,2.494,-.815],[0,PI,0],()=>{
  star([0,0,0],.108,metal,8,[],.487)
  for(let j=0;j<4;j++){
   let a=j*PI/2
   gem([.161*sin(a),.161*cos(a),-.011],[.034,.069,.021],gold,[0,0,-a])
  }
 })
}
function magus(){
 let c=cloth
 let hot=id===1
 let brimTone=id===5?blend('283579',cloth,.39):id===9?'216744':id===13?'693389':'ba1a28'
 local([0,2.968,-.04],[-.069,-.222,id===13?.176:.282],()=>{
  function brim(a,t){
   let r=.418+.702*t
   let y=.024-.187*t+.051*t*t+.069*cos(a*3-.9)*pow(t,1.6)+.036*sin(4*a+.3)*t*t
   return [sin(a)*r,y,cos(a)*r*.873]
  }
  surface(84,18,(u,v)=>{
   let a=u*TAU,t=1-v,p=brim(a,t)
   return [p,tint(brimTone,.88+.065*sin(9*a)+.077*t)]
  })
  surface(84,12,(u,v)=>{
   let a=u*TAU,p=brim(a,1-v)
   return [add(p,[0,-.021,0]),blend(ink,cloth,.257+.113*sin(a*4))]
  },true,true)
  trimLine(brim,0,TAU,1,1,gold,.017,108)
  trimLine(brim,0,TAU,.967,.967,edge,.0063,108)
  for(let j=0;j<30;j++){
   let a=(j+.5)*TAU/30
   let p=brim(a,.841)
   if(j%2===0)star(add(p,[0,.008,0]),.043,warm,4,[-1.55,-a,0])
   else{
    let q=brim(a,.884)
    line([brim(a-.091,.807),q,brim(a+.091,.807)],.009,gold,5,3)
    gem(q,.023,edge)
   }
  }
  let nodes=[[.002,0,-.023,.613,.567],[.023,.15,-.032,.532,.478],[.049,.307,-.048,.448,.413],[.016,.412,-.072,.379,.331],[-.091,.533,-.102,.295,.26],[-.228,.624,-.136,.236,.19],[-.424,.646,-.128,.164,.156],[-.57,.56,-.145,.115,.102],[-.667,.447,-.137,.079,.074],[-.836,.402,-.09,.047,.038],[-.906,.316,-.077,.005,.003]]
  path(spline(nodes,3),(a,i)=>blend(ink,brimTone,.705+.119*cos(a*6+i*.43)+.124*sin(i*1.124)),36)
  lathe([[-.013,.62,.597,0,-.016,gold],[.008,.62,.597,0,-.016,gold],[.027,.619,.59,0,-.016,ink],[.166,.573,.534,.019,-.018,ink],[.214,.555,.51,.019,-.027,gold],[.224,.554,.506,.019,-.027,warm]],ink,48)
  for(let j=0;j<18;j++){
   let a=j*TAU/18
   star([.6*sin(a)+.012,.104,.567*cos(a)-.014],.034,edge,4,[0,a,.11])
   if(j%3!==1)star([.449*sin(a)+.024,.317,.421*cos(a)-.043],.038,warm,5,[0,a,.164],.45)
  }
  goldCords(brim,brimTone)
  let x=id===5?-.181:-.106
  if(id===9){
   for(let i=-3;i<=2;i++){
    let a=i*.324-.24
    orb([sin(a)*.581,.132,.579*cos(a)],[.104,.173,.051],'63aa37',[0,a,-.688])
    flower([.602*sin(a),.118+.054*sin(6*a),.593*cos(a)],i%2?.108:.094,i%3?'fff4d7':'ffe037',[0,a,0])
   }
  }else{
   ornament([x,.149,.553],.221,[0,-.268,0],10)
   if(id===5){
    cabochon([x-.016,.151,.655],.112,'39cfe0',[0,-.26,0])
    for(let s of sides){
     const drape=[]
     for(let i=0;i<=22;i++){
      let t=i/22,angle=-.327+s*t*1.746
      let y=.159-.144*sin(PI*t)+.049*t
      let r=.645-y*.253
      let p=[.012+r*sin(angle),y,-.018+r*.964*cos(angle)]
      drape.push(p)
      if(i%2===1)orb(p,i===11?.021:.014,edge,[],8,5)
      if(i===11)gem(add(p,[0,-.034,.01]),[.02,.043,.018],accent)
     }
     line(drape,.0065,gold,6,1)
    }
   }
   if(hot){
    path([[x,.149,.656,.055],[x,.22,.673,.091],[x-.032,.302,.671,.057],[x+.025,.397,.645,.025],[x+.042,.455,.612,.001]],'ff7112',9)
    star([x,.22,.755],.073,'fff6ae',5)
   }
   if(id===13){
    batwing()
    gem([x-.018,.154,.656],[.152,.173,.067],gold,[0,-.186,.096])
    gem([x-.026,.155,.679],[.119,.135,.079],'ce68ec',[0,-.193,.096])
    star([x-.038,.201,.733],.052,'fff2fa')
   }
  }
  line([[x,.136,.582],[-.291,.019,.629],[-.547,-.073,.719],[-.713,-.129,.735]],.012,gold,7,5)
  local([-.709,-.116,.737],[0,0,-.286],()=>{
   rod([0,.015,0],[0,-.115,0],.011,gold)
   drop([0,-.146,0],.061,accent)
  })
  if(id!==13)local([-.902,.316,-.077],[0,0,-.281],()=>{
   rod([0,.012,0],[0,-.155,0],.009,metal)
   orb([0,-.05,0],.041,edge,[],9)
   drop([0,-.212,0],.068,accent)
  })
 })
}
export function headwear(){
 if(id===0){beret();return true}
 if(id===3||id===7){bonnet();return true}
 if(role===1){magus();return true}
 return false
}



import {mushroom,grimoire,alleyCat,featheredCap} from './accessories.mjs'
import {lion} from './insignia.mjs'
import {blade,drop,tassel,flask,bowDetails,moonGold,cabochon,crossbow} from './heirloom.mjs'
import {drawFace} from './face.mjs'
import {patterns,crest,weaponCharm,ringBlade,berryShield} from './expansion.mjs'
// Sculptures for 魔女夜宴. Boots to crown = 3.0, chin to crown = 1.0.
// Coordinates are in head lengths; hats, ears, tufts and other extras are outside the measure.
import {PI,TAU,sin,cos,abs,sqrt,min,max,pow,add,sub,mul,mix,blend,tint,rotate,
 begin,group,bindTo,local,surface,lathe,orb,path,spline,rod,line,loop,panel,block,gem,star,write,hairShape} from './shape.mjs'
import * as atelier from './detail.mjs'
const styles=[
 // hair, shadow, cloth, dark trim, accent, eyes, highlight, hairstyle
 ['e04643','871336','b7253c','480f2c','ffb730','fb4833','ff9780','bob'],
 ['ff9040','b22b17','e5402a','711434','ffcc32','ff9724','ffdc70','curl'],
 ['f48ab0','a23164','cf2851','4c1539','ffbc42','eb4691','ffd5db','pony'],
 ['ffd572','b4642a','b21f41','64132d','ff931a','65bf6e','fff1b6','twirl'],
 ['b7e3ff','698ccb','377cd4','153265','66efff','338bff','ffffff','braid'],
 ['e8eaff','878cc5','394895','181840','39e0e8','ffab25','ffffff','wave'],
 ['425ca5','16153c','283863','14182f','6bbfff','578cff','87aaf1','bob'],
 ['3cc9cf','126888','368cbe','193867','65f7ff','0aa4ae','aefffa','braids'],
 ['577e36','193537','418153','0d3940','ffbc41','9bcd53','beda61','braid'],
 ['78dfb3','29787b','218558','093b38','9ff13b','29b771','d5ffba','curl'],
 ['b16d48','582438','589633','153f38','c8e945','84bd38','ffbf70','pony'],
 ['ffea79','c08a30','527b32','25402d','ff5839','8abf25','fffbbc','wave'],
 ['b13e84','6b214c','7d387f','361435','e976ff','cd57ee','e89cff','curl'],
 ['58416a','201129','7540a3','301736','dd66ff','c07afa','a672ad','wave'],
 ['f9edff','b199c7','673175','29152f','ed61c7','fc5598','fffefe','bob'],
 ['a44295','501a68','8248ac','321643','fb96ff','b24fed','ee97d3','buns']
]
const black='261b37',ivory='fff3d9',white='fffffb',gold='f3bb4f',warm='ffdf84',silver='d8efff',edge='ffe990',oldgold='aa5c29',darkGold='ad5c26'
const sides=[-1,1]
let id,school,role,hair,shade,cloth,ink,accent,eyes,shine,cut,metal
// A pair of low tied tresses for Lulu.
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
function twinBuns(){
 const count=11
 for(let i=0;i<count;i++){
  const a=(i/(count-1)-.5)*PI*.955
  const s=sin(a),t=-cos(a),j=(i%3-1)
  let pts=[[s*.18,2.98,t*.21,.082,.061],[s*.416,2.849,t*.418-.018,.126,.117],[s*.478,2.56,t*.461-.071,.136,.12],[s*.487,2.293,t*.452-.061,.129,.117]]
  pts.push([s*.467,2.145,t*.411-.041,.112,.098],[s*(.387+.095*j),2.07,t*.399-.08,.003,.003])
  lock(pts,i*.117,[s,0,t])
 }
 for(let s of sides){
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
 if(id===11){
  mushroom()
 }else if(id===2||id===10||id===15){
  let dir=id===2?-1:1,col=id===10?cloth:ink
  local([id===15?-.207:dir*.225,2.957,.114],[-.18,dir*.24,id===15?.286:-dir*.268],()=>{
   if(id===15){
    lathe([[-.031,.01],[-.022,.292],[.032,.287],[.043,.186],[.304,.209],[.317,.004]],black)
    loop([0,.093,0],.19,.19,.031,accent)
    orb([0,.142,.185],[.102,.1,.054],white)
    block([0,.064,.204],[.102,.047,.045],white)
    for(let s of sides)orb([s*.04,.137,.237],.026,black)
   }else{
    let r=id===10?.511:.291
    lathe([[-.029,.068,.067],[.014,r*.895,r*.835],[.056,r*1.049,r*.995],[.113,r*.986,r*.962],[.192,r*.707,r*.71],[.242,.038,.041],[.245,.001,.001]],col,44,([x,y,z],c,a,j)=>{
     let f=sin(3*a-.53)*.031
     return [[x,y+f,z],blend(ink,id===2?'652a32':'89883c',.636+.207*cos(4*a+.68)+.068*j)]
    })
    loop([0,.063,0],r*1.042,r*.99,.017,gold,[.053,0,.007],38)
    featheredCap(id)
   }
  })
 }else if(id===14){
  alleyCat()
 }else{
  atelier.circlet()
  for(let s of sides){
   if(id===8){
    line([[s*.322,2.716,.127],[s*.49,2.889,.204],[s*.614,3.157,.162],[s*.574,3.379,.059]],.041,'8e5329',8,3)
    line([[s*.589,3.099,.16],[s*.772,3.198,.081],[s*.811,3.336,.022]],.029,'996639',8,3)
    line([[s*.606,3.144,.153],[s*.48,3.209,.133],[s*.46,3.267,.099]],.024,'81522b',8,3)
    for(let i=0;i<4;i++)blossom([s*(.45+.061*i),2.794+i*.059,.221],.071,i%2?ivory:'cbe862')
    for(let i=0;i<6;i++)orb([s*(.518+.059*i),3.153+.051*sin(i*.96),.104],[.044,.092,.045],i%2?cloth:'82a935',[0,0,s*(i%2?.478:-.524)])
   }else if(id===12){
    const horn=spline([[s*.38,2.746,.051,.164],[s*.541,2.873,.017,.153],[s*.607,3.094,.012,.134],[s*.527,3.238,.042,.096],[s*.363,3.368,.098,.004]],8)
    path(horn,(a,i)=>blend('270d34','ab4393',.459+.277*cos(a*2-.6)+.16*cos(i*1.32)),21)
    for(let i of [3,8,13,18,23,28]){
     const steps=horn.slice(i-1,i+2).map(p=>[...p.slice(0,3),p[3]+.009])
     path(steps,i===8?gold:'4c1b48',18)
    }
   }
  }
 }
}
// Weapon pivots follow the matching hand in Godot.
function weapon(p,s,serial){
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
   // The board camera sees the reverse side of the shield.
   for(let i=0;i<8;i++){
    const f=shape2[i],g=shape2[(i+1)%8]
    const back=p=>[p[0]*.924,p[1]*.922,-p[2]-.029]
    panel([back(g),back(f),[0,0,-.144]],i%2?ink:blend(ink,cloth,.248))
    rod(back(f),back(g),.012,oldgold,7)
    const q=back(f)
    orb([q[0]*.904,q[1]*.896,q[2]-.027],.017,metal,[],8,5)
   }
   for(let i of sides){
    line([[.136*i,.231,-.096],[.148*i,.129,-.139],[.147*i,-.029,-.153],[.127*i,-.158,-.124]],.028,'633531',8,4)
    for(let y of [-.169,.221])orb([i*.136,y,-.122],.037,oldgold,[],9,6)
   }
   if(serial===18){
    berryShield(ink,accent)
   }else if(id===0){
    lion()
   }else if(id===8){
    for(let i of sides)for(let j=0;j<3;j++)orb([i*(.132-.016*j),j*.15-.183,.156],[.055,.168,.022],warm,[0,0,-i*.716])
    rod([0,-.313,.177],[0,.32,.177],.021,metal)
   }else {
    star([0,.013,.135],.342,metal,id===4?6:4,[],.41)
    gem([0,.019,.215],[.116,.222,.097],accent)
    if(id===4){
     for(let i=0;i<8;i++){
      let u=shape2[i],v=shape2[(i+1)%8]
      line([add(u,[0,0,.034]),add(mix(u,v,.5),[0,0,.038]),add(v,[0,0,.034])],.0095,gold,6)
      orb(add(u,[0,0,.04]),.025,warm,[],8,6)
      gem([u[0]*.847,u[1]*.847,u[2]+.039],[.027,.043,.019],'95e8ff')
     }
     for(let i=0;i<6;i++){
      let a=i*PI/3
      local([0,.014,.174],[0,0,a],()=>{
       rod([0,.083,0],[0,.301,0],.014,'eff7ff',7)
       for(let j of sides)rod([0,.196,0],[j*.058,.25,0],.01,'f0faff',6)
      })
     }
     gem([0,.019,.277],[.074,.143,.057],'318dff')
    }
   }
  })
 }else if(s===-1||id===14){
  local(p,[-.27,0,s*.421],()=>{
   if(serial===29)ringBlade(s,ink,accent)
   else blade(id,s,ink,accent,serial)
  })
 }else if(id===1){
  orb([.739,1.751,.417],.163,'ff8e18')
  local([.749,1.727,.426],[],()=>{
   path(spline([[-.023,-.09,.17,.047,.038],[.021,-.033,.19,.081,.041],[-.016,.058,.196,.068,.035],[.016,.156,.173,.041,.034],[-.01,.257,.111,.003,.001]],5),'fff8a2',12)
   for(let i=0;i<6;i++){
    let x=sin(i*TAU/6)*.138,z=cos(i*TAU/6)*.138
    path([[x*.62,-.125,z*.62,.047],[x,-.009,z,.09],[x*.941,.137,z*.958,.063],[x-.078,.26+i%3*.054,z,.001]],i%2?'ffda39':'ff5d16',9)
   }
  })
 }else if(id===5||id===9){
  local(p,[-.253,0,-.082],()=>{
   rod([0,-1.319,0],[0,.69,0],.041,id===5?gold:'8b4c2e',12)
   rod([0,-1.17,0],[0,.413,0],.043,ink)
   for(let k of sides){
    const winding=[]
    for(let j=0;j<64;j++){
     let t=j/63,angle=k*8*PI*t
     winding.push([.043*sin(angle),-1.17+t*.944,.043*cos(angle)])
    }
    line(winding,.0039,metal,5)
   }
   drop([0,-1.306,.006],.057,accent)
   for(let y of [-1.17,-1.11,-.191,.179,.383,.496,.612])loop([0,y,0],.052,.052,.016,warm)
   gem([0,-1.308,0],[.048,.147,.048],accent)
   gem([0,.514,0],[.074,.123,.085],accent)
   if(id===5){
    let arc=[]
    for(let i=0;i<=24;i++){
     let a=-.66+4.493*i/24
     arc.push([.258*cos(a),.861-.258*sin(a),0,.004+.06*sin(i/24*PI)])
    }
    path(arc,metal,16)
    moonGold(arc,accent)
    for(let idx=2;idx<23;idx+=2){let p0=arc[idx];star([p0[0],p0[1],p0[3]+.005],.026,warm,4,[0,0,idx*.171])}
    let row=[];for(let i=0;i<arc.length;i++){let v=arc[i];row.push([v[0],v[1],v[3]+.001])}line(row,.0054,warm,6)
    star([0,.912,.02],.188,warm,8,[0,0,.128],.416)
    cabochon([0,.912,.066],.066,accent)
    for(let i of sides){
     line([[i*.202,.669,0],[i*.201,.502,0]],.011,gold)
     gem([i*.201,.458,0],[.047,.092,.053],accent)
    }
   }else{
    loop([0,.823,0],.209,.239,.046,'84472e',[PI/2,0,0])
    gem([0,.849,0],[.115,.186,.138],accent)
    for(let k of sides)tassel([.218*k,.757,.014],.914,accent)
    for(let i=-2;i<=2;i++){
     let a=i*.61
     orb([.216*sin(a),.831+.232*cos(a),0],[.044,.118,.055],cloth,[0,0,-a+.176])
    }
    blossom([.169,.995,.051],.099)
   }
  })
 }else if(id===13){
  grimoire()
 }else if(id===6){
  local(add(p,[-.009,.012,.098]),[-.303,.295,-.12],()=>{
   // A short crossbow with two recurved limbs, a rail, nut and fletched quarrel.
   let timber='492131'
   path([[-.723,.055,0,.042,.065],[-.643,.063,.002,.056,.083],[-.433,.046,.024,.059,.055],[-.267,.019,.042,.052,.035],[-.147,-.004,.054,.053,.041],[.117,0,.044,.052,.034]],timber,10)
   line([[-.719,.026,.058],[-.612,.018,.064],[-.304,.007,.079],[.111,-.015,.084]],.008,metal,6,5)
   rod([-.594,.108,.03],[.188,.043,.075],.012,silver)
   gem([.165,.044,.075],[.034,.098,.036],silver,[0,0,PI/2])
   rod([-.608,.133,0],[-.544,.035,.014],.022,gold)
   for(let s of sides){
    let pts=[[.043,.015,.055,.043,.042],[.074,-.002,.158*s,.047,.034],[.027,-.029,.257*s,.047,.042],[-.071,-.039,.39*s,.031,.021],[-.149,-.047,.493*s,.025,.023],[-.127,-.052,.567*s,.003,.001]]
    path(spline(pts,5),(a,i)=>blend(ink,cloth,.55+.41*cos(a)),12,[0,1,0])
    line(pts.map(([x,y,z])=>[x+.022,y+.012,z]),.008,silver,6,4)
    rod([-.134,-.046,.538*s],[-.553,.08,.021],.005,ivory,5)
    gem([-.103,-.031,.401*s],[.041,.056,.042],gold)
    star([.057,.002,.178*s],.085,gold,4)
    gem([.073,.002,.197*s],[.048,.074,.041],accent)
   }
   star([-.315,.047,.085],.09,gold,4,[0,.12,0])
   gem([-.315,.047,.113],[.035,.062,.026],accent)
   for(let j=0;j<4;j++)rod([-.64+.045*j,-.003,.068],[-.614+.045*j,.106,.074],.006,silver,6)
  })
 }else if(role===2){
  local(id===6?[.60,1.51,.38]:add(p,[.028,-.063,.046]),id===6?[PI/2,.012,-.064]:[.11,.332,-.163],()=>{
   let h=id===6?.428:.89,w=id===6?.14:.248
   let v=[[0,0,0],[.057,h*.31,0],[0,h*.593,0],[-w,h*.882,0],[-w*.82,h,0]]
   for(let i of sides){
    let pts=v.map(([x,y,z])=>[x,i*y,z])
    line(pts,.053,id===6?'cbe8ff':metal,11,5)
    bindTo('string')
    rod(pts.at(-1),[-w*.632,0,0],.008,ivory,6)
    bindTo()
    gem(pts[2],[.097,.191,.065],id===10?'98d942':id===2?'f5386b':cloth,[0,0,i*.52])
    star(pts[4],.071,warm)
   }
   bowDetails(id,h,w,accent)
   bindTo('Arrow_L')
   const nock=-w*.632
   rod([nock-.027,0,0],[.668,0,0],.016,ink,8)
   for(let i of sides)gem([nock+.044,i*.023,0],[.067,.019,.014],ivory,[0,0,-i*.227])
   rod([.55,0,0],[.621,0,0],.022,metal,8)
   gem([.66,0,0],[.063,.125,.046],accent,[0,0,PI/2])
   bindTo()
   if(id===6)crossbow(ink,accent)
   if(id===10)for(let s of sides)for(let j=0;j<4;j++)orb([-.085+.148*cos(.964*j),s*(.263+j*.118),.036],[.031,.089,.029],j%2?cloth:'99c953',[.06,.22,s*(j%2?.624:-.463)])
  })
 }else if(id===7){
  local(p,[0,-PI/6,0],()=>{
   loop([0,-.102,0],.105,.121,.012,gold,[PI/2,0,0])
   loop([0,-.106,0],.093,.114,.007,ink,[PI/2,0,0])
   lathe([[-.646,.038, .038,0,0,oldgold],[-.574,.165,.165,0,0,ink],[-.55,.189,.189,0,0,gold],[-.516,.168,.168,0,0,gold],[-.497,.159,.159,0,0,'316fd0'],[-.43,.159,.159,0,0,'65f6ff'],[-.351,.159,.159,0,0,'338ae0'],[-.319,.159,.159,0,0,'1457ba'],[-.297,.188,.188,0,0,gold],[-.273,.194,.194,0,0,warm],[-.164,.041,.041,0,0,ink]],gold,6)
   for(let i=0;i<6;i++){
    let a=TAU*i/6
    local([.176*sin(a),-.414,.176*cos(a)],[0,a,0],()=>{
     path([[0,-.173,0,.009],[0,-.11,0,.022],[0,0,.005,.015],[0,.116,0,.019],[0,.172,0,.014]],gold,7)
     rod([0,.151,.005],[0,.251,-.122],.009,gold,7)
     orb([0,.148,0],.023,edge,[],8,6)
     gem([0,-.115,.018],[.029,.044,.022],accent)
    })
    const b=a+PI/6
    local([.141*sin(b),-.411,.141*cos(b)],[0,b,0],()=>{
     for(let s of sides)line([[0,.122,.016],[s*.04,.056,.011],[s*.091,.003,.009],[s*.042,-.046,.011],[0,-.122,.017]],.0065,warm,6,4)
     star([0,0,.014],.064,'fffdd1',4)
     gem([0,0,.021],[.029,.059,.025],'f8fffc')
     gem([0,-.15,.008],[.021,.027,.017],ink)
    })
   }
   gem([0,-.684,0],[.058,.109,.057],'3abbfe')
   gem([0,-.622,0],[.067,.036,.061],gold)
   orb([0,-.136,0],.044,gold)
  })
 }else{
  local(add(p,[.065,-.166,.037]),[.02,.035,.196],()=>{
   let potion=['ff9921','49c8ff','93e816','dd81ff'][school]
   orb([0,-.083,0],[.183,.185,.182],q=>blend(potion,'fffcf1',pow(max(0,q[1]),3)),[],20,13)
   rod([0,.034,0],[0,.187,0],.063,ivory)
   loop([0,.087,0],.091,.082,.027,gold)
   loop([0,.145,0],.079,.079,.018,gold)
   rod([0,.148,0],[0,.219,0],.06,'ad602e')
   orb([-.072,-.002,.151],[.024,.049,.011],white,[0,-.164,-.532])
   flask(id,ink,cloth,potion)
   if(id===15)for(let i of sides)orb([i*.069,-.054,.164],[.023,.036,.016],ink)
  })
 }
}
function witch(index){
 const extension=patterns[index-16]
 id=extension?.[0]??index;school=id>>2;role=id%4
 const faceId=extension?.[1]??id
 ;[hair,shade,cloth,ink,accent,eyes,shine,cut]=extension?extension.slice(2):styles[id]
 metal=[4,6,7].includes(id)?'deeaff':gold
 begin()
 atelier.prepare({serial:index,faceId,id,school,role,hair,shade,cloth,ink,accent,eyes,shine,cut})
 atelier.apparel()
 atelier.finishApparel()
 for(let s of sides)atelier.boots(s)
 group('Head',[0,2.012,0],'Body')
 atelier.portrait()
 hairShape('fringe')
 atelier.fringe()
 hairShape('back')
 group('Tresses',[0,2.4,-.19],'Head')
 if(!atelier.tresses())twinBuns()
 hairShape(false)
 group('Headdress',[0,2.73,0],'Head')
 if(extension)crest(index,cloth,ink,accent,metal,atelier)
 else if(!atelier.headwear())cap()
 const arms={}
 for(let s of sides){
  let hand=atelier.arm(s,arms)
  if(s===1||role===0||id===14){
   weapon(hand,s,index)
   if(extension)weaponCharm(index,hand,s,accent,cloth)
  }
 }
 write('game/models/witch_'+String(index).padStart(2,'0')+'.glb',{id,arms,accent,serial:index})
}
// Preserve brow and eyeliner palettes separately from later hair recolours.
const inks={11:['f3eb83','a99836'],12:['9b4dc2','501977'],13:['41395d','151127']}
if(process.argv[2]==='paint'){
 if(!process.argv.includes('new'))styles.forEach(([hair,shade],i)=>{
  const [light,dark]=inks[i]??[hair,shade]
  drawFace(i,light,dark)
 })
 patterns.forEach(([base,faceId,hair,shade,cloth,ink,accent,eyes],j)=>drawFace(faceId,hair,shade,false,0,16+j,eyes))
 process.exit(0)
}
let ids=process.argv.slice(2).map(Number)
for(let i of ids.length?ids:Array.from({length:styles.length+patterns.length},(_,i)=>i))witch(i)

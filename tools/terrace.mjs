// Gold-inlaid mahogany and lapis table with four animated armillary corner jewels.
import {PI,TAU,sin,cos,begin,group,local,lathe,orb,path,line,rod,loop,panel,block,gem,star,write} from './shape.mjs'
const X=7.63,Z=5.82,wood='31213e',edge='624561',deep='201c38',navy='403f69',jade='7cecf2',berry='f16b97',gold='dfaa65',old='935c44',bright='ffe4a2',side=[-1,1]
begin()
group("Table")
block([0,-.214,0],[X*2+.52,.324,Z*2+.52],wood)
block([0,-.351,0],[X*2+.321,.087,Z*2+.32],deep)
block([0,-.335,0],[X*2+.506,.031,Z*2+.506],old)
block([0,-.077,0],[X*2+.564,.133,Z*2+.564],navy)
block([0,-.063,0],[X*2,.081,Z*2],deep)
for(let s of side){
 for(let i of [0,.19,.247]){
  let r=i===0?.028:i===.19?.012:.032
  let c=i===0?bright:gold
  rod([-X-.22,.009,(Z+i)*s],[X+.22,.009,(Z+i)*s],r,c,8)
  rod([(X+i)*s,.009,-Z-.22],[(X+i)*s,.009,Z+.22],r,c,8)
 }
 for(let i=0;i<=6;i++){
  let t=i*1.94-Z
  local([s*(X+.096),.016,t],[-PI/2,0,0],()=>{
   star([0,0,0],.12,old)
   star([0,0,.016],.074,bright)
   gem([0,0,.043],.042,i<3?berry:jade)
  })
  if(i===6)continue
  for(let k of side){
    line([[s*(X+.13),.013,t+.97+k*.75],[s*(X+.044),.013,t+.97+k*.30],[s*(X+.122),.013,t+.97+k*.086]],.011,gold)
  }
  gem([s*(X+.129),.014,t+.97],[.061,.044,.113],gold)
 }
 for(let i=0;i<=7;i++){
  let t=i*2.18-X
  star([t,.018,s*(Z+.096)],.113,gold,4,[-PI/2,0,0])
  if(i===7)continue
  for(let k of side){
    let c=t+1.09
    line([[c+k*.866,.019,(Z+.134)*s],[c+k*.57,.019,(Z+.07)*s],[c+k*.12,.019,(Z+.119)*s]],.011,gold,6,4)
    rod([c+k*.576,.019,(Z+.135)*s],[c+k*.154,.019,(Z+.135)*s],.011,old)
  }
  gem([t+1.09,.025,(Z+.116)*s],[.118,.039,.044],gold)
 }
 rod([-X,0,0],[X,0,0],.02,gold,6)
 for(let k of side){
  // The dividing marks sit outside the walkable rows.
  local([s*(X+.162),.017,0],[-PI/2,0,0],()=>{
   star([0,0,-.046],.461,old)
   star([0,0,.015],.36,gold)
   loop([0,0,.03],.142,.142,.035,bright,[PI/2,0,0])
   gem([0,0,.054],[.12,.12,.112],k<0?berry:jade)
  })
  local([s*(X+.097),-.19,k*(Z+.127)],[],()=>{
    lathe([[-.224,.212],[-.12,.321],[.023,.39],[.191,.372],[.27,.298],[.319,.302],[.368,.236],[.378,0]],gold,8,(p,c,t,j)=>[p,[deep,old,navy,navy,gold,old,bright,wood][j]])
    loop([0,.072,0],.379,.379,.026,old,[],8)
    for(let i of [0,1,2,3])local([0,0,0],[0,.5*PI*i],()=>{
      gem([0,.134,.355],[.061,.12,.042],gold)
      gem([0,.289,.273],[.058,.126,.072],k<0?berry:jade)
    })
    for(let r of [.185,.301])loop([0,.377,0],r,r,.018,gold)
  })
 }
}
for(let i=0;i<4;i++){
 let s=side[i%2],k=side[i>>1], p=[s*(X+.097),.628,k*(Z+.127)]
 group('Lantern'+i,p)
 local(p,[],()=>{
  gem([0,0,0],[.157,.332,.157],k<0?berry:jade,[],8)
  loop([0,0,0],.246,.246,.024,gold,[k*.44,0,s*.65])
  loop([0,0,0],.282,.282,.016,bright,[-k*.71,0,-s*.51])
  gem([0,.397,0],[.043,.086,.043],bright)
  for(let j of side)orb([.241*j,.143*j*s,0],.036,bright)
 })
}
write("game/models/terrace.glb")

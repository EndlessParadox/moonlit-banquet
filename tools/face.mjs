// Portrait master in facial coordinates. 0..1000 across one canonical head.
// The colors, makeup and linework below are original vector paths rasterized into the GLBs.
import {writeFileSync} from 'node:fs'
import {PI,TAU,sin,cos,abs,sqrt,min,max,pow,add,mix,blend,tint,group,local,surface,lathe,orb,path,spline,rod,line,loop,panel,block,gem,star,uvMap} from './shape.mjs'
const clr=c=>typeof c==='string'?c:c.map(x=>Math.round(min(1,max(0,x))*255).toString(16).padStart(2,'0')).join('')
const hex=(a,b,t)=>clr(blend(a,b,t))
const tagFill=c=>c.startsWith('@')?'url(#'+c.slice(1)+')':'#'+c
const ellipse=(x,y,rx,ry,c,alpha=1,rot=0)=>'<ellipse transform="rotate('+rot+' '+x+' '+y+')" cx="'+x+'" cy="'+y+'" rx="'+rx+'" ry="'+ry+'" fill="'+tagFill(c)+'" opacity="'+alpha+'"/>'
const curve=(d,c,a=1)=>'<path d="'+d+'" fill="'+tagFill(c)+'" opacity="'+a+'"/>'
const stroke=(d,c,width=2,a=1)=>'<path d="'+d+'" fill="none" stroke="'+tagFill(c)+'" stroke-width="'+width+'" stroke-linecap="round" stroke-linejoin="round" opacity="'+a+'"/>'
const linear=(id,stops,radial=false)=>'<'+(radial?'radial':'linear')+'Gradient id="'+id+'" '+(radial?'':'x1="0" y1="0" x2="0" y2="1"')+'>'+stops.map(([a,b,c=1])=>'<stop offset="'+a+'" stop-color="#'+b+'" stop-opacity="'+c+'"/>').join('')+'</'+(radial?'radial':'linear')+'Gradient>'
const diadem=(x,y,r,c,h=1)=>curve('M'+x+' '+(y-r*h)+'q.6 '+(r*h-.6)+' '+r+' '+r*h+'q-'+(r-.5)+' 1 -'+r+' '+r*h+'q-.6 -'+(r*h-.7)+' -'+r+' -'+r*h+'q'+(r-.5)+' -1 '+r+' -'+r*h+'z',c)
// iris hue, deep hue, lower iris fire, eye width/height, cant, eyebrow, smile, eye line
const looks=[
 ['de2826','5e0c25','ff9348',1.035,.928,-5.94,-1.136,0,666],
 ['ef7727','712014','ffdf58',.994,1.035,-1,.54,1,668],
 ['e43376','760d42','ffbf8c',.99,.99,-3.7,-.58,2,660],
 ['55a039','174a30','caff76',.987,1.07,2.45,1.15,3,668],
 ['2e83ee','142e75','62ecff',1.007,.99,-2.774,-.271,0,659],
 ['ef8724','7f3213','ffe052',1.03,.952,-3.364,.28,0,667],
 ['3372bc','131e60','7deaff',.979,.92,-2.75,-.776,4,669],
 ['229c9c','0c4c61','82ffd6',1.,1.06,1.81,.79,3,668],
 ['659b35','273b19','b5fd65',.97,.975,-2.1,-.23,0,660],
 ['239765','114535','afee51',1.01,1.035,2.,1.11,1,664],
 ['65a544','12472b','daec52',.971,1.,-3,-.41,2,662],
 ['97aa27','485712','fff169',1.025,1.081,1.87,1.12,1,674],
 ['b04edd','410f67','ffb4fd',1.043,.899,-3.71,-.821,2,663],
 ['9447c9','341650','feb3ff',1.0,.988,-.79,-.754,4,672],
 ['dd457f','700e45','ffa9c9',1.03,.957,-4.0,-.3,2,668],
 ['ac4bdc','53145e','ffb4ef',.99,1.06,-.24,.714,3,673]
]
export function drawFace(id,hair,shade,closed=false,pose=0,serial=id,eyeColor=""){
 let [iris,deep,fire,w,h,ang,rank,smile,eyeY]=looks[id]
 if(eyeColor){
  iris=eyeColor
  deep=hex(eyeColor,'1e092e',.68)
  fire=hex(eyeColor,serial%2?'fff09a':'bbfffd',.63)
  ang+=((serial%5)-2)*.55
  w*=1+((serial%7)-3)*.006
  h*=1+((serial%3)-1)*.025
 }
 // Different eye openings are more legible from a 37-degree board view.
 // The eyeball glints stay on the lit side of both eyes, independent of mirroring.
 w*=[1.056,1.067,1.036,1.067,1.047,1.061,1.053,1.067,1.062,1.045,1.053,1.061,1.05,1.037,1.067,1.061][id]
 h*=[1.131,1.193,1.146,1.203,1.14,1.148,1.123,1.168,1.139,1.178,1.163,1.228,1.112,1.146,1.15,1.197][id]
 // Attack, chant, falter, celebrate. Patches share the bind pose UVs.
 if(pose===1){ang-=4.21;rank-=1.76;h*=.934;smile=4}
 if(pose===2){ang-=1.6;rank-=1.11;h*=1.02}
 if(pose===3){ang+=2.1;rank+=2.81}
 if(pose===4){ang+=1.57;rank+=1.21}
 let luna=id===12
 let warm=luna?'c68361':'ffe4cf',skin=luna?'d89772':'fff0de'
 let highlight=luna?'edb294':'fff6ec', edge=luna?'995043':'ed927c',rose=luna?'dc5154':'ff6f74'
 let eyeliner=hex('221126',shade,.236)
 let brows=hex('4b1e2d',hair,.478)
 let hairlight=hex(hair,'ffbe9f',.12)
 let linecolor=luna?'782a39':'ab443f'
 let spark=hex(fire,'fffacc',.73)
 let out='<svg xmlns="http://www.w3.org/2000/svg" width="1536" height="1536" viewBox="0 0 1000 1000"><defs>'
 let irisL=hex(deep,'1b0c1a',.62), irisD=hex(deep,iris,.65)
 out+=linear("face",[[0,highlight],[.38,skin],[.79,warm],[1,edge]],true)
 out+=linear("flush",[[0,rose,.63],[.56,rose,.32],[1,rose,0]],true)
 out+=linear("under",[[0,edge,.72],[1,edge,0]],true)
 out+=linear("light",[[0,highlight,.99],[1,highlight,0]],true)
 out+=linear("lid",[[0,'793139',.02],[.71,'bf5f5b',.37],[1,'cc3e39',.75]])
 out+=linear("brow",[[0,hex('68363e',shade,.55)],[1,brows]])
 out+=linear("sclera",[[0,'b5848c'],[.28,'e3ced1'],[.41,'fff5f4'],[.62,'fffefe'],[1,'fffbf5']])
 out+=linear("gem",[[0,irisL],[.236,deep],[.53,irisD],[.781,iris],[1,fire]])
 out+=linear("edge",[[0,'1a0a18'],[.478,irisL],[1,hex(iris,'5f1e24',.52)]])
 out+=linear("aura",[[0,spark,.92],[.4,fire,.76],[1,fire,0]],true)
 out+=linear("blaze",[[0,'ffffff'],[1,'ffffff',0]],true)
 out+=linear("lip",[[0,linecolor],[1,hex(linecolor,rose,.55)]])
 out+=linear("pupil",[[0,'170916'],[.61,irisL],[.988,deep,.61]])
 // Perfectly matching the two canthi keeps the limbal ring clipped to the almond.
 const sclera='M-111 23 C-91 -48 -23 -76 28 -70 Q77 -65 114 -45 Q108 -2 76 38 C32 79 -59 83 -99 47 Q-106 39 -111 23Z'
 out+='<clipPath id="socket"><path d="'+sclera+'"/></clipPath></defs>'
 out+='<rect width="1000" height="1000" fill="#'+warm+'"/>'
 out+=ellipse(500,711,520,548,'@face')
 out+=ellipse(500,769,285,318,'@light',.57)
 out+=ellipse(500,807,364,209,'@light',.27)
 // Warm blush with a soft center, tinted top lid and lower bounce.
 for(let k of [-1,1]){
  let x=500+[189,195,188,193,188,190,186,193,196,192,191,191,188,184,190,196][id]*k
  out+=ellipse(x+k*58,eyeY+101,137,70,'@flush',.63,-k*5)
  out+=ellipse(x+k*72,eyeY+104,95,47,'@flush',.236,-k*6)
  out+=ellipse(x,eyeY-45,155,128,'@under',.39)
  for(let j=0;j<3;j++){
   let o=x+k*(34+j*16)
   out+=stroke('M'+(o+3)+' '+(eyeY+97)+'l-7 14',luna?'ffb69f':'fff2e5',2.2,.77)
  }
  out+='<g transform="translate('+x+' '+eyeY+') scale('+w*k+' '+h+') rotate('+ang+')">'
  if(pose===3){
   out+=ellipse(0,14,115,61,'@under',.4)
   out+=curve('M-100 15 Q-38 1 17 -6 Q91 -20 137 -48 Q119 -14 94 -11 Q114 -7 123 -11 Q107 1 89 4 Q108 7 111 11 Q96 17 62 11 Q-39 10 -100 21Z',eyeliner)
   out+=stroke('M-91 21 Q-27 19 110 44',hex(eyeliner,edge,.24),4.7,.85)
   out+=stroke('M-65 -11 Q9 -19 86 -59',hex(eyeliner,edge,.45),4.2,.6)
   out+=ellipse(98,26,15,7,'fff4db',.96)
  }else if(pose===4&&(![1,2,5,6,8,10,12,14].includes(id)||k===1)){
   out+=ellipse(0,32,126,57,'@flush',.267)
   out+=curve('M-116 27 C-89 -43 -27 -70 42 -57 Q79 -53 117 -75 Q118 -62 91 -48 Q109 -49 137 -56 Q126 -33 101 -28 Q113 -27 131 -27 Q119 -14 107 -13 L116 22 C66 -61 -42 -49 -116 27Z',eyeliner)
   out+=stroke('M-95 -12 Q-14 -93 36 -73',hex(eyeliner,edge,.46),3,.58)
   out+=ellipse(39,69,76,36,'@flush',.26)
  }else if(closed){
   // Draw a relaxed closed lid in the same local eye coordinates.
   out+=ellipse(0,15,114,61,'@under',.23)
   out+=curve('M-116 14 Q-21 -4 27 -10 Q81 -9 108 9 L101 40 Q44 74 -49 43 Z','@lid',.22)
   out+=curve('M-110 10 C-75 36 29 44 84 13 Q117 -4 135 -2 Q110 17 106 27 C37 65 -73 59 -110 10Z',eyeliner)
   out+=curve('M38 31 Q95 21 123 -11 Q111 16 94 21 L123 26 Q86 37 75 34 L100 41 Q62 45 55 41Z',eyeliner)
   out+=curve('M-78 9 Q-19 -21 40 -6 Q-15 -15 -78 9',hex(eyeliner,edge,.48),.65)
  }else{
  out+=curve('M-117 9C-103 -63 -62 -116 -6 -119 Q58 -120 116 -61 L104 -14L-99 54 Z','@lid',.65)
  out+=curve('M-104 27 C-95 90 34 91 83 38 L97 33 Q57 90 -38 80 Q-103 72 -104 27','@under')
  out+=curve(sclera,'@sclera')
  out+='<g clip-path="url(#socket)">'
  let dx=-4+(pose===1?-3:pose===2?1:0)
  out+='<g transform="translate('+dx+' -3) scale(1.128 1.008)">'
  out+=ellipse(0,0,66,81,'@edge')
  out+=ellipse(0,1,60.7,74,'@gem')
  out+=ellipse(0,59,68,51,'@aura',.65)
  out+=curve('M-50 -7 Q-48 50 0 56 Q46 51 51 -14 Q38 25 26 28 L0 37 L-31 26Z',iris,.49)
  for(let j=0;j<13;j++){
   let a=(j-6)*.206
   let r=49-6*cos(j*4.04)
   let xx=r*sin(a),yy=(r+6)*cos(a)
   out+=stroke('M'+xx+' '+yy+'l'+(-11*sin(a))+' '+(-15*cos(a)),j%3?fire:spark,1.7+(j%3)*1.41,.54)
  }
  out+=ellipse(0,-12,id===14?14:31,46,'@pupil')
  out+=ellipse(0,-12,id===14?7:20,33,irisL,.88)
  out+=curve('M-34 46Q0 67 34 46Q16 70 0 69Q-19 68 -34 46',spark,.93)
  out+=ellipse(-k*18,-43,39,16,'ffffff',.067,k*14)
  out+=ellipse(-k*32,-25,31,26,'@blaze',.66)
  out+=ellipse(-k*30,-26,12.84,13.61,'ffffff')
  out+=ellipse(-k*43,-12,3.6,4.1,'ffffff',.99)
  out+=ellipse(k*28,22,6.6,7.4,'ffffff',.95)
  out+=ellipse(k*18,31,2.7,3.6,'ffffff')
  out+=ellipse(-k*17,44,5.68,5.68,spark)
  out+=diadem(k*45,2.7,3.8,'ffffff',1.29)
  out+=diadem(-k*29,31,5.2,spark,1.24)
  if([5,7,11,15].includes(id))out+=diadem(k*13,-6,10.59,spark,1.27)
  if([2,3,4,8,9,10,12,13].includes(id))out+=diadem(k*19,-10,6.94,spark,1.27)
  if(pose===2||pose===4)out+=diadem(0,0,pose===2?15:19,spark,1.28)
  out+='</g></g>'

  // Tapered ink, reflected warm light, four distinct feather lashes instead of a heavy outline.
  out+=curve('M-117 31 C-109 -19 -71 -83 12 -89 Q68 -93 100 -75 Q120 -66 142 -80 C131 -59 112 -48 109 -29 Q104 -5 79 31 Q98 2 96 -34 C77 -64 -15 -86 -77 -34 Q-102 -16 -117 31Z',eyeliner)
  out+=curve('M-110 7 Q-45 -98 105 -43 L109 -55 Q-19 -123 -99 -23Z',eyeliner)
  out+=curve('M29 -75 Q72 -81 76 -106 Q77 -83 69 -73 L32 -63 M63 -72 Q111 -76 115 -105 Q118 -86 101 -67 L75 -59 M91 -46 Q129 -54 147 -64 Q124 -44 104 -36 L94 -24Z',eyeliner)
  out+=curve('M52 -76 L59 -100 Q52 -84 39 -79 M-9 -78Q-2 -85 2 -95Q-1 -81 -9 -77',eyeliner)
  out+=curve('M-108 27 Q-94 66 -36 67 Q-90 65 -108 27',hex('8d4246',edge,.41))
  out+=curve('M15 68 Q74 59 98 12 Q81 66 15 68 M64 52 L92 44 Q78 53 64 52 M76 44 L103 33 L84 44Z',hex(eyeliner,'a76055',.14))
  out+=curve('M-112 -25Q-57 -127 31 -100Q-60 -119 -112 -25',hex(eyeliner,edge,.52),.88)
  out+=curve('M-100 -19 Q-62 -87 1 -93 Q-70 -81 -100 -19',hex(eyeliner,edge,.69),.88)
  out+=stroke('M39 -80Q69 -80 90 -71',hex(brows,'e5957f',.21),1.2,.69)
  }
  // Brows curve up toward the temples. Healers have a higher arch.
  out+='<g transform="translate(0 '+(-rank*7+18)+') rotate('+(rank*5)+')">'
  out+=curve('M-100 -120 C-69 -145 -2 -172 61 -161 Q93 -153 120 -133 Q55 -178 -87 -113 Q-95 -111 -100 -120Z','@brow')
  out+=curve('M-95 -119 Q-43 -155 21 -157 Q-42 -151 -94 -117',hairlight,.89)
  out+='</g></g>'
  if([2,8,10,11].includes(id))for(let j=0;j<3;j++)out+=ellipse(x+k*(39-j*20),eyeY+109+6*sin(j*7.8),3.3,3.1,'af5745',.59)
 }
 if([5,10,12,13].includes(id))out+=ellipse(770,778,5.8,5.7,eyeliner,.78)
 if(id===15)out+=diadem(237,773,15,'9c3865',1.23)
 // Short nose, nostril tint and a fine, unbroken and slightly upturned smile.
 out+=ellipse(500,766,33,31,'@under',.21)
 out+=ellipse(500,777,13,16,'@under',.56)
 out+=curve("M497 775Q502 775 504 758Q507 779 498 783Z",linecolor,.52)
 out+=ellipse(498,757,3.1,5.8,'fffaf6')
 out+=ellipse(496,755,11,18,'@blaze',.56)
 out+='<g transform="translate(500 -3) scale('+(id===0?.997:id===5?.965:.90)+' 1) translate(-500 0)">'
 out+=ellipse(503,878,97,23,'@flush',.182)
 if(pose===2){
  out+=curve('M455 867 C455 839 541 831 546 862 Q541 901 501 902 Q467 901 455 867Z','@lip')
  out+=curve('M464 882 Q497 855 537 880 Q505 917 464 882Z','ff988d')
  out+=curve('M465 856 Q499 836 533 851 Q513 858 465 856Z','fff7e4')
 }else if(pose===3){
  out+=stroke('M455 871 Q486 842 512 856 Q531 862 548 858',linecolor,6.)
 }else if(pose===4){
  out+=curve('M415 845 Q491 874 586 840 Q565 921 502 916 Q438 916 415 845Z','@lip')
  out+=curve('M442 888 Q496 857 559 886 C540 923 469 925 442 888Z','ff9584')
  out+=curve('M428 851 Q495 871 572 847 Q507 882 428 851Z','fff7e4')
 }else if(smile===1||smile===3){
  out+=curve(smile===1?'M431 852 Q496 875 569 850 Q512 912 431 852':'M445 857Q501 871 555 854 Q503 899 445 857','@lip')
  out+=curve(smile===1?'M460 872Q492 862 540 872 Q499 896 460 872':'M469 871Q496 863 534 871 Q500 884 469 871','ff947f')
  out+=curve(smile===1?'M448 858Q506 874 554 855Q501 877 448 858':'M460 859Q500 866 536 859Q503 870 460 859','fff5e7')
 }else{
  const d=smile===4?'M440 870Q477 875 519 871Q538 871 557 868':smile===2?'M433 865Q479 875 523 868Q551 863 569 847':id===5?'M432 855Q466 876 521 868Q553 865 569 853':'M431 855Q466 876 517 869Q551 868 571 855'
  out+=stroke(d,linecolor,6.32)
  out+=stroke(d,hex(linecolor,'702338',.36),2.94)
  if(smile!==4){
   out+=ellipse(432,smile===2?866:855,4.3,3.5,linecolor)
   out+=ellipse(570,smile===2?847:855,4.1,4.2,linecolor)
  }
 }
 if(pose!==2&&pose!==4){
  out+=ellipse(500,895,33,12,'@blaze',.866)
  out+=ellipse(497,891,13,3.8,'fff9f0',.95)
 }
 out+='</g></svg>'
 const label=String(serial).padStart(2,'0')
 if(pose){
  out=out.replace('width="1536" height="1536" viewBox="0 0 1000 1000"','width="800" height="540" viewBox="100 420 800 540"')
  writeFileSync('source/facial/pose_'+label+'_'+pose+'.svg',out)
 }else if(closed){
  out=out.replace('width="1536" height="1536" viewBox="0 0 1000 1000"','width="1200" height="540" viewBox="100 450 800 360"')
  writeFileSync('source/facial/lid_'+label+'.svg',out)
 }else{
  writeFileSync('source/facial/face_'+label+'.svg',out)
  drawFace(id,hair,shade,true,0,serial,eyeColor)
  for(let e=1;e<=4;e++)drawFace(id,hair,shade,false,e,serial,eyeColor)
 }
}

// Profile landmarks in head lengths. Each horizontal section has its own depth and front curvature.
// [elevation, half width, frontal plane, occipital plane, cheek roundness]
// The cheek arc begins above the nose. Keep a narrow rounded chin and taper
// continuously into the underside of the jaw, even in three-quarter views.
const sculpt=[
 [2.000,.004,.314,.307,1.],
 [2.003,.031,.338,.275,.988],
 [2.009,.053,.352,.247,.971],
 [2.019,.08,.365,.211,.952],
 [2.036,.117,.376,.163,.947],
 [2.059,.159,.387,.106,.955],
 [2.092,.212,.397,.028,.968],
 [2.112,.242,.402,-.019,.981],
 [2.128,.266,.406,-.061,.984],
 [2.147,.293,.411,-.111,.982],
 [2.169,.321,.418,-.167,.965],
 [2.190,.345,.423,-.219,.942],
 [2.214,.369,.428,-.267,.925],
 [2.241,.391,.434,-.309,.946],
 [2.274,.411,.44,-.352,.981],
 [2.318,.431,.443,-.389,1.034],
 [2.359,.445,.441,-.407,1.066],
 [2.411,.457,.444,-.42,1.045],
 [2.476,.468,.453,-.438,1.022],
 [2.558,.47,.449,-.451,1.],
 [2.664,.455,.419,-.442,1.],
 [2.764,.409,.364,-.39,1.],
 [2.85,.341,.303,-.322,1.],
 [2.917,.267,.233,-.247,1.],
 [2.964,.177,.147,-.159,1.],
 [2.99,.091,.075,-.086,1.],
 [3.0,.001,.0007,-.001,1.]
]
const G=(x,y,dx,dy)=>Math.exp(-((x/dx)**2+(y/dy)**2))
export function sculptFace(id,serial=id){
 const dims=[1,.998,.982,1.017,.998,1.,.984,1.012,1.008,1.018,.996,1.022,.983,.966,.998,1.01][id]
 // Individual mandibular taper independent of the upper cranium and eye spacing.
 const fullness=[-.026,.017,-.019,.057,-.023,-.016,-.026,.036,.011,.021,-.023,.063,-.045,-.025,.017,.046][id]
 const rows=spline(sculpt,4)
 group("Complexion",[0,2.012,0],"Head")
 surface(120,rows.length-1,(u,v,i,j)=>{
  let a=TAU*(u-.5)
  let [y,r,f,b,q]=rows[j]
  const jaw=1+fullness*G(y-2.124,0,.103,1)
  let x=sin(a)*r*dims*jaw, z=(f+b)*.5+Math.sign(cos(a))*pow(abs(cos(a)),q)*(f-b)*.5
  if(cos(a)>.08){
   const nose=[1,1,1,.887,.955,.94,.947,.90,.994,.926,.985,.8,1.116,1.053,.938,.893][id]
   z+=nose*(.031*G(x,y-2.223,.049,.031)+.006*G(x,y-2.255,.063,.078))
   z+=.006*G(x,y-2.153,.069,.016)-.004*G(x,y-2.136,.065,.01)+.004*G(x,y-2.119,.061,.015)
   z-=.009*G(abs(x)-.186,y-2.358,.137,.071)
   z+=.0106*G(abs(x)-.219,y-2.237,.124,.07)
  }
  return [[x,y,z],'ffffff']
 })
 uvMap('source/facial/textures/face_'+String(serial).padStart(2,'0')+'.png',([x,y,z])=>{
  const side=z<.03&&y>2.097
  return [side?(x>0?.995:.005):min(.998,max(.002,x/dims+.5)),max(.001,min(.999,3.-y))]
 })
 group('Head')
}

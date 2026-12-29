// Build a fully local character index using the same name table as Godot.
import {readFileSync,writeFileSync,statSync,existsSync,copyFileSync,mkdirSync} from 'node:fs'
import assert from 'node:assert/strict'
const data=readFileSync('game/code/codex.gd','utf8')
const read=key=>JSON.parse(data.split('\n').find(s=>s.startsWith('const '+key+' =')).split('=')[1])
// The source package includes the reference art once in game/art.
function original(file,source){
 if(!existsSync(file))copyFileSync(source,file)
 if(!readFileSync(file).equals(readFileSync(source)))throw Error('Reference mismatch: '+file)
}
for(const folder of ['建模参考','原画三视图','设定','版本对照']){
 mkdirSync('archive/'+folder,{recursive:true})
}
for(const tag of ['dawn','dusk']){
 original('archive/设定/'+tag+'.png','game/art/units/'+tag+'.png')
}
const list=read('NAMES').map((name,i)=>{
 const base=String(i+1).padStart(2,'0')+'_'+name
 const idx=String(i).padStart(2,'0')
 original('archive/建模参考/'+base+'.png','game/art/sculpts/sculpt_'+idx+'.png')
 original('archive/原画三视图/'+base+'.png','game/art/portraits/study_'+idx+'.png')
 for(const key of ['脸型对照','面部表情','动作演示','面部特写','建模参考','头部三视图','三视图','原画三视图','透明底','模型','头像']){
   const file='archive/'+key+'/'+base+(key==='模型'?'.glb':key==='动作演示'?'.webp':'.png')
   if(statSync(file).size<1000)throw Error('Missing '+file)
 }
 return {name,alias:read('ALIAS')[i],latin:read('LATIN')[i],role:read('BONDS')[4+i%4],spell:read('SPELLS')[i]}
})
// Preserve the historical 1.0 vs 1.1 reference even after the mesh is edited.
for (const file of [...read('BONDS').slice(0,4).map(s=>s+'.png'),'版本脸型对照.png','脸型转面对照.mp4','下颌截面测量.csv']){
 const path='版本对照/'+file
 copyFileSync('source/art/'+path,'archive/'+path)
}
const film=existsSync('archive/全员动作展示.mp4')
const output=readFileSync('source/art/catalog.template.html','utf8').replace('@@INDEX@@',JSON.stringify(list)).replace('@@MOVIE@@',String(film))
const script=output.split('<script>')[1].split('</script>')[0]
new Function(script) // syntax check
// Check the local data, markup and generated relative paths at build time.
const ids=new Set(Array.from(output.matchAll(/\bid="([^"]+)"/g),m=>m[1]))
for (const [,id] of script.matchAll(/\$\('([^']+)'\)/g))assert(ids.has(id),'Missing section '+id)
assert(!output.includes('@@')&&!/https?:\/\//.test(output))
const targets=new Set()
function local(file){
 if(!file||file==='#'||(!film&&file.endsWith('.mp4')))return
 assert(!file.includes('..')&&!file.includes(':'))
 if(!targets.has(file))assert(statSync('archive/'+file).size>=500,file)
 targets.add(file)
}
for (const [,path] of output.split('<script>')[0].matchAll(/href="([^"]*)"/g))local(path)
const lines=script.split('\n')
const declarations=['tabs','dirs','schools','labels','stem','url'].map(key=>lines.find(l=>l.startsWith('const '+key+'=')))
const metadata=new Function('list',declarations.join('\n')+'\nreturn {tabs,dirs,schools,labels,stem,url}')(list)
assert.equal(metadata.tabs.length,11)
assert.equal(metadata.labels.length,11)
assert.deepEqual(metadata.schools,read('BONDS').slice(0,4))
for(let i=0;i<list.length;i++){
 local('模型/'+metadata.stem(i)+'.glb')
 local('头像/'+metadata.stem(i)+'.png')
 for(let n=0;n<metadata.tabs.length;n++){
   for(const section of n===3?[0,1]:[n])local(metadata.url(i,section))
 }
}
for(const name of metadata.schools)local('版本对照/'+name+'.png')
assert.equal(targets.size,193+Number(film))
console.log('Checked',targets.size,'unique local files in',list.length*metadata.tabs.length,'character pages')
writeFileSync('archive/index.html',output)
console.log('catalog',list.length,'characters and',list.length*11,'individual assets, film:',film)

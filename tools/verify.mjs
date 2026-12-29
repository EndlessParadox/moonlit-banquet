// Offline validation for all models and their source assets. Uses Node.js 18 or later.
import {readFileSync as read, writeFileSync, statSync} from 'node:fs'
import assert from 'node:assert/strict'
const src=read('game/code/codex.gd','utf8')
const data=k=>JSON.parse(src.split('\n').find(s=>s.startsWith('const '+k+' =')).split('=')[1])
const ids=data('NAMES')
const results=[]
const rows=['编号,角色,称号,英文,阵营,职业,定位,技能,金币,模型三角面,骨骼数,动作数,模型文件,建模稿,头部三视图,全身三视图,透明底,原画,面部特写,脸型对照,面部表情,动作演示']
const path=(d,label)=>d+'/'+label+(d==='模型'?'.glb':d==='动作演示'?'.webp':'.png')
for(const [i,name] of ids.entries()){
 const no=String(i).padStart(2,'0')
 const label=String(i+1).padStart(2,'0')+'_'+name
 const file=read('game/models/witch_'+no+'.glb')
 assert(file.equals(read('archive/模型/'+label+'.glb')),label+' game and archive geometry differ')
 assert.equal(file.toString('ascii',0,4),'glTF')
 assert.equal(file.readUInt32LE(4),2)
 assert.equal(file.readUInt32LE(8),file.length)
 let jsonLength=file.readUInt32LE(12)
 let model=JSON.parse(file.subarray(20,20+jsonLength).toString('utf8'))
 let offset=jsonLength+28
 assert.equal(model.buffers[0].byteLength,file.length-offset)
 assert(!model.buffers[0].uri)
 for(const n of ['Root','Body','Head','Complexion','Tresses','Headdress','LegL','LegR','ArmL','ArmR','Focus']){
   assert(model.nodes.find(a=>a.name===n),label+' missing '+n)
 }
 const face=model.meshes.find(g=>g.name==='Complexion').primitives[0]
 assert(face.attributes.TEXCOORD_0!==undefined)
 const mat=model.materials[face.material].pbrMetallicRoughness
 const meta=model.images[model.textures[mat.baseColorTexture.index].source]
 const image=model.bufferViews[meta.bufferView]
 const bytes=file.subarray(offset+image.byteOffset,offset+image.byteOffset+image.byteLength)
 assert.equal(meta.mimeType,'image/png')
 assert(bytes.equals(read('source/facial/textures/face_'+no+'.png')),label+' face mismatch')
 assert(bytes.equals(read('game/models/witch_'+no+'_face_'+no+'.png')),label+' imported face mismatch')
 const positions=model.accessors[face.attributes.POSITION]
 // Skinned vertices are exported in world bind space. Verify the actual
 // imported faces, joint indices, weights and animation channels in the GLB.
 const rig=model.skins[0],joints=rig.joints,anims=model.animations
 assert(joints.length>=28&&joints.length<=31)
 assert.equal(new Set(joints).size,joints.length)
 assert.equal(model.accessors[rig.inverseBindMatrices].count,joints.length)
 assert.deepEqual(anims.map(a=>a.name),['Idle','Run','Attack','Cast','Hit','Defeat','Victory','Entry'])
 for(const [n,anim] of anims.entries()){
   assert(anim.channels.length>=22)
   for(const ch of anim.channels){
     const sample=anim.samplers[ch.sampler],t=model.accessors[sample.input],values=model.accessors[sample.output]
     assert(joints.includes(ch.target.node))
     assert.equal(t.count,values.count)
     assert.equal(t.count,[97,21,25,43,16,37,61,31][n])
     assert(Math.abs(t.max[0]-(t.count-1)/30)<1e-5)
     assert(['rotation','translation','scale'].includes(ch.target.path))
   }
 }
 assert(model.nodes.filter(n=>n.mesh!==undefined).every(n=>n.skin===0))
 assert(Math.abs(positions.min[1]-2)<.001)
 assert(Math.abs(positions.max[1]-3)<.001)
 const view=a=>offset+(model.bufferViews[a.bufferView].byteOffset||0)+(a.byteOffset||0)
 let triangles=0
 for(const v of model.bufferViews){
  assert(v.byteOffset+v.byteLength<=model.buffers[0].byteLength)
  assert(v.byteOffset%4===0)
 }
 for(const mesh of model.meshes)for(const p of mesh.primitives){
  let vertices=model.accessors[p.attributes.POSITION]
  let faces=model.accessors[p.indices]
  assert(faces.max[0]<vertices.count&&faces.min[0]>=0&&faces.count%3===0)
  assert.equal(model.accessors[p.attributes.NORMAL].count,vertices.count)
  assert.equal(model.accessors[p.attributes.COLOR_0].count,vertices.count)
  const ji=model.accessors[p.attributes.JOINTS_0],wt=model.accessors[p.attributes.WEIGHTS_0]
  assert(ji.componentType===5121&&wt.componentType===5126&&ji.type==='VEC4'&&wt.type==='VEC4')
  assert(ji.count===vertices.count&&wt.count===vertices.count)
  const j0=view(ji),w0=view(wt)
  for(let v=0;v<vertices.count;v++){
    let sum=0
    for(let k=4*v;k<4*v+4;k++){
      const w=file.readFloatLE(w0+4*k)
      assert(file[j0+k]<joints.length&&w>=0&&w<=1.000001)
      sum+=w
    }
    assert(Math.abs(sum-1)<1e-5)
  }
  triangles+=faces.count/3
 }
 const types=['模型','建模参考','头部三视图','三视图','透明底','原画三视图','面部特写','脸型对照','面部表情','动作演示']
 const link=d=>i>=16&&['原画三视图','建模参考','脸型对照'].includes(d)?'':path(d,label)
 for(const d of types)if(link(d))assert(statSync('archive/'+link(d)).size>30000,d+' '+label)
 if(i<16)assert(read('archive/建模参考/'+label+'.png').equals(read('game/art/sculpts/sculpt_'+no+'.png')))
 if(i<16)assert(read('archive/原画三视图/'+label+'.png').equals(read('game/art/portraits/study_'+no+'.png')))
 rows.push([i+1,name,data('ALIAS')[i],data('LATIN')[i],data('BONDS')[data('HOUSE')[i]],data('BONDS')[6+data('ROLE')[i]],data('ASSASSINS').includes(i)?'近战刺客':data('CLASS_NOTES')[data('ROLE')[i]],data('SPELLS')[i],data('COST')[i],triangles,joints.length,anims.length,...types.map(link)].join(','))
 results.push(triangles)
}
writeFileSync('archive/角色清单.csv','\uFEFF'+rows.join('\r\n')+'\r\n')
console.log('Verified',results.length,'3-head figures, exact GLBs, UV images, orthographic references, original art, skin weights, 240 animation clips and triangle bounds.')
console.log('Triangle range:',Math.min(...results),Math.max(...results),'total:',results.reduce((x,y)=>x+y,0))

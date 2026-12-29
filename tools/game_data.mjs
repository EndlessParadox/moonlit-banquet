// Read the plain-data blocks shared by the game, illustrated catalogue and numerical reference.
import { readFileSync } from 'node:fs'
import assert from 'node:assert/strict'
const source=name=>readFileSync('game/code/'+name+'.gd','utf8').replaceAll('\r\n','\n')
const codex=source('codex')
export function read(key,text=codex) {
  const value=text.split(new RegExp('^const '+key+'\\s*=\\s*','m'))[1]
  assert(value,'Missing '+key)
  const end=value.startsWith('[\n')?value.indexOf('\n]')+2:value.indexOf('\n')
  return JSON.parse(value.slice(0,end))
}
const buffs=source('passives').split('const TRAITS={')[1].split('\n}')[0]
const traits=new Map(buffs.trim().split('\n').map(line=>{
  const [id,effect]=line.trim().replace(/,$/,'').split(':')
  return [Number(id),JSON.parse(effect)]
}))
const field=Object.fromEntries(['NAMES','ALIAS','LATIN','HOUSE','ROLE','ASSASSINS','SPELLS','EFFECT','COST','STATS','CLASS_NOTES','BONDS','STORY'].map(k=>[k,read(k)]))
export const members=read('MEMBERS')
export const roster=field.NAMES.map((name,i)=>{
  const role=field.ROLE[i],house=field.HOUSE[i],diver=field.ASSASSINS.includes(i)
  const stats=field.STATS[i]
  const entry={name,alias:field.ALIAS[i],latin:field.LATIN[i],house,role:field.BONDS[6+role],
    kind:diver?'近战刺客':field.CLASS_NOTES[role],cost:field.COST[i],spell:field.SPELLS[i],
    effect:field.EFFECT[i],story:field.STORY[i],trait:traits.get(i)||null,stats,rate:(1/stats[2]).toFixed(2)}
  assert.equal(Boolean(entry.trait),entry.cost>=3)
  assert(members[house].includes(i)&&entry.role&&stats.length===7)
  return entry
})
assert.equal(roster.length,30)
assert.equal(new Set(members.flat()).size,roster.length)
export const battle=key=>read(key,source('battle'))
const equipment=source('equipment')
export const componentLabels=read('LABELS',equipment)
export const parts=read('PART_NAMES',equipment)
export const categories=read('CATEGORIES',equipment)
const itemText=equipment.split('const RECIPES=[')[1].split('\n]')[0]
export const recipes=itemText.trim().split('\n').map(line=>{
  const [a,b,name,category,icon,effect]=JSON.parse(line.trim().replace(/,$/,'').replace(/,(ALL|MAGE|GUARD|DIVER|HUNTER|HEALER),/,',"$1",'))
  return {a,b,name,category:['通用',...categories][['ALL','GUARD','MAGE','HUNTER','HEALER','DIVER'].indexOf(category)],icon,effect}
})
assert.equal(recipes.length,21)
const itemIds=Object.fromEntries(Array.from(equipment.matchAll(/^const ([A-Z_]+)=(\d+)$/gm),m=>[m[1],Number(m[2])]))
const rows=source('loadouts').split('const BUILDS = [')[1].split('\n]')[0].trim().split('\n')
assert.equal(rows.length,roster.length)
const used=new Set()
rows.forEach((line,i)=>{
  const [fields,comment]=line.split('#')
  assert.equal(comment.trim(),roster[i].name)
  const [title,...choices]=JSON.parse(fields.trim().replace(/,$/,'').replace(/E\.([A-Z_]+)/g,(_,key)=>String(itemIds[key])))
  assert.equal(choices.length,3)
  assert.equal(new Set(choices.map(([id])=>id)).size,3)
  roster[i].build=title
  roster[i].picks=choices.map(([id,why])=>{
    const item=recipes[id-parts.length]
    assert(item&&why.length&&title.length)
    used.add(id)
    return [item.name,why]
  })
})
assert.equal(used.size,recipes.length)

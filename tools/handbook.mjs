// Regenerate the player reference from the same stat and recipe tables as the game.
import {writeFileSync} from 'node:fs'
import assert from 'node:assert/strict'
import {read,roster,members,recipes,parts,categories,componentLabels,battle} from './game_data.mjs'
const out=[]
const p=(...lines)=>out.push(...lines,'')
function table(columns,rows){
 const fmt=row=>'| '+row.join(' | ')+' |'
 p(fmt(columns),fmt(columns.map(()=>'---')),...rows.map(fmt))
}
const names=read('BONDS'), synergy=read('SYNERGY')
const fees=[1,2,3,4].map(k=>roster.filter(u=>u.cost===k).length)
const advice=[
 '茜拉只需 1 费。首店就能凑出三灰烬，让她跳向边角，把灼烧带到后排。前排吃紧时可先补刺梨叠守誓。',
 '朔音放在 3 费。先用伊瑟和星弦积攒法力优势，中期再让她跳入后排打断施法。镜遁在首次跌破半血时给她一次转移机会。',
 '刺梨是 2 费守誓。低费阵容提前有了前排，给森语的定时治疗争取时间，后续和柏妮搭配叠加守誓。',
 '维拉是 4 费猎星。用夜织和妮克丝压低血线，后期补入维拉，第四箭和破甲箭专门收割。',
 '澜珂、沫沫都只需 1 费，立刻享受开局攻速。汐歌提供续战能力，4 费鲛月击杀后跳向下一个后排目标。',
 '塔娅与枣蜜先过渡。3 费图兰负责抵挡开场控制，4 费弥砂在战斗后段用范围法术和星痕收尾。'
]
p('# 魔女夜宴 · 1.2 数值与配装',
'',
'在备战时按 **B** 打开装备工坊。想看配装效果，战斗中切到「暴击」或「被动」，战后点「查看触发次数」。')
p('### 怎么用推荐装备')
p('图鉴列出每位魔女优先考虑的三件装备。在工坊点顶部推荐卡，或按 **1 / 2 / 3**，直接跳到对应配方。星号标出当前魔女的三件推荐。缺两件相同材料时会显示「×2」。')
p('有成装时优先用背包里的那一件。没有成装时，工坊会优先展示能合的配方。若选定配方更适合其他队员，中栏会出现选人按钮。点击只换人并保留配方，确认穿戴或合成才会消耗物品。')
p('下方每个阵营都有推荐顺序和理由。全程最多合成 7 件进阶装备，可以先给主力和前排各做第一件，再看掉落决定后续搭配。')
p('## 选人和站位')
p('共 '+roster.length+' 人，1 至 4 费各有 '+fees.join('、')+' 人。六个阵营各 5 人，守誓、咒术、猎星、灵药分别有 '+names.slice(6).map(job=>roster.filter(u=>u.role===job).length).join('、')+' 人。每个阵营都能找到四种职业。羁绊只计算上阵的不同角色。')
p('**刺客**　'+roster.filter(u=>u.kind==='近战刺客').map(u=>u.name).join('、')+'属于近战输出，保留原职业羁绊。开战时优先跳到对方最后一排、靠近自己这一侧的目标旁。多名刺客尽量分目标，按棋盘顺序预留空格。没有相邻空格就寻找下一名敌人，全部被堵住时留在原地转为正常寻路。')
p('点选或拖动刺客可预览首跳。金圈是落点，粉色箭头指向开局目标。敌人可以在飞行中移动。朔音与鲛月的再跳会重新选位。')
table(['羁绊','不同角色数','各档效果'],names.map((name,i)=>[name,read('THRESHOLDS')[i].join(' / '),synergy[i]]))
p('## 一星角色与技能')
p('下表的攻速为基础每秒普攻次数，射程按格计算，法力为初始值。暴击列为概率，暴伤列为触发后的伤害倍率。法力达到 100 时，下次行动优先施法。')
for(const [i,ids] of members.entries()){
 const sorted=[...ids].sort((x,y)=>roster[x].cost-roster[y].cost||x-y)
 p('### '+names[i], '',advice[i])
 table(['费用','魔女','职业','生命','攻击','攻速','射程','法力','暴击','暴伤'], sorted.map(id=>{
   const u=roster[id],s=u.stats
   return [u.cost,u.name,u.role+(u.kind==='近战刺客'?' · 刺客':''),s[0],s[1],u.rate,s[3],s[4],s[5]+'%',s[6]+'%']
 }))
 table(['魔女','主动技能','3、4 费被动'], sorted.map(id=>{
   const u=roster[id]
   return [u.name,'**'+u.spell+'**　'+u.effect,u.trait?'**'+u.trait[0]+'**　'+u.trait[1]:'—']
 }))
 table(['魔女','搭配思路','第一件','第二件','第三件'], sorted.map(id=>{
   const u=roster[id]
   return [u.name,u.build,...u.picks.map(([name,why])=>'**'+name+'**<br>'+why)]
 }))
}
p('## 掉落与合成')
p('开局给 2 件随机散件。第 1 至 11 层只要进入下一层就会获得 1 件，第 4、8 层击败首领额外多 1 件。普通层失利后仍能继续时也会获得散件。首领重试不重复发放。到达第 12 层一共获得 15 件，最多能合成 7 件进阶装备并留下 1 件散件。')
p('散件可以直接穿。合成时先卸回背包，任意两件散件可合成一件进阶装备，同种也可。成装保留两个散件的基础属性，合成不可逆。每位魔女有三个装备位，可以叠穿同种散件，同名成装限一件。换装免费，升星优先保留原站位的装备，溢出和重复成装退还背包。出售时装备全部退回。')
table(parts,[componentLabels])
p('### 交叉查配方')
table(['散件',...parts],parts.map((key,i)=>[key,...parts.map((_,j)=>recipes.find(x=>x.a===Math.min(i,j)&&x.b===Math.max(i,j)).name)]))
p('### 进阶装备')
p('共 21 件。工坊的星标表示当前魔女的三件推荐，所有职业都能使用。守誓、咒术、猎星、灵药和刺客都有专用搭配，另有七件通用装备。')
for(const job of [...categories,'通用']){
 const set=recipes.filter(x=>x.category===job)
 assert(set.length>=(job==='通用'?3:2))
 table([job+' · '+set.length+' 件','材料','附加效果'],set.map(t=>[t.name,parts[t.a]+' ＋ '+parts[t.b],t.effect]))
}
p('### 五组搭配思路')
table(['角色','先合','再补','用法'],[
 ['图兰','山岳冠冕','行军壁垒','前排居中，让两侧队友吃到开场护盾。普攻继续补盾。'],
 ['弥砂','熔星魔典','折光水晶','用月辉格争取提早施法。魔典和水晶强化主动技能，星痕单独结算。'],
 ['维拉','隼眼连弩','逐星靴','第四次普攻必暴，触发弹射和额外回蓝。'],
 ['汐歌','暖泉壶','流光披帛','每 5 秒的护盾与施法护盾都能吃到暖泉壶的加成。'],
 ['鲛月','无声匕首','穿影针','先对准敌方脆弱后排。击杀后回蓝提速，再跳时重置首次突袭加伤。前两次普攻必暴只计算一次。']
])
p('## 数值计算')
p('- 一至三星的生命和攻击依次为基础值的 1、1.65、2.72 倍并四舍五入，再加装备的固定数值。升星不放大装备。\n- 基础攻速为攻击间隔的倒数。每个风轮让基础攻速提高 10%。开场潮汐、乘风、疾风发条与临时加速按比例相加，再乘以装备后的攻速。女巫沙漏为独立的 1.16 倍倍率。结算时取最接近的 0.05 秒，最短普攻间隔 0.35 秒。\n- 暴击率上限 100%，普通暴伤上限 250%，极夜星盘把上限提至 280%。普攻默认可以暴击，主动技能需要折光水晶。追加箭、回响、持续伤害和反伤单独结算，不再触发普攻暴击。\n- 命中一次普攻回 21 点法力，秘法手札额外提供 4 点。月辉格开局加 25 点。护盾最多等于受益者的生命上限。首领受到的眩晕时长为通常的 43%。\n- 每场第 26 秒后逐步提高伤害，45 秒时双方仍有存活单位则计为挑战失败。')
p('一星鲛月装备无声匕首和夜猫面具后，攻击由 63 提到 69，暴击由 24% 提到 54%，暴伤仍为 175%。不计羁绊、遗物和减伤时，第一刀造成 121 点暴击伤害，另加 38 点突袭伤害。')
p('### 商店费用分布')
p('每格先按等级抽费用，再从相应费用的魔女中加权抽取。已有同名魔女的权重更高。首次开店前三格按契约固定，升到三星后停止抽取同名卡。')
table(['等级','1 费','2 费','3 费','4 费'],read('RECRUIT').map((line,i)=>[i+3,...line.map(v=>v+'%')]))
p('### 敌方成长')
p('敌方属性按怪物基础值、楼层倍率、难度倍率相乘后四舍五入。首领有独立基础值，所以首领层的倍率会回落。')
table(['难度','起始烛火','起始金币','生命倍率','攻击倍率'],read('DIFFICULTY').map((d,i)=>[d,read('BASE_LIFE')[i],read('START_GOLD')[i],[.90,1,1.115][i],[.87,1,1.12][i]]))
const hp=battle('HEALTH_SCALE'),atk=battle('POWER_SCALE')
table(['层数','关卡','敌人数','生命倍率','攻击倍率','本层散件'],read('STAGES').map((stage,i)=>[i+1,stage,battle('WAVES')[i].length,hp[i].toFixed(2),atk[i].toFixed(2),i===11?'终局':([3,7].includes(i)?'胜利后 2 件':'继续时 1 件')]))
p('角色、装备与关卡表来自当前工程。修改数据后可在项目根目录运行 `node tools/handbook.mjs` 更新此文件。')
writeFileSync('数值与配装.md',out.join('\n'))
console.log('Guide:',roster.length,'heroes,',recipes.length,'recipes,',hp.length,'waves')

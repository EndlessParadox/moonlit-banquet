extends RefCounted
## Stable inventory IDs. Each of the 21 unordered pairs has one recipe.
const PARTS=6
const COUNT=27
const LIMIT=3
const ALL=-1
const GUARD=0
const MAGE=1
const HUNTER=2
const HEALER=3
const DIVER=4
const CATEGORIES=["守誓","咒术","猎星","灵药","刺客"]
const COLORS=["ffac7f","76e6d2","ff91bf","ffdb91","9dbdff","d1a1ff"]
const PART_NAMES=["焰钢","风轮","绯瞳","岩心","月露","星纱"]
const ICONS=["sword","fast","target","shield","zap","spark"]
const LABELS=["攻击 +6","攻速 +10%","暴击 +10%","生命 +80","初始法力 +12","暴伤 +20%"]
# First two columns are components. The recommended role never locks another role out.
const RECIPES=[
	[0,0,"铸日双锋",ALL,"cross","造成的所有伤害提高 10%。"],
	[0,1,"蜂群短弓",HUNTER,"bow","每第三次普攻向最低血量比例的敌人补射 85% 攻击力的箭。"],
	[0,2,"无声匕首",DIVER,"sword","前两次普攻必定暴击。刺客每次跳跃后的首次普攻额外造成 55% 攻击力的伤害。"],
	[0,3,"饮血玫瑰",ALL,"heart","普攻与技能直接伤害的 16% 转为自身治疗。"],
	[0,4,"熔星魔典",MAGE,"book","主动技能伤害提高 24%。"],
	[0,5,"残月镰",ALL,"moon","攻击生命低于 40% 的目标时伤害提高 28%。"],
	[1,1,"疾风发条",ALL,"fast","每次普攻命中获得 4% 攻速，最多 8 层。"],
	[1,2,"隼眼连弩",HUNTER,"target","普攻暴击会弹射到另一名敌人，造成 80% 攻击力的伤害。仅余一人时改为追击原目标。"],
	[1,3,"行军壁垒",GUARD,"flag","每第四次普攻命中，获得最大生命 9% 的护盾。"],
	[1,4,"萤火风铃",HEALER,"leaf","每第三次普攻命中，为生命比例最低的友军治疗 100% 攻击力。"],
	[1,5,"逐星靴",ALL,"feather","普攻暴击额外获得 9 点法力。"],
	[2,2,"夜猫面具",DIVER,"hat","普攻暴击时回复自身最大生命的 5%，每秒至多一次。"],
	[2,3,"绯色护符",ALL,"gem","生命首次低于 45% 时获得最大生命 24% 的护盾。"],
	[2,4,"折光水晶",MAGE,"magic","主动技能伤害可以暴击，额外增加 12% 暴击率。"],
	[2,5,"穿影针",DIVER,"hit","击杀后获得 25 点法力和 30% 攻速，持续 4 秒，可刷新。"],
	[3,3,"山岳冠冕",GUARD,"crown","开战获得最大生命 20% 的护盾，相邻队友获得佩戴者最大生命 8% 的护盾。"],
	[3,4,"暖泉壶",HEALER,"flask","施加的治疗与护盾提高 25%。"],
	[3,5,"荆棘甲",GUARD,"shield","遭到普攻时，反弹所受伤害的 30%。"],
	[4,4,"回潮沙漏",MAGE,"hourglass","施法后返还 18 点法力。"],
	[4,5,"流光披帛",HEALER,"spark","施法后为生命比例最低的两名友军各加 90% 攻击力的护盾。"],
	[5,5,"极夜星盘",ALL,"star","额外增加 18% 暴击率，暴击伤害上限提高至 280%。"]
]
const SUN=6
const BEES=7
const KNIFE=8
const ROSE=9
const BOOK=10
const SCYTHE=11
const SPRING=12
const BOW=13
const WALL=14
const BELL=15
const BOOTS=16
const MASK=17
const CHARM=18
const GLASS=19
const NEEDLE=20
const CROWN=21
const POT=22
const THORN=23
const CLOCK=24
const SILK=25
const ATLAS=26

static func name_of(i:int)->String:
	return PART_NAMES[i] if i<PARTS else RECIPES[i-PARTS][2]

static func icon_of(i:int)->String:
	return ICONS[i] if i<PARTS else RECIPES[i-PARTS][4]

static func category(i:int)->int:
	return ALL if i<PARTS else RECIPES[i-PARTS][3]

static func job(i:int)->String:
	return "散件" if i<PARTS else ("通用" if category(i)==ALL else CATEGORIES[category(i)])

static func color(i:int)->Color:
	return Color(COLORS[i]) if i<PARTS else Color(["ffce82","c9a0ff","81caff","84ebbd","ff97bf","f9e3b4"][posmod(category(i),6)])

static func parts(i:int)->Array:
	return [i] if i<PARTS else RECIPES[i-PARTS].slice(0,2)

static func recipe(a:int,b:int)->int:
	if a<0 or b<0 or a>=PARTS or b>=PARTS:
		return -1
	for k in RECIPES.size():
		if RECIPES[k][0]==mini(a,b) and RECIPES[k][1]==maxi(a,b):
			return k+PARTS
	return -1

static func can_make(bag:Array,i:int)->bool:
	if i<PARTS or i>=COUNT:
		return false
	var p=parts(i)
	return bag[p[0]]>=1 and bag[p[1]]>int(p[0]==p[1])

static func bonuses(list:Array)->Array:
	var p=[0,0,0,0,0,0]
	for item in list:
		for a in parts(item):
			p[a]+=1
	return p

static func stats_line(i:int)->String:
	if i<PARTS:
		return LABELS[i]
	var p=parts(i)
	if p[0]==p[1]:
		return ["攻击 +12","攻速 +20%","暴击 +20%","生命 +160","初始法力 +24","暴伤 +40%"][p[0]]
	return LABELS[p[0]]+"  ·  "+LABELS[p[1]]

static func description(i:int)->String:
	var text=stats_line(i)
	if i>=PARTS:
		text+="\n"+RECIPES[i-PARTS][5]
	return text

static func hint(i:int)->String:
	var title=name_of(i)+"  ·  "+job(i)
	if i>=PARTS:
		var p=parts(i)
		title+="   "+name_of(p[0])+" + "+name_of(p[1])
	return title+"|"+description(i)

static func allowed(list:Array,i:int)->bool:
	return i>=0 and i<COUNT and list.size()<LIMIT and (i<PARTS or i not in list)

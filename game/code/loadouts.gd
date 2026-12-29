extends RefCounted
## Display-only advice. Inventory changes still pass through Run.equip / forge.
const C=preload("res://code/codex.gd")
const E=preload("res://code/equipment.gd")
# Indexed by stable unit ID. Each recommendation pairs an item with a specific interaction.
const BUILDS = [
	["援护反击",[E.CROWN,"开局为相邻队友加盾"],[E.THORN,"嘲讽期间反弹普攻伤害"],[E.POT,"加厚赤狮壁垒的护盾"]], # 蕾奥娜
	["火球爆发",[E.BOOK,"放大火球的范围伤害"],[E.GLASS,"让余烬新星可以暴击"],[E.ATLAS,"提高火球暴击率与暴伤"]], # 琥珀
	["连射追击",[E.BEES,"第三箭与穿羽一起追射"],[E.SPRING,"加快穿羽的触发频率"],[E.SUN,"同时强化追箭与灼烧"]], # 绯羽
	["全队续航",[E.POT,"群疗与糖衣护盾同时增强"],[E.CLOCK,"缩短两次群体净化的间隔"],[E.SILK,"群疗后保护两名残血队友"]], # 蜜珂
	["控场护卫",[E.CROWN,"抵挡近身时的首轮伤害"],[E.CLOCK,"更快再次冻结周围敌人"],[E.POT,"同时加厚冰盾和开场盾"]], # 伊瑟
	["落月控场",[E.BOOK,"强化落月的范围伤害"],[E.GLASS,"让密集区内的落月暴击"],[E.CLOCK,"提高后续落月的施放频率"]], # 瑟琳
	["穿透速射",[E.BOW,"提高射速并补上弹射"],[E.SPRING,"连击叠攻速，提早攒满法力"],[E.BEES,"第三箭追击最弱目标"]], # 星弦
	["回蓝支援",[E.BELL,"引灯回蓝时同步治疗"],[E.SPRING,"加快引灯与风铃的触发"],[E.CLOCK,"频繁为两名队友治疗回蓝"]], # 澪
	["高血守护",[E.CROWN,"开场盾保护年轮的减伤血线"],[E.POT,"回血与群体护盾同时增强"],[E.WALL,"每四次命中补盾保住血线"]], # 柏妮
	["藤蔓控制",[E.CLOCK,"更频繁地施放范围眩晕"],[E.BOOK,"提高荆蔓牢笼的伤害"],[E.SILK,"控制敌人时保护残血队友"]], # 芙蕾
	["乘风连弩",[E.BOW,"借乘风叠速触发更多弹射"],[E.BEES,"高攻速下反复追加追箭"],[E.ATLAS,"增加暴击与连弩触发机会"]], # 榛果
	["单体急救",[E.POT,"提高急救量与后续护盾"],[E.SILK,"单体急救同时保护另一人"],[E.BELL,"两次施法之间补治疗"]], # 蘑铃
	["荆棘反伤",[E.THORN,"与黑棘王座的反伤叠加"],[E.CROWN,"开局撑到第一次嘲讽"],[E.CHARM,"半血反击后再补一层护盾"]], # 缪拉
	["诅咒增伤",[E.BOOK,"强化噬夜之书的直接伤害"],[E.CLOCK,"加快易伤标记的刷新"],[E.GLASS,"放大诅咒的单体爆发"]], # 夜织
	["双刃续战",[E.KNIFE,"落地突袭，前两刀必暴"],[E.MASK,"用前两刀必暴触发自疗"],[E.ROSE,"普攻和技能都能吸血"]], # 妮克丝
	["汲魂治疗",[E.POT,"强化收魂和灵魂交换"],[E.BOOK,"提高汲取伤害与等量治疗"],[E.CLOCK,"提高交换生命的频率"]], # 露露
	["突袭缠斗",[E.KNIFE,"跳入后排，首刀追加伤害"],[E.ROSE,"两段旋火斩都能吸血"],[E.CHARM,"在双斩护盾消失后保命"]], # 茜拉
	["镜遁突袭",[E.KNIFE,"镜遁再跳可再次触发突袭"],[E.CLOCK,"更频繁地眩晕并削减法力"],[E.GLASS,"增强碎镜禁咒的单体爆发"]], # 朔音
	["荆篱前排",[E.CROWN,"堆生命，同时加厚荆篱盾"],[E.WALL,"用高生命换取循环护盾"],[E.THORN,"扛住普攻并反击攻击者"]], # 刺梨
	["断弦暴击",[E.BOW,"第四箭必暴可触发弹射"],[E.BOOTS,"第四箭必暴，稳定额外回蓝"],[E.ATLAS,"放大断弦必暴的收益"]], # 维拉
	["潮涌前卫",[E.CROWN,"护住开局抢攻的队友"],[E.WALL,"借潮汐攻速更快补盾"],[E.CLOCK,"增加拍岸的控场次数"]], # 澜珂
	["连锁暴击",[E.GLASS,"三段水泡都能触发暴击"],[E.BOOK,"三段连锁均提高伤害"],[E.ATLAS,"放大水泡的暴击伤害"]], # 珊雅
	["逐浪速攻",[E.BEES,"利用逐浪提速连续追箭"],[E.BOW,"提高弹射频率与攻速"],[E.SPRING,"在潮汐结束后维持攻速"]], # 沫沫
	["珠光护盾",[E.POT,"同时强化珠光与摇篮护盾"],[E.SILK,"施法后给残血队友再补盾"],[E.BELL,"在两次珠光之间补治疗"]], # 汐歌
	["连跳收割",[E.KNIFE,"每次跃袭后的首刀额外加伤"],[E.NEEDLE,"击杀再跳时回蓝并提速"],[E.SCYTHE,"强化裂潮对残血的斩杀"]], # 鲛月
	["砂岩坚守",[E.CROWN,"开战先保护身边的队友"],[E.WALL,"持续补盾，等星砂叠层"],[E.POT,"增强自己与队友的双人盾"]], # 图兰
	["星痕爆发",[E.BOOK,"提高星阵的范围伤害"],[E.GLASS,"让星阵暴击，压低血线"],[E.SUN,"星阵和星痕都能获得增伤"]], # 弥砂
	["远程破绽",[E.BEES,"补射生命比例最低的敌人"],[E.SPRING,"提速攒蓝，更早打出易伤"],[E.BOOTS,"暴击回蓝，更快再次点名"]], # 塔娅
	["净化回蓝",[E.CLOCK,"频繁净化并给队友回蓝"],[E.POT,"抬高甜泉的单次治疗量"],[E.BELL,"缓解净化间隔的血量压力"]], # 枣蜜
	["砂刃突袭",[E.KNIFE,"保证落地后的两次暴击"],[E.GLASS,"让回砂刃的范围伤害暴击"],[E.MASK,"靠必暴回血撑到施法护盾"]], # 莎莉
]

static func picks(id:int)->Array:
	var row=BUILDS[id]
	return [row[1][0],row[2][0],row[3][0]]

static func priority(id:int,item:int)->int:
	for j in 3:
		if BUILDS[id][j+1][0]==item: return j+1
	return 0

static func reason(id:int,item:int)->String:
	var order=priority(id,item)
	return BUILDS[id][order][1] if order else ""

static func equipped_count(p)->int:
	var count=0
	for item in p.gear:
		if priority(p.id,item)>0: count+=1
	return count

static func summary(id:int)->String:
	var labels=[]
	for i in picks(id): labels.append(E.name_of(i))
	return " → ".join(labels)

static func hint(id:int,item:int)->String:
	var order=priority(id,item)
	return E.hint(item)+"\n"+C.NAMES[id]+" · 推荐 %d　"%order+reason(id,item)

static func missing(bag:Array,item:int)->Array:
	var missing_parts=[]
	var pair=E.parts(item)
	for k in 2:
		if bag[pair[k]]<=int(k==1 and pair[0]==pair[1]):
			missing_parts.append(pair[k])
	return missing_parts

static func shortage(parts:Array)->String:
	if parts.is_empty(): return ""
	var text=E.name_of(parts[0])
	if parts.size()==2:
		text+=" ×2" if parts[0]==parts[1] else "、"+E.name_of(parts[1])
	return text

static func state(p,bag:Array,item:int)->String:
	if item in p.gear: return "已穿戴"
	if bag[item]>0: return "可穿戴" if p.gear.size()<E.LIMIT else "在背包"
	var need=missing(bag,item)
	if need.is_empty(): return "可合成"
	return "缺"+shortage(need)

static func next_pick(p,bag:Array)->int:
	# A finished item costs no materials. Otherwise prefer a craftable core pick,
	# and if none is available, show the closest goal without consuming anything.
	var best=-1
	var score=-1
	for item in picks(p.id):
		if item in p.gear: continue
		var value=3 if bag[item]>0 else 2-missing(bag,item).size()
		if value>score:
			score=value
			best=item
	return best

static func suitable(id:int,item:int)->bool:
	return priority(id,item)>0 or E.category(item)==C.ROLE[id] or (E.category(item)==E.DIVER and id in C.ASSASSINS)

static func recipient(slots:Array,item:int,selected:int)->int:
	# Active board first, then substitutes. A known build takes precedence over a role match.
	var best=-1
	var quality=0
	for j in slots.size():
		var u=slots[j]
		if not u or not E.allowed(u.gear,item) or not suitable(u.id,item): continue
		var rank=priority(u.id,item)
		var score=(80 if j<21 else 0)+(10*(4-rank) if rank else 0)+u.star*2+int(j==selected)
		if score>quality:
			best=j
			quality=score
	return best

static func recipe_score(p,bag:Array,item:int)->int:
	var order=priority(p.id,item)
	var affinity=10*(4-order) if order else (5 if suitable(p.id,item) else 0)
	if item in p.gear: affinity=-5
	return (100 if E.can_make(bag,item) else 0)+affinity

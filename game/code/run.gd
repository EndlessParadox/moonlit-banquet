extends RefCounted
## Campaign model. All placement and economy operations are independent of the renderer.
const C = preload("res://code/codex.gd")
const FIELD=21
const SIZE=29
const SAVE_VERSION=3
var rng=RandomNumberGenerator.new()
var s={}
var message=""
var event={}
var last_merge=-1

func start(difficulty=1,pair=0,seed_value=0):
	rng.randomize()
	if seed_value:
		rng.seed=seed_value
	s={"version":SAVE_VERSION,"seed":rng.seed,"random":rng.state,"difficulty":difficulty,"start":pair,
		"hp":C.BASE_LIFE[difficulty],"stage":1,"wins":0,"losses":0,"streak":0,"best":0,
		"gold":C.START_GOLD[difficulty],"level":3,"xp":0,"shop":[],"slots":[],"locked":false,
		"next_id":1,"relics":[],"offers":[],"phase":"prep","last":{},"moon":[],"free":false,
		"best_unit":-1,"best_damage":0,"merges":0,"score":0,"attempt":1,"ranks":[]}
	s.slots.resize(SIZE)
	for id in C.STARTS[pair]:
		new_piece(id,best_open(id))
	roll()
	if pair<2:
		s.shop[0]=C.STARTS[pair][0]
		s.shop[1]=[6,1][pair]
	else:
		s.shop[0]=0 if pair==3 else 4
		s.shop[1]=C.STARTS[pair][1] if pair==2 else 13
	s.shop[2]=[11,11,6,6][pair]
	choose_moon()
	message=""
	event={}

func pack():
	s.random=rng.state
	return s.duplicate(true)

func restore(data):
	if not valid(data):
		return false
	s=data.duplicate(true)
	rng.seed=s.seed
	rng.state=s.random
	return true

static func has_types(d,keys,t):
	if typeof(d)!=TYPE_DICTIONARY:
		return false
	for k in keys:
		if typeof(d.get(k))!=t:
			return false
	return true

static func number_list(list,low,high,no_duplicates=true):
	if typeof(list)!=TYPE_ARRAY:
		return false
	var seen={}
	for id in list:
		if typeof(id)!=TYPE_INT or id<low or id>high or no_duplicates and seen.has(id):
			return false
		seen[id]=true
	return true

static func valid_report(last):
	if not has_types(last,["won","timeout","repeat","level_up"],TYPE_BOOL) or not has_types(last,["gold","damage","interest","streak","bonus","base"],TYPE_INT):
		return false
	if not has_types(last,["table"],TYPE_ARRAY) or last.table.is_empty() or last.table.size()>8:
		return false
	if typeof(last.get("time")) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(last.time) or last.time<0 or last.time>45.1:
		return false
	for row in last.table:
		if not has_types(row,["id","star","idx","damage","healing","guarded","taken","kills","casts"],TYPE_INT):
			return false
		if row.id<0 or row.id>=16 or row.star not in [1,2,3] or row.idx not in range(8):
			return false
		for k in ["damage","healing","guarded","taken","kills","casts"]:
			if row[k]<0 or row[k]>10000000:
				return false
	return true

static func valid(d)->bool:
	if not has_types(d,["version","seed","random","difficulty","start","hp","stage","wins","losses","streak","gold","level","xp","next_id","score","merges","attempt","best","best_unit","best_damage"],TYPE_INT) or d.version!=SAVE_VERSION:
		return false
	if not has_types(d,["slots","shop","relics","moon","offers","ranks"],TYPE_ARRAY) or not has_types(d,["free","locked"],TYPE_BOOL):
		return false
	if d.get("phase") not in ["prep","reward","result","end"] or typeof(d.get("last"))!=TYPE_DICTIONARY:
		return false
	if d.difficulty not in [0,1,2] or d.start not in [0,1,2,3] or d.slots.size()!=SIZE or d.shop.size()!=5:
		return false
	if d.level<3 or d.level>8 or d.stage<1 or d.stage>C.MAX_ROUND or d.gold<0 or d.gold>10000 or d.xp<0 or d.xp>=maxi(C.XP[d.level],1):
		return false
	if d.hp<0 or d.hp>C.BASE_LIFE[d.difficulty] or d.hp==0 and d.phase!="end":
		return false
	if d.best_unit not in range(-1,16) or d.best_damage<0 or d.score<0 or d.attempt<1 or d.attempt>90 or d.next_id<=1 or d.next_id>100000:
		return false
	var placed=0
	var uids={}
	var duplicates={}
	var total={}
	for i in SIZE:
		var u=d.slots[i]
		if u==null:
			continue
		if not has_types(u,["id","star","uid"],TYPE_INT) or u.star not in [1,2,3] or u.id not in range(16):
			return false
		if u.uid<=0 or u.uid>=d.next_id or uids.has(u.uid):
			return false
		uids[u.uid]=true
		var key=u.star*16+u.id
		duplicates[key]=duplicates.get(key,0)+1
		total[u.id]=total.get(u.id,0)+[1,3,9][u.star-1]
		if duplicates[key]>=3 or total[u.id]>9:
			return false
		placed+=int(i<FIELD)
	if uids.is_empty() or placed>d.level or not number_list(d.shop,-1,15,false):
		return false
	if d.relics.size()>4 or not number_list(d.relics,0,C.RELICS.size()-1):
		return false
	if d.moon.size()!=(3 if 5 in d.relics else 1) or not number_list(d.moon,0,FIELD-1):
		return false
	if d.offers.size()!=(3 if d.phase=="reward" else 0) or not number_list(d.offers,0,C.RELICS.size()-1):
		return false
	for relic in d.offers:
		if relic in d.relics:
			return false
	if d.ranks.size()>90 or d.ranks.size()!=d.wins+d.losses or d.wins<0 or d.losses<0:
		return false
	var floor_id=1
	var wins=0
	for i in d.ranks.size():
		var entry=d.ranks[i]
		if typeof(entry)!=TYPE_ARRAY or entry.size()!=3 or typeof(entry[0])!=TYPE_INT or typeof(entry[1])!=TYPE_BOOL or typeof(entry[2])!=TYPE_INT:
			return false
		if entry[0]!=floor_id or entry[2]<0 or entry[2]>12 or entry[1]!=(entry[2]==0):
			return false
		wins+=int(entry[1])
		if (i<d.ranks.size()-1 or d.phase=="prep") and (entry[1] or floor_id not in C.BOSS):
			floor_id+=1
	if d.stage!=floor_id or d.wins!=wins:
		return false
	if d.ranks.is_empty():
		return d.last.is_empty() and d.phase=="prep" and d.relics.is_empty()
	if not valid_report(d.last) or d.last.won!=d.ranks.back()[1] or d.last.damage!=d.ranks.back()[2]:
		return false
	if d.phase=="reward" and (d.stage not in [2,5,8,11] or d.last.repeat):
		return false
	var awards=0
	for round_id in [2,5,8,11]:
		awards+=int(d.stage>round_id)
	if d.relics.size()!=awards:
		return false
	return d.phase!="end" or d.hp==0 or (d.stage==C.MAX_ROUND and d.last.won)

func new_piece(id,slot):
	s.slots[slot]={"id":id,"star":1,"uid":s.next_id}
	s.next_id+=1

func field():
	return s.slots.slice(0,FIELD)

func count_board():
	var a=0
	for i in FIELD:
		if s.slots[i]!=null:
			a+=1
	return a

func counts():
	return C.count_bonds(field())

func interest():
	return mini(s.gold/10,4)

func streak_bonus():
	return mini(absi(s.streak)/2,3)

func reroll_price():
	return 0 if s.free else 2

func xp_cost():
	return mini(4,C.XP[s.level]-s.xp) if s.level<8 else 0

func best_open(id):
	if count_board()<s.level:
		var rows=[[0,1,2],[1,2,0],[2,1,0],[2,1,0]][id%4]
		var columns=[[2,4,3,0,6,1,5],[4,2,5,1,3,6,0],[3,1,5,0,6,2,4],[3,5,1,6,0,4,2]][id%4]
		for y in rows:
			var fallback=-1
			for x in columns:
				var slot=y*7+x
				if s.slots[slot]:
					continue
				if fallback<0:
					fallback=slot
				if y>0 and s.slots[slot-7] or y<2 and s.slots[slot+7]:
					continue
				return slot
			if fallback>=0:
				return fallback
	return s.slots.find(null,FIELD)

func has_match(id):
	for p in s.slots:
		if p and p.id==id and p.star<3:
			return true
	return false

func match_count(id,star):
	var count=0
	for p in s.slots:
		if p and p.id==id and p.star==star:
			count+=1
	return count

func next_star(id):
	if match_count(id,1)>=2:
		return 3 if match_count(id,2)>=2 else 2
	return 1

func copies(id):
	var n=0
	for p in s.slots:
		if p and p.id==id:
			n+=[1,3,9][p.star-1]
	return n

func roll():
	s.shop=[]
	var odds=C.RECRUIT[s.level-3]
	for index in 5:
		var r=rng.randi_range(1,100)
		var rarity=1
		for p in odds:
			r-=p
			if r<=0:
				break
			rarity+=1
		var pool=[]
		for id in 16:
			if C.COST[id]!=rarity or copies(id)>=9:
				continue
			if s.shop.count(id)>=2:
				continue
			pool.append(id)
			pool.append(id)
			# Modest, visible preference for units already in one's collection.
			if has_match(id):
				pool.append(id)
			if next_star(id)>1:
				pool.append(id)
		if pool.is_empty():
			for id in 16:
				if copies(id)<9:
					pool.append(id)
		s.shop.append(pool[rng.randi_range(0,pool.size()-1)] if pool else -1)

func choose_moon():
	var x=rng.randi_range(1,5)
	var y=rng.randi_range(0,2)
	s.moon=[7*y+x]
	if 5 in s.relics:
		s.moon.append(7*((y+1)%3)+(x+2)%7)
		s.moon.append(7*((y+2)%3)+(x+5)%7)

func reject(why):
	message=why
	return false

func ok(note="",data={}):
	message=note
	event=data
	return true

func reroll():
	if s.phase!="prep":
		return false
	if s.gold<reroll_price():
		return reject("金币不足，刷新需要 2 金币")
	s.gold-=reroll_price()
	s.free=false
	s.locked=false
	roll()
	return ok()

func toggle_lock():
	if s.phase!="prep":
		return false
	s.locked=not s.locked
	return ok("本轮商店将保留到下一轮" if s.locked else "已解除商店锁定")

func grant_xp(amount):
	s.xp+=amount
	while s.level<8 and s.xp>=C.XP[s.level]:
		s.xp-=C.XP[s.level]
		s.level+=1
	if s.level>=8:
		s.xp=0

func buy_xp():
	if s.phase!="prep":
		return false
	var price=xp_cost()
	if price==0:
		return reject("已达到最高等级")
	if s.gold<price:
		return reject("金币不足")
	s.gold-=price
	var old=s.level
	grant_xp(price)
	if s.level!=old:
		return ok("升至 %d 级，可以多上阵一位魔女"%s.level,{"level":s.level})
	return ok("获得 %d 点经验"%price)

func recruit(index,target=-1):
	if s.phase!="prep" or index<0 or index>=5:
		return false
	var id=s.shop[index]
	if id<0:
		return reject("这位魔女已加入队伍")
	if C.COST[id]>s.gold:
		return reject("金币不足，还差 %d 枚"%(C.COST[id]-s.gold))
	if copies(id)>=9:
		return reject("这位魔女已升至三星")
	var dest=best_open(id)
	if target>=SIZE:
		return reject("请选择有效的格子")
	if target>=0:
		if s.slots[target] and (s.slots[target].id!=id or next_star(id)<=s.slots[target].star):
			return reject("请放到空位上")
		if not s.slots[target] and (target>=FIELD or count_board()<s.level):
			dest=target
		elif target<FIELD and count_board()>=s.level and next_star(id)==1:
			return reject("上阵人数已满，升级后可增加人数")
	if dest<0 and next_star(id)==1:
		return reject("候补席已满，请合成或出售魔女")
	s.gold-=C.COST[id]
	s.shop[index]=-1
	# The temporary overflow cell is only used when buying an immediate triple at full capacity.
	if dest<0:
		dest=SIZE
		s.slots.append(null)
	new_piece(id,dest)
	var spot=dest
	var rank=1
	last_merge=-1
	for star in [1,2]:
		var found=[]
		for i in s.slots.size():
			var u=s.slots[i]
			if u and u.id==id and u.star==star:
				found.append(i)
		if found.size()<3:
			break
		# Preserve a deployed original and its formation, even when the newly bought piece auto-deployed.
		var keep=found[0]
		if keep==spot and found[1]<FIELD:
			keep=found[1]
		rank+=1
		for i in found:
			if i!=keep:
				s.slots[i]=null
		s.slots[keep].star=rank
		spot=keep
		last_merge=keep
		s.merges+=1
	s.slots.resize(SIZE)
	if rank>1:
		if spot>=FIELD and count_board()<s.level:
			var open=best_open(id)
			if open>=0:
				s.slots[open]=s.slots[spot]
				s.slots[spot]=null
				spot=open
				last_merge=open
		return ok("%s  升至%s星！"%[C.NAMES[id],"二" if rank==2 else "三"],{"slot":spot,"rank":rank,"id":id})
	return ok("已加入候补席" if dest>=FIELD else "",{"slot":dest,"rank":1,"id":id})

func swap(a,b):
	if s.phase!="prep" or a<0 or a>=SIZE or b<0 or b>=SIZE or not s.slots[a]:
		return false
	if a==b:
		return ok()
	if a>=FIELD and b<FIELD and s.slots[b]==null and count_board()>=s.level:
		return reject("上阵已满，可以和场上的魔女交换")
	var tmp=s.slots[a]
	s.slots[a]=s.slots[b]
	s.slots[b]=tmp
	return ok("",{"from":a,"slot":b})

func sell(i):
	if s.phase!="prep" or i<0 or i>=SIZE or not s.slots[i]:
		return false
	if s.slots.count(null)>=SIZE-1:
		return reject("请至少保留一位魔女")
	var p=s.slots[i]
	var price=C.sell(p.id,p.star)
	s.gold+=price
	s.slots[i]=null
	return ok("送别%s  +%d 金币"%[C.NAMES[p.id],price],{"sold":i})

func autofill():
	if s.phase!="prep":
		return false
	var added=0
	while count_board()<s.level:
		var best=-1
		var score=-1.0
		var active=counts()
		for i in range(FIELD,SIZE):
			var u=s.slots[i]
			if not u:
				continue
			var pts=u.star*10+C.COST[u.id]
			var seen=false
			for on in field():
				if on and on.id==u.id:
					seen=true
					break
			if not seen:
				for k in C.kinds(u.id):
					if active[k]+1 in C.THRESHOLDS[k]:
						pts+=4
			if active[4]==0 and u.id%4==0:
				pts+=6
			if pts>score:
				best=i
				score=pts
		if best<0:
			break
		swap(best,best_open(s.slots[best].id))
		added+=1
	return ok("已补入 %d 位魔女"%added) if added else reject("没有可补入的空位或魔女")

func resolve(report):
	if s.phase!="prep":
		return false
	var win=report.won
	var damage=0
	var bonus=0
	var saved=interest()
	if win:
		s.streak=maxi(0,s.streak)+1
		s.wins+=1
		s.best=maxi(s.streak,s.best)
		s.score+=100*s.stage+20*report.friends
		bonus=1
		if 9 in s.relics:
			s.hp=mini(C.BASE_LIFE[s.difficulty],s.hp+2)
	else:
		s.streak=mini(0,s.streak)-1
		s.losses+=1
		damage=2+ceili(s.stage/3.0)+mini(5,report.enemies)
		if s.difficulty==0:
			damage=maxi(2,damage-2)
		s.hp=maxi(0,s.hp-damage)
	for row in report.table:
		if row.damage>s.best_damage:
			s.best_damage=row.damage
			s.best_unit=row.id
	var repeat=not win and s.stage in C.BOSS and s.hp>0
	var ongoing=s.hp>0 and not (win and s.stage==C.MAX_ROUND)
	var base=6+int(s.difficulty==0)+2*int(6 in s.relics)
	var income=base+saved+streak_bonus()+bonus if ongoing else 0
	var old_level=s.level
	if ongoing:
		s.gold+=income
		grant_xp(2)
	s.last={"won":win,"damage":damage,"gold":income,"interest":saved,"streak":streak_bonus(),"bonus":bonus,"base":base,
		"time":report.time,"table":report.table,"repeat":repeat,"level_up":old_level!=s.level,"timeout":report.timeout}
	s.ranks.append([s.stage,win,damage])
	s.phase="result" if ongoing else "end"
	return ok()

func advance():
	if s.phase!="result":
		return false
	if s.stage in [2,5,8,11] and not s.last.repeat:
		var possible=[]
		for i in C.RELICS.size():
			if i in s.relics or (i==11 and s.level==8):
				continue
			possible.append(i)
		s.offers=[]
		for i in 3:
			s.offers.append(possible.pop_at(rng.randi_range(0,possible.size()-1)))
		s.phase="reward"
	else:
		next_round()
	return ok()

func take(i):
	if s.phase!="reward" or i not in s.offers:
		return false
	s.relics.append(i)
	if i==6:
		s.gold+=7
	if i==9:
		s.hp=mini(C.BASE_LIFE[s.difficulty],s.hp+8)
	if i==11:
		grant_xp(6)
	s.offers=[]
	next_round()
	return ok("获得遗物 · "+C.RELICS[i][0])

func next_round():
	if s.last.repeat:
		s.attempt+=1
	else:
		s.stage+=1
		s.attempt=1
	s.phase="prep"
	s.free=7 in s.relics
	if not s.locked:
		roll()
	s.locked=false
	choose_moon()

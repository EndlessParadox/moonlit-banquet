extends RefCounted
## Fixed-step tactics. Simulates the same fight at all playback speeds and without a viewport.
const C=preload("res://code/codex.gd")
const E=preload("res://code/equipment.gd")
const P=preload("res://code/passives.gd")
const DT=0.05
const LIMIT=45
const GRID=Vector2i(7,6)
# HP, attack, seconds per hit, reach, start mana
const MONSTERS=[
	[238,27,0.92,1,12],[415,32,1.2,1,15],[246,25,1.24,4,35],
	[313,37,1.11,3,20],[485,41,1.18,1,18],[273,39,1.03,4,34],
	[1450,63,1.20,3,40],[1850,73,1.24,1,25],[2180,85,1.08,4,28]
]
# Monster index, column, row. Forward is increasing row for the invaders.
const WAVES=[
	[[1,3,2],[0,1,1],[0,5,1]],
	[[1,2,2],[1,4,2],[0,0,1],[0,6,1]],
	[[1,2,2],[1,4,2],[2,3,0],[0,1,1],[0,5,1]],
	[[6,3,1],[1,2,2],[1,4,2],[0,0,1],[0,6,1]],
	[[1,1,2],[1,5,2],[3,2,1],[3,4,1],[0,3,2],[2,3,0]],
	[[1,2,2],[4,3,2],[1,4,2],[3,1,1],[3,5,1],[2,0,0],[2,6,0]],
	[[4,1,2],[4,5,2],[3,3,1],[5,0,0],[5,6,0],[0,2,2],[0,4,2],[2,3,0]],
	[[7,3,2],[3,1,0],[3,5,0],[0,1,2],[0,5,2],[5,3,0],[2,3,1]],
	[[4,0,2],[4,2,2],[4,4,2],[4,6,2],[5,1,1],[3,3,1],[5,5,1],[2,3,0]],
	[[4,1,2],[4,5,2],[1,3,2],[0,0,1],[0,6,1],[5,1,0],[5,3,0],[5,5,0],[2,2,1]],
	[[4,2,2],[4,3,2],[4,4,2],[1,0,2],[1,6,2],[5,1,1],[5,5,1],[3,3,1],[2,1,0],[2,5,0]],
	[[8,3,0],[4,2,2],[4,4,2],[4,3,2],[5,0,1],[5,6,1],[2,1,0],[2,5,0],[3,3,1]]
]
const HEALTH_SCALE=[1.10,1.38,1.72,1.76,2.13,2.33,2.49,2.21,2.88,3.29,3.46,2.67]
const POWER_SCALE=[1.06,1.32,1.73,1.79,2.16,2.34,2.46,2.21,2.86,3.23,3.36,2.66]
const DIRS=[Vector2i(0,-1),Vector2i(1,-1),Vector2i(-1,-1),Vector2i(1,0),Vector2i(-1,0),Vector2i(1,1),Vector2i(-1,1),Vector2i(0,1)]

var units=[]
var allies=[]
var foes=[]
var ranks=[]
var relics=[]
var occupancy={}
var events=[]
var pending=[]
var ticks=0
var done=false
var won=false
var timeout=false
var emit_fx=true
var rng=RandomNumberGenerator.new()
var firing_order=[]
var stage=1

static func wave(s):
	var lineup=[]
	for a in WAVES[s.stage-1]:
		var k=a[0]
		var t=MONSTERS[k]
		var endurance=HEALTH_SCALE[s.stage-1]*[.90,1.0,1.115][s.difficulty]
		var force=POWER_SCALE[s.stage-1]*[.87,1.0,1.12][s.difficulty]
		lineup.append({"id":C.TOTAL+k,"pos":Vector2i(a[1],a[2]),"hp":roundi(t[0]*endurance),"atk":roundi(t[1]*force),
			"period":t[2],"reach":t[3],"mana":t[4],"boss":k>=6})
	return lineup

func _init(state=null,fx=true):
	if state!=null:
		setup(state,fx)

func setup(s,fx):
	emit_fx=fx
	stage=s.stage
	rng.seed=absi((s.seed%2147483647)+s.stage*7919+s.attempt*29)
	relics=s.relics.duplicate()
	var field=s.slots.slice(0,21)
	var counts=C.count_bonds(field)
	for k in C.BONDS.size():
		ranks.append(C.tier(k,counts[k]))
	for i in field.size():
		var p=field[i]
		if not p:
			continue
		var gear=p.get("gear",[])
		var base=C.profile(p.id,p.star,gear)
		var hp=base.hp
		var atk=base.atk
		var gap=1./base.rate
		var reach=base.reach
		var mana=base.mana+[0,10,18,26,36][ranks[1]]
		mana+=25*int(2 in relics)
		if 0 in relics and i<7:
			hp=roundi(hp*1.25)
		if 10 in relics and i>=14:
			atk=roundi(atk*1.24)
		if i in s.moon:
			mana+=25
			if 5 in relics:
				atk=roundi(atk*1.15)
		if 1 in relics:
			gap/=1.16
		add_unit(p.id,p.star,0,Vector2i(i%7,3+i/7),hp,atk,gap,reach,mana,i,gear,base.crit,base.cdmg)
	for f in wave(s):
		add_unit(f.id,1,1,f.pos,f.hp,f.atk,f.period,f.reach,f.mana,-1)
	for u in allies:
		var portion=[0.,.18,.34,.52][ranks[C.GUARD]]
		if u.role!=0:
			portion=portion*.5 if neighbors(allies,u.pos).any(func(g):return g.role==0) else 0.
		if 8 in relics: portion+=.17
		if portion>0.: guard(u,u,u.cap*portion)
		if E.CROWN in u.gear:
			for p in neighbors(allies,u.pos):
				guard(u,p,u.cap*(.20 if u.idx==p.idx else .08))
	events.clear()
	firing_order=units.duplicate()
	# Interleave sides with a seeded shuffle so simultaneous strikes do not always favor slot zero.
	for i in range(firing_order.size()-1,0,-1):
		var pick=rng.randi_range(0,i)
		var tmp=firing_order[pick]
		firing_order[pick]=firing_order[i]
		firing_order[i]=tmp

func add_unit(id,star,side,pos,hp,atk,period,reach,mana,slot,gear=[],crit=0,cdmg=150):
	var u={"idx":units.size(),"id":id,"side":side,"pos":pos,"star":star,"cap":hp,"hp":hp,"shield":0,"guarded":0,
		"mana":mini(100,mana),"atk":atk,"period":maxi(7,roundi(period/DT)),"reach":reach,"ready":rng.randi_range(5,10),
		"hits":0,"stun":0,"taunt":-1,"taunted":0,"burn":0,"scorch":0.0,"source":-1,"curse":0,
		"rebound":0,"aid":false,"damage":0,"healing":0,"taken":0,"kills":0,"casts":0,"slot":slot,"boss":id>=C.TOTAL+6,
		"gear":gear.duplicate(),"role":C.ROLE[id] if side==0 else -1,"rate":1./period,
		"crit":crit,"cdmg":cdmg,"crits":0,"procs":0,"wind":0,"charm":false,"mask":0,
		"swift":0,"haste":0,"rejump":false,"arriving":0,"focus_to":0,"leaps":0,
		"last_target":-1,"arrive":0,"previous":pos,"ambush":false}
	units.append(u)
	occupancy[pos]=u.idx
	if side==0:
		allies.append(u)
	else:
		foes.append(u)

func record(kind,source,target,amount=0,note=""):
	if emit_fx:
		events.append({"kind":kind,"who":source.idx if source!=null else -1,"to":target.idx if target!=null else -1,"value":amount,"note":note})

static func distance(a:Vector2i,b:Vector2i)->int:
	return maxi(absi(a.x-b.x),absi(a.y-b.y))

static func survivors(team)->Array:
	var alive=[]
	for u in team:
		if u.hp>0:
			alive.append(u)
	return alive

func enemies(u):
	return survivors(foes if u.side==0 else allies)

func allies_of(u):
	return survivors(allies if u.side==0 else foes)

func weakest(team):
	var low=null
	var best=INF
	for u in team:
		if u.hp<=0:
			continue
		var weight=float(u.hp)/u.cap
		if weight<best:
			low=u
			best=weight
	return low

func target(u,list):
	if u.taunt>=0 and u.taunted>ticks and units[u.taunt].hp>0:
		return units[u.taunt]
	var choice=null
	var best=INF
	for a in list:
		var score=10.*distance(u.pos,a.pos)+float(a.hp)/a.cap+abs(a.pos.x-u.pos.x)*.37
		if a.idx==u.last_target:
			score-=1.4
			if u.focus_to>ticks and distance(u.pos,a.pos)<=u.reach: score-=8.
		if a.arriving>ticks: score+=100.
		if score<best:
			best=score
			choice=a
	return choice

func farthest(u,list):
	var best=-1.
	var candidate=null
	for p in list:
		var score=u.pos.distance_squared_to(p.pos)
		if score>best:
			best=score
			candidate=p
	return candidate

func neighbors(team,pos,radius=1):
	var result=[]
	for p in team:
		if p.hp>0 and distance(p.pos,pos)<=radius:
			result.append(p)
	return result

func most_crowded(team):
	var best=0
	var choice=null
	for p in team:
		var n=neighbors(team,p.pos).size()
		if n>best:
			best=n
			choice=p
	return choice

func leap(u,again=false):
	# Reserve before any other jumper plans her route. A sealed backline falls back to the next reachable row.
	var best=INF
	var dest=u.pos
	var victim=null
	for foe in foes:
		if foe.hp<=0:
			continue
		for d in DIRS:
			var p=foe.pos+d
			if p.x<0 or p.y<0 or p.x>=GRID.x or p.y>=GRID.y or occupancy.has(p):
				continue
			var cost=foe.pos.y*100.+absf(foe.pos.x-u.pos.x)*3.+p.y*1.2+absf(u.pos.x-p.x)*.7
			if again and u.last_target==foe.idx:
				cost+=900.
			# Prefer an unmarked backliner on the same row.
			for ally in allies:
				if ally.idx!=u.idx and ally.hp>0 and ally.last_target==foe.idx and ally.focus_to>ticks:
					cost+=25.
			if cost<best:
				victim=foe
				best=cost
				dest=p
	if not victim: return false
	occupancy.erase(u.pos)
	u.previous=u.pos
	u.pos=dest
	occupancy[dest]=u.idx
	u.leaps+=1
	u.ambush=true
	u.arrive=ticks+(7 if again else 10)
	u.arriving=u.arrive
	u.ready=u.arrive
	u.last_target=victim.idx
	u.focus_to=u.arrive+36
	u.taunted=0
	record("jump",u,victim,u.arrive-ticks)
	return true

func interval(u)->int:
	if u.side!=0: return u.period
	var speed=1.+u.wind*.10
	if ticks<160: speed+=[0.,.14,.22,.32,.46][ranks[4]]
	if u.haste>ticks: speed+=.35
	if u.swift>ticks: speed+=.30
	if E.SPRING in u.gear: speed+=.04*mini(8,u.hits)
	return maxi(7,roundi(1./(u.rate*speed*DT)))

func move(u,goal,targets):
	# BFS finds an unoccupied square in reach; each move reserves the destination immediately.
	var start:Vector2i=u.pos
	var queue=[start]
	var first={start:start}
	var head=0
	var candidate=null
	var preference=INF
	var count=0
	var depth={start:0}
	var limit=99
	while head<queue.size():
		var a=queue[head]
		head+=1
		if depth[a]>limit:
			break
		if a!=start:
			for other in targets:
				if distance(a,other.pos)>u.reach:
					continue
				var cost=depth[a]*10.+(0. if other.idx==goal.idx else 3.)+a.distance_to(goal.pos)*.17+first[a].distance_to(goal.pos)*.21
				if cost<preference:
					preference=cost
					candidate=first[a]
					limit=depth[a]
		if depth[a]>=limit:
			continue
		for dir in DIRS:
			var b=a+dir*(1 if u.side==0 else -1)
			if b.x<0 or b.y<0 or b.x>=7 or b.y>=6 or first.has(b) or occupancy.has(b):
				continue
			first[b]=b if a==start else first[a]
			depth[b]=depth[a]+1
			queue.append(b)
			count+=1
	if candidate==null:
		u.ready=ticks+4
		return
	occupancy.erase(start)
	u.previous=start
	u.pos=candidate
	occupancy[u.pos]=u.idx
	u.arrive=ticks+(8 if u.reach<=1 else 7)
	u.ready=u.arrive
	record("move",u,goal)

func add_mana(u,n):
	if u.hp>0:
		u.mana=clampi(int(u.mana+n),0,100)

func heal(source,u,value):
	if u==null or u.hp<=0:
		return
	if source and E.POT in source.gear: value*=1.25
	var n=mini(u.cap-u.hp,maxi(0,roundi(value)))
	if n==0:
		return
	u.hp+=n
	if source:
		source.healing+=n
	record("heal",source,u,n)

func guard(source,u,value):
	if u.hp<=0:
		return
	if source and E.POT in source.gear: value*=1.25
	var n=mini(u.cap-u.shield,roundi(value))
	if n<=0:
		return
	u.shield+=n
	if source:
		source.guarded+=n
	record("guard",source,u,n)

func stun(source,u,seconds):
	if u.hp>0 and not P.blocks_control(self,u):
		u.stun=maxi(u.stun,ticks+roundi(seconds*(.43 if u.boss else 1.0)/DT))
		record("stun",source,u)

func damage(a,b,amount,kind="attack",can_rebound=true):
	if b==null or b.hp<=0: return 0
	var scale=P.incoming(self,b)
	var is_crit=false
	if a.side==0:
		if 3 in relics: scale*=1.13
		if ranks[3] and b.hp*2<b.cap: scale*=[1.,1.15,1.25,1.38,1.55][ranks[3]]
		if ranks[5]: scale*=1.+mini(5,ticks/60)*[0.,.04,.06,.09,.12][ranks[5]]
		if E.SUN in a.gear: scale*=1.10
		if E.SCYTHE in a.gear and b.hp<.4*b.cap: scale*=1.28
		if kind=="spell" and E.BOOK in a.gear: scale*=1.24
		if kind=="attack" or (kind=="spell" and E.GLASS in a.gear):
			var guaranteed=kind=="attack" and ((a.id==19 and a.hits%4==0) or (E.KNIFE in a.gear and a.hits<=2))
			is_crit=guaranteed or rng.randi_range(1,100)<=a.crit
			if is_crit:
				scale*=.01*a.cdmg
				a.crits+=1
	if b.curse>ticks: scale*=1.25
	if ticks>520: scale*=1.0+(ticks-520)/135.
	var n=mini(b.shield+b.hp,maxi(1,roundi(amount*scale)))
	var blocked=mini(n,b.shield)
	b.shield-=blocked
	b.hp-=n-blocked
	b.taken+=n
	a.damage+=n
	record("hurt",a,b,n,"crit" if is_crit else kind)
	if b.hp<=0:
		a.kills+=1
		occupancy.erase(b.pos)
		record("fall",a,b)
		if b.side==1:
			P.fell(self,a)
			if E.NEEDLE in a.gear:
				add_mana(a,25)
				a.swift=ticks+80
	else:
		if kind not in ["burn","reflect","bonus"]:
			add_mana(b,6 if not b.boss else 4)
		if b.side==0:
			P.hurt(self,b)
			if E.CHARM in b.gear and b.hp<.45*b.cap and not b.charm:
				b.charm=true
				guard(b,b,b.cap*.24)
			if ranks[C.HEALER] and not b.aid and b.hp<.4*b.cap:
				b.aid=true
				heal(null,b,b.cap*[0.,.14,.30,.48][ranks[C.HEALER]])
	if kind in ["attack","spell"] and E.ROSE in a.gear: heal(a,a,n*.16)
	if is_crit and kind=="attack":
		if E.BOOTS in a.gear: add_mana(a,9)
		if E.MASK in a.gear and ticks>=a.mask:
			a.mask=ticks+20
			heal(a,a,a.cap*.05)
	if can_rebound and a.hp>0:
		var reflected=(.45 if b.rebound>ticks else 0.)+(.30 if kind=="attack" and E.THORN in b.gear else 0.)
		if reflected>0.: damage(b,a,n*reflected,"reflect",false)
	return n

func follow_arrow(a,b,factor,other=false):
	var pool=survivors(foes)
	if other and pool.size()>1: pool.erase(b)
	var target_unit=weakest(pool)
	if target_unit:
		record("extra",a,target_unit)
		damage(a,target_unit,a.atk*factor,"arrow")

func normal(a,b):
	if b==null or b.hp<=0: return
	# Count confirmed strikes only. A wind-up cancelled by a kill spends no guaranteed crit or on-hit charge.
	a.hits+=1
	add_mana(a,21+4*int(a.side==0 and 11 in relics))
	var before=a.crits
	damage(a,b,a.atk)
	if a.side!=0 or a.hp<=0: return
	if ranks[0] and C.HOUSE[a.id]==0 and b.hp>0:
		var power=a.atk*[0.,.20,.30,.41,.56][ranks[0]]
		if b.burn==0 or power>=b.scorch:
			b.scorch=power
			b.source=a.idx
		b.burn=3
	if a.hits%3==0:
		if ranks[C.HUNTER] and a.role==2:
			follow_arrow(a,b,[0.,.65,1.35,2.25][ranks[C.HUNTER]])
		if E.BEES in a.gear: follow_arrow(a,b,.85)
		if E.BELL in a.gear: heal(a,weakest(allies),a.atk)
	if E.BOW in a.gear and a.crits>before: follow_arrow(a,b,.8,true)
	if E.WALL in a.gear and a.hits%4==0: guard(a,a,a.cap*.09)
	if a.ambush:
		a.ambush=false
		if E.KNIFE in a.gear and b.hp>0: damage(a,b,a.atk*.55,"bonus")
	P.on_attack(self,a,b)

func schedule(a,b,spell):
	var delay=5 if spell else (4 if a.reach>1 else 2)
	pending.append([ticks+delay,a.idx,b.idx,spell])
	record("cast" if spell else "attack",a,b,delay)

func hero_spell(a,b):
	var power=a.atk
	var friendly=allies_of(a)
	var hostile=enemies(a)
	if hostile.is_empty():
		return
	var impact=b
	match a.id:
		0:
			guard(a,a,power*4)
			for t in neighbors(hostile,a.pos):
				damage(a,t,1.6*power,"spell")
				t.taunt=a.idx
				t.taunted=ticks+40
		1:
			for t in neighbors(hostile,b.pos):
				damage(a,t,3.2*power,"spell")
		2:
			for j in 3:
				var t=weakest(hostile)
				if t:
					record("extra",a,t,j)
					damage(a,t,1.65*power,"spell")
		3:
			for t in friendly:
				t.burn=0
				t.stun=0
				heal(a,t,power*2.8)
		4:
			for t in neighbors(hostile,a.pos):
				damage(a,t,power*2.0,"spell")
				stun(a,t,1.7)
			guard(a,a,power*3)
		5:
			impact=most_crowded(hostile)
			for t in neighbors(hostile,impact.pos):
				damage(a,t,power*4.2,"spell")
				add_mana(t,-25)
		6:
			var v=Vector2(b.pos-a.pos).normalized()
			for t in hostile:
				var off=Vector2(t.pos-a.pos)
				if off.dot(v)>0.0 and absf(off.cross(v))<.66:
					damage(a,t,power*2.8,"spell")
					record("extra",a,t)
		7:
			for j in 2:
				var t=weakest(friendly)
				if t:
					friendly.erase(t)
					heal(a,t,power*3)
					add_mana(t,20)
		8:
			heal(a,a,a.cap*.18)
			for t in neighbors(friendly,a.pos):
				guard(a,t,power*2.4)
		9:
			for t in neighbors(hostile,b.pos):
				damage(a,t,power*2.3,"spell")
				stun(a,t,1.5)
		10:
			var factor=4.8 if hostile.size()==1 else 2.4
			hostile.sort_custom(func(p,q):return a.pos.distance_squared_to(p.pos)<a.pos.distance_squared_to(q.pos))
			for t in hostile.slice(0,4):
				record("extra",a,t)
				damage(a,t,power*factor,"spell")
		11:
			var t=weakest(friendly)
			if t:
				heal(a,t,4.5*power)
				guard(a,t,1.5*power)
		12:
			guard(a,a,power*5)
			a.rebound=ticks+60
			for t in neighbors(hostile,a.pos):
				t.taunt=a.idx
				t.taunted=ticks+60
		13:
			for t in hostile:
				if float(t.hp)/t.cap>float(impact.hp)/impact.cap:
					impact=t
			damage(a,impact,3.*power,"spell")
			impact.curse=ticks+80
		14:
			var dealt=damage(a,b,4.*power,"spell")
			heal(a,a,dealt*.45)
		15:
			var dealt=damage(a,b,power*3,"spell")
			var t=weakest(friendly)
			if t:
				heal(a,t,dealt)
				guard(a,t,power*2)
		16:
			for j in 2:
				if b.hp>0: damage(a,b,power*1.65,"spell")
			guard(a,a,power*1.5)
		17:
			damage(a,b,power*3.4,"spell")
			stun(a,b,1.2)
			add_mana(b,-30)
		18:
			guard(a,a,a.cap*.24)
			for t in neighbors(hostile,a.pos): damage(a,t,power*1.7,"spell")
		19:
			impact=weakest(hostile)
			impact.curse=ticks+80
			record("extra",a,impact)
			damage(a,impact,power*3.8,"spell")
		20:
			for t in neighbors(hostile,a.pos):
				damage(a,t,power*1.4,"spell")
				stun(a,t,.9)
			guard(a,a,power*3.)
		21:
			var chain=b
			var pool=hostile.duplicate()
			for j in mini(3,pool.size()):
				record("extra",a,chain,j)
				damage(a,chain,power*(2.6-.5*j),"spell")
				pool.erase(chain)
				if pool.is_empty(): break
				var last=chain.pos
				pool.sort_custom(func(x,y):return last.distance_squared_to(x.pos)<last.distance_squared_to(y.pos))
				chain=pool[0]
		22:
			damage(a,b,power*2.2,"spell")
			a.haste=ticks+80
		23:
			for j in mini(2,friendly.size()):
				var t=weakest(friendly)
				heal(a,t,power*2.7)
				guard(a,t,power*1.2)
				friendly.erase(t)
		24:
			var dealt=damage(a,b,power*(5. if b.hp*2<b.cap else 3.8),"spell")
			heal(a,a,dealt*.30)
		25:
			guard(a,a,power*4.8)
			friendly.erase(a)
			if friendly: guard(a,weakest(friendly),power*3.)
			for t in neighbors(hostile,a.pos):
				t.taunt=a.idx
				t.taunted=ticks+40
		26:
			impact=most_crowded(hostile)
			for t in neighbors(hostile,impact.pos):
				damage(a,t,power*3.5,"spell")
				stun(a,t,1.3)
		27:
			impact=farthest(a,hostile)
			record("extra",a,impact)
			damage(a,impact,power*3.3,"spell")
			impact.curse=ticks+40
		28:
			var t=weakest(friendly)
			t.stun=0
			t.burn=0
			heal(a,t,power*4.)
			add_mana(t,24)
		29:
			for t in neighbors(hostile,b.pos):
				damage(a,t,power*2.2,"spell")
			guard(a,a,power*2.)
	record("burst",a,impact)
	P.on_cast(self,a,impact.pos)
	if E.CLOCK in a.gear: add_mana(a,18)
	if E.SILK in a.gear:
		var pool=allies_of(a)
		for i in mini(2,pool.size()):
			var t=weakest(pool)
			guard(a,t,power*.9)
			pool.erase(t)
	if ranks[C.MAGE] and a.role==1:
		record("echo",a,impact)
		for t in neighbors(hostile,impact.pos):
			damage(a,t,power*[0.,.65,1.55,2.35][ranks[C.MAGE]],"echo")

func enemy_spell(a,b):
	var power=a.atk
	var friendly=allies_of(a)
	var hostile=enemies(a)
	if hostile.is_empty():
		return
	var impact=b
	match a.id-C.TOTAL:
		0:
			var drain=damage(a,b,power*1.65,"spell")
			heal(a,a,drain*.65)
		1:
			damage(a,b,power*1.7,"spell")
			stun(a,b,.9)
		2:
			impact=weakest(friendly)
			heal(a,impact,4.*power)
		3:
			for t in neighbors(hostile,b.pos):
				damage(a,t,power*1.65,"spell")
				if t.hp>0:
					t.burn=3
					t.scorch=power*.28
					t.source=a.idx
		4:
			impact=a
			for t in neighbors(friendly,a.pos):
				guard(a,t,power*1.6)
		5:
			impact=farthest(a,hostile)
			record("extra",a,impact)
			damage(a,impact,power*2.4,"spell")
		6:
			impact=most_crowded(hostile)
			for t in neighbors(hostile,impact.pos):
				damage(a,t,power*2.55,"spell")
				if t.hp>0:
					t.burn=3
					t.scorch=power*.25
					t.source=a.idx
		7:
			impact=farthest(a,hostile)
			for t in neighbors(hostile,impact.pos):
				damage(a,t,power*1.9,"spell")
				stun(a,t,1.7)
			heal(a,a,a.cap*.075)
		8:
			impact=a
			for t in hostile:
				damage(a,t,power*1.6,"spell")
				add_mana(t,-10)
			guard(a,a,power*2.5)
	record("burst",a,impact)

func pulse():
	if ticks%20==0:
		for u in units:
			if u.hp>0 and u.burn>0:
				u.burn-=1
				damage(units[u.source],u,u.scorch,"burn",false)
	if ranks[2] and ticks%60==0:
		var group=survivors(allies)
		for i in mini(2,group.size()):
			var p=weakest(group)
			heal(null,p,p.cap*[0.,.05,.08,.12,.17][ranks[2]])
			group.erase(p)
	if ticks%100==0:
		for friend in allies:
			if friend.hp>0: P.timed(self,friend)
	if ticks%80==0:
		for u in allies:
			if ranks[1]:
				add_mana(u,[0,4,6,9,13][ranks[1]])
			if 4 in relics:
				heal(null,u,u.cap*.06)

func resolve_pending():
	var active=[]
	for hit in pending:
		if ticks<hit[0]:
			active.append(hit)
			continue
		var a=units[hit[1]]
		var b=units[hit[2]]
		if a.hp<=0:
			continue
		if b.hp<=0:
			var group=enemies(a)
			if group.is_empty():
				continue
			b=target(a,group)
			if not hit[3] and distance(a.pos,b.pos)>a.reach:
				continue
		if hit[3]:
			if a.side==0:
				hero_spell(a,b)
			else:
				enemy_spell(a,b)
		else:
			normal(a,b)
	pending=active

func step():
	if done:
		return
	ticks+=1
	events.clear()
	for assassin in allies:
		if assassin.hp>0 and assassin.id in C.ASSASSINS and (ticks==1 or (assassin.rejump and assassin.stun<=ticks and assassin.arriving<ticks)):
			leap(assassin,ticks!=1)
			assassin.rejump=false
	pulse()
	resolve_pending()
	var left=survivors(allies)
	var right=survivors(foes)
	if left.is_empty() or right.is_empty() or ticks>=roundi(LIMIT/DT):
		done=true
		timeout=not left.is_empty() and not right.is_empty()
		won=not left.is_empty() and right.is_empty()
		return
	for u in firing_order:
		if u.hp<=0 or u.ready>ticks or u.stun>ticks:
			continue
		var group=right if u.side==0 else left
		var b=target(u,group)
		if distance(u.pos,b.pos)>u.reach:
			# Resolve the landing before chasing a target which moved during flight.
			if u.arriving==ticks: continue
			move(u,b,group)
			continue
		u.last_target=b.idx
		if u.mana>=100:
			u.mana=0
			u.casts+=1
			u.ready=ticks+maxi(10,roundi(interval(u)*.73))
			schedule(u,b,true)
		else:
			u.ready=ticks+interval(u)
			schedule(u,b,false)

func leaderboard():
	var table=[]
	for a in allies:
		table.append({"id":a.id,"star":a.star,"idx":a.idx,"damage":a.damage,"healing":a.healing,"guarded":a.guarded,"taken":a.taken,"kills":a.kills,"casts":a.casts,"criticals":a.crits,"passives":a.procs,"jumps":a.leaps})
	table.sort_custom(func(a,b):return a.damage>b.damage or (a.damage==b.damage and a.idx<b.idx))
	return table

func report():
	return {"won":won,"time":ticks*DT,"timeout":timeout,"friends":survivors(allies).size(),"enemies":survivors(foes).size(),"table":leaderboard()}

func finish():
	while not done:
		step()
	return report()

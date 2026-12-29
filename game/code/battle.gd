extends RefCounted
## Fixed-step tactics. Simulates the same fight at all playback speeds and without a viewport.
const C=preload("res://code/codex.gd")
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
const HEALTH_SCALE=[1.07,1.32,1.46,1.47,1.69,1.87,2.02,1.68,2.54,2.79,2.93,2.43]
const POWER_SCALE=[1.04,1.34,1.61,1.65,1.94,2.14,2.27,1.97,2.76,2.96,3.10,2.68]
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
		var endurance=HEALTH_SCALE[s.stage-1]*[.82,1.0,1.13][s.difficulty]
		var force=POWER_SCALE[s.stage-1]*[.78,1.0,1.14][s.difficulty]
		lineup.append({"id":16+k,"pos":Vector2i(a[1],a[2]),"hp":roundi(t[0]*endurance),"atk":roundi(t[1]*force),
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
	for k in 8:
		ranks.append(C.tier(k,counts[k]))
	for i in field.size():
		var p=field[i]
		if not p:
			continue
		var hp=C.stat(p.id,p.star,0)
		var atk=C.stat(p.id,p.star,1)
		var gap=C.stat(p.id,p.star,2)
		var reach=C.stat(p.id,p.star,3)
		var mana=C.stat(p.id,p.star,4)
		mana+=[0,15,25,40][ranks[1]]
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
		add_unit(p.id,p.star,0,Vector2i(i%7,3+i/7),hp,atk,gap,reach,mana,i)
	for f in wave(s):
		add_unit(f.id,1,1,f.pos,f.hp,f.atk,f.period,f.reach,f.mana,-1)
	if ranks[4] or 8 in relics:
		for u in allies:
			var extra=0.0
			if ranks[4]:
				if u.id%4==0:
					extra=[0.,.22,.45][ranks[4]]
				else:
					for guard in allies:
						if guard.id%4==0 and distance(guard.pos,u.pos)<=1:
							extra=[0.,.11,.225][ranks[4]]
							break
			if 8 in relics:
				extra+=.17
			u.shield=roundi(u.cap*extra)
			u.guarded=u.shield
	firing_order=units.duplicate()
	# Interleave sides with a seeded shuffle so simultaneous strikes do not always favor slot zero.
	for i in range(firing_order.size()-1,0,-1):
		var pick=rng.randi_range(0,i)
		var tmp=firing_order[pick]
		firing_order[pick]=firing_order[i]
		firing_order[i]=tmp

func add_unit(id,star,side,pos,hp,atk,period,reach,mana,slot):
	var u={"idx":units.size(),"id":id,"side":side,"pos":pos,"star":star,"cap":hp,"hp":hp,"shield":0,"guarded":0,
		"mana":mini(100,mana),"atk":atk,"period":maxi(7,roundi(period/DT)),"reach":reach,"ready":rng.randi_range(5,10),
		"hits":0,"stun":0,"taunt":-1,"taunted":0,"burn":0,"scorch":0.0,"source":-1,"curse":0,
		"rebound":0,"aid":false,"damage":0,"healing":0,"taken":0,"kills":0,"casts":0,"slot":slot,"boss":id>=22,
		"last_target":-1,"arrive":0,"previous":pos,"special":0}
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
	var n=mini(u.cap-u.shield,roundi(value))
	if n<=0:
		return
	u.shield+=n
	if source:
		source.guarded+=n
	record("guard",source,u,n)

func stun(source,u,seconds):
	if u.hp>0:
		u.stun=maxi(u.stun,ticks+roundi(seconds*(.43 if u.boss else 1.0)/DT))
		record("stun",source,u)

func damage(a,b,amount,kind="attack",can_rebound=true):
	if b==null or b.hp<=0:
		return 0
	var scale=1.0
	if a.side==0:
		if 3 in relics:
			scale*=1.13
		if ranks[3] and b.hp*2<b.cap:
			scale*=[1.,1.24,1.40,1.65][ranks[3]]
	if b.curse>ticks:
		scale*=1.25
	# Overtime gives an unambiguous end to sustain-heavy encounters.
	if ticks>520:
		scale*=1.0+(ticks-520)/135.
	var n=mini(b.shield+b.hp,maxi(1,roundi(amount*scale)))
	var blocked=mini(n,b.shield)
	b.shield-=blocked
	b.hp-=n-blocked
	b.taken+=n
	a.damage+=n
	record("hurt",a,b,n,kind)
	if b.hp<=0:
		a.kills+=1
		occupancy.erase(b.pos)
		record("fall",a,b)
	else:
		if kind not in ["burn","reflect"]:
			add_mana(b,6 if not b.boss else 4)
		if b.side==0 and ranks[7] and not b.aid and b.hp<.4*b.cap:
			b.aid=true
			heal(null,b,b.cap*[0.,.2,.45][ranks[7]])
	if b.rebound>ticks and can_rebound and a.hp>0:
		damage(b,a,n*.45,"reflect",false)
	return n

func normal(a,b):
	if b==null or b.hp<=0:
		return
	damage(a,b,a.atk)
	if a.side==0 and ranks[0] and a.id<4 and b.hp>0:
		b.burn=3
		b.scorch=a.atk*[0.0,.22,.38,.65][ranks[0]]
		b.source=a.idx
	if a.side==0 and ranks[6] and a.id%4==2 and a.hits%3==0:
		var p=weakest(foes)
		if p:
			record("extra",a,p)
			damage(a,p,a.atk*[0.,1.,2.5][ranks[6]],"arrow")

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
			for t in hostile:
				if t.pos.y<impact.pos.y:
					impact=t
			record("extra",a,impact)
			var dealt=damage(a,impact,4.*power,"spell")
			heal(a,a,dealt*.45)
		15:
			var dealt=damage(a,b,power*3,"spell")
			var t=weakest(friendly)
			if t:
				heal(a,t,dealt)
				guard(a,t,power*2)
	record("burst",a,impact)
	if ranks[5] and a.id%4==1:
		record("echo",a,impact)
		for t in neighbors(hostile,impact.pos):
			damage(a,t,power*[0.,1.,2.3][ranks[5]],"echo")

func enemy_spell(a,b):
	var power=a.atk
	var friendly=allies_of(a)
	var hostile=enemies(a)
	if hostile.is_empty():
		return
	var impact=b
	match a.id:
		16:
			var drain=damage(a,b,power*1.65,"spell")
			heal(a,a,drain*.65)
		17:
			damage(a,b,power*1.7,"spell")
			stun(a,b,.9)
		18:
			impact=weakest(friendly)
			heal(a,impact,4.*power)
		19:
			for t in neighbors(hostile,b.pos):
				damage(a,t,power*1.65,"spell")
				if t.hp>0:
					t.burn=3
					t.scorch=power*.28
					t.source=a.idx
		20:
			impact=a
			for t in neighbors(friendly,a.pos):
				guard(a,t,power*1.6)
		21:
			impact=farthest(a,hostile)
			record("extra",a,impact)
			damage(a,impact,power*2.4,"spell")
		22:
			impact=most_crowded(hostile)
			for t in neighbors(hostile,impact.pos):
				damage(a,t,power*2.55,"spell")
				if t.hp>0:
					t.burn=3
					t.scorch=power*.25
					t.source=a.idx
		23:
			impact=farthest(a,hostile)
			for t in neighbors(hostile,impact.pos):
				damage(a,t,power*1.9,"spell")
				stun(a,t,1.7)
			heal(a,a,a.cap*.075)
		24:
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
			heal(null,p,p.cap*[0.,.08,.14,.22][ranks[2]])
			group.erase(p)
	if ticks%80==0:
		for u in allies:
			if ranks[1]:
				add_mana(u,[0,5,9,15][ranks[1]])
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
			move(u,b,group)
			continue
		u.last_target=b.idx
		if u.mana>=100:
			u.mana=0
			u.casts+=1
			u.ready=ticks+maxi(10,roundi(u.period*.73))
			schedule(u,b,true)
		else:
			u.hits+=1
			add_mana(u,21+4*int(u.side==0 and 11 in relics))
			u.ready=ticks+u.period
			schedule(u,b,false)

func leaderboard():
	var table=[]
	for a in allies:
		table.append({"id":a.id,"star":a.star,"idx":a.idx,"damage":a.damage,"healing":a.healing,"guarded":a.guarded,"taken":a.taken,"kills":a.kills,"casts":a.casts})
	table.sort_custom(func(a,b):return a.damage>b.damage or (a.damage==b.damage and a.idx<b.idx))
	return table

func report():
	return {"won":won,"time":ticks*DT,"timeout":timeout,"friends":survivors(allies).size(),"enemies":survivors(foes).size(),"table":leaderboard()}

func finish():
	while not done:
		step()
	return report()

extends SceneTree
## Direct mechanical assertions, separate from the smoke campaigns and rendered UI checks.
const C=preload("res://code/codex.gd")
const E=preload("res://code/equipment.gd")
const P=preload("res://code/passives.gd")
const B=preload("res://code/battle.gd")
const R=preload("res://code/run.gd")
const Storage=preload("res://code/storage.gd")
var count=0
var failures=[]
var passives={}
var gear_checks={}

func check(ok,label):
	count+=1
	if not ok:
		failures.append(label)
		if failures.size()<=20: printerr("FAIL ",label)

func roster():
	check(C.TOTAL==30 and C.MEMBERS.size()==6 and C.BONDS.size()==10,"6 factions, 4 roles")
	var ids=[]
	var names=[]
	var tally=[0,0,0,0]
	for house in 6:
		check(C.MEMBERS[house].size()==5,"5 members per faction")
		var roles={}
		var board=[]
		check(C.STARTS[house].size()==2,"starting pair")
		for id in C.STARTS[house]:
			check(C.HOUSE[id]==house and C.COST[id]<=2,"affordable starter %d"%id)
		for id in C.MEMBERS[house]:
			check(C.HOUSE[id]==house and id not in ids and C.NAMES[id] not in names,"identity %d"%id)
			ids.append(id)
			names.append(C.NAMES[id])
			tally[C.COST[id]-1]+=1
			roles[C.ROLE[id]]=true
			check(P.TRAITS.has(id)==(C.COST[id]>=3),"high-cost passive %d"%id)
			var q=C.profile(id,1)
			check(q.rate>0 and q.crit>0 and q.cdmg>=150 and q.reach>=1,"attributes %d"%id)
			check((q.reach==1)==(C.ROLE[id]==E.GUARD or id in C.ASSASSINS),"melee %d"%id)
			check(q.hp<C.profile(id,2).hp and C.profile(id,2).atk<C.profile(id,3).atk,"star growth")
			board.append({"id":id})
			var bonds=C.count_bonds(board+board)
			check(bonds[house]==board.size() and C.tier(house,bonds[house])==board.size()-1,"unique ranks")
		check(roles.size()==4,"faction covers every role")
	check(ids.size()==30 and tally==[8,8,7,7],"roster price distribution")
	check(P.TRAITS.size()==14 and C.ASSASSINS.size()==5,"14 traits and 5 divers")
	for role in 4:
		check(C.ROLE.count(role)>=6 and C.tier(C.GUARD+role,6)==3,"reachable role tier")
	var q=C.profile(24,1,[E.GLASS,E.ATLAS,E.SPRING])
	check(q.crit==64 and q.cdmg==215 and q.mana==42 and is_equal_approx(q.rate,1.2/.79),"combined profile")

func chips(s):
	var total=0
	for i in E.COUNT:
		total+=s.bag[i]*E.parts(i).size()
	for p in s.slots:
		if p:
			for i in p.gear: total+=E.parts(i).size()
	return total

func inventory():
	var made={}
	var jobs={}
	var r=R.new()
	r.start(1,2,10304)
	var s=r.s
	var slot=s.slots.find_custom(func(u):return u!=null)
	for x in E.PARTS:
		for y in range(x,E.PARTS):
			var i=E.recipe(x,y)
			check(i>=E.PARTS and i<E.COUNT and not made.has(i) and i==E.recipe(y,x),"unique unordered pair")
			made[i]=true
			jobs[E.category(i)]=jobs.get(E.category(i),0)+1
			check(E.parts(i)==[x,y] and E.bonuses([x,y])==E.bonuses([i]),"inherit both components")
			s.bag.fill(0)
			s.bag[x]+=1
			check(not r.forge(i) and r.bag_size()==1,"one ingredient insufficient")
			s.bag[y]+=1
			check(not r.forge(i,R.SIZE) and r.bag_size()==2,"invalid recipient is atomic")
			check(r.forge(i,slot) and s.slots[slot].gear==[i] and r.bag_size()==0,"craft and wear")
			var clone=R.new()
			check(clone.restore(r.pack()) and clone.s==s and chips(clone.s)==2,"gear round trip")
			s.bag[x]+=1
			s.bag[y]+=1
			check(not r.forge(i,slot) and r.bag_size()==2,"duplicate prevention")
			check(r.unequip(slot,0) and s.bag[i]==1 and r.bag_size()==3,"unequip")
	check(made.size()==21 and jobs[E.ALL]>=3,"21 recipes and universal coverage")
	for role in 5: check(jobs[role]>=2,"specialization %d"%role)
	s.bag.fill(0)
	s.bag[2]=4
	check(r.equip(slot,2) and r.equip(slot,2) and r.equip(slot,2),"components fit three slots")
	check(not r.equip(slot,2) and r.bag_size()==1,"three-slot cap")
	s.phase="result"
	check(not r.equip(slot,2) and not r.unequip(slot,0) and chips(s)==4,"locked after combat")
	s.phase="prep"
	s.slots.fill(null)
	s.bag.fill(0)
	for j in [3,21,22,23]: r.new_piece(14,j)
	s.slots[3].star=2
	s.slots[21].star=2
	s.slots[3].gear=[E.KNIFE,E.BOW]
	s.slots[21].gear=[E.KNIFE]
	s.slots[22].gear=[E.CLOCK]
	s.slots[23].gear=[E.MASK,1]
	r.new_piece(22,5)
	s.shop[0]=14
	check(chips(s)==11 and r.recruit(0) and s.slots[3].star==3,"cascade to 3 stars")
	check(chips(s)==11 and s.slots[3].gear.size()==3 and s.bag[E.KNIFE]==1,"merge refunds overflow")
	check(r.sell(3) and chips(s)==11 and r.bag_size()==6,"sale returns all items")
	check(not r.equip(-1,0) and not r.equip(5,-1) and not r.unequip(5,0) and not r.forge(-2),"invalid gear actions")

func report(win):
	return {"won":win,"time":11.2,"timeout":false,"friends":2 if win else 0,"enemies":0 if win else 1,
		"table":[{"id":0,"star":1,"idx":0,"damage":30,"healing":0,"guarded":0,"taken":2,"kills":1,"casts":0}]}

func legacy(r):
	var old=r.pack()
	old.version=3
	old.erase("bag")
	old.last.erase("loot")
	for p in old.slots:
		if p: p.erase("gear")
	for i in 5: old.shop[i]=clampi(old.shop[i],-1,15)
	var restored=R.new()
	if not restored.restore(old):
		check(false,"legacy rejected %d %s"%[old.stage,old.phase])
		return
	check(restored.s.bag==r.s.bag and restored.s.version==R.SAVE_VERSION,"old drops restored exactly")
	check(R.valid(restored.pack()) and restored.s.random==old.random and restored.s.shop==old.shop,"old economy preserved")
	check(restored.s.slots.all(func(p):return not p or p.gear==[]),"old pieces get empty gear slots")

func economy():
	var first={}
	for seed_id in range(13,73):
		var r=R.new()
		r.start(1,0,seed_id)
		var s=r.s
		check(r.bag_size()==2 and R.valid(r.pack()),"starting supplies")
		first[str(s.bag)]=true
		if seed_id>18: continue
		legacy(r)
		var expected=2
		for floor_id in range(1,13):
			legacy(r)
			if floor_id in [4,8,12]:
				check(r.resolve(report(false)) and s.last.repeat and s.last.loot==[],"boss loss")
				legacy(r)
				check(r.advance() and s.stage==floor_id and chips(s)==expected,"boss not farmable")
			var clone=R.new()
			check(clone.restore(r.pack()),"clone before reward")
			clone.roll()
			var ok=floor_id!=3
			r.resolve(report(ok))
			clone.resolve(report(ok))
			check(s.last.loot==clone.s.last.loot and s.bag==clone.s.bag,"independent loot stream")
			var amount=0 if floor_id==12 else (2 if floor_id in [4,8] else 1)
			expected+=amount
			check(s.last.loot.size()==amount and chips(s)==expected and R.valid(r.pack()),"loot %d"%floor_id)
			legacy(r)
			check(not r.resolve(report(true)) and chips(s)==expected,"no duplicate claim")
			if floor_id==12: break
			r.advance()
			if s.phase=="reward":
				legacy(r)
				check(r.take(s.offers.front()),"relic pick")
		check(expected==15 and s.phase=="end","15 components through final")
	check(first.size()>10,"random component diversity")
	var fresh=R.new()
	fresh.start(1,0,123)
	var original=fresh.pack()
	var idx=original.slots.find_custom(func(u):return u!=null)
	for gear in [[E.SUN,E.SUN],[0,0,0,0],[-1],[E.COUNT],[null],["1"]]:
		var bad=original.duplicate(true)
		bad.slots[idx].gear=gear
		check(not fresh.restore(bad) and fresh.pack()==original,"reject corrupt gear")
	for q in [-1,100,1.5,null]:
		var bad=original.duplicate(true)
		bad.bag[0]=q
		check(not R.valid(bad),"reject corrupt inventory")
	for path in OS.get_cmdline_user_args():
		var stored=Storage.new(true).load_file(path)
		check(stored!=null,"external save parses read-only")
		if stored!=null and not stored.run.is_empty():
			var copy=R.new()
			check(copy.restore(stored.run) and R.valid(copy.pack()),"external save round trip")
		print("External profile verified (read only): ",stored!=null)

func fight(id=1,items=[],friends=[],floor_id=6):
	var r=R.new()
	r.start(1,0,473)
	var s=r.s
	s.slots.fill(null)
	s.moon=[19]
	s.stage=floor_id
	s.level=8
	r.new_piece(id,3)
	s.slots[3].gear=items.duplicate()
	for i in friends.size(): r.new_piece(friends[i],[4,5,14,16,18,20,10][i])
	return B.new(s,true)

func leaps():
	for floor_id in range(1,13):
		var b=fight(0,[],C.ASSASSINS,floor_id)
		b.step()
		var targets={}
		var back_row=6
		for t in b.foes: back_row=mini(back_row,t.pos.y)
		var n=0
		for a in b.allies:
			if a.id not in C.ASSASSINS:
				check(a.leaps==0,"frontline stays")
				continue
			n+=1
			check(a.leaps==1 and a.ready==11 and a.pos!=a.previous,"leap at first tick")
			var v=b.units[a.last_target]
			check(b.distance(a.pos,v.pos)==1 and b.occupancy[a.pos]==a.idx,"landing is adjacent")
			if n==1: check(v.pos.y==back_row,"rear priority")
			targets[v.idx]=true
		check(targets.size()>=mini(2,b.foes.filter(func(t):return t.pos.y==back_row).size()),"split focus")
		check(b.events.filter(func(x):return x.kind=="jump").size()==5,"five jump events")
		var prior=b.ticks
		while not b.done:
			for u in b.units:
				if u.hp>0 and (b.occupancy.get(u.pos)!=u.idx or u.pos.x<0 or u.pos.x>=7 or u.pos.y<0 or u.pos.y>=6):
					check(false,"invalid occupancy on floor %d tick %d"%[floor_id,b.ticks])
					return
			b.step()
		check(b.ticks>prior and not b.timeout,"resolves after jumps")
		var repeat=fight(0,[],C.ASSASSINS,floor_id)
		repeat.emit_fx=false
		check(b.report()==repeat.finish(),"jump simulation identical without animation")
	var full=fight(14)
	for x in 7:
		for y in 6:
			if not full.occupancy.has(Vector2i(x,y)): full.occupancy[Vector2i(x,y)]=99
	var start=full.allies[0].pos
	check(not full.leap(full.allies[0]) and full.occupancy[start]==0,"no landing, keep origin")
	# Only one open tile by the front row. The back row is sealed.
	full.occupancy.erase(Vector2i(1,3))
	check(full.leap(full.allies[0]) and full.allies[0].pos==Vector2i(1,3),"fallback landing")
	var interrupted=fight(16,[E.KNIFE],[],1)
	var hero=interrupted.allies[0]
	var foe=interrupted.foes[0]
	hero.crit=0
	interrupted.schedule(hero,foe,false)
	interrupted.damage(hero,foe,100000,"bonus")
	interrupted.ticks+=2
	interrupted.resolve_pending()
	check(hero.hits==0 and hero.crits==0,"cancelled strike consumes no guaranteed crit")
	interrupted.normal(hero,interrupted.foes[1])
	check(hero.hits==1 and hero.crits==1,"next confirmed strike crits")

func use_passive(test,mark,u):
	passives[u.id]=true
	check(test and u.procs==mark,"passive %d %s (%d procs)"%[u.id,P.TRAITS[u.id][0],u.procs])

func traits():
	for id in P.TRAITS:
		var b=fight(id,[],[0,11])
		var a=b.allies[0]
		var buddy=b.allies[1]
		var f=b.foes[0]
		f.hp=5000
		f.cap=5000
		a.crit=0
		a.mana=0
		a.casts=1
		a.shield=0
		buddy.mana=0
		buddy.hp-=200
		match id:
			2:
				a.hits=2
				b.normal(a,f)
				use_passive(a.damage==a.atk+roundi(a.atk*.85) and f.taken==a.atk,1,a)
			3:
				b.hero_spell(a,f)
				var shield=roundi(a.atk*1.5)
				a.casts=2
				b.hero_spell(a,f)
				use_passive(a.shield==shield and buddy.shield==shield,1,a)
			5:
				b.hero_spell(a,f)
				var frozen=b.foes.any(func(t):return t.stun==28)
				a.casts=2
				b.hero_spell(a,f)
				use_passive(frozen,1,a)
			7:
				a.hits=2
				b.normal(a,f)
				use_passive(buddy.mana==20,1,a)
			8:
				var low=b.damage(f,a,100)
				a.hp=300
				use_passive(low==78 and b.damage(f,a,100)==100,1,a)
			10:
				var before=b.interval(a)
				for i in 12: b.normal(a,f)
				use_passive(a.wind==5 and b.interval(a)<before,5,a)
			12:
				b.damage(f,a,a.cap*.6)
				var shield=a.shield
				b.damage(f,a,1)
				use_passive(f.stun==32 and shield==roundi(a.cap*.14),1,a)
			15:
				var hp=buddy.hp
				b.damage(a,f,f.hp,"spell")
				use_passive(buddy.hp==hp+roundi(a.atk*.7),1,a)
			17,24:
				b.step()
				var prev=a.last_target
				b.ticks=a.arrive
				if id==17:
					a.stun=40
					b.damage(f,a,a.cap*.6)
					check(a.stun==0 and a.shield==roundi(a.cap*.2),"mirror cleanse and guard")
				else:
					a.hp-=200
					b.damage(a,b.units[prev],10000,"spell")
					check(a.hp==a.cap-200+roundi(a.cap*.16),"tide recovery")
				b.step()
				use_passive(a.leaps==2 and a.last_target!=prev and a.ready==b.ticks+7,1,a)
			19:
				a.hits=3
				b.normal(a,f)
				use_passive(a.crits==1 and f.taken==roundi(a.atk*a.cdmg*.01)+roundi(a.atk*.5),1,a)
			23:
				b.ticks=99
				b.pulse()
				check(a.procs==0,"no early pearl shield")
				b.ticks=100
				b.pulse()
				use_passive(buddy.shield==roundi(a.atk*1.4) and a.guarded==2*buddy.shield,1,a)
			25:
				b.stun(f,a,1.)
				b.ticks=119
				b.stun(f,a,1.)
				check(a.mana==20 and a.stun==0,"immune until 6s")
				b.ticks=120
				b.stun(f,a,1.)
				use_passive(a.stun==140,1,a)
			26:
				f.hp=2000
				b.hero_spell(a,f)
				use_passive(b.events.any(func(e):return e.kind=="extra" and e.to==f.idx) and f.taken>=roundi(1.8*a.atk*1.6),1,a)
	check(passives.size()==14,"every high-cost passive exercised")

func equipment():
	for item in range(E.PARTS,E.COUNT):
		var b=fight(16 if item==E.KNIFE else 1,[item],[20,28])
		var a=b.allies[0]
		var ally=b.allies[1]
		var f=b.foes[0]
		f.hp=5000
		f.cap=5000
		ally.hp-=220
		a.mana=0
		a.crit=0
		a.casts=1
		var ok=false
		match item:
			E.SUN: ok=b.damage(a,f,100,"bonus")==110
			E.BEES:
				a.hits=2
				b.normal(a,f)
				ok=a.damage==a.atk+roundi(a.atk*.85)
			E.KNIFE:
				b.leap(a)
				for i in 3: b.normal(a,f)
				ok=a.crits==2 and a.damage==2*roundi(a.atk*a.cdmg*.01)+roundi(a.atk*.55)+a.atk
				b.leap(a,true)
				var before=a.damage
				b.normal(a,f)
				check(a.damage-before==a.atk+roundi(a.atk*.55) and a.crits==2,"re-leap primes another ambush but not guaranteed crit")
			E.ROSE:
				a.hp-=150
				b.damage(a,f,100,"attack")
				b.damage(a,f,100,"spell")
				b.damage(a,f,100,"bonus")
				ok=a.healing==32
			E.BOOK: ok=b.damage(a,f,100,"attack")==100 and b.damage(a,f,100,"spell")==124
			E.SCYTHE:
				f.hp=2000
				ok=b.damage(a,f,100,"spell")==100 and b.damage(a,f,100,"spell")==128
			E.SPRING:
				var original=b.interval(a)
				a.hits=8
				var boosted=b.interval(a)
				a.hits=20
				ok=boosted<original and boosted==b.interval(a)
			E.BOW:
				a.crit=100
				b.normal(a,f)
				ok=a.damage==f.taken+roundi(a.atk*.8) and a.crits==1
			E.WALL:
				a.hits=3
				b.normal(a,f)
				ok=a.shield==roundi(a.cap*.09)
			E.BELL:
				a.hits=2
				b.normal(a,f)
				ok=ally.hp==ally.cap-220+a.atk
			E.BOOTS:
				a.crit=100
				b.normal(a,f)
				ok=a.mana==30
			E.MASK:
				a.hp-=150
				a.crit=100
				b.normal(a,f)
				b.normal(a,f)
				b.ticks=20
				b.normal(a,f)
				ok=a.healing==2*roundi(a.cap*.05)
			E.CHARM:
				b.damage(f,a,a.cap*.6)
				b.damage(f,a,1)
				ok=a.charm and a.shield==roundi(a.cap*.24)-1
			E.GLASS:
				a.crit=100
				ok=b.damage(a,f,100,"spell")==a.cdmg and a.crits==1 and b.events.back().note=="crit"
			E.NEEDLE:
				var original=b.interval(a)
				b.damage(a,f,10000,"spell")
				ok=a.mana==25 and a.swift==80 and b.interval(a)<original
				b.ticks=80
				ok=ok and b.interval(a)==original
			E.CROWN: ok=a.shield==roundi(a.cap*.20) and ally.shield==roundi(a.cap*.08)
			E.POT:
				b.heal(a,ally,100)
				b.guard(a,ally,100)
				ok=ally.shield==125 and a.healing==125
			E.THORN:
				f.rebound=30
				b.damage(f,a,100,"attack")
				b.damage(f,a,100,"spell")
				ok=f.taken==30 and a.taken==200
			E.CLOCK:
				b.hero_spell(a,f)
				ok=a.mana==18
			E.SILK:
				b.hero_spell(a,f)
				ok=ally.shield==roundi(a.atk*.9) and a.guarded==2*ally.shield
			E.ATLAS:
				var q=C.profile(24,1,[E.ATLAS,E.SCYTHE,E.BOOTS])
				ok=q.cdmg==255 and q.crit==42
		check(ok,"item %d %s"%[item,E.name_of(item)])
		if ok: gear_checks[item]=true
	check(gear_checks.size()==21,"all 21 items exercised")

func factions():
	var b=fight(20,[],[21,22,23,24])
	var a=b.allies[0]
	var peak=b.interval(a)
	b.ticks=159
	check(b.interval(a)==peak and b.ranks[4]==4,"tide opening")
	b.ticks=160
	check(b.interval(a)>peak,"tide end at 8s")
	b=fight(27,[],[25,26,28,29])
	a=b.allies[0]
	var f=b.foes[0]
	f.cap=10000
	f.hp=10000
	for i in 7:
		b.ticks=i*60
		check(b.damage(a,f,100,"spell")==100+12*mini(i,5),"stardust layer %d"%i)

func _initialize():
	roster()
	inventory()
	economy()
	leaps()
	traits()
	equipment()
	factions()
	print("EXPANSION ",count," checks, ",passives.size()," passives, ",gear_checks.size()," items, ",failures.size()," failures")
	quit(0 if failures.is_empty() else 5)

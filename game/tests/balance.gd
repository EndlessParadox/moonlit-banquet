extends SceneTree
const C=preload("res://code/codex.gd")
const B=preload("res://code/battle.gd")
const Run=preload("res://code/run.gd")
var failed=0
var rounds=0
var timeouts=0
var loghist=false
var skills=[]
const Builds=preload("res://code/loadouts.gd")
var prioritize_picks=false
var tactic=0
var seed_base=1024
var observed={}
var total_crit=0
var total_jumps=0
var battle_seconds=0.

func strength(p):
	return [0.,1.,1.75,3.1][p.star]*(1.+C.COST[p.id]*.15)

func choose_team(r):
	var deployed=[]
	var pool=[]
	for i in r.s.slots.size():
		if r.s.slots[i]:
			pool.append(r.s.slots[i])
			r.s.slots[i]=null
	while pool:
		var best=-1.
		var choice
		var count=C.count_bonds(deployed)
		for p in pool:
			var v=strength(p)
			if C.ROLE[p.id]==0 and count[C.GUARD]<(2 if r.s.level>4 else 1):
				v+=2
			var kinds=C.kinds(p.id)
			if deployed.any(func(q):return q.id==p.id):
				v-=.48
			else:
				for k in kinds:
					if count[k]+1 in C.THRESHOLDS[k]:
						v+=.44
				if C.HOUSE[p.id]==r.s.start:
					v+=.23
			if v>best:
				best=v
				choice=p
		pool.erase(choice)
		deployed.append(choice)
		var slot=r.best_open(choice.id)
		r.s.slots[slot]=choice

func shop(r):
	var s=r.s
	var k=0
	var reserve=0 if s.stage in [11,12] else ((s.stage-1)*2 if s.level<7 else 5)
	while k<40:
		k+=1
		var top=-1.
		var idx=-1
		for i in 5:
			var id=s.shop[i]
			if id==-1 or C.COST[id]>s.gold:
				continue
			var n=r.copies(id)
			var score=0.
			if r.next_star(id)>=2:
				score=20.
			elif n==1 or n>=4:
				score=8.
			elif n==3 and C.COST[id]<=2 and s.level>=6:
				score=3.
			elif s.slots.count(null)>29-s.level:
				score=(8. if C.ROLE[id]==0 and r.counts()[C.GUARD]==0 else 6.)+C.COST[id]*.1
			elif n==0 and s.slots.count(null)>29-s.level-4:
				score=(3. if C.HOUSE[id]==s.start else (1. if C.COST[id]>=3 else 0.))
			if score>top and score>0:
				top=score
				idx=i
		if idx>=0 and (top>=5 or s.gold>=reserve+3):
			if not r.recruit(idx):
				if s.slots.count(null)<=29-s.level-7:
					r.sell(28 if s.slots[28] else 27)
				else:
					break
			continue
		if s.gold>=reserve+4 and s.level<min(8,4+s.stage/2):
			r.buy_xp()
			continue
		if r.reroll_price()==0 or s.gold>=reserve+4:
			r.reroll()
			continue
		break
	if tactic==0:
		choose_team(r)
	else:
		r.autofill()

func outfit(r):
	var e=preload("res://code/equipment.gd")
	# Compare the same stores with and without equipment. Spend only dropped parts.
	for p in r.s.slots:
		if p:
			for i in range(p.gear.size()-1,-1,-1):
				r.s.bag[p.gear.pop_at(i)]+=1
	# In the optional recommendation run, first try each unit's highest-ranked
	# available recipe. Only physical drops are used. Reuse completed items first.
	if prioritize_picks:
		var offered={}
		for item in range(e.PARTS,e.COUNT): offered[item]=r.s.bag[item]
		for rank in 3:
			for p in r.field():
				if not p: continue
				var item=Builds.picks(p.id)[rank]
				if offered[item]>0:
					offered[item]-=1
				elif e.can_make(r.s.bag,item):
					if not r.forge(item): failed+=1
	for item in range(e.PARTS,e.COUNT):
		while e.can_make(r.s.bag,item):
			if not r.forge(item): break
	for k in range(e.COUNT-1,-1,-1):
		while r.s.bag[k]:
			var high=-1.
			var best=-1
			for pos in 21:
				var p=r.s.slots[pos]
				if not p or not e.allowed(p.gear,k): continue
				var cat=e.category(k)
				var score=strength(p)-.65*p.gear.size()
				if prioritize_picks:
					var rank=Builds.priority(p.id,k)
					if rank>0: score+=5.+2.*(4-rank)
				if cat==C.ROLE[p.id] or (cat==4 and p.id in C.ASSASSINS): score+=3
				if 3 in e.parts(k) and C.ROLE[p.id]==0: score+=.8
				if 0 in e.parts(k) and C.ROLE[p.id] in [1,2]: score+=.8
				if score>high:
					high=score
					best=pos
			if best<0 or not r.equip(best,k): break

func play(seed_id,level,pair,busts,totals):
	var r=Run.new()
	r.start(level,pair,seed_id)
	var s=r.s
	var battle_count=0
	var relic_priority=[8,1,2,4,3,10,5,6,11,9,0,7]
	while s.phase!="end" and battle_count<40:
		battle_count+=1
		shop(r)
		if not OS.get_cmdline_user_args().has("bare"): outfit(r)
		if r.count_board()==0:
			failed+=1
			break
		var b=B.new(s,false)
		var report=b.finish()
		if report.timeout:
			timeouts+=1
		rounds+=1
		battle_seconds+=report.time
		for hero in b.allies:
			total_crit+=hero.crits
			total_jumps+=hero.leaps
			if hero.procs: observed[hero.id]=true
		for u in b.units:
			skills[u.id]+=u.casts
		totals[s.stage-1]+=1
		if not report.won:
			busts[s.stage-1]+=1
		if loghist:
			var names=[]
			for u in b.allies:
				names.append(C.NAMES[u.id]+str(u.star))
			print(s.stage," ",report.won," ",report.friends,"/",report.enemies," %.1fs "%report.time,s.hp,"hp ",s.gold,"g ",s.level,"lv ",names)
		r.resolve(report)
		if s.phase=="result":
			r.advance()
		if s.phase=="reward":
			for relic in relic_priority:
				if relic in s.offers:
					r.take(relic)
					break
	return s

func _initialize():
	skills.resize(C.TOTAL+C.FOES.size())
	skills.fill(0)
	var args=OS.get_cmdline_user_args()
	var n=int(args[0]) if args else 5
	for opt in args:
		if opt.begins_with("seed="): seed_base=int(opt.trim_prefix("seed="))
	loghist=args.has("verbose")
	tactic=int(args.has("simple"))
	prioritize_picks=args.has("picks")
	var start=Time.get_ticks_msec()
	for level in 3:
		var busts=[]
		var totals=[]
		busts.resize(12)
		totals.resize(12)
		busts.fill(0)
		totals.fill(0)
		var success=[0,0,0,0,0,0]
		var perfect=0
		var avghp=0
		for pair in C.STARTS.size():
			var before=busts.duplicate()
			var samples=totals.duplicate()
			for j in n:
				var s=play(seed_base+j*17,level,pair,busts,totals)
				if s.hp>0:
					success[pair]+=1
					avghp+=s.hp
					perfect+=int(s.losses==0)
			if args.has("detail"):
				var split=[]
				for k in 12:
					split.append(roundi(100.*(busts[k]-before[k])/maxi(1,totals[k]-samples[k])))
				print("start ",pair," / ",level," failure rates ",split)
		var losses=[]
		for i in 12:
			losses.append(roundi(busts[i]*100./maxi(1,totals[i])))
		print("difficulty ",level," | cleared ",success," /",n," | perfect ",perfect," | life ",avghp/float(n*C.STARTS.size())," | lost % per wave ",losses)
	print("stats seed=",seed_base," avg seconds=%.2f"%(battle_seconds/maxi(1,rounds))," criticals=",total_crit," jumps=",total_jumps," triggered passives=",observed.size())
	print("skills ",skills," | fights ",rounds," | timeouts ",timeouts," | errors ",failed," | elapsed ",Time.get_ticks_msec()-start," ms")
	quit(1 if failed or timeouts else 0)

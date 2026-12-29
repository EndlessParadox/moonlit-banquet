extends SceneTree
const C=preload("res://code/codex.gd")
const B=preload("res://code/battle.gd")
const Run=preload("res://code/run.gd")
var failed=0
var rounds=0
var timeouts=0
var loghist=false
var skills=[]
var tactic=0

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
			if p.id%4==0 and count[4]<(2 if r.s.level>4 else 1):
				v+=2
			var kinds=C.kinds(p.id)
			if deployed.any(func(q):return q.id==p.id):
				v-=.48
			else:
				for k in kinds:
					if count[k]+1 in C.THRESHOLDS[k]:
						v+=.44
				if p.id/4==r.s.start:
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
				score=(8. if id%4==0 and r.counts()[4]==0 else 6.)+C.COST[id]*.1
			elif n==0 and s.slots.count(null)>29-s.level-4:
				score=(3. if id/4==s.start else (1. if C.COST[id]>=3 else 0.))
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

func play(seed_id,level,pair,busts,totals):
	var r=Run.new()
	r.start(level,pair,seed_id)
	var s=r.s
	var battle_count=0
	var relic_priority=[8,1,2,4,3,10,5,6,11,9,0,7]
	while s.phase!="end" and battle_count<40:
		battle_count+=1
		shop(r)
		if r.count_board()==0:
			failed+=1
			break
		var b=B.new(s,false)
		var report=b.finish()
		if report.timeout:
			timeouts+=1
		rounds+=1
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
	skills.resize(25)
	skills.fill(0)
	var args=OS.get_cmdline_user_args()
	var n=int(args[0]) if args else 5
	loghist=args.has("verbose")
	tactic=int(args.has("simple"))
	var start=Time.get_ticks_msec()
	for level in 3:
		var busts=[]
		var totals=[]
		busts.resize(12)
		totals.resize(12)
		busts.fill(0)
		totals.fill(0)
		var success=[0,0,0,0]
		var perfect=0
		var avghp=0
		for pair in 4:
			for j in n:
				var s=play(1024+j*17,level,pair,busts,totals)
				if s.hp>0:
					success[pair]+=1
					avghp+=s.hp
					perfect+=int(s.losses==0)
		var losses=[]
		for i in 12:
			losses.append(roundi(busts[i]*100./maxi(1,totals[i])))
		print("difficulty ",level," | cleared ",success," /",n," | perfect ",perfect," | life ",avghp/float(n*4)," | lost % per wave ",losses)
	print("skills ",skills," | fights ",rounds," | timeouts ",timeouts," | errors ",failed," | elapsed ",Time.get_ticks_msec()-start," ms")
	quit(failed)

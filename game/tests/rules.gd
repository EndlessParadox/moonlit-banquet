extends SceneTree
const C=preload("res://code/codex.gd")
const B=preload("res://code/battle.gd")
const R=preload("res://code/run.gd")
const Storage=preload("res://code/storage.gd")
var errors=[]
var tests=0
var spent=0
var covered={}
var simulated=0
var files=0
func expect(value,description):
	tests+=1
	if not value:
		errors.append(description)
		if errors.size()<15:
			printerr("FAIL ",description)
func inspect(r,state):
	var snap=r.pack()
	expect(R.valid(snap),state+" schema "+str(snap.phase))
	var read=R.new()
	expect(read.restore(snap) and read.pack()==snap,state+" round trip")
func check_finance():
	for diff in 3:
		for pair in C.STARTS.size():
			var r=R.new()
			r.start(diff,pair,748516)
			expect(r.count_board()==2 and r.s.gold==C.START_GOLD[diff],"initial pair")
			expect(r.s.hp==C.BASE_LIFE[diff] and not r.s.free and r.s.moon.size()==1,"opening values")
			inspect(r,"opening")
			var clone=R.new()
			clone.restore(r.pack())
			for lvl in range(3,9):
				r.s.level=lvl
				clone.s.level=lvl
				for k in 20:
					r.roll()
					clone.roll()
					expect(r.s.shop==clone.s.shop and r.s.shop.size()==5,"deterministic offers")
					for id in r.s.shop:
						expect(id in range(C.TOTAL) and C.RECRUIT[lvl-3][C.COST[id]-1]>0,"rarity odds")
	var a=R.new()
	a.start(1,0,312)
	var s=a.s
	for pair in [[0,0],[9,0],[10,1],[19,1],[40,4],[52,4]]:
		s.gold=pair[0]
		expect(a.interest()==pair[1],"bank interest")
	s.gold=0
	var original=a.pack()
	expect(not a.reroll() and not a.buy_xp() and not a.recruit(0),"unaffordable")
	expect(a.pack()==original,"failed buys preserve state")
	s.free=true
	expect(a.reroll() and not s.free and s.gold==0,"free roll consumed once")
	s.gold=67
	a.grant_xp(3)
	expect(a.xp_cost()==1 and a.buy_xp() and s.level==4 and s.gold==66,"partial xp")
	a.grant_xp(200)
	expect(s.level==8 and s.xp==0 and not a.buy_xp(),"max level")
	s.slots.fill(null)
	a.new_piece(0,1)
	a.new_piece(0,2)
	a.new_piece(1,3)
	expect(a.counts()[0]==2 and a.counts()[C.GUARD]==1,"distinct names for bonds")
	expect(C.tier(0,4)==3 and C.tier(C.GUARD,3)==1,"thresholds")
	s.level=3
	for slot in range(21,29):
		a.new_piece(slot-19,slot)
	var before=a.pack()
	s.shop[0]=12
	var cash=s.gold
	expect(not a.recruit(0) and s.gold==cash and s.shop[0]==12,"full roster prevents purchase")
	expect(not a.swap(21,4),"full field forbids extra")
	expect(a.swap(21,3) and a.swap(3,21),"bench swap")
	s.shop[0]=0
	expect(a.recruit(0) and s.slots.size()==29 and s.slots[1].star==2 and not s.slots[2] and a.last_merge==1,"full-bench triple")
	expect(a.autofill() and a.count_board()==s.level,"auto fill")
	s.slots.fill(null)
	a.new_piece(0,4)
	for slot in range(21,24):
		a.new_piece(0,slot)
	s.slots[4].star=2
	s.slots[21].star=2
	expect(a.next_star(0)==3 and a.copies(0)==8,"cascade readiness")
	for i in [1,2,24,25,26,27,28]:
		a.new_piece(i%14+1,i)
	s.shop[1]=0
	expect(a.recruit(1) and a.copies(0)==9 and s.slots[4].star==3 and s.merges==3,"cascade to three")
	s.shop[2]=0
	expect(not a.recruit(2),"no fourth star")
	for j in 25:
		a.roll()
		expect(0 not in s.shop,"maxed unit filtered")
	cash=s.gold
	expect(a.sell(4) and s.gold==cash+9*C.COST[0],"sell all copies")
	while s.slots.count(null)<28:
		var slot=0
		while not s.slots[slot]:
			slot+=1
		a.sell(slot)
	expect(not a.sell(28),"keep last unit")
	a.restore(before)
	inspect(a,"full roster")
func battles():
	for diff in 3:
		for band in C.STARTS.size():
			for stage in range(1,13):
				var r=R.new()
				r.start(diff,band,15151+band*17)
				var s=r.s
				s.stage=stage
				s.slots.fill(null)
				s.level=8
				s.relics=[band,(band+4)%12,(band+8)%12]
				for j in 8:
					var id=(band*5+j)%C.TOTAL
					var n=r.best_open(id)
					r.new_piece(id,n)
					s.slots[n].star=2 if stage>4 else 1
				var a=B.new(s,true)
				var baseline=B.new(s,false)
				for u in a.units:
					u.mana=100
					baseline.units[u.idx].mana=100
				while not a.done and a.ticks<1000:
					a.step()
					var occupied={}
					for u in a.units:
						if u.hp<=0:
							continue
						if occupied.has(u.pos) or a.occupancy.get(u.pos,-1)!=u.idx or u.hp>u.cap or u.shield<0 or u.mana<0 or u.mana>100 or u.pos.x not in range(7) or u.pos.y not in range(6):
							expect(false,"invalid unit on tick "+str(a.ticks))
							return
						occupied[u.pos]=u.idx
					if a.occupancy!=occupied:
						expect(false,"occupancy drift")
						return
					spent+=1
				var report=a.report()
				expect(a.done and report.time<=45.1 and report.table.size()==8,"combat deadline")
				expect(report==baseline.finish(),"visual effects must not alter combat")
				for u in a.units:
					if u.casts:
						covered[u.id]=true
				simulated+=1
	expect(covered.size()==C.TOTAL+C.FOES.size(),"all heroes and monsters cast")
func outcome(win,level=1):
	return {"won":win,"friends":2 if win else 0,"enemies":0 if win else 4,"timeout":false,"time":12.5,
		"table":[{"id":0,"star":1,"idx":0,"damage":160+level,"healing":0,"guarded":0,"taken":61,"kills":1,"casts":2}]}
func progress():
	var storage=Storage.new(true)
	for d in 3:
		var r=R.new()
		r.start(d,d,5104)
		var s=r.s
		for floor_id in range(1,13):
			if floor_id in C.BOSS:
				var prev=s.hp
				r.resolve(outcome(false))
				expect(s.last.repeat and s.hp<prev and s.stage==floor_id,"boss loss")
				inspect(r,"retry result")
				expect(r.advance() and s.stage==floor_id and s.phase=="prep" and s.attempt==2,"boss retry")
			var lock=s.shop.duplicate()
			r.toggle_lock()
			var reloaded=R.new()
			expect(reloaded.restore(r.pack()),"restore before advancing")
			var will_win=floor_id!=2
			var old=s.hp
			r.resolve(outcome(will_win,floor_id))
			if not will_win:
				expect(s.stage==2 and not s.last.repeat and old>s.hp,"regular loss")
			if s.phase=="end" and floor_id<C.MAX_ROUND:
				expect(d==2 and not will_win or d==2 and s.hp==0,"early loss")
				break
			inspect(r,"after combat")
			var preserved=r.pack()
			expect(not r.recruit(1) and not r.reroll() and not r.buy_xp() and not r.autofill() and not r.toggle_lock() and not r.swap(0,1) and not r.sell(1) and not r.resolve(outcome(true)) and r.pack()==preserved,"phase locks")
			if s.phase=="end":
				break
			r.advance()
			if s.phase=="reward":
				expect(floor_id in [2,5,8,11] and s.offers.size()==3 and not r.take(-1),"reward schedule")
				inspect(r,"reward")
				expect(r.take(s.offers[0]),"take offered relic")
			expect(s.shop==lock and not s.locked,"lock lasts one round")
			expect(s.phase=="prep" and s.stage==floor_id+1,"next floor")
			inspect(r,"between rounds")
			if d>=1:
				# Keep enough health for testing the remaining gates after deliberate defeats.
				s.hp=C.BASE_LIFE[d]
		expect(s.stage==12 and s.phase=="end" and s.hp>0,"victory")
		storage.save_run(r)
		expect(not storage.has_run() and storage.data.complete[d]==1 and storage.data.best[d]==s.score,"scoreboard")
	var defeat=R.new()
	defeat.start(2,0,4101)
	for i in 20:
		defeat.resolve(outcome(false))
		if defeat.s.phase=="end":
			break
		defeat.advance()
		if defeat.s.phase=="reward":
			defeat.take(defeat.s.offers[0])
	inspect(defeat,"exhaustion")
	expect(defeat.s.hp==0 and defeat.s.phase=="end","defeat")
	storage.save_run(defeat)
	expect(storage.data.runs==4 and storage.data.complete==[1,1,1],"lifetime results")
func disk():
	var root_dir=ProjectSettings.globalize_path("res://../build-tools/temp/").simplify_path()
	var folder=root_dir.path_join("rules-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()])
	var store=Storage.new(false,folder)
	expect(not store.fallback and not store.read_only and not store.has_run(),"portable save location")
	if store.fallback or store.read_only:
		return
	var r=R.new()
	r.start(1,0,461)
	expect(store.save_run(r),"initial write")
	var opening=r.pack()
	r.recruit(2)
	expect(store.save_run(r),"second write")
	var again=Storage.new(false,folder)
	expect(again.has_run() and again.data.run==r.pack(),"read latest save")
	var damaged=FileAccess.open(store.path(),FileAccess.WRITE)
	damaged.store_32(0)
	damaged.close()
	again=Storage.new(false,folder)
	expect(again.restored_backup and again.data.run==opening,"load fallback")
	expect(again.save_run(r),"rewrite damaged primary")
	again=Storage.new(false,folder)
	expect(not again.restored_backup and again.data.run==r.pack(),"repair primary")
	r.resolve(B.new(r.s,false).finish())
	expect(again.save_run(r),"real round write")
	r.advance()
	r.resolve(B.new(r.s,false).finish())
	r.advance()
	expect(again.save_run(r),"reward write")
	again=Storage.new(false,folder)
	expect(again.data.run==r.pack() and again.data.run.phase=="reward","reward read")
	var saved=r.pack()
	for change in [["stage",14],["difficulty",-1],["start",6],["gold",-5],["xp",106],["offers",[99,2,3]],["offers",[1,1,2]],["relics",[-1]],["version",2],["hp",0],["shop",[8,"0",9,14,0]],["moon",[33]],["ranks",[null]],["last",{}],["best_unit",C.TOTAL]]:
		var wrong=saved.duplicate(true)
		wrong[change[0]]=change[1]
		expect(not R.valid(wrong) and not r.restore(wrong) and r.pack()==saved,"reject invalid "+change[0])
	var wrong=saved.duplicate(true)
	wrong.slots[0]=wrong.slots[2].duplicate()
	expect(not R.valid(wrong),"reject duplicated identity")
	wrong=saved.duplicate(true)
	wrong.last.table[0].id=300
	expect(not R.valid(wrong),"reject invalid report")
	for name in ["profile.sav","profile.bak"]:
		if FileAccess.file_exists(store.path(name)):
			expect(DirAccess.remove_absolute(store.path(name))==OK,"temporary file cleanup")
			files+=1
	expect(DirAccess.remove_absolute(folder)==OK,"temporary directory cleanup")
func _initialize():
	var start=Time.get_ticks_msec()
	check_finance()
	progress()
	disk()
	battles()
	print("RULES ",tests," checks, ",simulated," simulated battles, ",spent," ticks, ",covered.size()," different casters, ",files," temporary files cleaned, ",errors.size()," failures (",Time.get_ticks_msec()-start," ms)")
	quit(0 if errors.is_empty() else 3)

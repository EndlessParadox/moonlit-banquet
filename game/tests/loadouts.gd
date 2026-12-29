extends SceneTree
## Make the recommended items through the actual inventory API and try every build on every floor.
const C=preload("res://code/codex.gd")
const E=preload("res://code/equipment.gd")
const L=preload("res://code/loadouts.gd")
const B=preload("res://code/battle.gd")
const R=preload("res://code/run.gd")
var checks=0
var failures=[]
var used={}
var battles=0

func check(ok,label):
	checks+=1
	if not ok:
		failures.append(label)
		if failures.size()<=12: printerr("FAIL ",label)

func preview(id):
	var r=R.new()
	r.start(1,C.HOUSE[id],9751+id)
	var s=r.s
	s.slots.fill(null)
	r.new_piece(id,3)
	var p=r.owner_at(3)
	var picks=L.picks(id)
	check(picks.size()==E.LIMIT and L.BUILDS[id][0]!="","build "+C.NAMES[id])
	for j in picks.size():
		var item=picks[j]
		used[item]=true
		check(item>=E.PARTS and item<E.COUNT and picks.count(item)==1,"three distinct items")
		check(L.priority(id,item)==j+1 and L.suitable(id,item),"rank %d/%d"%[id,j])
		check(L.reason(id,item)!="" and L.summary(id).contains(E.name_of(item)) and L.hint(id,item).contains(C.NAMES[id]),"tooltip")
		s.bag.fill(0)
		var pair=E.parts(item)
		check(L.missing(s.bag,item)==pair and L.state(p,s.bag,item).begins_with("缺"),"nothing owned")
		check(L.shortage(pair).contains("×2")==(pair[0]==pair[1]),"matching parts")
		s.bag[pair[0]]+=1
		check(L.missing(s.bag,item)==[pair[1]] and not E.can_make(s.bag,item),"one part missing")
		s.bag[pair[1]]+=1
		var snap=r.pack()
		check(L.state(p,s.bag,item)=="可合成" and L.next_pick(p,s.bag)==item,"craft ready")
		check(L.recipient(s.slots,item,3)==3,"eligible recipient")
		check(r.pack()==snap,"advice leaves inventory untouched")
		check(r.forge(item,3) and r.bag_size()==0 and L.state(p,s.bag,item)=="已穿戴","craft and wear")
		check(L.next_pick(p,s.bag)!=item and L.recipient(s.slots,item,3)==-1,"skip equipped")
		check(r.unequip(3,j) and L.state(p,s.bag,item)=="可穿戴","back to inventory")
		check(r.equip(3,item) and r.bag_size()==0,"reuse from stock")
	check(p.gear==picks and L.next_pick(p,s.bag)==-1,"build complete")
	s.level=8
	s.moon=[19]
	for floor_id in range(1,13):
		s.stage=floor_id
		var battle=B.new(s,false)
		while not battle.done: battle.step()
		battles+=1
		check(battle.ticks>0 and not battle.timeout and battle.report().table.size()==1,"battle %d/%d"%[id,floor_id])
	check(p.gear==picks,"loadout persists through combat")

func priorities():
	var r=R.new()
	r.start(1,0,661)
	var s=r.s
	s.slots.fill(null)
	r.new_piece(24,1)
	r.new_piece(14,2)
	r.new_piece(29,21)
	s.slots[21].star=3
	var p=s.slots[1]
	var bag=s.bag
	bag.fill(0)
	bag[0]=1
	bag[2]=1
	bag[E.SCYTHE]=1
	check(L.next_pick(p,bag)==E.SCYTHE,"stock before crafting")
	bag[E.SCYTHE]=0
	check(L.next_pick(p,bag)==E.KNIFE,"craftable first")
	bag[0]=0
	bag[2]=0
	bag[5]=1
	check(L.next_pick(p,bag)==E.NEEDLE,"nearby goal")
	check(L.recipient(s.slots,E.KNIFE,2)==2,"prefer selected on tie")
	check(L.recipient(s.slots,E.KNIFE,21)==1,"field before bench")
	p.gear=[0,0,0]
	bag[E.KNIFE]=1
	check(L.state(p,bag,E.KNIFE)=="在背包" and L.recipient(s.slots,E.KNIFE,1)==2,"avoid full slots")
	s.slots[2].gear=[E.KNIFE]
	check(L.recipient(s.slots,E.KNIFE,1)==21,"bench fallback")
	check(L.recipient(s.slots,E.CROWN,1)==-1,"no suitable recipient")
	check(L.recipient(s.slots,E.ROSE,1)==2,"personal pick for generic item")

func _initialize():
	check(L.BUILDS.size()==C.TOTAL,"roster coverage")
	for id in C.TOTAL: preview(id)
	check(used.size()==E.COUNT-E.PARTS,"every advanced item has at least one build")
	priorities()
	print("LOADOUTS ",checks," checks, ",C.TOTAL," builds, ",used.size()," items, ",battles," battles, failures ",failures.size())
	quit(0 if failures.is_empty() else 5)

extends RefCounted
## Hero-specific triggers. All state lives on the combat copy, never on the campaign unit.
const TRAITS={
	2:["穿羽","每第三次普攻向另一名敌人追射 85% 攻击力的箭，单挑时追射原目标。"],
	3:["糖衣","首次施法后，全队额外获得她攻击力 1.5 倍的护盾。"],
	5:["月食","首次落月会使范围内敌人再眩晕 1.4 秒。"],
	7:["引灯","每第三次普攻为另一名法力最低的友军恢复 20 点法力。"],
	8:["年轮","生命高于一半时受到的伤害降低 22%。"],
	10:["乘风","每命中两次普攻获得 10% 攻速，最多叠加 5 层。"],
	12:["黑棘绽放","生命首次跌破一半时，震晕邻近敌人 1.6 秒，并获得最大生命 14% 的护盾。"],
	15:["收魂","每当敌人倒下，治疗生命比例最低的友军，治疗量为攻击力的 70%。"],
	17:["镜遁","首次跌破半血时净化眩晕、获得 20% 最大生命的护盾，并跃向另一名后排敌人。"],
	19:["断弦","每第四次普攻必定暴击，并追加 50% 攻击力的伤害。"],
	23:["珠光","每 5 秒为血量比例最低的两位友军各提供 1.4 倍攻击力的护盾。"],
	24:["掠潮","击杀后跳向下一名后排敌人，回复 16% 最大生命，并提前准备下一刀。"],
	25:["砂岩之躯","前 6 秒免疫眩晕。首次抵挡控制时获得 20 点法力。"],
	26:["星痕","每次施法额外轰击最虚弱的敌人，造成 1.8 倍攻击力的伤害，目标每损失 1% 生命，伤害增加 1%。"]
}

static func mark(sim,u):
	u.procs+=1
	sim.record("passive",u,u,0,TRAITS[u.id][0])

static func incoming(sim,u)->float:
	if u.id==8 and u.hp*2>u.cap:
		if u.procs==0: mark(sim,u)
		return .78
	return 1.

static func blocks_control(sim,u)->bool:
	if u.id!=25 or sim.ticks>=120:
		return false
	if not u.procs:
		mark(sim,u)
		sim.add_mana(u,20)
	return true

static func on_attack(sim,u,b):
	match u.id:
		2:
			if u.hits%3==0:
				mark(sim,u)
				sim.follow_arrow(u,b,.85,true)
		7:
			if u.hits%3==0:
				var dest=null
				for ally in sim.allies:
					if ally!=u and ally.hp>0 and (not dest or ally.mana<dest.mana):
						dest=ally
				if dest:
					mark(sim,u)
					sim.add_mana(dest,20)
		10:
			if u.hits%2==0 and u.wind<5:
				u.wind+=1
				mark(sim,u)
		19:
			if u.hits%4==0:
				mark(sim,u)
				if b.hp>0: sim.damage(u,b,u.atk*.5,"bonus")

static func on_cast(sim,u,center):
	match u.id:
		3:
			if u.casts==1:
				mark(sim,u)
				for ally in sim.allies_of(u):
					sim.guard(u,ally,u.atk*1.5)
		5:
			if u.casts==1:
				mark(sim,u)
				for foe in sim.neighbors(sim.foes,center):
					sim.stun(u,foe,1.4)
		26:
			var victim=sim.weakest(sim.foes)
			if victim:
				mark(sim,u)
				sim.record("extra",u,victim)
				sim.damage(u,victim,u.atk*1.8*(2.-float(victim.hp)/victim.cap),"bonus")

static func hurt(sim,u):
	if u.hp*2>=u.cap or u.procs>0:
		return
	match u.id:
		12:
			mark(sim,u)
			sim.guard(u,u,u.cap*.14)
			for enemy in sim.neighbors(sim.foes,u.pos):
				sim.stun(u,enemy,1.6)
		17:
			mark(sim,u)
			u.stun=0
			sim.guard(u,u,u.cap*.20)
			if sim.survivors(sim.foes).size()>1:
				u.rejump=true

static func fell(sim,killer):
	if killer.id==24 and killer.hp>0:
		mark(sim,killer)
		sim.heal(killer,killer,killer.cap*.16)
		killer.rejump=true
	for ally in sim.allies:
		if ally.id==15 and ally.hp>0:
			mark(sim,ally)
			sim.heal(ally,sim.weakest(sim.allies),ally.atk*.70)

static func timed(sim,u):
	if u.id==23 and sim.ticks%100==0:
		mark(sim,u)
		var pool=sim.allies_of(u)
		for i in mini(2,pool.size()):
			var dest=sim.weakest(pool)
			sim.guard(u,dest,u.atk*1.4)
			pool.erase(dest)

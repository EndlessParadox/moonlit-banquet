extends SceneTree
## Run the actual game driver on all imported models, including interrupted and
## accelerated actions. This script never constructs the save manager.
const C=preload("res://code/codex.gd")
const Pawn=preload("res://code/puppet.gd")
const Motion=preload("res://code/motion.gd")
var checked=0
var failures=0
var actor_id=0
var tested=0

func _initialize():
	call_deferred("verify")

func expect(ok,label):
	checked+=1
	if not ok:
		failures+=1
		if failures<16: printerr("FAIL ",C.NAMES[actor_id]," ",label)

func validate_tracks(a):
	var m=a.motion
	var s=m.skeleton
	expect(s.get_bone_count()>=28,"joint count")
	for name in ["Hips","Neck","Grip_L","Shin_R","Curl_L","Hem_R"]:
		expect(s.find_bone(name)>=0,name)
	for k in Motion.NAMES.size():
		var clip=Motion.NAMES[k]
		a.show_action(k,0.)
		var first=[]
		for j in s.get_bone_count(): first.append(s.get_bone_global_pose(j))
		var delta=0.
		var samples=roundi(m.duration*30.)
		for f in range(1,samples):
			m.scrub(f/30.)
			for j in s.get_bone_count():
				var t=s.get_bone_global_pose(j)
				# The nocked arrow is scaled down uniformly to .001 while its projectile
				# is in flight. All skeleton attachments keep their authored unit scale.
				var rigid=absf(t.basis.determinant()-1.)<.002
				if s.get_bone_name(j)=="Arrow_L" and clip in ["Cast","Attack"]:
					var scale3=t.basis.get_scale()
					rigid=scale3.is_equal_approx(Vector3.ONE*scale3.x) and scale3.x>=.00099 and scale3.x<1.0002
				if not t.is_finite() or not rigid:
					expect(false,"joint transform "+clip+" / "+s.get_bone_name(j))
					break
				delta=maxf(delta,t.origin.distance_to(first[j].origin))
		expect(delta>.007,clip+" motion amplitude")
		expect(m.player.get_animation(clip).get_track_count()>=14,clip+" track count")
		m.scrub(m.duration*.384)
		var held=s.get_bone_global_pose(m.neck)
		a.freeze_demo=true
		a.animate(.54,false,false)
		expect(held.is_equal_approx(s.get_bone_global_pose(m.neck)),clip+" hold")
		a.freeze_demo=false
		m.scrub(.012)
		m.scrub(m.duration*.384)
		expect(held.is_equal_approx(s.get_bone_global_pose(m.neck)),clip+" frame seeking")
		tested+=1
	a.show_action(0,0.)
	for k in 6:
		a.preview_face=k
		a.animate(0.,false,true)
		expect(a.motion.rest,"reference pose")
		expect(is_equal_approx(a.shut,1. if k==5 else 0.),"eyelid "+str(k))
		var wanted=Vector2(k-1,1) if k in [1,2,3,4] else Vector2.ZERO
		expect(a.paint.get_shader_parameter("expression")==wanted,"portrait atlas "+str(k))
	a.preview_face=-1
	a.animate(.02,false)
	expect(not m.rest and m.clip=="Idle","resume after rest")

func battle(a):
	var m=a.motion
	a.place(Vector3.ZERO,0.,true)
	expect(m.clip=="Entry","spawn")
	a.animate(.72,true)
	a.animate(.02,true)
	expect(m.clip=="Idle","placement")
	a.walk(Vector3(1.,0.,0.),.4)
	a.animate(.16,false)
	expect(m.clip=="Run" and a.position.x>.32,"stride")
	a.animate(.29,false)
	expect(m.clip=="Idle" and a.position.is_equal_approx(a.dest),"arrive")
	a.hit()
	a.animate(.063,false)
	expect(m.clip=="Hit" and m.expression().y>.99,"hit")
	a.animate(.38,false)
	for spell in [false,true]:
		a.attack(spell,.25)
		var delay=.25*(.6 if not spell and C.STATS[a.id][3]>1 else 1.)
		var act="Cast" if spell else "Attack"
		for n in 5: a.animate(delay/5.,false)
		expect(m.clip==act and is_equal_approx(m.elapsed,.60 if spell else .30),act+" impact")
		expect(m.expression().y>.99,act+" face")
		a.hit()
		a.animate(.014,false)
		expect(m.clip==act,"damage keeps "+act)
		for n in 12: a.animate(.056,false)
		expect(m.clip=="Idle","recover from "+act)
	var arrow=m.skeleton.find_bone("Arrow_L")
	if arrow>=0:
		a.attack(false,.22)
		a.animate(.18,false)
		m.start("Run",0.)
		expect(m.skeleton.get_bone_pose_scale(arrow).is_equal_approx(Vector3.ONE),"nock restored after interrupt")
	a.switch_rank(2)
	expect(m.clip=="Victory","star upgrade")
	a.celebrate()
	a.animate(.33,false)
	expect(m.clip=="Victory" and m.expression().x==3 and m.expression().y>.9,"celebration")
	a.defeat()
	a.animate(.158,false)
	expect(m.clip=="Defeat" and a.visible,"defeat")
	for n in 15: a.animate(.05,false)
	expect(not a.visible,"fade")

func verify():
	for id in C.TOTAL:
		actor_id=id
		var packed=load(C.modelfile(id))
		for exhibit in [true,false]:
			var a=Pawn.new()
			root.add_child(a)
			a.mount(packed,id,1,id+10,exhibit)
			if exhibit:
				validate_tracks(a)
			else:
				battle(a)
			a.queue_free()
			await process_frame
	print("RIG ",checked," checks / ",tested," clips / ",failures," failures")
	quit(1 if failures>0 else 0)

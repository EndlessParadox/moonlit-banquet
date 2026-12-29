extends RefCounted
## One clock for imported skeletal tracks. Battle events and the gallery both
## drive it explicitly. Godot never advances an unseen or paused actor by itself.
const NAMES=["Idle","Run","Attack","Cast","Hit","Defeat","Victory","Entry"]
const LABELS=["待机","跑动","普攻","施法","受击","倒下","胜利","登场"]
const SYMBOLS=["heart","fast","sword","magic","hit","feather","trophy","star"]
const CYCLE=[7,0,1,2,3,6,4,5]
const FPS=30.
var player:AnimationPlayer
var skeleton:Skeleton3D
var neck:int
var chest:int
var clip:=""
var duration:=0.
var elapsed:=0.
var pace:=1.
var anticipation:=0.
var recovery:=0.
var contact:=0.
var rest:=false
var end_hold:=0.
var head_base:=Quaternion.IDENTITY
var chest_base:=Quaternion.IDENTITY
var accelerated:=false
var action_count:=0

func _init(model):
	player=model.find_child("AnimationPlayer",true,false) as AnimationPlayer
	skeleton=model.find_child("Skeleton3D",true,false) as Skeleton3D
	assert(skeleton and player)
	neck=skeleton.find_bone("Neck")
	chest=skeleton.find_bone("Chest")
	player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for n in NAMES:
		assert(player.has_animation(n))
		if n in ["Run","Idle"]:
			player.get_animation(n).loop_mode=Animation.LOOP_LINEAR
	remember()

func remember():
	head_base=skeleton.get_bone_pose_rotation(neck)
	chest_base=skeleton.get_bone_pose_rotation(chest)

func clear_overrides():
	skeleton.set_bone_pose_rotation(neck,head_base)
	skeleton.set_bone_pose_rotation(chest,chest_base)

func bind_pose():
	if rest:
		return
	player.stop()
	skeleton.reset_bone_poses()
	remember()
	rest=true
	clip=""
	end_hold=0.
	elapsed=0.
	duration=0.

func start(name:String,blend:=.075,rate:=1.,offset:=0.):
	clear_overrides()
	var again=clip==name
	if again:
		player.stop(true)
	rest=false
	clip=name
	action_count+=1
	duration=player.get_animation(name).length
	elapsed=clampf(offset,0.,duration)
	end_hold=0.
	anticipation=0.
	recovery=0.
	contact=0.
	pace=rate
	accelerated=false
	# Recover a nocked arrow even if the previous draw was interrupted.
	if not name in ["Attack","Cast"]:
		for key in ["String_L","Arrow_L","Grip_L"]:
			var index=skeleton.find_bone(key)
			if index>=0:
				skeleton.reset_bone_pose(index)
	player.play(name,0. if again else blend)
	if elapsed>0.:
		player.seek(elapsed,true)
	else:
		player.advance(0.)
	remember()

func action(cast:bool,delay:float):
	start("Cast" if cast else "Attack",minf(.052,delay*.31))
	anticipation=maxf(.055,delay)
	recovery=.55 if cast else .37
	contact=.6 if cast else .3
	accelerated=true
	return anticipation+recovery

func progress():
	return clampf(elapsed/maxf(.001,duration),0.,1.)

func scrub(to:float):
	if rest:
		return
	elapsed=clampf(to,0.,duration)
	end_hold=0.
	clear_overrides()
	# Drop any active cross-fade so scrubbing reproduces an exact imported frame.
	player.stop(true)
	player.play(clip,0.)
	player.seek(minf(elapsed,maxf(.000001,duration-.00001)),true)
	remember()

func advance(dt:float):
	if rest or dt<=0.:
		return
	if elapsed>=duration and not clip in ["Idle","Run"]:
		end_hold+=dt
		return
	var delta=dt*pace
	if accelerated:
		# Match the impact to the simulation tick, independent of the recovery.
		var before=minf(dt,maxf(0.,contact-elapsed)*anticipation/contact)
		delta=before*contact/anticipation+(dt-before)*(duration-contact)/recovery
	clear_overrides()
	if clip in ["Idle","Run"]:
		elapsed=fposmod(elapsed+delta,duration)
	else:
		elapsed=minf(duration,elapsed+delta)
	player.advance(delta)
	remember()

func board_tick(dt:float,travel:bool,preparing:bool,reverse:bool,hurt:float,dead:bool,offset:float):
	if dead:
		if clip!="Defeat": start("Defeat",.047,1.86)
	elif clip=="Victory":
		pass
	elif clip=="" or clip in ["Idle","Run"] or elapsed>=duration or (travel and clip in ["Entry","Hit"]):
		if travel:
			if clip!="Run": start("Run",.076,1.14)
		elif clip!="Idle":
			start("Idle",.136,1.,fposmod(offset,3.2))
	advance(dt)
	# With a high board camera, turn the face up without moving the feet.
	var pitch=-.45 if preparing else (-.394 if reverse else -.122)
	var impact=0. if clip in ["Hit","Defeat"] else hurt/.175
	skeleton.set_bone_pose_rotation(neck,head_base*Quaternion(Vector3.RIGHT,pitch-.098*impact))
	skeleton.set_bone_pose_rotation(chest,chest_base*Quaternion(Vector3.RIGHT,-.106*impact))

func expression():
	if rest: return Vector2.ZERO
	var t=elapsed
	match clip:
		"Attack": return Vector2(0.,smoothstep(.006,.109,t)*(1.-smoothstep(.521,.707,t)))
		"Cast": return Vector2(1.,smoothstep(.13,.26,t)*(1.-smoothstep(.895,1.097,t)))
		"Hit": return Vector2(2.,smoothstep(.014,.046,t)*(1.-smoothstep(.269,.382,t)))
		"Defeat": return Vector2(2.,smoothstep(.09,.161,t))
		"Victory": return Vector2(3.,smoothstep(.384,.464,t)*(1.-smoothstep(1.161,1.246,t)))
	return Vector2.ZERO

func eye_close():
	if rest: return 0.
	# Blinks and the landing expression share the same closed lid.
	if clip=="Entry":
		return 1.-smoothstep(.042,.186,elapsed)
	return 0.

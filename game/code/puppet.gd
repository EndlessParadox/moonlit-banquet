extends Node3D
## An articulated figure with independent weight shift, gaze, hair and hand animations.
const Motion=preload("res://code/motion.gd")
const Spellwork=preload("res://code/spellwork.gd")
var motion:Motion
var ribbons:Spellwork
var freeze_demo:=false
var preview_face:=-1
var preview_rate:=1.
const C=preload("res://code/codex.gd")
const F=preload("res://code/figure.gd")
const BASE=preload("res://materials/base.gdshader")

var id:int
var uid:int
var star:=1
var height:=3.05
var model:Node3D
var body:Node3D
var head:Node3D
var right:Node3D
var left:Node3D
var boot_l:Node3D
var boot_r:Node3D
var hair:Node3D
var cape:Node3D
var prop:Node3D
var paint:ShaderMaterial
var circle:ShaderMaterial
var color:Color
var pos:=Vector3.ZERO
var dest:=Vector3.ZERO
var speed:=0.0
var scale_factor:=1.0
var walking:=0.0
var aim:=0.0
var focus:=0.0
var hurt:=0.0
var warm:=0.0
var death:=-1.0
var casting:=false
var strike:=0.0
var duration:=1.0
var entrance:=1.0
var idle_offset:=0.0
var rest:Vector3
var dialog:=false
var flying:=false
var preview:=false
var locked:=false
var hidden_by_drag:=false
var hostiles:=false
var phase_time:=0.0
var swing:=0.0
var start_yaw:=0.0
var shut:=0.
var reverse_camera=false
var air_start:=Vector3.ZERO
var air_end:=Vector3.ZERO
var air_time:=0.
var air_duration:=0.
var air_peak:=0.

func mount(packed:PackedScene,index:int,rank:int,key:int,exhibit=false):
	id=index
	uid=key
	star=rank
	dialog=exhibit
	model=packed.instantiate()
	add_child(model)
	hostiles=id>=C.TOTAL
	color=Color(C.SPELL_COLORS[C.HOUSE[id]]) if not hostiles else Color("ff667e")
	paint=F.paint(model,.0068 if dialog else (.013 if not hostiles else .014),color)
	paint.set_shader_parameter("board_piece",0. if dialog or hostiles else 1.)
	body=model.find_child("Body",true,false)
	head=model.find_child("Head",true,false)
	right=model.find_child("ArmR",true,false)
	left=model.find_child("ArmL",true,false)
	boot_l=model.find_child("LegL",true,false)
	boot_r=model.find_child("LegR",true,false)
	cape=model.find_child("Cape",true,false)
	hair=model.find_child("Tresses",true,false)
	prop=model.find_child("Focus",true,false)
	rest=body.position
	idle_offset=fposmod(1.273*float(uid)+id*.495,TAU)
	flying=id-C.TOTAL in [0,2,5,8]
	start_yaw=0.0
	if not hostiles:
		paint.set_shader_parameter("eyelids",load("res://art/eyes/lid_%02d.png"%id))
		paint.set_shader_parameter("expressions",load("res://art/eyes/pose_%02d.png"%id))
		motion=Motion.new(model)
		ribbons=Spellwork.new()
		model.add_child(ribbons)
		ribbons.setup(id,motion,dialog)
		if dialog:
			motion.start("Idle",0.)
		else:
			motion.start("Entry",0.,1.72)
	if dialog:
		entrance=1.0
		return
	switch_rank(rank)
	var shadow=MeshInstance3D.new()
	var disc=PlaneMesh.new()
	var size=(1.69 if id<C.TOTAL else (2.02 if id>=C.TOTAL+6 else 1.49))
	disc.size=Vector2(size,size)
	shadow.mesh=disc
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shadow.position.y=.033
	circle=ShaderMaterial.new()
	circle.shader=BASE
	circle.set_shader_parameter("tint",Color("ff7486") if hostiles else Color("6df4da"))
	shadow.material_override=circle
	add_child(shadow)
	entrance=0.0

func board_detail(detail:int,featured:=false):
	if dialog or hostiles: return
	# Keep the head and jaw at the gallery setting. Reduce tiny costume
	# and prop details only on the board in the two lighter presets.
	for part in model.find_children("*","MeshInstance3D",true,false):
		part.lod_bias=2. if featured or part.name in ["Head","Complexion"] else [.52,1.,2.][detail]

func switch_rank(rank):
	if star!=rank:
		entrance=.3
		warm=.52
		if motion: motion.start("Victory",.06,1.73)
	star=rank
	scale_factor=(.753+.024*(star-1)) if id<C.TOTAL else [.774,.725,.714,.711,.721,.739,.89,.882,.768][id-C.TOTAL]
	var cap=[3.31,3.83,3.38,3.36,3.29,3.78,3.32,3.28,3.52,3.46,3.44,3.43,3.45,3.84,3.39,3.42,3.41,3.36,3.22,3.58,3.27,3.71,3.28,3.56,3.4,3.61,3.72,3.39,3.69,3.58,2.36,2.48,2.63,2.73,2.72,2.36,2.86,3.06,3.49][id]
	height=cap*scale_factor

func place(point:Vector3,orientation:float,instant=false):
	dest=point
	aim=orientation
	if instant or position.distance_to(dest)<.015:
		position=dest
		model.rotation.y=aim
		speed=0.
		walking=0.
	else:
		speed=position.distance_to(dest)/.235

func leap(point:Vector3,seconds:float):
	air_start=position
	air_end=point
	air_duration=maxf(.05,seconds)
	air_time=0.
	air_peak=clampf(.97+point.distance_to(position)*.153,1.17,2.14)
	dest=point
	look_to(dest)
	speed=0.
	strike=0.
	if motion: motion.start("Entry",.061,.8/air_duration)

func walk(point:Vector3,seconds:float):
	dest=point
	look_to(point)
	speed=position.distance_to(dest)/seconds

func look_to(point:Vector3):
	var dir=point-position
	if dir.length_squared()>.01:
		aim=atan2(dir.x,dir.z)

func attack(burst=false,delay=.25):
	casting=burst
	strike=motion.action(casting,delay*(.60 if not casting and C.STATS[id][3]>1 else 1.)) if motion else (0.61 if casting else .46)
	duration=strike
	if casting:
		warm=.7

func show_action(index:int,blend=.068):
	casting=index==3
	motion.start(Motion.NAMES[index],blend)
	sync_action()

func sync_action():
	duration=motion.duration
	strike=maxf(0.,duration-motion.elapsed) if motion.clip in ["Attack","Cast"] else 0.
	var t=motion.elapsed
	var glow=0.
	if motion.clip=="Cast":
		glow=smoothstep(.048,.593,t)*(1.-smoothstep(.603,1.18,t))
	if motion.clip=="Victory":
		glow=.369*smoothstep(.275,.79,t)*(1.-smoothstep(.952,1.718,t))
	paint.set_shader_parameter("spell",glow)
	paint.set_shader_parameter("flash",.53*sin(PI*clampf(t/.252,0.,1.)) if motion.clip=="Hit" else 0.)

func hit():
	hurt=.175
	if motion and strike<=0. and death<0. and motion.clip in ["Idle","Entry"]:
		motion.start("Hit",.04,1.69)

func celebrate():
	if motion and death<0.:
		strike=0.
		warm=.429
		motion.start("Victory",.092,2.04)

func defeat():
	death=0.
	strike=0.
	speed=0.
	warm=.4

func select(on:bool):
	if focus==float(on):
		return
	focus=float(on)
	paint.set_shader_parameter("focus",focus)
	if circle:
		circle.set_shader_parameter("focus",focus)
		circle.set_shader_parameter("tint",Color("ffd987") if on else (Color("ff7486") if hostiles else Color("6df4da")))

func animate(dt:float,preparing:bool,still=false):
	if death>=(.714 if motion else .48):
		visible=false
		return
	var step=minf(.1,dt)
	var demo_dt=0. if freeze_demo else dt*preview_rate
	phase_time+=demo_dt if dialog else dt
	var t=phase_time*2.33+idle_offset
	var wave=sin(t)
	var lift=sin(t*1.41)
	var travel=0.
	if air_duration>0.:
		air_time=minf(air_duration,air_time+dt)
		var u=air_time/air_duration
		position=air_start.lerp(air_end,u)
		var arc=4.*u*(1.-u)
		model.position.y=arc*air_peak
		model.rotation.x=.36*sin(u*TAU)
		model.rotation.z=.19*arc*(1. if uid%2 else -1.)
		if u>=1.:
			model.position.y=0.
			model.rotation.x=0.
			model.rotation.z=0.
			air_duration=0.
			warm=.24
	elif speed>0.:
		position=position.move_toward(dest,dt*speed)
		if position.distance_to(dest)<.002:
			speed=0.
		else:
			travel=1.
	walking=move_toward(walking,travel,step*10.0)
	swing+=dt*(15.0 if walking>.1 else 4.0)
	model.rotation.y=lerp_angle(model.rotation.y,aim,1.0-exp(-dt*16.0))
	if entrance<1.:
		entrance=minf(1.,entrance+dt*4.6)
	if hurt>0.:
		hurt=maxf(0.,hurt-dt)
		paint.set_shader_parameter("flash",.7*hurt/.175)
	if warm>0.:
		warm=maxf(0.,warm-dt)
		paint.set_shader_parameter("spell",warm/.7)
	var out=1.
	if death>=0.:
		death+=dt
		out=1.-smoothstep(.452,.712,death) if motion else 1.-smoothstep(.125,.46,death)
		circle.set_shader_parameter("presence",out)
	var scale_to=scale_factor*(1.+.036*focus)*(.925 if not dialog and not preparing else 1.)
	scale_to*=.70+.30*smoothstep(0.,.54,entrance)+.047*sin(PI*entrance)
	if hidden_by_drag:
		scale_to*=.55
	model.scale=Vector3.ONE*maxf(.0001,scale_to*out)
	strike=maxf(0.,strike-dt)
	if motion:
		if dialog:
			if still:
				motion.bind_pose()
			else:
				if motion.rest: motion.start("Idle",0.)
				motion.advance(demo_dt)
			sync_action()
		else:
			motion.board_tick(dt,travel>0.,preparing,reverse_camera,hurt,death>=0.,idle_offset)
		var blink_phase=fposmod(phase_time+idle_offset*.83,3.47+.145*(id%7))
		var k=0. if still or motion.clip not in ["Idle","Run"] else (1.-smoothstep(.04,.073,absf(blink_phase-.097)))
		k=maxf(k,motion.eye_close())
		var face=motion.expression()
		if dialog and preview_face>=0:
			k=1. if preview_face==5 else 0.
			face=Vector2(float(preview_face-1),1.) if preview_face in [1,2,3,4] else Vector2.ZERO
		paint.set_shader_parameter("expression",face)
		ribbons.update_pose()
		if shut!=k:
			shut=k
			paint.set_shader_parameter("shut",shut)
		return
	var progress=1.-strike/duration
	var hand=sin(PI*minf(progress*1.30,1.))
	var push=sin(PI*progress)
	var blow=sin(PI*minf(1.,maxf(0.,progress-.16)*1.36))
	var stride=sin(swing)*walking
	var bob=.024*wave+.096*absf(stride)
	var tilt=0.
	if flying:
		bob+=.094*lift+.057
	if not dialog:
		tilt=-.494 if preparing else (-.426 if reverse_camera else -.12)
		if hostiles:
			tilt=-.364 if preparing else -.145
	if still:
		bob=0.
		stride=0.
		lift=0.
		wave=0.
	body.position=rest+Vector3(.015*wave,bob+.145*push*float(casting)+.55*(1.-out),(.081 if casting else .235)*blow-.35*hurt)
	body.rotation=Vector3(.127*walking+.124*blow-.63*hurt-(1.-out)*.52, .038*wave-.32*hand, .033*stride+.017*lift-.056*push)
	head.rotation=Vector3(tilt+.021*lift-.062*push,.049*wave+.242*hand,.019*lift)
	if boot_l:
		boot_l.rotation.x=stride*.53
	if boot_r:
		boot_r.rotation.x=-stride*.53
	if cape:
		cape.rotation=Vector3(.033+.031*lift+.27*walking+.135*push,0.,.018*wave)
	if hair:
		hair.rotation=Vector3(.044+.032*wave+.15*walking+.093*hand,0.,.035*lift-.038*stride)
	if still and dialog:
		if hair:
			hair.rotation=Vector3.ZERO
		if cape:
			cape.rotation=Vector3.ZERO
	if id-C.TOTAL in [0,5,6]:
		var flap=sin(phase_time*9.7+idle_offset)*.286+.21*walking
		left.rotation=Vector3(0.,-.23*hand,flap+.423*hand)
		right.rotation=Vector3(0.,.23*hand,-flap-.423*hand)
	else:
		if left:
			left.rotation=Vector3(.035*wave+.284*stride-hand*(1.01 if casting else .441),-.096*push,.065*lift+.165*push)
		if right:
			right.rotation=Vector3(-.053*lift-.284*stride-hand*(.85 if casting else 1.02),.18*push,-.047*lift-.124*push)
		if prop:
			prop.rotation.x=.023*lift+.522*hand

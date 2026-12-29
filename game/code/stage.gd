extends SubViewport
## Both board and gallery are real 3D scenes. All picking uses the active camera projection.
const C=preload("res://code/codex.gd")
const F=preload("res://code/figure.gd")
const Puppet=preload("res://code/puppet.gd")
const Tile=preload("res://materials/tiles.gdshader")
const Board=preload("res://models/terrace.glb")
const B=preload("res://code/battle.gd")
const CELL_X=2.18
const CELL_Y=1.94
const BOARD_RECT=Rect2(0,-86,1600,900)
const COMBAT_RECT=Rect2(0,-67,1600,900)
const EMPTY=Vector2i(-1,-1)
const CENTER=Vector3(0,0,0)
const RENDER_SIZE=Vector2i(1600,900)
var camera:Camera3D
var world:Node3D
var frame:Node3D
var cache={}
var cells=[]
var jewels=[]
var people={}
var combatants=[]
const Follow=preload("res://code/follow.gd")
var feed:Follow
var watching:=-1
var index={}
var arrangement={}
var current_moon=[]
var sample
const Motion=preload("res://code/motion.gd")
const RATES=[1.,.5,.25,1.5]
var showcase=false
var elevated:=false
var show_fx=true
var action=2
var auto_list=true
var stopped=false
var rate_index=0
var show_time=0.
var gallery:=false
var battle:=false
var active:=false
var initial:=true
var time:=0.
var idle_time:=0.
var angle:=0.
var reversed=false
var yaw:=0.
var pitch:=38.
var look:=0.
var quality:=1
var sun:DirectionalLight3D
var hover_cell:=EMPTY
var chosen:=-1
var over:=-1000
var compatible:=false
var spotlight:=-1
var intro=0.
var ready_camera=false
var closeup=false
const MOODS=["日常","专注","咏唱","受击","欢庆","闭眼"]
const VIEWS=[0.,90.,180.,35.,-35.,-90.]
const PORTRAIT_TILTS=[0.,12.,-10.]
var mood:=0
var face_tilt:=0
var cycle_faces:=false
var face_elapsed:=0.

static func point(cell:Vector2i):
	return Vector3((cell.x-3)*CELL_X,0.,(cell.y-2.5)*CELL_Y)

static func slot_cell(i:int)->Vector2i:
	return Vector2i(i%7,i/7+3)

static func cell_slot(cell:Vector2i)->int:
	return cell.x+7*(cell.y-3) if cell.y>=3 and cell.y<6 and cell.x>=0 and cell.x<7 else -1

func lamp(at,col,energy,shadows=false):
	var l=DirectionalLight3D.new()
	l.light_color=Color(col)
	l.light_energy=energy
	l.shadow_enabled=shadows
	l.shadow_opacity=.52
	l.shadow_bias=.023
	l.shadow_normal_bias=.84
	l.directional_shadow_max_distance=56.0 if not gallery else 16.0
	l.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	l.light_angular_distance=0.0
	l.shadow_blur=1.4
	world.add_child(l)
	l.position=at
	l.look_at(Vector3.ZERO)
	return l

func build(exhibit:bool,resources:Dictionary,quality_setting:int):
	cache=resources
	gallery=exhibit
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	transparent_bg=true
	own_world_3d=true
	handle_input_locally=false
	size=Vector2i(860,1040) if gallery else RENDER_SIZE
	world=Node3D.new()
	add_child(world)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(0.,0.,0.,0.)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("f6f2ff")
	env.ambient_light_energy=.277
	var we=WorldEnvironment.new()
	we.environment=env
	world.add_child(we)
	sun=lamp(Vector3(-4,7,5),"fff4e6",.62,true)
	lamp(Vector3(4,1,4),"f6f1ff",.26)
	lamp(Vector3(2,3,-4),"ffecdc",.46)
	camera=Camera3D.new()
	world.add_child(camera)
	camera.current=true
	if gallery:
		camera.projection=Camera3D.PROJECTION_ORTHOGONAL
		set_closeup(false)
	else:
		camera.projection=Camera3D.PROJECTION_PERSPECTIVE
		camera.fov=rad_to_deg(2.0*atan(450./(40.*62.)))
		frame=Board.instantiate()
		world.add_child(frame)
		F.paint(frame,0.)
		for i in 4:
			jewels.append(frame.find_child("Lantern"+str(i),true,false))
		update_camera()
		var mesh=PlaneMesh.new()
		mesh.size=Vector2(CELL_X-.022,CELL_Y-.022)
		for row in 6:
			for col in 7:
				var plane=MeshInstance3D.new()
				plane.mesh=mesh
				plane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var shader=ShaderMaterial.new()
				shader.shader=Tile
				shader.set_shader_parameter("stone",Color(["484568","564f74","3c4b71","515f85"][(row+col)%2+2*int(row>=3)]))
				plane.material_override=shader
				world.add_child(plane)
				plane.position=point(Vector2i(col,row))
				cells.append(shader)
	set_quality(quality_setting)
	ready_camera=true

func set_quality(value):
	quality=value
	msaa_3d=([Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][quality] if not gallery else [Viewport.MSAA_2X,Viewport.MSAA_4X,Viewport.MSAA_4X][quality])
	sun.shadow_enabled=quality>0
	if not gallery:
		size=[Vector2i(1280,720),RENDER_SIZE,Vector2i(2080,1170)][value]
		for a in people.values():
			a.board_detail(value,feed!=null and a==feed.subject)

func activate(enabled:bool):
	if enabled==active:
		return
	active=enabled
	render_target_update_mode=SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED

func orient(reverse):
	reversed=reverse
	angle=PI if reverse else 0.
	pitch=39.75 if battle else 38.
	update_camera()

func update_camera():
	var x=deg_to_rad(pitch)
	var distance=41.82 if battle else 40.
	camera.position=distance*Vector3(sin(angle)*cos(x),sin(x),cos(angle)*cos(x))
	camera.look_at(CENTER)

func screen_rect():
	return COMBAT_RECT if battle else BOARD_RECT

func project(v:Vector3):
	var area=screen_rect()
	return camera.unproject_position(v)*area.size/Vector2(size)+area.position

func pick(mouse:Vector2)->Vector2i:
	if not active or not ready_camera:
		return EMPTY
	var area=screen_rect()
	var uv=(mouse-area.position)/area.size*Vector2(size)
	var p=Plane(Vector3.UP,0.).intersects_ray(camera.project_ray_origin(uv),camera.project_ray_normal(uv))
	if p==null:
		return EMPTY
	var cell=Vector2i(floori(p.x/CELL_X+3.5),floori(p.z/CELL_Y+3.))
	if cell.x>=0 and cell.x<7 and cell.y>=0 and cell.y<6:
		return cell
	return EMPTY

func actor_at(mouse:Vector2,include_body=true):
	var cell=pick(mouse)
	if include_body:
		var bottom=-100.
		var choice=-1000
		for actor in people.values():
			if not actor.visible or actor.death>=0.:
				continue
			var base=project(actor.position)
			var crest=project(actor.position+Vector3.UP*actor.height)
			var center=base.lerp(crest,.59)
			var normalized=(base.y-mouse.y)/maxf(1.,base.y-crest.y)
			if normalized<-.07 or normalized>1.03:
				continue
			var width=29.+10.*smoothstep(.17,.59,normalized)
			if actor.id>=C.TOTAL+6:
				width+=10.
			if absf(mouse.x-center.x)<width and base.y>bottom:
				bottom=base.y
				choice=actor.uid
		if choice!=-1000:
			return choice
	return arrangement.get(cell,-1000)

func create(id,rank,key):
	if not cache.has(id):
		cache[id]=load(C.modelfile(id))
	var node=Puppet.new()
	world.add_child(node)
	node.mount(cache[id],id,rank,key,gallery)
	node.board_detail(quality)
	return node

func select_face(index:int,cycle:=false):
	mood=posmod(index,MOODS.size())
	cycle_faces=cycle
	face_elapsed=0.
	if sample:
		sample.preview_face=mood if closeup else -1

func set_closeup(on):
	if on!=closeup:
		face_tilt=0
		cycle_faces=false
		mood=0
		face_elapsed=0.
	closeup=on
	camera.size=1.845 if on else (4.74 if showcase else 4.41)
	camera.position=Vector3(0,2.456 if on else (1.9 if showcase else 1.785),8)
	camera.rotation=Vector3.ZERO
	if on:
		camera.rotation.x=-deg_to_rad(PORTRAIT_TILTS[face_tilt])
		camera.position=Vector3(0.,2.456,0.)+camera.basis.z*8.
	if on or not showcase:
		elevated=false
	elif elevated:
		var phi=deg_to_rad(38.0)
		camera.size=4.55
		camera.rotation.x=-phi
		camera.position=Vector3(0.,1.91,0.)+camera.basis.z*8.0
	if sample:
		sample.preview_face=mood if on else -1
		sample.paint.set_shader_parameter("board_piece",1. if elevated else 0.)
		for part in ["Focus","Blade"]:
			var item=sample.model.find_child(part,true,false)
			if item:
				item.visible=not on

func begin_demo(index:int,chain:bool,blend=0.):
	action=index
	show_time=0.
	auto_list=chain
	stopped=false
	if sample:
		sample.show_action(index,blend)
		sample.freeze_demo=false
		sample.preview_rate=RATES[rate_index] if showcase else 1.

func seek_frame(fraction:float):
	stopped=true
	auto_list=false
	sample.freeze_demo=true
	var seconds=clampf(fraction,0.,1.)*sample.motion.duration
	sample.motion.scrub(seconds)
	show_time=seconds
	sample.animate(0.,false,false)

func display(id):
	if sample and sample.id==id:
		return
	if sample:
		sample.queue_free()
	sample=create(id,1,0)
	sample.place(Vector3.ZERO,-.28,true)
	set_closeup(closeup)
	look=-.28
	idle_time=0.

func turn(dx):
	look+=dx
	idle_time=0.

func watch(slot:int):
	if feed:
		if is_instance_valid(feed.subject): feed.subject.board_detail(quality)
		feed.attach(null)
	watching=-1
	if slot<0 or not battle or slot>=combatants.size():
		return
	var target=combatants[slot]
	if not target.motion or not target.visible:
		return
	if not feed:
		feed=Follow.new()
		add_child(feed)
		feed.setup(self)
	watching=slot
	target.board_detail(quality,true)
	feed.attach(target)

func follow_live():
	if watching<0: return
	if combatants[watching].visible:
		feed.frame()
		return
	watch(-1)
	# When the tracked unit has vanished, keep the inset on a living ally.
	for i in combatants.size():
		if combatants[i].motion and combatants[i].death<0.:
			watch(i)
			return

func clear():
	watch(-1)
	for actor in people.values():
		actor.queue_free()
	people.clear()
	index.clear()
	arrangement.clear()
	combatants.clear()
	initial=true
	battle=false
	if not gallery:
		orient(false)
		repaint(EMPTY,-1,-1000,false,-1,true)

func place(key,id,star,where,slot,seen):
	var fresh=not people.has(key)
	if fresh:
		people[key]=create(id,star,key)
	var actor=people[key]
	var direction=(.17 if where.x<3 else -.17 if where.x>3 else -.24)
	if id<C.TOTAL:
		direction+=.105*sin(actor.idle_offset)
	actor.place(point(where),direction,fresh or initial)
	actor.switch_rank(star)
	actor.death=-1
	actor.visible=true
	actor.hidden_by_drag=false
	seen[key]=true
	arrangement[where]=key
	index[key]=slot

func sync(s):
	if battle:
		clear()
	current_moon=s.moon.duplicate()
	var seen={}
	index.clear()
	arrangement.clear()
	for i in 21:
		var p=s.slots[i]
		if p:
			place(p.uid,p.id,p.star,slot_cell(i),i,seen)
	var wave=B.wave(s)
	for j in wave.size():
		var f=wave[j]
		place(-j-1,f.id,1,f.pos,-j-1,seen)
	for key in people.keys():
		if not seen.has(key):
			people[key].queue_free()
			people.erase(key)
	initial=false
	repaint(EMPTY,-1,-1000,false,-1,true)

func start_fight(s,sim):
	sync(s)
	battle=true
	combatants=[]
	for u in sim.units:
		var key=arrangement[u.pos]
		var actor=people[key]
		actor.position=point(u.pos)
		actor.speed=0.
		actor.aim=PI if u.side==0 else 0.
		actor.select(false)
		combatants.append(actor)
	repaint(EMPTY,-1,-1000,false,-1,true)

func repaint(cell,selected,hot,can_drop,highlight,force=false):
	if not force and hover_cell==cell and selected==chosen and hot==over and compatible==can_drop and spotlight==highlight:
		return
	hover_cell=cell
	chosen=selected
	over=hot
	compatible=can_drop
	spotlight=highlight
	for i in cells.size():
		var shader=cells[i]
		var place_id=i-21
		var row=i/7
		var same=(cell==Vector2i(i%7,row))
		shader.set_shader_parameter("moon",float(place_id in current_moon))
		shader.set_shader_parameter("focus",float(chosen>=0 and chosen==place_id))
		shader.set_shader_parameter("hover",float(same))
		shader.set_shader_parameter("legal",float(row>=3 and can_drop))
		shader.set_shader_parameter("prep",float(not battle))
		shader.set_shader_parameter("tone",Color("ffe191") if chosen==place_id and row>=3 else (Color("7cdfff") if row>=3 else Color("ff7583")))
	for key in people:
		var actor=people[key]
		var slot=index[key]
		var in_group=highlight>=0 and actor.id<C.TOTAL and highlight in C.kinds(actor.id)
		actor.select(in_group or (chosen>=0 and slot==chosen) or (hot!=-1000 and hot==slot))

func all_motions(sim):
	for ev in sim.events:
		var who=combatants[ev.who] if ev.who>=0 else null
		var to=combatants[ev.to] if ev.to>=0 else null
		match ev.kind:
			"move","jump":
				var u=sim.units[ev.who]
				arrangement.erase(u.previous)
				arrangement[u.pos]=who.uid
				if ev.kind=="jump":
					who.leap(point(u.pos),ev.value*B.DT)
				else:
					who.walk(point(u.pos),(u.arrive-sim.ticks)*B.DT)
			"attack","cast":
				who.look_to(to.position)
				who.attack(ev.kind=="cast",ev.value*B.DT)
			"hurt":
				to.hit()
			"fall":
				to.defeat()
				arrangement.erase(sim.units[ev.to].pos)

func tick(dt:float,still=false,spin=true):
	if not active:
		return
	time+=dt
	if gallery:
		if sample:
			idle_time+=dt
			if spin and idle_time>4.5:
				look+=dt*.325
			if closeup and cycle_faces:
				face_elapsed+=dt
				if face_elapsed>=(.46 if mood==5 else 1.4):
					select_face(mood+1,true)
			sample.aim=look
			sample.preview_rate=RATES[rate_index] if showcase else 1.
			sample.freeze_demo=stopped and showcase
			sample.ribbons.enabled=show_fx and showcase and not closeup
			if showcase and not still:
				sample.motion.clear_overrides()
			sample.animate(dt,false,still)
			if elevated and not still:
				# Match the upward gaze on the board. Only the neck receives this
				# extra rotation, leaving the authored grip and release timing alone.
				var m=sample.motion
				var tilt=-.45 if m.clip in ["Idle","Entry","Victory"] else -.288
				if m.clip=="Defeat": tilt=-.058
				m.skeleton.set_bone_pose_rotation(m.neck,m.head_base*Quaternion(Vector3.RIGHT,tilt))
			if showcase and not stopped and not still:
				show_time+=dt*sample.preview_rate
				var d=sample.motion.duration
				var end_time=d+(.44 if action==5 else .198)
				if action in [0,1]:
					end_time=(d if action==0 else d*2.)
				if show_time>=end_time and (auto_list or action not in [0,1]):
					var slot=Motion.CYCLE.find(action)
					var next=Motion.CYCLE[(slot+1)%Motion.CYCLE.size()] if auto_list else action
					begin_demo(next,auto_list,.105 if next!=action else .0)
		return
	for actor in people.values():
		actor.reverse_camera=battle and reversed
		actor.animate(dt,not battle,still)
	if battle: follow_live()
	for i in jewels.size():
		var n=jewels[i]
		n.rotation.y=time*(1.5 if i%2==0 else -1.5)
		n.position.y=.605+.065*sin(.9*i+time*2.04)
	for j in current_moon:
		cells[j+21].set_shader_parameter("clock_time",time)

extends "res://tools/studio.gd"
## Sixteen 3D actors seen at the same elevation, in a repeatable animation pose.
func take():
	DirAccess.make_dir_recursive_absolute(dest)
	root.msaa_3d = Viewport.MSAA_4X
	world=Node3D.new()
	root.add_child(world)
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("252a46")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("f7f4ff")
	env.ambient_light_energy=.338
	var we:=WorldEnvironment.new()
	we.environment=env
	world.add_child(we)
	light(Color("fff3de"),.709,Vector3(-4,7,5),false)
	light(Color("e0eaff"),.29,Vector3(4,1,4),false)
	light(Color("fff2dd"),.599,Vector3(2,3,-4),false)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=14.76
	world.add_child(camera)
	camera.current=true
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var args=OS.get_cmdline_user_args()
	if args.is_empty(): args=["board","back","pose","faces"]
	var witches=[]
	for i in 16:
		var a=preload("res://code/puppet.gd").new()
		world.add_child(a)
		a.mount(load("res://models/witch_%02d.glb"%i),i,1,0,true)
		a.freeze_demo=true
		witches.append(a)
	for name in args:
		var studying_face=name.begins_with("face")
		var theatre=name.begins_with("pose")
		var rear=name.begins_with("back")
		var pitch=0. if studying_face else .108 if theatre else deg_to_rad(37.)
		var height=2.421 if studying_face else 1.84 if theatre else 1.746
		var row=1.238 if studying_face else 4.7 if theatre else 4.249
		var col=row*float(root.size.x)/root.size.y
		camera.size=4.*row
		camera.rotation.x=-pitch
		camera.position=Vector3(0,height,0)+camera.basis.z*17.
		var id=0
		for a in witches:
			a.position=Vector3((id%4-1.5)*col,0,0)+camera.basis.y*(1.5-id/4)*row + camera.basis.z*(id/4)*4.
			for m in a.model.find_children("*","MeshInstance3D",true,false):
				if m.get_parent() is Skeleton3D:
					m.visible=not studying_face or m.name in ["Complexion","Head"]
			if studying_face:
				a.motion.bind_pose()
			else:
				var action=3 if theatre and id%2 else 2 if theatre else 0
				a.show_action(action,0.)
				a.paint.set_shader_parameter("board_piece",0. if theatre else 1.)
				a.motion.scrub((.56 if action==3 else .22) if theatre else .179+fmod(id*.716,2.851))
				if not theatre: a.motion.board_tick(0.,false,true,false,0.,false,0.)
			a.aim=0. if studying_face else (PI-.30) if rear else (.53 if theatre else .207 if id%2 else -.209)
			a.model.rotation.y=a.aim
			a.phase_time=0. if studying_face else a.motion.elapsed
			a.animate(0.,false,studying_face)
			id+=1
		for k in 4: await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		print("Study ",name,"   ",img.get_size(),"   ",img.save_png(dest+"study_"+name+".png"))
	quit()

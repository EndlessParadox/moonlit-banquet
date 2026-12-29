extends "res://tools/studio.gd"
## Studio QC. Top row 0 / 20 / 40 / 60 / 80%, second row from 65 degrees.
func take():
	DirAccess.make_dir_recursive_absolute(dest)
	root.msaa_3d = Viewport.MSAA_4X
	world = Node3D.new()
	root.add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("dce1ed")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("f7f4ff")
	env.ambient_light_energy = 0.33
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	light(Color("fff3de"),0.675,Vector3(-4,7,5),false)
	light(Color("e0eaff"),0.318,Vector3(4,1,4),false)
	light(Color("fff2dd"),0.57,Vector3(2,3,-4),false)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 8.96
	world.add_child(camera)
	camera.position = Vector3(0,1.88,9)
	camera.current = true
	var args = OS.get_cmdline_user_args()
	if args.is_empty():
		args = ["5-Cast","0-Attack","2-Attack"]
	var first=true
	for w in args:
		var parts=w.split("-")
		var id=int(parts[0])
		var clip=parts[1]
		var units=[]
		for k in 10:
			var model = load("res://models/witch_%02d.glb" % id).instantiate()
			world.add_child(model)
			preload("res://code/figure.gd").paint(model,.0075)
			var anim=model.find_child("AnimationPlayer",true,false) as AnimationPlayer
			var sk=model.find_child("*Skeleton*",true,false)
			if first:
				first=false
				model.print_tree_pretty()
				print("Clips ",anim.get_animation_list(),"   bones ",sk.get_bone_count())
			model.rotation_degrees.y = (0 if k<5 else 69) if parts.size()<3 else float(parts[2])+(0 if k<5 else 80)
			model.position=Vector3((k%5-2)*3.16,2.18 if k<5 else -2.23,0)
			anim.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			anim.play(clip)
			var phases=[0.,.217,.375,.53,.734]
			if clip=="Cast": phases=[0.,.238,18./42.,.589,.721]
			if clip=="Run": phases=[0.,.15,.35,.5,.75]
			if clip=="Defeat": phases=[0.,.15,.417,.65,1.]
			anim.seek(anim.current_animation_length*phases[k%5],true)
			units.append(model)
		for j in 3:
			await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		print(w," result ",img.save_png(dest+"test_"+w+".png"))
		for m in units:
			m.queue_free()
		await process_frame
	quit()

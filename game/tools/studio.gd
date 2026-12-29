extends SceneTree

var world:Node3D
var camera:Camera3D
var backdrop := Color("e9e6ed")
var dest := ProjectSettings.globalize_path("res://../previews/")

func _initialize():
	call_deferred("take")

func light(col,energy,at,shadow):
	var l = DirectionalLight3D.new()
	l.light_color = col
	l.light_energy = energy
	l.shadow_enabled = shadow
	l.shadow_bias = 0.03
	l.shadow_normal_bias = 0.85
	l.directional_shadow_max_distance = 20
	world.add_child(l)
	l.position = at
	l.look_at(Vector3.ZERO)
	return l

func take():
	DirAccess.make_dir_recursive_absolute(dest)
	root.msaa_3d = Viewport.MSAA_4X
	root.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	world = Node3D.new()
	root.add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = backdrop
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("f7f4ff")
	env.ambient_light_energy = 0.272
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	light(Color("fff3de"),0.68,Vector3(-4,7,5),true)
	light(Color("e0eaff"),0.306,Vector3(4,1,4),false)
	light(Color("fff2dd"),0.57,Vector3(2,3,-4),false)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 4.54
	world.add_child(camera)
	camera.position = Vector3(0,1.81,9)
	camera.current = true
	var args = OS.get_cmdline_user_args()
	if args.is_empty():
		args = ["5"]
	for w in args:
		var id = int(w)
		var units = []
		var index = 0
		for a in [0.0,90.0,180.0]:
			var model = load("res://models/witch_%02d.glb" % id).instantiate()
			world.add_child(model)
			preload("res://code/figure.gd").paint(model,.0075)
			model.rotation_degrees.y = a
			model.position.x = (index-1) * 2.55
			units.append(model)
			if index==0 and id==5:
				model.print_tree_pretty()
			index += 1
		for j in 4:
			await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		var file = dest+"studio_%02d.png"%id
		print(file,"  ",img.get_size()," result ",img.save_png(file))
		for m in units:
			m.queue_free()
		await process_frame
	quit()

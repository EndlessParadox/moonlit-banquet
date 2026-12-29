extends SceneTree

const C=preload("res://code/codex.gd")
const Plate=preload("res://tools/plates.gd")
const F=preload("res://code/figure.gd")
var dest := ProjectSettings.globalize_path("res://../archive/").simplify_path()+"/"
var rig:SubViewport
var sheet:SubViewport
var board:Node2D
var world:Node3D
var camera:Camera3D

func _initialize():
	call_deferred("produce")

func lamp(at,col,power):
	var l=DirectionalLight3D.new()
	l.light_color=Color(col)
	l.light_energy=power
	world.add_child(l)
	l.position=at
	l.look_at(Vector3.ZERO)

func setup():
	for folder in ["三视图","透明底","模型"]:
		DirAccess.make_dir_recursive_absolute(dest+folder)
	sheet=SubViewport.new()
	sheet.size=Vector2i(3000,1800)
	sheet.disable_3d=true
	sheet.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	rig=SubViewport.new()
	rig.transparent_bg=true
	rig.size=sheet.size
	rig.own_world_3d=true
	rig.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	rig.msaa_3d=Viewport.MSAA_4X
	sheet.add_child(rig)
	world=Node3D.new()
	rig.add_child(world)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(0,0,0,0)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("f6f2ff")
	env.ambient_light_energy=.273
	var we=WorldEnvironment.new()
	we.environment=env
	world.add_child(we)
	lamp(Vector3(-4,7,5),"fff4e6",.62)
	lamp(Vector3(4,1,4),"f6f1ff",.26)
	lamp(Vector3(2,3,-4),"ffecdc",.46)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	world.add_child(camera)
	camera.current=true
	board=Plate.new()
	board.models=rig.get_texture()
	sheet.add_child(board)

func model(i,x,y,scale_px,a):
	var m=load(C.modelfile(i)).instantiate()
	world.add_child(m)
	m.rotation_degrees.y=a
	m.position=Vector3((x-rig.size.x*.5)/scale_px,(rig.size.y*.5-y)/scale_px,0)
	F.paint(m,.0063)
	return m

func save_view(vp,path):
	var img=vp.get_texture().get_image()
	var err=img.save_png(path)
	assert(err==OK)
	print(path,"  ",img.get_size(),"  ",img.get_pixel(0,0))

func produce():
	setup()
	var args=OS.get_cmdline_user_args()
	var ids=[]
	for a in args:
		if a.is_valid_int():
			ids.append(int(a))
	if ids.is_empty():
		ids=range(C.TOTAL)
	camera.size=1800./336.
	camera.position=Vector3(0,0,10)
	for id in ids:
		var models=[]
		for j in 3:
			models.append(model(id,Plate.guide_x(id,j),1504,336.,j*90.0))
		board.index=id
		board.queue_redraw()
		for f in 4:
			await RenderingServer.frame_post_draw
		var name="%02d_%s"%[id+1,C.NAMES[id]]
		save_view(rig,dest+"透明底/"+name+".png")
		save_view(sheet,dest+"三视图/"+name+".png")
		var err=DirAccess.copy_absolute(ProjectSettings.globalize_path(C.modelfile(id)),dest+"模型/"+name+".glb")
		assert(err==OK)
		for unit in models:
			unit.queue_free()
		await process_frame
	if ids.size()==C.TOTAL or args.has("poster"):
		rig.size=Vector2i(3200,4800)
		sheet.size=rig.size
		camera.size=4800./156.
		for j in C.TOTAL:
			model(C.MEMBERS[j/5][j%5],360+(j%5)*620,868+(j/5)*749,156.,-12.0 if j%2==0 else 12.0)
		board.index=-1
		board.queue_redraw()
		for f in 6:
			await RenderingServer.frame_post_draw
		save_view(sheet,dest+"全员图鉴.png")
		var miniature=sheet.get_texture().get_image()
		miniature.resize(1120,1680,Image.INTERPOLATE_LANCZOS)
		miniature.save_png(ProjectSettings.globalize_path("res://../previews/roster30.png"))
	quit()

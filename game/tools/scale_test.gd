extends SceneTree
## A deterministic board test. Compares the same characters in the same poses
## with different distances for Godot's automatically imported shadow and mesh LODs.
const Stage=preload("res://code/stage.gd")
var board
var actors=[]
var folder=ProjectSettings.globalize_path("res://../previews/").simplify_path()+"/"
func _initialize():
	call_deferred("measure")
func set_detail(value):
	for a in actors:
		for part in a.model.find_children("*","MeshInstance3D",true,false):
			if not part.mesh or part==a.ribbons: continue
			part.lod_bias=2. if part.name in ["Head","Complexion"] else value
func pose(t):
	for i in actors.size():
		var a=actors[i]
		var m=a.motion
		m.scrub(fposmod(t+i*.525,3.2))
		a.animate(0.,true)
func measure():
	DirAccess.make_dir_recursive_absolute(folder)
	board=Stage.new()
	root.add_child(board)
	board.build(false,{},1)
	board.activate(true)
	var rect=TextureRect.new()
	root.add_child(rect)
	rect.size=board.size
	rect.texture=board.get_texture()
	for i in 16:
		var actor=board.create(i,1,i+16)
		actors.append(actor)
		var cell=Vector2i((i%4)*2, [0,2,3,5][i/4])
		actor.place(board.point(cell),.24 if i%2==0 else -.27,true)
		actor.entrance=1.
		actor.motion.start("Idle",0.)
	pose(.48)
	var previous:Image
	for settings in [["high",2.],["normal",1.],["eco",.52],["control",2.]]:
		set_detail(settings[1])
		pose(.48)
		for k in 8: await RenderingServer.frame_post_draw
		var count=board.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
		var pic=board.get_texture().get_image()
		var n=0
		var high=0
		if previous:
			for y in range(74,733,2):
				for x in range(268,1332,2):
					var a=pic.get_pixel(x,y)
					var b=previous.get_pixel(x,y)
					var dist=maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))
					if dist>.08: n+=1
					if dist>.3: high+=1
		else:
			previous=pic
		pic.save_png(folder+"geometry_"+("gl_" if RenderingServer.get_current_rendering_method()=="gl_compatibility" else "vk_")+settings[0]+".png")
		var begin=Time.get_ticks_usec()
		for k in 54:
			for a in actors: a.animate(.016,true)
			await RenderingServer.frame_post_draw
		print("Bias ",settings[1]," primitives ",count,"   elapsed ",snappedf((Time.get_ticks_usec()-begin)/54000.,.01)," ms.  Changed ",n," major ",high)
	quit()

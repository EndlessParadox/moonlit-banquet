extends "res://tools/archive.gd"
## Render the same angles, camera, lighting and scale before and after a geometry change.
const FRAME=Vector2i(4608,1120)
class Compare:
	extends "res://tools/plates.gd"
	var previous:Texture2D
	func _draw():
		var col=Color(ACCENTS[index/4])
		var stripe=Color("ded9db")
		draw_rect(Rect2(0,0,1600,1226),Color("faf7f1"))
		draw_rect(Rect2(0,0,1600,9),col)
		label_at(C.NAMES[index],34,77,59,INK,BRUSH)
		var x=49+61*C.NAMES[index].length()
		stroke(x,35,x,76,GOLD,1.5)
		label_at("脸型修订    /    同机位对照",x+23,65,26,INK,bold)
		label_at("魔女夜宴",1560,69,47,INK,BRUSH,2)
		stroke(34,102,1566,102,GOLD,1.4)
		for j in 3:
			var cx=361+480*j
			label_at(["正面    0°","斜侧    35°","侧面    90°"][j],cx,144,22,col,bold,1)
		for k in 2:
			var y=165+495*k
			var hue=col if k==1 else Color("736e7e")
			draw_rect(Rect2(32,y,78,480),hue)
			label_at("修",71,y+214,35,PAPER,BRUSH,1)
			label_at("前" if k==0 else "后",71,y+269,35,PAPER,BRUSH,1)
			for j in 3:
				var x0=128+480*j
				var area=Rect2(x0,y,468,480)
				draw_rect(area,Color("ebe7e6"))
				for off in [36.,389.,423.]:
					stroke(x0,y+off,x0+468,y+off,Color(GOLD,.24),1.)
				draw_texture_rect_region(previous if k==0 else models,area,Rect2(300+1536*j,80,936,960))
		label_at("正交投影    ·    等比显示    ·    同一组灯光",35,1194,21,DUST,normal)
		label_at("MOONLIT COVEN     /     FACE STUDY       %02d"%(index+1),1564,1194,19,col,roman,2)
func produce():
	setup()
	board.queue_free()
	board=Compare.new()
	sheet.add_child(board)
	rig.size=FRAME
	rig.msaa_3d=Viewport.MSAA_4X
	sheet.size=Vector2i(1600,1226)
	board.models=rig.get_texture()
	var args=OS.get_cmdline_user_args()
	var precapture=args.has("before")
	var ids=[]
	for arg in args:
		if arg.is_valid_int(): ids.append(int(arg))
	if ids.is_empty(): ids=range(16)
	var base=ProjectSettings.globalize_path("res://../build-tools/jaw/").simplify_path()+"/"
	var preview=ProjectSettings.globalize_path("res://../previews/").simplify_path()+"/"
	var originals=ProjectSettings.globalize_path("res://../source/art/jaw/").simplify_path()+"/"
	var folder=dest+"脸型对照/"
	for path in [base,preview,folder]:
		DirAccess.make_dir_recursive_absolute(path)
	camera.position=Vector3(0,0,9)
	camera.size=1120./743.
	for i in ids:
		var actors=[]
		for k in 3:
			var m=model(i,768.+1536*k,930.+2.*743.,743.,[0.,35.,90.][k])
			for node in m.find_children("*","MeshInstance3D",true,false):
				if node.name in ["Focus","Blade"]: node.visible=false
			actors.append(m)
		board.index=i
		var old=base+"before_%02d.png"%i
		if precapture:
			board.visible=false
		else:
			if not FileAccess.file_exists(old) or args.has("archived"): old=originals+"before_%02d.png"%i
			board.previous=ImageTexture.create_from_image(Image.load_from_file(old))
			board.queue_redraw()
		for t in 4: await RenderingServer.frame_post_draw
		if precapture: save_view(rig,old)
		else:
			var page=preview+"compare_%02d.png"%i
			save_view(sheet,page)
			var copy=DirAccess.copy_absolute(page,folder+"%02d_%s.png"%[i+1,C.NAMES[i]])
			assert(copy==OK)
		for m in actors: m.queue_free()
		await process_frame
	quit()

extends "res://tools/archive.gd"
## Orthographic face details, one independent capture per view so wide hats crop cleanly.
class Detail:
	extends "res://tools/plates.gd"
	var faces=[]
	var scale_px=1.
	func _draw():
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE*scale_px)
		draw_rect(Rect2(0,0,3000,1440),PAPER)
		var c=Color(ACCENTS[C.HOUSE[index]])
		draw_rect(Rect2(0,0,3000,14),c)
		draw_rect(Rect2(54,56,132,83),INK)
		label_at("%02d"%(index+1),120,119,57,PAPER,roman,1)
		label_at(C.NAMES[index],222,126,84,INK,BRUSH)
		var x=224+88*C.NAMES[index].length()
		stroke(x+36,65,x+36,134,GOLD,2)
		label_at(C.ALIAS[index]+"    /    "+C.LATIN[index].to_upper(),x+77,115,36,c,bold)
		flower(1500,98,42,GOLD)
		label_at("面部特写",2946,106,60,INK,BRUSH,2)
		label_at("P O R T R A I T    /    D E T A I L",2946,144,23,DUST,roman,2)
		for j in 3:
			var left=54+973*j
			var r=Rect2(left,186,946,968)
			draw_rect(r,c.lerp(PAPER,.89))
			draw_circle(Vector2(left+473,674),441,c.lerp(PAPER,.945))
			draw_arc(Vector2(left+473,674),456,0,TAU,144,Color(c,.157),1.67,true)
			if faces.size()>j:
				draw_texture_rect(faces[j],r,false)
			diamond(left+16,1227,16,c,1.39)
			label_at(["正面","斜侧","侧面"][j],left+62,1245,46,INK,bold)
			label_at(["FRONT    /    0°","THREE-QUARTER    /    35°","PROFILE    /    90°"][j],left+941,1245,34,c,roman,2)
			stroke(left,1299,left+946,1299,Color(GOLD,.8),2)
		label_at("魔女夜宴",54,1395,68,INK,BRUSH)
		stroke(376,1341,376,1399,GOLD,2)
		label_at("实机模型    /    等比正交投影    /    完整发饰见头部三视图",423,1382,34,DUST,normal)
		label_at("MOONLIT COVEN     /     1 H = 625 PX",2945,1383,32,DUST,roman,2)

func produce():
	setup()
	board.queue_free()
	board=Detail.new()
	sheet.add_child(board)
	rig.size=Vector2i(946,968)
	camera.size=968./625.
	camera.position=Vector3(0,2.466,10)
	var folder=dest+"面部特写/"
	var samples=ProjectSettings.globalize_path("res://../previews/").simplify_path()+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	DirAccess.make_dir_recursive_absolute(samples)
	var args=OS.get_cmdline_user_args()
	for id in C.TOTAL:
		if args and str(id) not in args: continue
		board.index=id
		board.faces.clear()
		var m=load(C.modelfile(id)).instantiate()
		world.add_child(m)
		F.paint(m,.0042)
		for part in ["Focus","Blade"]:
			var obj=m.find_child(part,true,false)
			if obj: obj.visible=false
		for yaw in [0.,35.,90.]:
			m.rotation_degrees.y=yaw
			for frame in 3: await RenderingServer.frame_post_draw
			board.faces.append(ImageTexture.create_from_image(rig.get_texture().get_image()))
		sheet.size=Vector2i(3000,1440)
		board.scale_px=1.
		board.queue_redraw()
		for frame in 3: await RenderingServer.frame_post_draw
		save_view(sheet,folder+"%02d_%s.png"%[id+1,C.NAMES[id]])
		sheet.size=Vector2i(1500,720)
		board.scale_px=.5
		board.queue_redraw()
		for frame in 3: await RenderingServer.frame_post_draw
		save_view(sheet,samples+"detail_%02d.png"%id)
		m.queue_free()
		await process_frame
	quit()

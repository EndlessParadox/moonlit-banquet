extends "res://tools/archive.gd"
## Orthographic identity index. Each photo is rendered from the corresponding playable GLB.
class Collection:
	extends "res://tools/plates.gd"
	var portraits=[]
	var px=1.
	var yaw=0.
	func _draw():
		draw_set_transform(Vector2.ZERO,0.,Vector2.ONE*px)
		draw_rect(Rect2(0,0,2728,3692),PAPER)
		draw_rect(Rect2(0,0,2728,168),INK)
		label_at("魔女夜宴",56,110,84,PAPER,BRUSH)
		stroke(441,43,441,120,GOLD,2)
		label_at("角色面部索引",485,89,40,PAPER,bold)
		label_at("M O O N L I T    C O V E N    /    P O R T R A I T S",487,129,22,Color("d4ae70"),roman)
		label_at("实机模型    /    "+("正面" if yaw==0. else "侧面" if yaw==90. else "斜侧"),2666,89,39,PAPER,bold,2)
		label_at("30  WITCHES     ·     ORTHOGRAPHIC     /     "+str(int(yaw))+"°",2666,129,22,Color("d4ae70"),roman,2)
		flower(1364,81,41)
		for j in portraits.size():
			var i=C.MEMBERS[j/5][j%5]
			var q=j/5
			var x=56+527*(j%5)
			var y=209+566*q
			var c=Color(ACCENTS[q])
			var r=Rect2(x,y,505,460)
			draw_rect(r,c.lerp(PAPER,.83))
			draw_circle(Vector2(x+252.5,y+228),201,c.lerp(PAPER,.91))
			draw_arc(Vector2(x+252.5,y+228),213,0.,TAU,96,Color(c,.19),2.0,true)
			draw_texture_rect_region(portraits[i],r,Rect2(0,28,640,583))
			draw_rect(Rect2(x,y+460,505,76),INK)
			draw_rect(Rect2(x,y+460,75,76),c)
			label_at("%02d"%(i+1),x+37,y+512,38,PAPER,roman,1)
			label_at(C.NAMES[i],x+96,y+517,50,PAPER,BRUSH)
			label_at(C.LATIN[i].to_upper(),x+486,y+509,25,Color("e2c28a"),roman,2)
		stroke(55,3616,2670,3616,GOLD,1.5)
		label_at("同一镜头与比例    /    发饰在画幅外的部分见头部三视图",58,3664,26,DUST,normal)
		label_at("灰烬    ·    辉月    ·    森语    ·    暮鸦    ·    潮汐    ·    星砂",2668,3664,26,DUST,normal,2)

func produce():
	setup()
	board.queue_free()
	board=Collection.new()
	sheet.add_child(board)
	rig.size=Vector2i(640,640)
	sheet.size=Vector2i(2728,3692)
	camera.size=1.58
	camera.position=Vector3(0,2.47,10)
	var destination=dest+"头像/"
	DirAccess.make_dir_recursive_absolute(destination)
	var previews=ProjectSettings.globalize_path("res://../previews/").simplify_path()+"/"
	DirAccess.make_dir_recursive_absolute(previews)
	for angle in [0.,90.,35.]:
		board.px=1.
		sheet.size=Vector2i(2728,3692)
		board.yaw=angle
		board.portraits.clear()
		for i in C.TOTAL:
			var m=load(C.modelfile(i)).instantiate()
			world.add_child(m)
			m.rotation_degrees.y=angle
			for part in ["Focus","Blade"]:
				var weapon=m.find_child(part,true,false)
				if weapon:
					weapon.visible=false
			F.paint(m,.0041)
			for frame in 3:
				await RenderingServer.frame_post_draw
			var image=rig.get_texture().get_image()
			board.portraits.append(ImageTexture.create_from_image(image))
			if angle==0.:
				var err=image.save_png(destination+"%02d_%s.png"%[i+1,C.NAMES[i]])
				assert(err==OK)
			m.queue_free()
			await process_frame
		board.queue_redraw()
		for j in 3:
			await RenderingServer.frame_post_draw
		save_view(sheet,dest+"面部索引_%02d.png"%int(angle))
		sheet.size=Vector2i(1364,1846)
		board.px=.5
		board.queue_redraw()
		for j in 3:
			await RenderingServer.frame_post_draw
		save_view(sheet,previews+"faces_%02d.png"%int(angle))
	quit()

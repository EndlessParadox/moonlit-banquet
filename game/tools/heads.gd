extends "res://tools/archive.gd"
## Orthographic portrait study. Fixed offsets are measured on the same mesh from the same camera.
class FacePlate:
	extends "res://tools/plates.gd"
	var unit=550.
	var chin=1172.
	var eye=2.335
	func _draw():
		var id=index
		var hue=Color(ACCENTS[C.HOUSE[id]])
		var center=1500.
		draw_rect(Rect2(0,0,3000,1800),Color("f9f6f0"))
		draw_rect(Rect2(0,0,3000,13),hue)
		draw_rect(Rect2(0,175,3000,1173),Color("efe9e6"))
		draw_rect(Rect2(0,1586,3000,214),Color("eae5dd"))
		draw_rect(Rect2(67,52,144,86),INK)
		label_at("%02d"%(id+1),139,117,59,PAPER,roman,1)
		label_at(C.NAMES[id],253,133,91,INK,BRUSH)
		var title_end=253+94*C.NAMES[id].length()
		stroke(title_end+31,67,title_end+31,135,GOLD,2)
		label_at(C.ALIAS[id]+"   /   "+C.LATIN[id].to_upper(),title_end+77,114,41,hue,bold)
		label_at("头部三视图",2925,106,58,INK,BRUSH,2)
		label_at("O R T H O G R A P H I C    /    H E A D",2922,143,22,DUST,roman,2)
		flower(center,97,42,hue)
		for j in 3:
			var cx=590+j*910
			draw_dashed_line(Vector2(cx,188),Vector2(cx,1348),Color(GOLD,.34),1.5,12)
			if j!=2:
				stroke(cx+455,224,cx+455,1312,Color(INK,.139),1.5)
		var marks=[[3.,"颅顶"],[2.624,"额际"],[eye,"眼线"],[2.223,"鼻尖"],[2.,"下颏"]]
		for mark in marks:
			var y=chin-(mark[0]-2.)*unit
			var c=Color(hue,.48) if mark[1] in ["眼线","下颏"] else Color(GOLD,.47)
			stroke(116,y,2868,y,c,1.7)
			diamond(119,y,5.,hue)
			label_at(mark[1],32,y+9,26,hue,normal)
			label_at("%.3f"%mark[0],2968,y+9,27,hue,roman,2)
		var area=Rect2(125,176,2750,1172)
		draw_texture_rect_region(models,area,area)
		stroke(73,1348,2927,1348,GOLD,1.5)
		for j in 3:
			var cx=590+j*910
			label_at(["正面","右向侧面","背面"][j],cx,1456,53,INK,bold,1)
			label_at(["FRONT    /    0°","PROFILE    /    90°","BACK    /    180°"][j],cx,1518,31,hue,roman,1)
		label_at("魔女夜宴",72,1715,77,INK,BRUSH)
		label_at("同一实机模型   ·   等比正交投影   ·   无透视",479,1687,33,INK,bold)
		label_at("靴底为零点，颅顶至下颏为一个头长。额际为发型定位参考线。",478,1745,28,DUST,normal)
		label_at("模型比例    1 H = %d px"%roundi(unit),2923,1693,37,INK,bold,2)
		label_at("MOONLIT COVEN    /    MODEL SHEET",2923,1744,28,DUST,roman,2)

func produce():
	setup()
	board.queue_free()
	board=FacePlate.new()
	board.models=rig.get_texture()
	sheet.add_child(board)
	DirAccess.make_dir_recursive_absolute(dest+"头部三视图")
	var ids=[]
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			ids.append(int(a))
	if ids.is_empty():
		ids=range(C.TOTAL)
	camera.position=Vector3(0,0,10)
	var eye_y=[666,668,660,668,659,667,669,668,660,664,662,674,663,672,668,673,660,667,674,672,668,668,668,664,669,663,659,660,673,662]
	for id in ids:
		var meshes=[]
		var extent=.57
		var peak=3.
		for j in 3:
			var m=load(C.modelfile(id)).instantiate()
			world.add_child(m)
			m.rotation_degrees.y=j*90.
			for name_key in ["Focus","Blade"]:
				var obj=m.find_child(name_key,true,false)
				if obj:
					obj.visible=false
			F.paint(m,.0048)
			meshes.append(m)
			for part in ["Head","Headdress","Complexion","Tresses"]:
				var node=m.find_child(part,true,false)
				if node is MeshInstance3D:
					var bounds=node.global_transform*node.get_aabb()
					extent=maxf(extent,maxf(absf(bounds.position.x),absf(bounds.end.x)))
					peak=maxf(peak,bounds.end.y)
		var factor=floorf(minf(433./extent,938./(peak-2.)))
		camera.size=1800./factor
		board.index=id
		board.unit=factor
		board.eye=3.-eye_y[id]*.001
		board.chin=roundf(1130.+(factor-420.)*.253)
		for j in 3:
			meshes[j].position=Vector3((j-1)*910./factor,(900.-board.chin)/factor-2.,0.)
		board.queue_redraw()
		for frame in 4:
			await RenderingServer.frame_post_draw
		var stem="%02d_%s"%[id+1,C.NAMES[id]]
		save_view(sheet,dest+"头部三视图/"+stem+".png")
		for unit in meshes:
			unit.queue_free()
		await process_frame
	quit()

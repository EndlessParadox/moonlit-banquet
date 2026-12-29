extends "res://tools/archive.gd"
## Six expression states from the actual character shader, in the same rest pose.
const Actor=preload("res://code/puppet.gd")
class Expressions:
	extends "res://tools/plates.gd"
	const Stage=preload("res://code/stage.gd")
	const BG=Color("12192e")
	const SOFT=Color("bfc8df")
	const LIGHT=Color("f9dfb4")
	const EN=["REST","FOCUS","CHANT","HURT","JOY","BLINK"]
	var poses=[]
	var ratio=1.
	func _draw():
		draw_set_transform(Vector2.ZERO,0.,Vector2.ONE*ratio)
		var accent=Color(C.HUES[C.HOUSE[index]])
		draw_rect(Rect2(0,0,2100,1680),BG)
		draw_rect(Rect2(0,0,2100,10),accent)
		label_at("%02d"%(index+1),48,110,66,accent,roman)
		stroke(164,54,164,113,GOLD,1.7)
		label_at(C.NAMES[index],201,113,76,LIGHT,BRUSH)
		var n=230+C.NAMES[index].length()*82
		label_at(C.ALIAS[index]+"    /    "+C.BONDS[C.HOUSE[index]],n,103,31,SOFT,normal)
		flower(1050,86,27,GOLD)
		label_at("面部表情",2050,88,57,PAPER,BRUSH,2)
		label_at("E X P R E S S I O N S     /     0 °",2050,126,21,SOFT,roman,2)
		for k in 6:
			var x=48+676*(k%3)
			var y=166+708*(k/3)
			var area=Rect2(x,y,652,612)
			var center=area.get_center()
			draw_rect(area,BG.lerp(accent,.14))
			draw_circle(center,296,BG.lerp(accent,.20))
			draw_arc(center,301,0.,TAU,160,Color(accent,.28),1.5,true)
			if poses.size()>k: draw_texture_rect(poses[k],area,false)
			draw_rect(area,Color(accent,.35),false,1.4)
			diamond(x+12,y+649,12,accent,1.4)
			label_at(Stage.MOODS[k],x+44,y+662,34,PAPER,bold)
			label_at(EN[k],x+647,y+661,29,accent,roman,2)
		stroke(48,1580,2052,1580,Color(GOLD,.60),1.4)
		label_at("魔女夜宴",47,1651,51,LIGHT,BRUSH)
		label_at("MOONLIT COVEN",311,1643,27,SOFT,roman)
		label_at("实机模型    /    正交投影    /    同一组灯光",2052,1645,27,SOFT,normal,2)
func produce():
	setup()
	board.queue_free()
	board=Expressions.new()
	sheet.add_child(board)
	rig.size=Vector2i(1304,1224)
	camera.size=612./463.
	camera.position=Vector3(0,2.454,10)
	var folder=dest+"面部表情/"
	var samples=ProjectSettings.globalize_path("res://../previews/").simplify_path()+"/"
	DirAccess.make_dir_recursive_absolute(folder)
	DirAccess.make_dir_recursive_absolute(samples)
	var args=OS.get_cmdline_user_args()
	for id in C.TOTAL:
		if args and str(id) not in args: continue
		board.index=id
		board.poses.clear()
		var actor=Actor.new()
		world.add_child(actor)
		actor.mount(load(C.modelfile(id)),id,1,0,true)
		for part in ["Focus","Blade"]:
			var obj=actor.model.find_child(part,true,false)
			if obj: obj.visible=false
		for k in 6:
			actor.preview_face=k
			actor.animate(0.,false,true)
			for frame in 3: await RenderingServer.frame_post_draw
			board.poses.append(ImageTexture.create_from_image(rig.get_texture().get_image()))
		for r in [1.,.5]:
			sheet.size=Vector2i(2100*r,1680*r)
			board.ratio=r
			board.queue_redraw()
			for frame in 3: await RenderingServer.frame_post_draw
			save_view(sheet,(folder+"%02d_%s.png"%[id+1,C.NAMES[id]]) if r==1. else samples+"moods_%02d.png"%id)
		actor.queue_free()
		await process_frame
	quit()

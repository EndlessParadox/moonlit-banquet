extends "res://tools/archive.gd"
## Turntable contact sheets. The orthographic camera and in-engine models match the model plates.
const W=1792
const H=768
const FRAMES_PER_SIDE=36
const FRAMES=FRAMES_PER_SIDE*4
const RATE=24
const SCALE=129.0
class Table:
	extends "res://tools/plates.gd"
	var facing=0.
	var school=0
	func _draw():
		var c=Color(ACCENTS[school])
		var trim=Color("ffdfa1")
		draw_rect(Rect2(0,0,1792,768),PAPER)
		draw_rect(Rect2(0,0,1792,85),INK)
		label_at("魔女夜宴",32,62,50,trim,BRUSH)
		stroke(258,24,258,63,GOLD,1.3)
		label_at(C.BONDS[school]+"   /   角色转台",281,52,23,PAPER,bold)
		flower(896,42,21,GOLD)
		label_at("O R T H O G R A P H I C",1450,49,15,trim,roman,2)
		for j in 5:
			var x=1486+j*40.5
			draw_circle(Vector2(x,43),3,trim if j==int((facing+45)/90.) else Color("635564"))
		stroke(1486,43,1648,43,Color(GOLD,.65),1.)
		diamond(1486+162*facing/360.,43,7,trim)
		label_at("%03d°"%roundi(facing),1759,53,26,trim,roman,2)
		for k in 5:
			var x=192+352*k
			var y=625
			var id=C.MEMBERS[school][k]
			draw_rect(Rect2(x-170,104,340,625),c.lerp(PAPER,.919))
			draw_rect(Rect2(x-170,104,340,3),c)
			draw_circle(Vector2(x,356),148,c.lerp(PAPER,.965))
			draw_arc(Vector2(x,356),154,0.,TAU,96,Color(c,.203),1.2,true)
			label_at("%02d"%(id+1),x-149,146,24,c,roman)
			diamond(x+142,135,5.5,c,1.29)
			draw_set_transform(Vector2(x,y),0,Vector2(1.,.137))
			draw_circle(Vector2.ZERO,124,c.lerp(PAPER,.844))
			draw_arc(Vector2.ZERO,128,0.,TAU,88,c.lerp(PAPER,.53),2.,true)
			draw_set_transform(Vector2.ZERO)
			label_at(C.NAMES[id],x,681,39,INK,BRUSH,1)
			label_at(C.ALIAS[id]+"    /    "+C.LATIN[id].to_upper(),x,712,16,c,normal,1)
		draw_texture(models,Vector2.ZERO)
		label_at("三头身    ·    等比正交投影    ·    同步旋转",29,755,15,DUST,normal)
		label_at("MOONLIT COVEN     /     CHARACTER ROTATION      %02d  /  06"%(school+1),1763,756,15,DUST,roman,2)

func u24(bytes,number):
	for j in 3:
		bytes.append((number>>(j*8))&255)
func write_chunk(handle,key,data):
	handle.store_buffer(key.to_ascii_buffer())
	handle.store_32(data.size())
	handle.store_buffer(data)
	if data.size()%2:
		handle.store_8(0)
func open_webp(file):
	var out=FileAccess.open(file,FileAccess.WRITE)
	assert(out)
	out.store_buffer("RIFF".to_ascii_buffer())
	out.store_32(0)
	out.store_buffer("WEBP".to_ascii_buffer())
	var data=PackedByteArray([2,0,0,0])
	u24(data,W-1)
	u24(data,H-1)
	write_chunk(out,"VP8X",data)
	write_chunk(out,"ANIM",PackedByteArray([255,255,255,255,0,0]))
	return out
func append_frame(out,img,duration):
	img.convert(Image.FORMAT_RGB8)
	var bytes=img.save_webp_to_buffer(true,.899)
	var kind=bytes.slice(12,16).get_string_from_ascii()
	assert(kind in ["VP8 ","VP8L"])
	var data=PackedByteArray([0,0,0,0,0,0])
	u24(data,W-1)
	u24(data,H-1)
	u24(data,duration)
	data.append(2)
	data.append_array(bytes.slice(12))
	write_chunk(out,"ANMF",data)
func finish_webp(out):
	var length=out.get_position()
	out.seek(4)
	out.store_32(length-8)
	out.close()
	print("Animation size: ",length)

func produce():
	setup()
	board.queue_free()
	board=Table.new()
	board.models=rig.get_texture()
	sheet.add_child(board)
	rig.size=Vector2i(W,H)
	sheet.size=rig.size
	camera.size=H/SCALE
	camera.position=Vector3(0,0,10)
	var folder=dest+"转台/"
	DirAccess.make_dir_recursive_absolute(folder)
	var sample=ProjectSettings.globalize_path("res://../previews/").simplify_path()+"/"
	DirAccess.make_dir_recursive_absolute(sample)
	var args=OS.get_cmdline_user_args()
	for school in 6:
		if args and str(school) not in args:
			continue
		var models=[]
		board.school=school
		for i in 5:
			var obj=model(C.MEMBERS[school][i],192+352*i,625,SCALE,0.)
			models.append(obj)
		var webp=open_webp(folder+C.BONDS[school]+".webp")
		var begin=Time.get_ticks_msec()
		for i in FRAMES:
			var u=float(i%FRAMES_PER_SIDE)/FRAMES_PER_SIDE
			var degrees=90.*(float(i/FRAMES_PER_SIDE)+smoothstep(0.,1.,u))
			for m in models:
				m.rotation_degrees.y=degrees
			board.facing=degrees
			board.queue_redraw()
			for k in (4 if not i else 2):
				await RenderingServer.frame_post_draw
			var frame=sheet.get_texture().get_image()
			if i in [0,15,36,72]:
				frame.save_png(sample+"turn_%d_%02d.png"%[school,i])
			var ms=roundi((i+1)*1000./RATE)-roundi(i*1000./RATE)
			if i%FRAMES_PER_SIDE==0:
				ms+=425 if i==0 else 195
			append_frame(webp,frame,ms)
		finish_webp(webp)
		print("Completed ",C.BONDS[school]," ",FRAMES," frames in ",Time.get_ticks_msec()-begin," ms")
		for m in models:
			m.queue_free()
		await process_frame
	quit()

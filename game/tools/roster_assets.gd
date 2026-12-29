extends "res://tools/archive.gd"
## Consistent bust and full-body card images use the same models, palettes and lighting as combat.
func produce():
	setup()
	board.queue_free()
	rig.size=Vector2i(512,640)
	camera.size=3.98
	camera.position=Vector3(0,1.88,10)
	var pages=[]
	for page in 4:
		pages.append(Image.create(2048,1280,false,Image.FORMAT_RGBA8))
	for i in C.TOTAL:
		var m=load(C.modelfile(i)).instantiate()
		world.add_child(m)
		m.rotation_degrees.y=13. if i%2==0 else -13.
		F.paint(m,.0097)
		for f in 3: await RenderingServer.frame_post_draw
		var img=rig.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		pages[i/8].blit_rect(img,Rect2i(0,0,512,640),Vector2i(512*(i%4),640*((i/4)%2)))
		m.queue_free()
		await process_frame
		if i>=16:
			var title="%02d_%s.png"%[i+1,C.NAMES[i]]
			# The two new gallery pages are orthographic model sheets and head studies.
			var study=Image.load_from_file(dest+"三视图/"+title)
			var head=Image.load_from_file(dest+"头部三视图/"+title)
			study.resize(1600,960,Image.INTERPOLATE_LANCZOS)
			head.resize(1800,1080,Image.INTERPOLATE_LANCZOS)
			assert(study.save_png("res://art/portraits/study_%02d.png"%i)==OK)
			assert(head.save_png("res://art/sculpts/sculpt_%02d.png"%i)==OK)
	for page in 4:
		var err=pages[page].save_png("res://art/units/squad_%d.png"%page)
		if err!=OK:
			quit(err)
			return
	print("30 rendered cards, 14 new character plates and 14 head studies")
	quit()

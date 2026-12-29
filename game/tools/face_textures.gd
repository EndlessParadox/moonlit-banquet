extends SceneTree
# Rasterize the project's own vector materials for the color layer of its glTF meshes.
func _initialize():
	var base=ProjectSettings.globalize_path("res://../source/facial/").simplify_path()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/eyes/"))
	DirAccess.make_dir_recursive_absolute(base.path_join("textures"))
	var first=16 if OS.get_cmdline_user_args().has("new") else 0
	for id in range(first,30):
		var file=base.path_join("face_%02d.svg"%id)
		if not FileAccess.file_exists(file):
			continue
		var img=Image.new()
		var err=img.load_svg_from_string(FileAccess.get_file_as_string(file),1.)
		if err!=OK:
			printerr("Unable to load face ",id," ",err)
			quit(1)
			return
		err=img.save_png(base.path_join("textures/face_%02d.png"%id))
		if err!=OK:
			quit(1)
			return
		err=img.load_svg_from_string(FileAccess.get_file_as_string(base.path_join("lid_%02d.svg"%id)))
		if err!=OK or img.save_png("res://art/eyes/lid_%02d.png"%id)!=OK:
			printerr("Unable to rasterize eyelid ",id)
			quit(1)
			return
		var atlas=Image.create(1600,1080,false,Image.FORMAT_RGBA8)
		for q in 4:
			var src=FileAccess.get_file_as_string(base.path_join("pose_%02d_%d.svg"%[id,q+1]))
			err=img.load_svg_from_string(src)
			if err!=OK or img.get_size()!=Vector2i(800,540):
				printerr("Expression size ",id," ",q)
				quit(1)
				return
			img.convert(Image.FORMAT_RGBA8)
			atlas.blit_rect(img,Rect2i(0,0,800,540),Vector2i(800*(q%2),540*(q/2)))
		if atlas.save_png("res://art/eyes/pose_%02d.png"%id)!=OK:
			quit(1)
			return
		print("face ",id," + eyelids + four expressions exported")
	quit()

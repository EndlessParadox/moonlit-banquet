extends SceneTree
## Offline reference layout for checking silhouettes against the first plate.
func _initialize():
	call_deferred("take")
func take():
	var sheet=SubViewport.new()
	sheet.size=Vector2i(1584,1704)
	sheet.disable_3d=true
	sheet.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	for i in 16:
		var pad=TextureRect.new()
		var t=AtlasTexture.new()
		t.atlas=load("res://art/sculpts/sculpt_%02d.png"%i)
		t.region=Rect2(0,t.atlas.get_height()*.384,t.atlas.get_width()*.357,t.atlas.get_height()*.616)
		pad.texture=t
		pad.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		pad.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pad.position=Vector2((i%4)*396,(i/4)*426)
		pad.size=Vector2(396,426)
		sheet.add_child(pad)
	for i in 5: await RenderingServer.frame_post_draw
	var path=ProjectSettings.globalize_path("res://../previews/comparison_reference.png")
	print(sheet.get_texture().get_image().save_png(path))
	quit()

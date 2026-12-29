extends SceneTree
class Menu:
	extends "res://code/menu.gd"
	func _draw():
		zones.clear()
		if nav=="title":
			title_screen()
		else:
			choose_screen()
		if modal=="gallery":
			gallery()
		elif modal=="settings":
			settings_panel()
var ui
func _initialize():
	call_deferred("show")
func show():
	ui=Menu.new()
	root.add_child(ui)
	ui.size=Vector2(1600,900)
	ui.begin_session(true)
	await shot("title")
	ui.choose()
	await shot("choose")
	ui.view_book(5)
	await shot("gallery")
	ui.change_sample(0)
	await shot("leona")
	ui.dispatch("art",1)
	await shot("book")
	ui.do_modal("settings")
	await shot("options")
	quit()
func shot(filename):
	for i in 10:
		ui.update_play(.075)
		ui.queue_redraw()
		await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	print(filename," saved ",img.save_png(ProjectSettings.globalize_path("res://../previews/"+filename+".png").simplify_path()))

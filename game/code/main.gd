extends "res://code/hud.gd"
var test_runner
var last_shape=Input.CURSOR_ARROW

func _ready():
	var flags=OS.get_cmdline_user_args()
	var qa=flags.has("--check-ui") or flags.has("--verify-build") or flags.has("--test-campaign")
	begin_session(qa)
	Engine.max_fps=120 if qa else 60
	get_window().min_size=Vector2i(960,540)
	if (flags.has("--actions") or flags.has("--faces")) and not qa:
		view_book(5)
		if flags.has("--faces"): dispatch("portrait_tab")
	if qa:
		test_runner=load("res://code/verification.gd").new()
		add_child(test_runner)
		test_runner.call_deferred("start",self,flags)
	queue_redraw()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		issue_quit()
	elif what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not qa_mode:
		if fighting and not sim.done and modal=="":
			paused=true
		cancel_drag()

func _process(dt):
	update_play(dt)
	queue_redraw()

func _input(event):
	if not is_node_ready():
		return
	if event is InputEventMouseMotion:
		point_to(event.position)
	elif event is InputEventMouseButton:
		if event.pressed:
			press_at(event.position,event.button_index)
		else:
			release_at(event.position,event.button_index)
	elif event is InputEventKey and event.pressed and not event.echo and not (event.ctrl_pressed or event.alt_pressed or event.meta_pressed):
		key_pressed(event.keycode)

func _draw():
	zones.clear()
	hovered={}
	input_block=modal!=""
	match nav:
		"title": title_screen()
		"choose": choose_screen()
		"game": game_screen()
	if modal!="":
		input_block=false
		zones.clear()
		hovered={}
		draw_modal()
	draw_feedback()
	display_tip()
	var pointer=Input.CURSOR_ARROW
	if spin_drag or is_drag:
		pointer=Input.CURSOR_DRAG
	elif (hovered.get("enabled",false) and hovered.get("key","") not in ["","relic_info","bond"]) or hover_id>=0:
		pointer=Input.CURSOR_POINTING_HAND
	if last_shape!=pointer:
		last_shape=pointer
		Input.set_default_cursor_shape(pointer)

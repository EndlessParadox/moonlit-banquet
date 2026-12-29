extends "res://code/canvas.gd"
## The session owns state transitions, profile persistence, fixed-step playback and input routing.
const Stage=preload("res://code/stage.gd")
const Run=preload("res://code/run.gd")
const Builds=preload("res://code/loadouts.gd")
const B=preload("res://code/battle.gd")
const Storage=preload("res://code/storage.gd")
const Foley=preload("res://code/foley.gd")
const ART_RECT=Rect2(385,202,1088,534)
const CATALOG_RECT=Rect2(442,202,497,530)
const BENCH_X=292
const BENCH_GAP=129
const CARD_X=259
const CARD_PITCH=263
const CARD_W=249
const CARD_Y=735
const CARD_H=149
const DARKEN=Color("080b20b9")
const ZONE=Rect2(250,54,1100,590)
var run=Run.new()
var s={}
var sim
var board:Stage
var exhibit:Stage
var models={}
var studies={}
var sound:Foley
var store
var cfg={}
var selected=-1
var enemy=-1
var hover_slot=NONE
var hover_cell=Stage.EMPTY
var enemy_list=[]
var sample_unit=5
const Motion=preload("res://code/motion.gd")
const TRACK_LEFT=1000.
const TRACK_WIDTH=487.
var gallery_mode=0
var auto_spin=false
var spin_drag=false
var fixed_angle=-1
var pair=0
var level=1
var preparing=false
var fighting=false
var paused=false
var mirror_combat=false
var marker_boxes=[]
var finished_in=0.
var bank=0.
var fx=[]
var notice=""
var notice_left=0.
var notice_icon="spark"
var notice_tint=GOLD
var saved_at=-10.
var save_ok=true
var help_tab=0
var hover_id=NONE
var hover_kind=-1
var pending_action=""
var want_exit=false
var origin=Vector2.ZERO
var drag_index=-1
var drag_card=-1
var shake=0.
var benefit=-1
var benefit_timer=0.
var has_profile=false
var qa_mode=false
var qa_headless=false
var previous_volume=65
var events_log=[]
var metric="damage"
var detail_stats=false
var jump_key=[]
var jump_plan={}
var confirm_heading=""
var confirm_body=""
var prior_modal=""
var gear_slot=-1
var craft_page=0
var craft_item=E.PARTS
var workshop_order=[]
var workshop_note=""
var workshop_error=false

func begin_session(test=false):
	qa_mode=test
	qa_headless=DisplayServer.get_name()=="headless"
	initialize_canvas()
	store=Storage.new(test)
	cfg=store.data.settings
	if cfg.fullscreen and not qa_mode and not qa_headless:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	sound=Foley.new()
	add_child(sound)
	sound.prepare(cfg.volume)
	board=Stage.new()
	add_child(board)
	board.build(false,models,cfg.quality)
	exhibit=Stage.new()
	add_child(exhibit)
	exhibit.build(true,models,cfg.quality)
	has_profile=store.has_run()
	if has_profile:
		level=store.data.run.difficulty
		pair=store.data.run.start
	if store.read_only:
		toast("目录不可写，本次游戏无法保存","warn",5.)
	elif store.restored_backup:
		toast("主存档异常，已恢复上一次的备份","save",4.)
	elif store.fallback:
		toast("游戏目录不可写，存档已放到用户目录","save",4.)
	get_tree().auto_accept_quit=false

func save():
	if s.is_empty():
		return
	save_ok=store.save_run(run)
	has_profile=store.has_run()
	if save_ok:
		saved_at=tm
	else:
		saved_at=-10.
		toast("进度仅保留在内存中，请检查存储空间","warn",4.)

func preference(key,value):
	cfg[key]=value
	if key=="volume":
		sound.volume=value
	elif key=="fullscreen" and not qa_mode and not qa_headless:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if value else DisplayServer.WINDOW_MODE_WINDOWED)
	elif key=="quality":
		board.set_quality(value)
		exhibit.set_quality(value)
	if not store.write():
		toast("设置仅在本次游戏有效","warn")

func toast(message,symbol="spark",duration=2.15):
	if message=="":
		return
	notice=message
	notice_icon=symbol if symbol!="warn" else "info"
	notice_tint=ROSE if symbol=="warn" else (MINT if symbol=="check" else GOLD)
	notice_left=duration

func cancel_drag():
	for actor in board.people.values():
		actor.hidden_by_drag=false
	is_drag=false
	drag_index=-1
	drag_card=-1
	mouse_key=""
	mouse_arg=-1
	spin_drag=false

func reset_pointer():
	cancel_drag()
	hover_slot=NONE
	hover_cell=Stage.EMPTY
	hover_id=NONE
	hover_kind=-1
	hovered={}
	zones.clear()
	tip_text=""
	tip_id=""
	input_block=false
	tooltip_age=0.

func reset_focus():
	selected=-1
	enemy=-1
	benefit=-1
	benefit_timer=0.
	notice_left=0.
	board.repaint(Stage.EMPTY,-1,NONE,false,-1,true)
	reset_pointer()

func do_modal(next):
	reset_pointer()
	if modal=="gallery":
		exhibit.activate(false)
	modal=next
	if modal=="gallery":
		if gallery_mode==0:
			exhibit.activate(true)
			mount_sample()
		else:
			current_art()
	refresh_views()

func current_art():
	var index=sample_unit+gallery_mode*C.TOTAL
	if not studies.has(index):
		if studies.size()>=4:
			studies.erase(studies.keys()[0])
		studies[index]=load(("res://art/portraits/study_%02d.png" if gallery_mode==1 else "res://art/sculpts/sculpt_%02d.png")%sample_unit)
	return studies[index]

func change_sample(id):
	sample_unit=posmod(id,C.TOTAL)
	if gallery_mode==0:
		mount_sample()
	else:
		current_art()

func mount_sample():
	exhibit.display(sample_unit)
	exhibit.set_closeup(exhibit.closeup)
	if not exhibit.closeup:
		exhibit.begin_demo(exhibit.action if exhibit.showcase else 0,exhibit.auto_list)
	set_view_angle(fixed_angle)

func action_index(index,chain=false):
	gallery_mode=0
	exhibit.showcase=true
	exhibit.set_closeup(false)
	exhibit.begin_demo(index,chain,.076)

func seek_demo(x):
	if exhibit.closeup or exhibit.sample.motion.rest:
		action_index(exhibit.action)
	exhibit.seek_frame((x-TRACK_LEFT)/TRACK_WIDTH)

func set_view_angle(slot):
	fixed_angle=slot
	if slot>=0:
		exhibit.look=deg_to_rad(Stage.VIEWS[slot])
		exhibit.idle_time=0.
		auto_spin=false
		if not exhibit.showcase or exhibit.closeup:
			exhibit.sample.strike=0.
		exhibit.sample.model.rotation.y=exhibit.look

func view_book(id=-1):
	exhibit.elevated=false
	exhibit.set_closeup(false)
	exhibit.look=.38
	fixed_angle=-1
	exhibit.showcase=true
	exhibit.action=2
	exhibit.auto_list=true
	exhibit.rate_index=0
	if id>=0:
		sample_unit=id
	gallery_mode=0
	auto_spin=false
	do_modal("gallery")
	exhibit.look=.49
	exhibit.sample.model.rotation.y=exhibit.look

func refresh_views():
	var visible_board=nav=="game"
	board.activate(visible_board)
	if board.feed: board.feed.wake(visible_board and fighting and modal=="")
	preparing=visible_board and not fighting and s.phase=="prep"
	if visible_board and modal!="":
		board.render_target_update_mode=SubViewport.UPDATE_ONCE
	elif visible_board:
		board.render_target_update_mode=SubViewport.UPDATE_ALWAYS

func abandon():
	reset_focus()
	nav="title"
	paused=false
	fighting=false
	sim=null
	board.clear()
	fx.clear()
	do_modal("")
	has_profile=store.has_run()

func ask_confirm(what,heading,text):
	pending_action=what
	prior_modal=modal
	confirm_heading=heading
	confirm_body=text
	do_modal("confirm")

func choose():
	nav="choose"
	do_modal("")

func enter_play(resume=false,seed_value=0):
	run=Run.new()
	if resume:
		if not has_profile or not run.restore(store.data.run):
			toast("没有可恢复的存档","warn")
			return
	else:
		run.start(level,pair,seed_value)
	s=run.s
	pair=s.start
	level=s.difficulty
	nav="game"
	paused=false
	fighting=false
	bank=0.
	sim=null
	fx.clear()
	events_log.clear()
	board.clear()
	refresh_round()
	do_modal("")
	if not resume:
		save()
	elif s.phase=="prep":
		toast("已回到第 %d 层"%s.stage,"save")

func refresh_round():
	reset_focus()
	metric="damage"
	detail_stats=false
	paused=false
	shake=0.
	sim=null
	bank=0.
	fx.clear()
	events_log.clear()
	fighting=false
	enemy_list=B.wave(s)
	board.sync(s)
	refresh_views()

func begin_battle():
	if not preparing or fighting or modal!="":
		return
	if run.count_board()<1:
		toast("请先将至少一位魔女放到场上","warn")
		sound.play("warn")
		return
	save()
	reset_focus()
	sim=B.new(s)
	board.start_fight(s,sim)
	board.orient(mirror_combat)
	paused=false
	fighting=true
	preparing=false
	metric="damage"
	detail_stats=false
	bank=0.
	finished_in=0.
	fx.clear()
	events_log.clear()
	sound.play("begin")
	refresh_views()

func finish_battle():
	if not fighting or not sim.done:
		return
	fighting=false
	board.watch(-1)
	run.resolve(sim.report())
	save()
	sound.play("win" if sim.won else "lose")
	reset_pointer()
	shake=0.
	refresh_views()

func after_round():
	if s.phase!="result":
		return
	if run.advance():
		if s.phase=="prep":
			refresh_round()
		else:
			reset_pointer()
		save()

func relic_pick(id):
	if s.phase!="reward":
		return
	if run.take(id):
		refresh_round()
		save()
		toast(run.message,C.RELICS[id][1])
		sound.play("merge")

func economy(success,sample,mode=""):
	if not success:
		toast(run.message,"warn")
		sound.play("warn")
		return
	var e=run.event
	var rank=e.get("rank",0)
	if e.has("slot"):
		selected=e.slot
		enemy=-1
		if rank:
			benefit=e.id
			benefit_timer=.87
			if rank>1:
				sample="merge"
	elif e.has("sold"):
		selected=-1
	if mode=="fill":
		selected=-1
	if mode in ["swap","sell","buy","fill"]:
		board.sync(s)
	if rank>1 and e.slot<21:
		add_fx("merge",board.project(Stage.point(Stage.slot_cell(e.slot))),GOLD,.85,Vector2.ZERO,str(rank))
	if run.message:
		toast(run.message,"star" if rank>1 else "check")
	else:
		notice_left=0.
	sound.play(sample)
	save()
	reset_pointer()

func in_prep():
	return preparing and modal==""

func toggle_pause():
	if fighting and modal=="" and not sim.done:
		paused=not paused
		sound.play("tap")

func close_overlay():
	if modal=="confirm":
		do_modal(prior_modal)
	elif modal!="":
		do_modal("")
	elif nav=="choose":
		abandon()
	elif nav=="title":
		ask_confirm("quit","离开夜宴","要退出游戏吗？已保存的旅程可以随时继续。")
	elif is_drag:
		cancel_drag()
	elif selected!=-1 or enemy!=-1:
		reset_focus()
	elif fighting:
		toggle_pause()
	else:
		do_modal("settings")

func confirm_now():
	var item=pending_action
	pending_action=""
	do_modal("")
	match item:
		"quit": issue_quit()
		"restart": enter_play()
		"home": abandon()
		"choose": choose()

func speed_change():
	preference("speed",cfg.speed%3+1)
	sound.play("slide")

func toggle_sound():
	if cfg.volume>0:
		previous_volume=cfg.volume
		preference("volume",0)
	else:
		preference("volume",previous_volume if previous_volume>0 else 65)
		sound.play("coin")

func issue_quit(code=0):
	if want_exit:
		return
	want_exit=true
	set_process_input(false)
	set_process(false)
	sound.release_players()
	# The audio mixer retires voices in wall time, even in fixed-FPS replays.
	var drain_until=Time.get_ticks_msec()+360
	while Time.get_ticks_msec()<drain_until:
		await get_tree().process_frame
	get_tree().quit(code)

func add_fx(type_id,from,tint,life,to=Vector2.ZERO,text="",scale_factor=1.):
	if fx.size()>150:
		fx.pop_front()
	fx.append({"type":type_id,"a":from,"b":to,"c":tint,"age":0.,"life":life,"text":text,"scale":scale_factor})

func gear_owner():
	return run.owner_at(gear_slot)

func select_recipe(item:int):
	var position=workshop_order.find(item)
	if position<0: return
	craft_page=position/7
	craft_item=item
	workshop_note=""

func sort_plans():
	var p=gear_owner()
	if not p: return
	workshop_order=range(E.PARTS,E.COUNT)
	workshop_order.sort_custom(func(a,b):
		var a_rank=Builds.recipe_score(p,s.bag,a)
		var b_rank=Builds.recipe_score(p,s.bag,b)
		return a_rank>b_rank or (a_rank==b_rank and a<b))
	craft_page=0
	craft_item=workshop_order.front()
	var best=Builds.next_pick(p,s.bag)
	if best>=0 and (s.bag[best]>0 or E.can_make(s.bag,best) or not E.can_make(s.bag,craft_item)):
		craft_item=best
		craft_page=workshop_order.find(best)/7

func open_workshop():
	if not in_prep(): return
	gear_slot=selected
	if not gear_owner():
		for j in Run.SIZE:
			if s.slots[j]:
				gear_slot=j
				break
	if not gear_owner(): return
	workshop_note=""
	notice_left=0.
	sort_plans()
	do_modal("workshop")

func handle_gear(success):
	workshop_error=not success
	workshop_note=run.message
	if success:
		save()
		sort_plans()
		reset_pointer()
	sound.play("merge" if success else "warn")

func dispatch(key,arg=-1):
	if key=="":
		return
	match key:
		"workshop":
			open_workshop()
		"gear_owner","suggest_owner":
			if modal!="workshop" or not run.owner_at(arg): return
			var keep=craft_item
			gear_slot=arg
			workshop_note=""
			sort_plans()
			if key=="suggest_owner": select_recipe(keep)
		"equip","equip_stock","unequip","forge","forge_wear","plan","recommend","recipe_page":
			if modal!="workshop" or s.phase!="prep": return
			match key:
				"equip","equip_stock": handle_gear(run.equip(gear_slot,arg))
				"unequip": handle_gear(run.unequip(gear_slot,arg))
				"forge": handle_gear(run.forge(arg))
				"forge_wear": handle_gear(run.forge(arg,gear_slot))
				"plan","recommend": select_recipe(arg)
				"recipe_page":
					craft_page=posmod(craft_page+arg,3)
					craft_item=workshop_order[craft_page*7]
					workshop_note=""
			return
		"exit":
			ask_confirm("quit","离开夜宴","要退出游戏吗？" if save_ok else "进度尚未写入磁盘。仍然退出游戏吗？")
		"accept":
			confirm_now()
		"back":
			close_overlay()
		"home":
			if fighting:
				ask_confirm("home","返回主菜单","当前战斗将中止，继续旅程时会回到本层备战。")
			else:
				abandon()
		"choose":
			choose()
		"continue":
			enter_play(true)
		"pair":
			pair=arg
		"difficulty":
			level=arg
		"start":
			if has_profile:
				ask_confirm("restart","开启新的旅程","现有第 %d 层的进度会被替换。历史通关和最高分将保留。"%store.data.run.stage)
			else:
				enter_play()
		"gallery":
			view_book(arg)
		"unit":
			change_sample(arg)
		"cycle":
			change_sample(sample_unit+arg)
		"portrait_tab":
			gallery_mode=0
			exhibit.set_closeup(true)
			do_modal("gallery")
			set_view_angle(0)
		"face_mood":
			exhibit.select_face(arg)
		"face_loop":
			exhibit.select_face(exhibit.mood,not exhibit.cycle_faces)
		"face_tilt":
			exhibit.face_tilt=arg
			exhibit.set_closeup(true)
		"art":
			exhibit.set_closeup(false)
			gallery_mode=arg
			if arg==0:
				exhibit.showcase=false
			do_modal("gallery")
		"action_tab":
			gallery_mode=0
			exhibit.showcase=true
			exhibit.set_closeup(false)
			if fixed_angle<0:
				exhibit.look=.48
			do_modal("gallery")
		"show_action":
			action_index(arg)
			if arg==3: sound.play("cast")
		"all_actions":
			if exhibit.closeup:
				action_index(exhibit.action,true)
			else:
				exhibit.auto_list=not exhibit.auto_list
				exhibit.stopped=false
				exhibit.show_time=exhibit.sample.motion.elapsed
		"demo_elevate":
			if exhibit.closeup:
				action_index(exhibit.action)
			exhibit.elevated=not exhibit.elevated
			exhibit.set_closeup(false)
		"demo_fx":
			exhibit.show_fx=not exhibit.show_fx
		"demo_rate":
			exhibit.rate_index=posmod(exhibit.rate_index+1,Stage.RATES.size())
		"demo_stop":
			if exhibit.closeup:
				action_index(exhibit.action)
			else:
				exhibit.stopped=not exhibit.stopped
		"demo_frame":
			if exhibit.closeup: action_index(exhibit.action)
			var state=exhibit.sample.motion
			var at=roundf(state.elapsed*Motion.FPS)+arg
			exhibit.seek_frame(at/(Motion.FPS*state.duration))
		"angle","face_angle":
			set_view_angle(arg)
		"zoom":
			exhibit.set_closeup(not exhibit.closeup)
			if exhibit.closeup:
				set_view_angle(0)
			elif exhibit.showcase:
				exhibit.begin_demo(exhibit.action,exhibit.auto_list)
		"play_pose":
			action_index(3)
			sound.play("cast")
		"spin":
			auto_spin=not auto_spin
			if auto_spin:
				fixed_angle=-1
				exhibit.idle_time=5.
		"guide":
			help_tab=maxi(0,arg)
			do_modal("guide")
		"help_tab":
			help_tab=arg
		"settings":
			do_modal("settings")
		"volume":
			preference("volume",clampi(cfg.volume+arg,0,100))
			sound.play("coin")
		"mute":
			toggle_sound()
		"option":
			preference(arg,not cfg[arg])
		"quality":
			preference("quality",arg)
		"speed":
			speed_change()
		"camera":
			if fighting and modal=="":
				mirror_combat=not mirror_combat
				board.orient(mirror_combat)
				fx.clear()
				shake=0.
		"pause":
			toggle_pause()
		"battle":
			begin_battle()
		"advance":
			after_round()
		"relic":
			relic_pick(arg)
		"follow_live":
			if fighting and not sim.done:
				if arg==-1:
					for u in sim.allies:
						if u.hp>0:
							arg=u.idx
							break
				if arg>=0: board.watch(arg)
		"close_log":
			board.watch(-1)
		"lens_zoom":
			if board.watching>=0:
				board.feed.portrait=not board.feed.portrait
				board.feed.frame()
		"breakdown":
			detail_stats=not detail_stats
		"stats":
			metric=arg
		"select_enemy":
			enemy=-1 if enemy==arg else arg
			selected=-1
		"blank":
			selected=-1
			enemy=-1
		"slot":
			if in_prep():
				if selected==arg:
					selected=-1
				elif selected>=0 and s.slots[selected]:
					economy(run.swap(selected,arg),"place","swap")
					selected=-1
				elif s.slots[arg]:
					selected=arg
				else:
					selected=-1
				enemy=-1
		"card":
			if in_prep():
				economy(run.recruit(arg),"coin","buy")
				if run.event.get("rank",0)<2:
					selected=-1
		"sell":
			if in_prep() and arg>=0 and s.slots[arg]:
				economy(run.sell(arg),"coin","sell")
		"roll":
			if in_prep():
				economy(run.reroll(),"slide")
		"xp":
			if in_prep():
				economy(run.buy_xp(),"xp")
		"lock":
			if in_prep():
				economy(run.toggle_lock(),"lock")
		"fill":
			if in_prep():
				economy(run.autofill(),"place","fill")
		_:
			return
	if key not in ["pause","battle","roll","card","sell","xp","lock","fill","relic","volume","speed","mute"]:
		sound.play("tap")

func key_pressed(key):
	if key==KEY_F11:
		dispatch("option","fullscreen")
		return
	if key==KEY_ESCAPE:
		close_overlay()
		return
	if key==KEY_M:
		dispatch("mute")
		return
	if modal=="gallery":
		if key in [KEY_LEFT,KEY_A]:
			dispatch("cycle",-1)
		elif key in [KEY_RIGHT,KEY_D]:
			dispatch("cycle",1)
		elif key==KEY_TAB:
			dispatch("art",(gallery_mode+1)%3)
		elif key in [KEY_1,KEY_2,KEY_3] and gallery_mode==0:
			dispatch("angle",key-KEY_1)
		elif key==KEY_Z:
			dispatch("zoom" if gallery_mode==0 else "portrait_tab")
		elif key==KEY_SPACE and gallery_mode==0:
			dispatch("play_pose")
		elif key==KEY_X:
			dispatch("action_tab")
		elif gallery_mode==0 and exhibit.closeup:
			if key==KEY_P: dispatch("face_loop")
			if key==KEY_COMMA: exhibit.select_face(exhibit.mood-1)
			if key==KEY_PERIOD: exhibit.select_face(exhibit.mood+1)
			if key==KEY_Q: dispatch("angle",4)
			if key==KEY_E: dispatch("angle",3)
		elif gallery_mode==0 and exhibit.showcase:
			if key==KEY_B: dispatch("demo_elevate")
			if key==KEY_P: dispatch("demo_stop")
			if key==KEY_COMMA: dispatch("demo_frame",-1)
			if key==KEY_PERIOD: dispatch("demo_frame",1)
			if key==KEY_R: dispatch("demo_rate")
		return
	if modal!="":
		if modal=="guide" and key in [KEY_RIGHT,KEY_LEFT]:
			dispatch("help_tab",posmod(help_tab+(1 if key==KEY_RIGHT else -1),5))
		if modal=="workshop":
			if key==KEY_B: close_overlay()
			elif key in [KEY_1,KEY_2,KEY_3] and gear_owner():
				dispatch("recommend",Builds.picks(gear_owner().id)[key-KEY_1])
			elif key in [KEY_LEFT,KEY_RIGHT]: dispatch("recipe_page",-1 if key==KEY_LEFT else 1)
		return
	if key==KEY_F1:
		dispatch("guide")
		return
	if key==KEY_G:
		dispatch("gallery",s.slots[selected].id if selected>=0 and s.slots[selected] else -1)
		return
	if nav=="title" and key in [KEY_ENTER,KEY_SPACE]:
		dispatch("continue" if has_profile else "choose")
		return
	if nav=="choose":
		if key>=KEY_1 and key<=KEY_6:
			dispatch("pair",key-KEY_1)
		if key==KEY_ENTER:
			dispatch("start")
		return
	if nav!="game" or is_drag:
		return
	if key==KEY_SPACE or key==KEY_ENTER:
		if fighting:
			toggle_pause()
		elif preparing:
			begin_battle()
		elif s.phase=="result":
			after_round()
		return
	if key==KEY_C and fighting:
		dispatch("close_log" if board.watching>=0 else "follow_live")
		return
	if key==KEY_V and fighting:
		dispatch("camera")
		return
	if key==KEY_TAB and (fighting or preparing):
		speed_change()
		return
	if not in_prep():
		return
	match key:
		KEY_B: dispatch("workshop")
		KEY_D: dispatch("roll")
		KEY_F: dispatch("xp")
		KEY_L: dispatch("lock")
		KEY_A: dispatch("fill")
		KEY_E:
			var point=action_at(cursor)
			var slot=point.get("arg",-1) if point.get("key")=="slot" else -1
			if slot<0 or not s.slots[slot]:
				slot=selected
			if slot>=0:
				dispatch("sell",slot)
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5:
			dispatch("card",key-KEY_1)

func action_at(p,dragging=false):
	var action=hit(p)
	if not action.is_empty():
		return action
	if not in_prep() or not ZONE.has_point(p):
		return {}
	var cell=board.pick(p)
	var slot=Stage.cell_slot(cell)
	if not dragging:
		var id=board.actor_at(p,selected<0 or slot>=0 and s.slots[slot]!=null)
		if id!=NONE:
			slot=board.index.get(id,-1)
			if id<0:
				return {"key":"select_enemy","arg":-id-1,"tip":"","enabled":true}
	if slot>=0:
		return {"key":"slot","arg":slot,"tip":"","enabled":true}
	return {"key":"blank","arg":-1,"tip":"","enabled":true}

func point_to(p):
	var dx=p.x-cursor.x
	cursor=p
	if mouse_key=="motion_track" and modal=="gallery":
		seek_demo(p.x)
	if spin_drag:
		if absf(dx)>.01:
			fixed_angle=-1
			exhibit.turn(dx*.014)
			auto_spin=false
	if in_prep() and mouse_key in ["slot","card"] and p.distance_to(origin)>7.:
		if mouse_key=="slot" and s.slots[mouse_arg]:
			drag_index=mouse_arg
			if mouse_arg<21:
				board.people[s.slots[mouse_arg].uid].hidden_by_drag=true
			is_drag=true
		if mouse_key=="card" and s.shop[mouse_arg]>=0:
			drag_card=mouse_arg
			is_drag=true

func press_at(point,button):
	point_to(point)
	var z=action_at(cursor)
	var key=z.get("key","")
	var arg=z.get("arg",-1)
	if button==MOUSE_BUTTON_RIGHT:
		if is_drag:
			cancel_drag()
			return
		if modal!="":
			close_overlay()
			return
		if in_prep() and key=="card" and s.shop[arg]>=0:
			view_book(s.shop[arg])
		elif in_prep() and key=="slot" and s.slots[arg]:
			selected=arg
			enemy=-1
		elif in_prep():
			reset_focus()
		return
	if button in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if modal=="gallery":
			dispatch("cycle",-1 if button==MOUSE_BUTTON_WHEEL_UP else 1)
		elif modal=="workshop":
			dispatch("recipe_page",-1 if button==MOUSE_BUTTON_WHEEL_UP else 1)
		return
	if button!=MOUSE_BUTTON_LEFT or not z.get("enabled",false):
		return
	origin=cursor
	mouse_key=key
	mouse_arg=arg
	if key=="motion_track":
		seek_demo(cursor.x)
	if key=="drag_model":
		spin_drag=true

func release_at(point,button):
	if button!=MOUSE_BUTTON_LEFT:
		return
	point_to(point)
	var z=action_at(cursor,is_drag)
	var key=z.get("key","")
	var arg=z.get("arg",-1)
	var hit_key=mouse_key
	var hit_arg=mouse_arg
	var moved=is_drag
	var source=drag_index
	var card=drag_card
	cancel_drag()
	if moved and in_prep():
		if key=="slot":
			if source>=0:
				economy(run.swap(source,arg),"place","swap")
			elif card>=0:
				economy(run.recruit(card,arg),"coin","buy")
			selected=-1
			enemy=-1
		elif key=="sell_drop" and source>=0:
			dispatch("sell",source)
		else:
			toast("已取消拖动","back",.85)
		return
	if not z.get("enabled",false) or hit_key=="" or hit_key!=key or arg!=hit_arg:
		return
	dispatch(hit_key,hit_arg)

func predicted_jump()->Dictionary:
	# Project the first simulation tick on a copy, including other divers' tile reservations.
	# The normal formation and shop handlers also handle drag swaps, purchases and upgrades.
	var source=drag_index if is_drag else selected
	var slot=hover_slot if is_drag else selected
	var card=drag_card if is_drag else -1
	if slot<0 or slot>=Run.FIELD: return {}
	var id=s.shop[card] if card>=0 else (s.slots[source].id if run.owner_at(source) else -1)
	if id not in C.ASSASSINS: return {}
	var key=[s.stage,source,slot,card,id,s.level,s.gold]
	for unit in s.slots:
		key.append(unit.id*4+unit.star if unit else -1)
	if key==jump_key: return jump_plan
	jump_key=key
	jump_plan={}
	var preview=Run.new()
	preview.s=s.duplicate(true)
	if card>=0:
		if not preview.recruit(card,slot): return {}
		slot=preview.event.slot
	elif source!=slot and not preview.swap(source,slot):
		return {}
	if slot>=Run.FIELD: return {}
	var trial=B.new(preview.s,false)
	trial.step()
	for u in trial.allies:
		if u.slot==slot and u.leaps:
			jump_plan={"from":u.previous,"land":u.pos,"target":trial.units[u.last_target].pos,"slot":u.slot}
			break
	return jump_plan

func inspect():
	hover_cell=Stage.EMPTY
	hover_slot=NONE
	hover_id=NONE
	hover_kind=-1
	if not in_prep():
		return
	var z=action_at(cursor,is_drag)
	var action=z.get("key","")
	var arg=z.get("arg",-1)
	if action in ["slot","select_enemy","blank"] and ZONE.has_point(cursor):
		hover_cell=board.pick(cursor)
	if action=="slot":
		hover_slot=arg
		if arg<21 and not is_drag:
			hover_cell=Stage.slot_cell(arg)
		if s.slots[arg]:
			hover_id=s.slots[arg].id
	elif action=="card":
		hover_id=s.shop[arg]
	elif action=="select_enemy":
		hover_id=enemy_list[arg].id
		hover_slot=-arg-1
	elif action=="bond":
		hover_kind=arg
	var hot=hover_slot
	if hot==NONE and enemy>=0:
		hot=-enemy-1
	board.repaint(hover_cell,selected,hot,is_drag or selected>=0,hover_kind)

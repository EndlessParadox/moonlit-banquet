extends Node
## Driven only by the explicit verification flags. No real profile is read or written.
var ui
var failures=[]
var at="ui"
var output=""
var frames=0
var count=0
var stage=""
var started=0
var run_seed=31825
var watchdog=0.
var suite=""
var full=false
func _process(dt):
	watchdog+=dt
	if watchdog>145.:
		printerr("QA watchdog ",stage)
		get_tree().quit(6)
func check(value,message):
	count+=1
	if not value:
		failures.append(message)
		printerr("FAIL ",message," (",stage,")")
func settle(n=2):
	for i in n:
		await RenderingServer.frame_post_draw
func move(pos):
	var motion=InputEventMouseMotion.new()
	motion.position=pos
	get_viewport().push_input(motion,true)
func click(pos,button=MOUSE_BUTTON_LEFT):
	move(pos)
	for value in [true,false]:
		var event=InputEventMouseButton.new()
		event.position=pos
		event.button_index=button
		event.pressed=value
		get_viewport().push_input(event,true)
	await settle()
func press(key):
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=key
	get_viewport().push_input(event,true)
	await settle()
func button(key,arg=null):
	stage="button "+key+" "+str(arg)
	for zone in ui.zones:
		if zone.key==key and (arg==null or zone.arg==arg) and zone.enabled:
			await click(zone.r.get_center())
			return
	check(false,"button not available "+key+" "+str(arg))
	await settle()

func photo(name_id,keep=false):
	stage="snapshot "+name_id
	if not keep:
		move(Vector2(-10,-10))
	await settle(4)
	var pic=get_viewport().get_texture().get_image()
	check(pic!=null,"image "+name_id)
	if pic:
		var dest=output.path_join(at+"_"+name_id+".png")
		check(pic.save_png(dest)==OK,"save "+name_id)
		print("frame ",name_id," ",pic.get_size())

func start(root,flags):
	ui=root
	full=flags.has("--test-campaign") or flags.has("--verify-build")
	started=Time.get_ticks_msec()
	output=ProjectSettings.globalize_path("res://../previews/").simplify_path() if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().get_base_dir().path_join("previews")
	at="release" if not OS.has_feature("editor") else "game"
	if flags.has("--low"):
		at="small"
		ui.preference("quality",0)
	if flags.has("--high"):
		at="high"
		ui.preference("quality",2)
	DirAccess.make_dir_recursive_absolute(output)
	await settle(5)
	check(ui.store.volatile_only,"isolated profile")
	for unit in C.TOTAL:
		var line_count=ui.lines_for(C.EFFECT[unit],14,183).size()
		check(line_count<=3,"skill fits detail panel "+str(unit))
	check(not "3\n0%" in "\n".join(ui.lines_for("近战 30% 攻击",14,48)),"whole percentages")
	await photo("title")
	await button("gallery")
	await photo("gallery")
	if full:
		await check_motion_lab()
		await quality_book()
	await button("zoom")
	check(ui.exhibit.closeup and ui.fixed_angle==0,"inspect portrait")
	await photo("face")
	if full: await check_portrait()
	await button("angle",1)
	await photo("profile")
	await press(KEY_3)
	check(is_equal_approx(absf(ui.exhibit.sample.model.rotation.y),PI),"back pose")
	await press(KEY_Z)
	await button("art",2)
	await photo("modelref")
	await button("art",1)
	await photo("concept")
	await button("back")
	await button("guide")
	await photo("guide")
	await button("help_tab",2)
	await photo("bonds")
	await button("help_tab",4)
	await photo("equipment_guide")
	await press(KEY_ESCAPE)
	await button("choose")
	await photo("choose")
	await button("pair",5)
	check(ui.pair==5,"stardust selectable")
	await button("pair",4)
	check(ui.pair==4,"tide selectable")
	await button("pair",0)
	await button("difficulty",1)
	await button("start")
	check(ui.in_prep() and ui.s.stage==1,"new run")
	ui.enter_play(false,run_seed)
	ui.board.tick(.39)
	ui.update_play(2.15)
	await photo("prep")
	await button("card",2)
	ui.board.tick(.4)
	await photo("recruit")
	await press(KEY_SPACE)
	check(ui.fighting,"start combat")
	ui.update_play(.17)
	for i in 13:
		ui.update_play(.153)
	await photo("battle")
	await press(KEY_SPACE)
	if ui.fighting:
		check(ui.paused,"pause")
		await photo("pause")
		await check_live_view()
		await press(KEY_SPACE)
	for i in 340:
		if not ui.fighting:
			break
		ui.update_play(.168)
	check(ui.s.phase=="result","outcome")
	check(ui.board.watching==-1,"close view after battle")
	await photo("round")
	await button("breakdown")
	check(ui.detail_stats and ui.s.last.table[0].has("criticals"),"combat trigger table")
	await photo("triggers")
	await button("advance")
	check(ui.s.stage==2 and ui.in_prep(),"second wave")
	await photo("second")
	await expansion_flow()
	if full:
		await test_controls()
		if failures.is_empty():
			await test_campaign(true)
		if failures.is_empty():
			await test_campaign(false)
	report()
const Stage=preload("res://code/stage.gd")
const C=preload("res://code/codex.gd")
const R=preload("res://code/run.gd")
func get_button(key,arg=null):
	for zone in ui.zones:
		if zone.key==key and (arg==null or zone.arg==arg) and zone.enabled:
			return zone.r.get_center()
	check(false,"missing region "+key+" "+str(arg))
	return Vector2(-20,-20)

func drag(from,to):
	move(from)
	var event=InputEventMouseButton.new()
	event.position=from
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	get_viewport().push_input(event,true)
	move(from.lerp(to,.41))
	await settle()
	move(to)
	await settle()
	check(ui.is_drag or ui.spin_drag,"drag held")
	event=InputEventMouseButton.new()
	event.position=to
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=false
	get_viewport().push_input(event,true)
	await settle(3)

func sample_live_cast():
	var v=ui.board
	for frame in 120:
		if not ui.fighting or ui.sim.done: break
		ui.update_play(.044)
		for u in ui.sim.allies:
			var actor=v.combatants[u.idx]
			var m=actor.motion
			if m.clip=="Cast" and m.elapsed>=.204 and m.elapsed<.461 and u.hp>0:
				var was=ui.sim.ticks
				ui.dispatch("follow_live",u.idx)
				check(v.watching==u.idx and v.feed.subject==actor,"real-time view follows active caster")
				check(ui.sim.ticks==was,"select camera without advancing simulation")
				await photo("live_cast")
				await button("lens_zoom")
				await photo("live_release")
				await button("lens_zoom")
				await button("close_log")
				return
	check(false,"expected an ally to cast")

func check_live_view():
	stage="watching directly in battle"
	var v=ui.board
	var tick=ui.sim.ticks
	check(v.watching==-1,"log by default")
	await press(KEY_C)
	check(v.watching>=0 and v.feed!=null,"C follows first ally")
	if v.watching<0: return
	var actor=v.combatants[v.watching]
	check(actor==v.feed.subject and actor.head.get_layer_mask_value(19),"same actor on both cameras")
	check(is_equal_approx(actor.body.lod_bias,2.),"full body detail on watched witch")
	check(v.feed.find_world_3d()==v.find_world_3d(),"shared camera world")
	var saved=actor.motion.elapsed
	var other=ui.sim.allies[1].idx
	await button("follow_live",other)
	check(v.watching==other and not actor.head.get_layer_mask_value(19),"follow another ally by portrait")
	check(is_equal_approx(actor.head.lod_bias,2.) and is_equal_approx(actor.body.lod_bias,[.52,1.,2.][v.quality]),"restore board costume detail and keep head detail")
	check(is_equal_approx(saved,actor.motion.elapsed) and ui.sim.ticks==tick,"pause locks both cameras")
	await photo("live_face")
	await button("lens_zoom")
	check(not v.feed.portrait,"live full-body frame")
	await photo("live_pose")
	await button("lens_zoom")
	await press(KEY_C)
	check(v.watching==-1 and v.feed.subject==null,"C closes the live view")
	await button("follow_live",-1)
	check(v.watching>=0,"open live view by button")
	await button("close_log")
	check(v.watching==-1,"restore log")
	await button("follow_live",other)

func check_portrait():
	var v=ui.exhibit
	for k in 6:
		await button("face_mood",k)
		check(v.mood==k and v.sample.motion.rest and not v.sample.prop.visible,"posed face "+str(k))
		var mood=v.sample.paint.get_shader_parameter("expression")
		check(mood.is_equal_approx(Vector2(k-1,1.) if k>0 and k<5 else Vector2.ZERO),"face atlas "+str(k))
		check(is_equal_approx(v.sample.shut,1. if k==5 else 0.),"closed eyelids "+str(k))
	await press(KEY_COMMA)
	await press(KEY_E)
	check(v.mood==4 and ui.fixed_angle==3 and is_equal_approx(v.look,deg_to_rad(35.)),"portrait 35 degrees")
	await button("unit",14)
	check(v.sample.preview_face==4 and not v.sample.prop.visible,"face retained on next witch")
	await photo("nyx_wink")
	await button("face_angle",4)
	await button("face_tilt",1)
	check(is_equal_approx(v.camera.rotation_degrees.x,-12.) and v.look<0.,"portrait pitch")
	await button("face_mood",2)
	await photo("sing")
	await press(KEY_P)
	check(v.cycle_faces,"cycle moods")
	v.tick(1.48,true,false)
	await settle()
	check(v.mood==3,"next mood")
	await button("face_loop")
	check(not v.cycle_faces,"stop cycling")
	await button("action_tab")
	check(v.sample.prop.visible and v.sample.preview_face==-1 and not v.sample.motion.rest,"return after portrait")
	await button("art",2)
	await button("portrait_tab")
	await button("unit",5)
	check(ui.fixed_angle==0 and v.mood==0 and v.face_tilt==0 and v.closeup,"return directly from reference")

func check_motion_lab():
	stage="animation player"
	var v=ui.exhibit
	check(v.showcase and v.auto_list and not v.stopped,"automatic exhibition")
	await button("demo_stop")
	var held=v.sample.motion.elapsed
	await settle(5)
	check(v.stopped and is_equal_approx(held,v.sample.motion.elapsed),"freeze clock")
	await button("show_action",3)
	await button("motion_track")
	var state=v.sample.motion
	check(v.stopped and not v.auto_list and is_equal_approx(state.elapsed,.7),"seek middle of Cast")
	await button("demo_frame",1)
	check(is_equal_approx(state.elapsed,22./30.),"next pose")
	await press(KEY_COMMA)
	check(is_equal_approx(state.elapsed,.7),"previous pose")
	await click(Vector2(1000.+487.*18./42.,685))
	var before=state.skeleton.get_bone_global_pose(state.skeleton.find_bone("Grip_L"))
	await drag(Vector2(573,405),Vector2(608,405))
	var after=state.skeleton.get_bone_global_pose(state.skeleton.find_bone("Grip_L"))
	check(before.is_equal_approx(after) and v.stopped,"orbit frozen pose")
	await button("angle",0)
	await photo("moon_cast")
	var saved_pose=state.skeleton.get_bone_global_pose(state.skeleton.find_bone("Grip_L"))
	await button("demo_elevate")
	check(v.elevated and is_equal_approx(v.camera.rotation_degrees.x,-38.),"board angle")
	await photo("elevated")
	check(v.stopped and saved_pose.is_equal_approx(state.skeleton.get_bone_global_pose(state.skeleton.find_bone("Grip_L"))),"board angle preserves pose")
	await press(KEY_B)
	check(not v.elevated and is_zero_approx(v.camera.rotation.x),"return to eye level")
	check(v.sample.ribbons.visible,"visible magic")
	await button("demo_fx")
	check(not v.sample.ribbons.visible,"effects off")
	await button("demo_fx")
	for rate in [1,2,3,0]:
		await button("demo_rate")
		check(v.rate_index==rate,"animation speed "+str(rate))
	await press(KEY_P)
	check(not v.stopped,"resume timeline")
	await button("all_actions")
	check(v.auto_list,"automatic sequence")
	v.tick(2.0)
	check(v.action==6,"automatic cast to victory")
	await button("show_action",1)
	v.tick(.76)
	check(v.action==1 and v.sample.motion.elapsed<.51,"run loop")
	await button("unit",0)
	await button("show_action",2)
	await button("angle",1)
	await click(Vector2(1000.+487.*.412,685))
	await photo("sword")
	check(v.sample.ribbons.visible and v.sample.ribbons.mesh.get_surface_count()==1,"sword trail")
	var mesh=v.sample.ribbons.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	check(mesh.size()>65,"sweep vertices")
	var blade=v.sample.ribbons.joint("Grip_R")
	var curve=v.sample.ribbons.pose("Grip_R",v.sample.motion.elapsed)
	print("sword pose error ",blade.origin.distance_to(curve.origin))
	check(blade.origin.distance_to(curve.origin)<.008,"trail follows blade")
	await button("unit",2)
	await button("show_action",3)
	await click(Vector2(1000.+487.*16./42.,685))
	await photo("draw_bow")
	var rig=v.sample.motion.skeleton
	var pinch=rig.get_bone_global_pose(rig.find_bone("Hand_R"))
	var nock=rig.get_bone_global_pose(rig.find_bone("String_L"))
	print("pinch error ",nock.origin.distance_to(pinch.origin),"  seek ",v.sample.motion.elapsed)
	check(nock.origin.distance_to(pinch.origin)<.028,"bowstring gripped")
	await button("angle",0)
	await button("show_action",6)
	await click(Vector2(1000.+487.*.375,685))
	await photo("victory")
	check(v.sample.paint.get_shader_parameter("expression").y>.96,"victory eyes")
	for i in 8:
		await button("show_action",i)
		check(v.sample.motion.clip==v.Motion.NAMES[i],"motion button "+str(i))
	await button("art",0)
	await button("angle",1)
	check(v.sample.motion.rest and not v.showcase,"orthographic rest")
	await press(KEY_X)
	check(v.showcase and not v.sample.motion.rest,"return to action lab")
	await button("unit",5)
	await button("angle",0)

func quality_book():
	stage="gallery sweep"
	await button("art",0)
	for n in C.TOTAL:
		await button("unit",n)
		check(ui.exhibit.sample.id==n and ui.exhibit.sample.head!=null,"real actor "+str(n))
		for j in 3:
			var item=ui.Builds.picks(n)[j]
			var z=ui.hit(Vector2(1155+135*j,554))
			check(z.get("arg")==item and z.get("tip")==ui.Builds.hint(n,item),"gallery recommendation %d/%d"%[n,j])
			check(ui.word_size(ui.Builds.reason(n,item),15,ui.sans)<=251,"recommendation width")
		var driver=ui.exhibit.sample.motion
		check(driver.skeleton.get_bone_count()>=28,"rig "+str(n))
		for clip in driver.NAMES:
			check(driver.player.has_animation(clip) and driver.player.get_animation(clip).get_track_count()>=14,"tracks "+str(n)+clip)
		await press(KEY_TAB)
		check(ui.gallery_mode==1 and ui.current_art().get_width()>=1024,"study "+str(n))
		await press(KEY_TAB)
		check(ui.gallery_mode==2 and ui.current_art().get_width()>=1024,"sculpt "+str(n))
		await press(KEY_TAB)
	await button("unit",0)
	await press(KEY_Z)
	await photo("leona_face")
	await button("unit",4)
	await photo("ise_face")
	await drag(Vector2(580,446),Vector2(860,446))
	check(not ui.spin_drag and ui.fixed_angle==-1,"manual rotation")
	await press(KEY_Z)
	await button("spin")
	var angle=ui.exhibit.look
	ui.update_play(.36)
	check(ui.auto_spin and ui.exhibit.look>angle,"spin")
	await button("unit",5)
	await button("angle",0)
	await press(KEY_SPACE)
	check(ui.exhibit.sample.strike>0.,"casting pose")
	await button("angle",0)

func expansion_flow():
	stage="expanded guilds"
	ui.pair=4
	ui.level=1
	ui.enter_play(false,83436)
	ui.update_play(.52)
	await settle()
	check(ui.run.counts()[4]==2 and ui.s.bag.size()==27 and ui.run.bag_size()==2,"tide start")
	await photo("tide")
	await button("workshop")
	check(ui.modal=="workshop" and ui.gear_owner()!=null,"open via click")
	await photo("workshop")
	var i=ui.craft_item
	var slot=ui.gear_slot
	check(ui.E.can_make(ui.s.bag,i),"available recipe first")
	var saved_bag=ui.run.pack()
	await button("recommend",ui.E.CROWN)
	check(ui.craft_item==ui.E.CROWN,"open first recommendation")
	await press(KEY_2)
	check(ui.craft_item==ui.E.WALL,"show closer build")
	await press(KEY_3)
	check(ui.craft_item==ui.E.CLOCK,"open third recommendation")
	check(saved_bag==ui.run.pack(),"browsing does not spend parts")
	await button("plan",i)
	await button("recipe_page",1)
	check(ui.craft_page==1,"recipe click")
	await press(KEY_RIGHT)
	check(ui.craft_page==2,"recipe key")
	await press(KEY_RIGHT)
	check(ui.craft_page==0 and ui.craft_item==i,"recipe wrap")
	await button("forge_wear",i)
	check(ui.run.bag_size()==0 and ui.s.slots[slot].gear==[i],"craft and wear")
	await button("unequip",0)
	check(ui.run.bag_size()==1 and ui.s.bag[i]==1,"free unequip")
	var another=-1
	for j in 21:
		if j!=slot and ui.s.slots[j]: another=j
	await button("gear_owner",another)
	await button("equip",i)
	check(ui.s.slots[another].gear==[i],"transfer")
	await photo("equipped")
	await press(KEY_B)
	check(ui.in_prep(),"workshop hotkey closes")
	check_saved("workshop inventory")
	await restart_at_phase()
	check(ui.s.slots[another].gear==[i],"equipment restored")
	await press(KEY_B)
	await press(KEY_ESCAPE)
	await press(KEY_G)
	await button("unit",24)
	await button("art",0)
	await button("angle",0)
	await photo("new_gallery")
	move(Vector2(1290,554))
	await settle(30)
	await photo("build_tip",true)
	await button("art",1)
	await photo("new_study")
	await button("art",2)
	await photo("new_head")
	await press(KEY_ESCAPE)
	ui.pair=5
	ui.enter_play(false,314926)
	check(ui.run.counts()[5]==2,"stardust start")
	var s=ui.s
	s.level=8
	s.slots.fill(null)
	var spots=[1,4,7,13,14,16,19,20,21,22,23]
	var ids=[25,18,24,17,14,26,23,22,28,27,29]
	for j in ids.size(): ui.run.new_piece(ids[j],spots[j])
	s.shop=[16,19,24,27,29]
	s.slots[7].gear=[ui.E.KNIFE,ui.E.MASK]
	s.slots[16].gear=[ui.E.CLOCK]
	s.bag=[2,1,1,1,1,1,0,0,1,0,1,0,0,0,0,0,1,0,1,0,0,1,0,0,0,0,0]
	ui.refresh_round()
	ui.update_play(.65)
	ui.selected=7
	var plan=ui.predicted_jump()
	check(plan.has("land") and plan.slot==7,"predict selected jump")
	var original=ui.run.pack()
	ui.is_drag=true
	ui.drag_index=7
	ui.hover_slot=12
	var alternative=ui.predicted_jump()
	check(not alternative.is_empty() and alternative.slot==12 and alternative.target!=plan.target,"live landing preview by flank")
	check(ui.run.pack()==original,"preview preserves economy and combat seed")
	ui.cancel_drag()
	check(ui.Builds.equipped_count(s.slots[7])==1,"count recommended items only")
	await photo("expanded_board")
	await press(KEY_B)
	check(ui.gear_slot==7,"preselected assassin")
	await photo("forge_demo")
	check(ui.craft_item==ui.E.NEEDLE,"skip worn knife")
	await button("recommend",ui.E.SCYTHE)
	check(ui.craft_item==ui.E.SCYTHE,"third card")
	await press(KEY_1)
	check(ui.craft_item==ui.E.KNIFE and ui.craft_page>0,"jump to worn item on later page")
	ui.dispatch("plan",ui.E.CROWN)
	await settle()
	await photo("suggest_owner")
	await button("suggest_owner",1)
	check(ui.gear_slot==1 and ui.craft_item==ui.E.CROWN,"recipe retained on owner change")
	check(ui.run.pack()==original,"recommendations are advisory")
	await photo("equip_stock")
	await button("equip_stock",ui.E.CROWN)
	check(s.slots[1].gear==[ui.E.CROWN] and s.bag[ui.E.CROWN]==0 and s.bag[3]==1,"wear existing item")
	await button("unequip",0)
	check(ui.run.pack()==original,"undo stock equip")
	await button("gear_owner",7)
	await button("recommend",ui.E.KNIFE)
	check(ui.craft_item==ui.E.KNIFE,"select a non-default formula")
	await button("forge",ui.E.KNIFE)
	check(ui.s.bag[ui.E.KNIFE]==2 and ui.s.bag[0]==1 and ui.s.bag[2]==0,"craft into bag")
	await press(KEY_ESCAPE)
	ui.selected=-1
	await settle()
	ui.set_process(false)
	await button("battle")
	ui.update_play(.05)
	var live=ui.sim.allies.filter(func(u):return u.slot==7).front()
	var victim=ui.sim.units[live.last_target]
	check(ui.sim.ticks==1 and live.pos==plan.land and victim.pos==plan.target,"forecast matches opening tick")
	var locked=victim.idx
	while ui.sim.ticks<5 and not ui.sim.done:
		ui.update_play(.05)
	print("Leap preview ",plan," tick ",ui.sim.ticks," land ",live.pos," target now ",victim.pos)
	check(live.pos==plan.land and live.last_target==locked,"reserve tile and retain target identity in flight")
	var air=0
	for u in ui.sim.allies:
		if u.leaps and ui.board.combatants[u.idx].model.position.y>.1: air+=1
	check(air==3,"three visible arcing jumps")
	ui.queue_redraw()
	await photo("assassin_jump")
	ui.update_play(.17)
	ui.update_play(.16)
	var model_at=ui.board.combatants[live.idx].position
	check(live.pos==plan.land and live.arriving<=ui.sim.ticks and model_at.distance_to(Stage.point(plan.land))<.005,"touch down on forecast tile")
	ui.queue_redraw()
	await photo("assassin_landed")
	ui.set_process(true)
	await button("stats","criticals")
	check(ui.metric=="criticals","crit table")
	await button("stats","passives")
	check(ui.metric=="passives","trait table")
	for step_index in 350:
		if not ui.fighting: break
		ui.update_play(.15)
	await settle()
	await button("breakdown")
	check(ui.detail_stats and ui.s.last.table.any(func(row):return row.jumps>=1),"jump report")
	await photo("jump_report")
	ui.abandon()
	ui.pair=0

func test_controls():
	stage="draft and movement"
	ui.level=1
	ui.pair=0
	ui.enter_play(false,run_seed)
	await settle()
	var s=ui.s
	for j in 21:
		check(ui.board.pick(on_board(j))==Stage.slot_cell(j),"pick cell "+str(j))
	var gold=s.gold
	var id=s.shop[2]
	await click(get_button("card",2),MOUSE_BUTTON_RIGHT)
	check(ui.sample_unit==id and ui.modal=="gallery" and s.gold==gold,"inspect before buying")
	await press(KEY_ESCAPE)
	await drag(get_button("card",2),on_board(15))
	check(s.slots[15] and s.slots[15].id==id and s.gold==gold-C.COST[id],"direct drag purchase")
	if not s.slots[15]:
		return
	ui.board.tick(.5)
	await drag(on_board(15),get_button("slot",21))
	check(s.slots[15]==null and s.slots[21] and ui.run.count_board()==2,"move to bench")
	await click(get_button("slot",21))
	await click(on_board(18))
	check(s.slots[18] and not s.slots[21],"click to deploy")
	ui.board.tick(.31)
	await click(on_board(18)-Vector2(0,85))
	check(ui.selected==18,"select from head")
	await photo("selected",true)
	await press(KEY_G)
	check(ui.modal=="gallery" and ui.sample_unit==id,"open selected in gallery")
	await press(KEY_ESCAPE)
	move(on_board(18))
	await press(KEY_E)
	check(not s.slots[18] and gold==s.gold,"sell by keyboard")
	s.shop[3]=0 # Force a known third copy without tying this input test to the old pool size.
	await press(KEY_1)
	await press(KEY_4)
	check(ui.run.copies(0)==3 and s.merges==1 and s.slots[2].star==2,"auto triple via hotkeys")
	ui.update_play(.49)
	await photo("merge")
	await press(KEY_L)
	check(s.locked,"shop lock")
	await press(KEY_F)
	check(s.level==4 and s.xp==0,"buy experience")
	await press(KEY_D)
	check(not s.locked and s.gold==0,"refresh")
	await button("settings")
	await photo("settings")
	await press(KEY_M)
	check(ui.cfg.volume==0 and ui.sound.volume==0,"mute")
	await press(KEY_M)
	check(ui.cfg.volume==65,"unmute")
	for i in 12:
		await button("volume",-5)
	check(ui.cfg.volume==5,"lowest positive audio level")
	await press(KEY_M)
	await press(KEY_M)
	check(ui.cfg.volume==5 and ui.sound.volume==5,"restore quiet audio after unmute")
	ui.preference("volume",65)
	await press(KEY_ESCAPE)
	check_saved("placement")
	var backup=ui.run.pack()
	await button("home")
	check(ui.nav=="title" and ui.has_profile,"home preserves")
	await photo("continue")
	await button("continue")
	check(ui.in_prep() and ui.run.pack()==backup,"restore exact formation")
	await button("battle")
	await button("home")
	check(ui.modal=="confirm","battle return warning")
	await button("accept")
	await button("continue")
	check(ui.in_prep() and ui.run.pack()==backup,"combat restores pre-battle state")
	await button("home")
	await button("choose")
	await button("start")
	check(ui.modal=="confirm","overwrite warning")
	await button("back")
	check(ui.nav=="choose" and ui.store.data.run==backup,"cancel overwrite")
	await button("start")
	await button("accept")
	check(ui.in_prep() and ui.s.stage==1 and ui.s.merges==0,"restart")
func on_board(i):
	return ui.board.project(Stage.point(Stage.slot_cell(i)))
func check_saved(label):
	check(ui.save_ok and ui.store.has_run() and ui.store.data.run==ui.run.pack() and R.valid(ui.s),label+" saved")
func restart_at_phase():
	var before=ui.run.pack()
	await press(KEY_ESCAPE)
	await button("home")
	check(ui.nav=="title" and ui.has_profile,"resume available")
	await button("continue")
	check(ui.run.pack()==before,"resume "+before.phase)

func shop_and_arrange():
	# A simple legal strategy. Spend only the current wallet and use the same handlers as human input.
	var r=ui.run
	var s=ui.s
	var reserve=0 if s.stage>=11 else ((s.stage-1)*2 if s.level<7 else 5)
	for _decision in 40:
		var top=-1.
		var index=-1
		for i in 5:
			var id=s.shop[i]
			if id<0 or C.COST[id]>s.gold or r.copies(id)==9:
				continue
			var n=r.copies(id)
			var score=0.
			if r.next_star(id)>=2:
				score=20.
			elif n==1 or n>=4:
				score=8.
			elif n==3 and C.COST[id]<=2 and s.level>=6:
				score=3.
			elif s.slots.count(null)>29-s.level:
				score=(8. if C.ROLE[id]==0 and r.counts()[C.GUARD]==0 else 6.)+C.COST[id]*.1
			elif n==0 and s.slots.count(null)>29-s.level-4:
				score=3. if C.HOUSE[id]==s.start else (1. if C.COST[id]>=3 else 0.)
			if score>top and score>0:
				top=score
				index=i
		if index>=0 and (top>=5 or s.gold>=reserve+3):
			ui.dispatch("card",index)
			if s.shop[index]!=-1:
				if s.slots.count(null)<=29-s.level-7:
					ui.dispatch("sell",28 if s.slots[28] else 27)
				else:
					break
			continue
		if s.gold>=reserve+4 and s.level<mini(8,4+s.stage/2):
			ui.dispatch("xp")
			continue
		if r.reroll_price()==0 or s.gold>=reserve+4:
			ui.dispatch("roll")
			continue
		break
	if ui.run.count_board()<s.level and s.slots.slice(21).count(null)<8:
		ui.dispatch("fill")
	ui.reset_focus()
	ui.board.tick(.55)
	ui.update_play(2.35)
func use_loot():
	# Use only what this run dropped. Carry finished items across rounds and use the public UI handlers.
	ui.dispatch("workshop")
	check(ui.modal=="workshop","campaign workshop")
	var s=ui.s
	for idx in range(ui.E.PARTS,ui.E.COUNT):
		for _pair in 8:
			if not ui.E.can_make(s.bag,idx): break
			ui.dispatch("plan",idx)
			ui.dispatch("forge",idx)
			check(not ui.workshop_error,"campaign craft")
	for idx in range(ui.E.COUNT-1,ui.E.PARTS-1,-1):
		for _copy in 8:
			if s.bag[idx]==0: break
			var winner=-1
			var best=-100.
			for pos in 21:
				var p=s.slots[pos]
				if not p or not ui.E.allowed(p.gear,idx): continue
				var score=p.star+ui.C.COST[p.id]*.14-p.gear.size()*.62
				var role=ui.C.ROLE[p.id]
				if ui.E.category(idx)==role or (ui.E.category(idx)==ui.E.DIVER and p.id in C.ASSASSINS): score+=3.
				if 3 in ui.E.parts(idx) and role==0: score+=.85
				if 0 in ui.E.parts(idx) and role in [1,2]: score+=.85
				if score>best:
					best=score
					winner=pos
			if winner<0: break
			ui.dispatch("gear_owner",winner)
			ui.dispatch("equip",idx)
			check(not ui.workshop_error,"campaign equip")
	ui.close_overlay()
	check(s.slots.any(func(u):return u and u.gear.size()>0),"campaign wears gear")

func test_campaign(want_win):
	ui.level=0 if want_win else 1
	ui.pair=0
	ui.enter_play(false,run_seed)
	var reached=[]
	await settle()
	if not want_win:
		ui.dispatch("sell",2)
		await settle()
	var retry=false
	for game_number in range(32):
		stage="campaign "+str(ui.s.stage)
		if want_win:
			shop_and_arrange()
			use_loot()
		await settle()
		var s=ui.s
		check_saved("stage "+str(s.stage))
		check(ui.in_prep() and ui.run.count_board() in range(1,s.level+1),"legal ready state")
		reached.append(s.stage)
		if s.stage==4 and want_win:
			await photo("first_boss")
		if s.stage==8 and want_win:
			await photo("party")
		if s.stage==12 and want_win:
			await photo("final_prep")
			var start=Time.get_ticks_msec()
			await settle(48)
			print("bench: ",roundi(48000./maxi(1,Time.get_ticks_msec()-start))," FPS | board ",ui.board.size," | units ",ui.board.people.size())
		await button("battle")
		check(ui.fighting and not ui.paused,"battle started")
		if not ui.fighting:
			break
		var economic_state=ui.run.pack()
		await press(KEY_D)
		check(ui.run.pack()==economic_state,"no buying while fighting")
		if s.stage==1 and want_win:
			await press(KEY_G)
			var t=ui.sim.ticks
			ui.update_play(.18)
			check(ui.sim.ticks==t and ui.modal=="gallery","gallery suspends battle")
			await press(KEY_ESCAPE)
			await press(KEY_TAB)
			await press(KEY_TAB)
			check(ui.cfg.speed==3,"triple speed")
			await press(KEY_TAB)
		if s.stage==12 and want_win:
			await button("stats","taken")
			check(ui.metric=="taken","damage taken")
			await button("stats","damage")
			for i in 4:
				ui.update_play(.17)
			await button("camera")
			await photo("reverse")
			await sample_live_cast()
			for i in 8:
				ui.update_play(.17)
			check(ui.board.reversed and ui.fighting,"mirror combat")
			for i in 3:
				ui.update_play(.173)
			await photo("mirror")
			await press(KEY_V)
			check(not ui.board.reversed,"normal combat")
			for i in 10:
				ui.update_play(.17)
			await photo("boss")
		for i in 350:
			if not ui.fighting:
				break
			ui.update_play(.172)
		await settle()
		check(not ui.fighting and s.phase in ["result","end"] and ui.save_ok,"combat complete")
		if s.phase=="end":
			check((s.hp>0)==want_win and not ui.store.has_run(),"clear profile at end")
			check(R.valid(s),"final state")
			await photo("victory" if want_win else "lost")
			break
		if s.phase!="result":
			break
		check_saved("result")
		if want_win and s.stage==2:
			await restart_at_phase()
			s=ui.s
		if not want_win and s.last.repeat:
			retry=true
			await photo("retry")
		await button("advance")
		if s.phase=="reward":
			check_saved("relic choices")
			if want_win and s.stage==2:
				await photo("relic")
				await restart_at_phase()
				s=ui.s
			var best=s.offers[0]
			for n in [8,1,2,4,3,10,5,6,11,9,0,7]:
				if n in s.offers:
					best=n
					break
			await button("relic",best)
			check(best in s.relics and ui.in_prep(),"relic choice")
		if not failures.is_empty():
			print("failed in flow ",failures)
			break
	print("campaign win=",want_win," floors=",reached," HP=",ui.s.hp," score=",ui.s.score," merges=",ui.s.merges)
	if want_win:
		check(ui.s.phase=="end" and ui.s.stage==12 and ui.s.hp>0 and ui.s.relics.size()==4 and ui.store.data.complete[0]==1,"campaign clear")
	else:
		check(ui.s.phase=="end" and ui.s.hp==0 and retry,"loss and retry")
	if ui.s.phase=="end":
		await button("home")
		check(ui.nav=="title" and not ui.has_profile,"post-game menu")

func report():
	print("CHECKS ",count," | failures ",failures," | elapsed ",Time.get_ticks_msec()-started,"ms")
	ui.issue_quit(0 if failures.is_empty() else 5)

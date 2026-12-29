extends SceneTree
const Stage=preload("res://code/stage.gd")
const R=preload("res://code/run.gd")
const C=preload("res://code/codex.gd")
const B=preload("res://code/battle.gd")
const BG=preload("res://art/boards/terrace.png")
var base:TextureRect
var table
var r

func _initialize():
	call_deferred("show")

func show():
	base=TextureRect.new()
	base.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	base.size=Vector2(1600,900)
	root.add_child(base)
	base.texture=BG
	table=Stage.new()
	root.add_child(table)
	table.build(false,{},2)
	var board=TextureRect.new()
	board.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	board.position=Stage.BOARD_RECT.position
	board.size=Stage.BOARD_RECT.size
	board.texture=table.get_texture()
	root.add_child(board)
	table.activate(true)
	r=R.new()
	r.start(1,0,31825)
	await shot(1)
	var i=0
	r.s.slots.fill(null)
	r.s.level=8
	for id in [0,4,6,7,1,2,3,5]:
		r.new_piece(id,[1,5,14,20,9,7,13,11][i])
		i+=1
	r.s.relics=[5]
	r.choose_moon()
	await shot(4)
	i=0
	r.s.slots.fill(null)
	for id in [8,12,15,11,10,14,9,13]:
		r.new_piece(id,[0,4,15,20,10,9,13,11][i])
		i+=1
	await shot(8)
	await shot(12)
	var sim=B.new(r.s)
	table.start_fight(r.s,sim)
	for j in 72:
		sim.step()
		table.all_motions(sim)
		table.tick(B.DT)
	await draw_and_save("fight")
	quit()

func shot(level):
	r.s.stage=level
	table.clear()
	table.sync(r.s)
	for i in 18:
		table.tick(.04)
	await draw_and_save("board_%02d"%level)

func draw_and_save(filename):
	for i in 4:
		await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	print(filename,": ",img.save_png(ProjectSettings.globalize_path("res://../previews/"+filename+".png").simplify_path()))

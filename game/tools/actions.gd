extends "res://tools/archive.gd"
## Capture the same skinned scenes, spell effects and expressions used by the game.
## Native 30 Hz timeline, with two Run strides, an attack, a cast and a full fall.
const Motion=preload("res://code/motion.gd")
const Actor=preload("res://code/puppet.gd")
const RATE=30
const W=640
const H=800
const TOTAL=360
const CUT=[0,30,126,166,192,240,300,318,360]
const ORDER=[7,0,1,2,3,6,4,5]
const CHECKPOINTS=[13,59,142,175,209,259,304,343]

class Showcase:
	extends "res://tools/plates.gd"
	const BRIGHT=Color("ffdeb1")
	const BAR=Color("e1bb78")
	const SOFT=Color("a7aec7")
	const DEEP=Color("0c1123")
	const KEYS=["登场","待机","跑动","普攻","施法","胜利","受击","倒下"]
	const SECONDARY=["ENTRY","IDLE","RUN","ATTACK","CAST","VICTORY","HIT","DEFEAT"]
	var multi=false
	var tick=0
	var current=0
	var phase=0.
	var height0=682.
	var centre=320.
	var step=0.
	var shade:Color
	var band=0
	func set_frame(frame_no,clip_index,weight):
		tick=frame_no
		current=clip_index
		phase=weight
		band=C.HOUSE[index]
		shade=Color(C.HUES[band])
		queue_redraw()
	func dial(x,y,r):
		var p=Vector2(x,y)
		draw_circle(p,r,Color(shade,.041))
		draw_arc(p,r+9.,0.,TAU,136,Color(shade,.126),1.55,true)
		draw_arc(p,r,0.,TAU,136,Color(shade,.22),1.4,true)
		for i in 32:
			var a=TAU*i/32.+tick*.00059
			var q=p+Vector2(cos(a),sin(a))*(r+9.)
			if i%8==0: flower(q.x,q.y,9.7,Color(BRIGHT,.62))
			elif i%4==0: diamond(q.x,q.y,3.6,Color(shade,.623))
			else: diamond(q.x,q.y,1.72,Color(shade,.37))
	func floor_mark(x,y,r):
		draw_set_transform(Vector2(x,y),0.,Vector2(1.,.178))
		draw_circle(Vector2.ZERO,r,Color(shade,.051))
		for j in 12:
			draw_circle(Vector2.ZERO,r*(.727-.048*j),Color("07091419"))
		draw_arc(Vector2.ZERO,r-8,0.,TAU,120,Color(shade,.49),2.7,true)
		draw_arc(Vector2.ZERO,r,0.,TAU,120,Color(shade,.29),2.8,true)
		draw_set_transform(Vector2.ZERO)
	func progress_line(x,y,w):
		for i in 8:
			var m=x+(w+6)*i/8.
			var d=(w+6)/8.-6
			var t=1. if i<current else phase if i==current else 0.
			draw_rect(Rect2(m,y,d,3.1),Color("333957"))
			if t>0.: draw_rect(Rect2(m,y,t*d,3.1),BAR)
			if i==current: diamond(m+t*d,y+1.55,5.3,BRIGHT)
	func _draw():
		var w=1920 if multi else 640
		var h=1080 if multi else 800
		# Painted backdrop is analytic. The figures and their VFX come from rig.
		draw_rect(Rect2(0,0,w,h),DEEP)
		for j in 96:
			var value=sin(PI*j/96.)
			draw_rect(Rect2(0,floor(h*j/96.),w,ceil(h/96.)+1),DEEP.lerp(Color("242b50"),value*.556).lerp(shade,value*.037))
		for j in (184 if multi else 52):
			var x=fposmod(j*1981.33+82.65,w-46)+23
			var y=fposmod(j*107.37+21.42,h-51)+26
			var l=.187+.118*sin(tick*.031+2.276*j)
			diamond(x,y,1.+.68*(j%3),Color(BRIGHT if j%2==0 else shade,l),1.269)
		if multi:
			stroke(64,127,w-64,127,Color(BAR,.401),1.7)
			label_at("魔女夜宴",63,95,72,BRIGHT,BRUSH)
			stroke(392,48,392,99,Color(BAR,.508))
			label_at("M O O N L I T    C O V E N",421,70,23,BRIGHT,roman)
			label_at("实机动作集",422,103,21,SOFT,bold)
			var clan=C.BONDS[band]
			flower(839,71,16,Color(BAR,.788))
			flower(1081,71,16,Color(BAR,.788))
			label_at(clan,960,94,63,shade,BRUSH,1)
			label_at("第  %d  幕     /     6"%(band+1),w-64,88,29,SOFT,bold,2)
			for j in 5:
				var i=C.MEMBERS[band][j]
				var x=centre+(j-2.)*step
				dial(x,484,171.)
				floor_mark(x,height0,149.)
				if j<4:
					var f=x+step*.5
					for n in [0,1]:
						stroke(f,152+n*586,f,241+n*586,Color(shade,.24),1.4)
				label_at(C.NAMES[i],x,882,58,PAPER,BRUSH,1)
				var subtitle=C.SPELLS[i] if current==4 else C.ALIAS[i]+"    ·    "+C.BONDS[C.GUARD+C.ROLE[i]]
				label_at(subtitle,x,925,24,shade,bold,1)
			stroke(64,958,w-64,958,Color(BAR,.401),1.7)
			label_at(KEYS[current],65,1034,40,BRIGHT,bold)
			label_at(SECONDARY[current],169,1030,23,SOFT,roman)
			progress_line(336,1019,1316)
			label_at("%02d    /    08"%(current+1),w-64,1030,29,BRIGHT,roman,2)
		else:
			label_at("%02d"%(index+1),32,65,36,shade,roman)
			stroke(90,31,90,66,Color(BAR,.607))
			label_at(C.NAMES[index],111,69,52,PAPER,BRUSH)
			label_at(C.ALIAS[index]+"    ·    "+C.BONDS[band],w-32,58,21,shade,bold,2)
			stroke(32,93,w-32,93,Color(BAR,.415),1.3)
			dial(320,407,222.)
			floor_mark(320,height0,183.)
			label_at(KEYS[current],32,752,32,BRIGHT,bold)
			label_at(C.SPELLS[index] if current==4 else SECONDARY[current],122,750,20,SOFT,normal if current==4 else roman)
			label_at("魔女夜宴",w-33,752,29,BRIGHT,BRUSH,2)
			progress_line(33,776,w-66)
		var fade=smoothstep(0.,6.,tick)*(1.-smoothstep(350.,360.,tick))
		draw_texture_rect(models,Rect2(0,0,w,h),false,Color(Color.WHITE,fade))
		if multi and tick>348:
			draw_rect(Rect2(0,0,w,h),Color(DEEP,.95*smoothstep(348.,360.,tick)))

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
	var bytes=img.save_webp_to_buffer(true,.847)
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

func sample_angle(t,id):
	# Key turns are eased around release frames so the prop clears the face.
	var turns=[.48,.23,-.29,.993,.893,.33,-.22,.307,.65]
	if C.ROLE[id]==2:
		turns=[.336,.06,-.232,1.04,.967,.613,.133,.304,.721]
	if C.ROLE[id]==0:
		turns=[-.53,-.136,.311,.833,.366,-.309,.149,.26,.624]
	var times=[0.,.86,3.26,4.56,5.87,7.16,8.92,10.36,12.]
	var k=0
	while k<7 and t>times[k+1]: k+=1
	return lerpf(turns[k],turns[k+1],smoothstep(times[k],times[k+1],t))

func produce():
	setup()
	var args=OS.get_cmdline_user_args()
	var film=args.has("film")
	var test=args.has("test")
	var ids=[]
	for arg in args:
		if arg.is_valid_int(): ids.append(int(arg))
	if ids.is_empty(): ids=range(6 if film else C.TOTAL)
	board.queue_free()
	board=Showcase.new()
	sheet.add_child(board)
	var size=Vector2i(1920,1080) if film else Vector2i(W,H)
	var factor=134. if film else 129.5
	board.multi=film
	board.height0=804. if film else 683.
	board.centre=size.x*.5
	board.step=374. if film else 0.
	rig.size=Vector2i(2880,1620) if film else size*2
	sheet.size=size
	board.models=rig.get_texture()
	camera.size=size.y/factor
	var base=ProjectSettings.globalize_path("res://../build-tools/encode/").simplify_path()+"/"
	var preview=ProjectSettings.globalize_path("res://../previews/").simplify_path()+"/"
	var folder=dest+"动作演示/"
	for location in [folder,base,preview]: DirAccess.make_dir_recursive_absolute(location)
	var raw:FileAccess
	if film and not test:
		raw=FileAccess.open(base+"cast.rgba",FileAccess.WRITE)
		assert(raw)
	var started=Time.get_ticks_msec()
	for item in ids:
		var first=C.MEMBERS[item][0] if film else item
		board.index=first
		var group=[]
		for j in (5 if film else 1):
			var id=C.MEMBERS[item][j] if film else item
			var a=Actor.new()
			world.add_child(a)
			a.mount(load(C.modelfile(id)),id,1,id,true)
			a.position.x=(j-2.)*board.step/factor
			group.append(a)
		var handle:FileAccess
		var filename=folder+"%02d_%s.webp"%[first+1,C.NAMES[first]]
		if not film and not test: handle=open_webp(filename)
		var phase=0
		for frame_no in TOTAL:
			if frame_no>=CUT[phase+1]: phase+=1
			if test and frame_no not in CHECKPOINTS: continue
			var act=ORDER[phase]
			var t=float(frame_no)/RATE
			var duration=CUT[phase+1]-CUT[phase]
			var weight=(frame_no-CUT[phase])/float(duration)
			var pitch=.132+.041*sin(t*1.08)+.106*smoothstep(5.92,7.1,t)*(1.-smoothstep(7.19,8.413,t))
			camera.rotation.x=-pitch
			var dy=(board.height0-.5*size.y)/factor
			camera.position=camera.basis.z*9.+camera.basis.y*dy
			for a in group:
				var changed=frame_no==CUT[phase]
				if changed or test:
					a.show_action(act,0. if phase==0 or test else .089)
				if test:
					var local=(frame_no-CUT[phase])/float(RATE)
					a.motion.scrub(fposmod(local,a.motion.duration) if act==1 else local)
				a.aim=sample_angle(t,a.id)
				a.model.rotation.y=a.aim
				a.phase_time=t
				a.animate(0. if test or changed else 1./RATE,false,false)
			board.set_frame(frame_no,phase,weight)
			if frame_no==0 or test:
				for j in 3: await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var img=sheet.get_texture().get_image()
			if test or (frame_no in [71,177,211,266] and (film or item in [0,2,5,14])):
				var label="group" if film else "clip"
				assert(img.save_png(preview+"%s_%02d_%03d.png"%[label,item,frame_no])==OK)
			if test: continue
			if film:
				img.convert(Image.FORMAT_RGBA8)
				raw.store_buffer(img.get_data())
				if raw.get_error()!=OK:
					push_error("Unable to store video frame")
					quit(1)
					return
			else:
				var ms=roundi((frame_no+1)*1000./RATE)-roundi(frame_no*1000./RATE)
				append_frame(handle,img,ms)
		if handle: finish_webp(handle)
		print("Sequence ",item," / ",TOTAL," frames. Elapsed ",(Time.get_ticks_msec()-started)/1000.," s")
		for a in group: a.queue_free()
		await process_frame
	if raw:
		assert(raw.get_position()==ids.size()*TOTAL*size.x*size.y*4)
		raw.close()
	quit()

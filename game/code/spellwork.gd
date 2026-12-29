extends MeshInstance3D
## Short-lived, pose-sampled effects. Rewinding the gallery regenerates the same
## sweep at any time, including when there is no preceding rendered frame.
const C=preload("res://code/codex.gd")
var serial:int
var motion
var id:int
var hero:bool
var tint:Color
var tip:=Color("fff3bc")
var core:=Color("fffded")
var vertices:=PackedVector3Array()
var colours:=PackedColorArray()
var transparent:StandardMaterial3D
var right:=Vector3.RIGHT
var up:=Vector3.UP
var forward:=Vector3.BACK
var qtime:=0.
var emblem=0
var enabled=true
var channel_cache={}
static var tracks={}
const LIGHTS=["ffb958","92e6ff","9affe3","dfa2ff","67fff0","ffd077"]
const SUN=["fffca4","edfdff","f5ff93","ffc3f9","fff4cb","fff7be"]
const AXES=[Vector3.RIGHT,Vector3.UP,Vector3.BACK]
const ZERO=Vector3.ZERO
const L="Grip_L"
const R="Grip_R"

func setup(index,driver,exhibit):
	motion=driver
	serial=index
	id=C.RIG[index]
	hero=exhibit
	emblem=C.HOUSE[index]
	tint=Color(LIGHTS[emblem])
	tip=Color(SUN[emblem])
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode=GeometryInstance3D.GI_MODE_DISABLED
	mesh=ArrayMesh.new()
	transparent=StandardMaterial3D.new()
	transparent.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	transparent.vertex_color_use_as_albedo=true
	transparent.vertex_color_is_srgb=true
	transparent.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	transparent.cull_mode=BaseMaterial3D.CULL_DISABLED
	transparent.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
	transparent.render_priority=2
	material_override=transparent
	custom_aabb=AABB(Vector3(-3,-1,-3),Vector3(6,7,8))
	visible=false

func flash(a:Color,v:float):
	return Color(a,clampf(v,0.,1.))

func triangle(a,b,c,ca,cb,cc):
	vertices.append(a)
	vertices.append(b)
	vertices.append(c)
	colours.append(ca)
	colours.append(cb)
	colours.append(cc)

func quad(a,b,c,d,ca,cb,cc,cd):
	triangle(a,b,c,ca,cb,cc)
	triangle(c,d,a,cc,cd,ca)

func beam(p,q,w,colour,tail=null):
	var axis=(q-p).cross(forward)
	if axis.length_squared()<.0000001:
		axis=right
	var normal=axis.normalized()*w
	if tail==null: tail=colour
	quad(p-normal,q-normal,q+normal,p+normal,colour,tail,tail,colour)

func ray(p,q,w,colour):
	var normal=(p-q).cross(forward).normalized()*w
	var at=p.lerp(q,.273)
	quad(p,at-normal,q,at+normal,flash(colour,.01),colour,flash(colour,.01),colour)

func glint(p,r,c):
	var v=right*r*.163
	var u=up*r*.211
	quad(p-up*r,p-v,p+up*r,p+v,c,c,c,c)
	quad(p-right*r*.748,p-u,p+right*r*.748,p+u,c,c,c,c)
	if r>.065:
		var d=r*.129
		quad(p+right*d,p+up*d,p-right*d,p-up*d,core,core,core,core)

func aura(p,r,c):
	var n=14 if hero else 9
	var u=p+right*r
	var fade=flash(c,0.)
	for i in range(1,n+1):
		var a=TAU*i/n
		var v=p+(right*cos(a)+up*sin(a))*r
		triangle(p,u,v,c,fade,fade)
		u=v

func circ(p,u,v,r,width,colour,start=0.,length=TAU,count=48):
	var dir=u*cos(start)+v*sin(start)
	var a=p+dir*(r-width)
	var b=p+dir*(r+width)
	for i in range(1,count+1):
		var t=start+length*float(i)/count
		dir=u*cos(t)+v*sin(t)
		var c=p+dir*(r+width)
		var d=p+dir*(r-width)
		quad(a,b,c,d,colour,colour,colour,colour)
		a=d
		b=c

func seal(p,x,y,r,fade,angle):
	circ(p,x,y,r,.009,flash(tint,.82*fade))
	circ(p,x,y,r*.863,.005,flash(tip,.83*fade))
	var count=[8,6,5,4,7,12][emblem]
	var old=null
	for k in count+1:
		var t=angle+TAU*k/count
		var u=x*cos(t)+y*sin(t)
		var n=x*(-sin(t))+y*cos(t)
		var point=p+u*r
		var col=flash(tip,fade*.83)
		var outer=p+u*r*1.136
		var inner=p+u*r*.827
		quad(outer,point+n*.034,inner,point-n*.034,col,col,col,col)
		if old!=null:
			beam(old,inner,.004,flash(tint,.65*fade))
		old=inner
		if hero:
			circ(p,x,y,r*.938,.013,flash(tip,fade*.681),t+.073,TAU/count-.146,9)
			var z=t+PI/count
			var h=(x*cos(z)+y*sin(z))
			beam(p+h*r*.82,p+h*r*.741,.009,col)

# Evaluate the actual imported keys once for each weapon, clip and character.
func bone_path(bone):
	var key="%02d/"%serial+motion.clip+"/"+bone
	if tracks.has(key): return tracks[key]
	var skeleton:Skeleton3D=motion.skeleton
	var anim:Animation=motion.player.get_animation(motion.clip)
	var chain=[]
	var index=skeleton.find_bone(bone)
	while index>=0:
		var segment=[]
		var path=NodePath(str(motion.player.get_node(motion.player.root_node).get_path_to(skeleton))+":"+skeleton.get_bone_name(index))
		segment.append(anim.find_track(path,Animation.TYPE_POSITION_3D))
		segment.append(anim.find_track(path,Animation.TYPE_ROTATION_3D))
		segment.append(skeleton.get_bone_rest(index))
		chain.push_front(segment)
		index=skeleton.get_bone_parent(index)
	var samples=[]
	for k in range(roundi(anim.length*60.)+1):
		var at=k/60.
		var t=Transform3D.IDENTITY
		for ch in chain:
			var b:Transform3D=ch[2]
			if ch[0]>=0: b.origin=anim.position_track_interpolate(ch[0],at)
			if ch[1]>=0: b.basis=Basis(anim.rotation_track_interpolate(ch[1],at))
			t=t*b
		samples.append(t)
	tracks[key]=samples
	return samples

func pose(bone,seconds):
	var series=bone_path(bone)
	var f=clampf(seconds*60.,0.,series.size()-1.)
	var j=floori(f)
	return series[j].interpolate_with(series[mini(j+1,series.size()-1)],f-j)

func joint(bone):
	var idx=motion.skeleton.find_bone(bone)
	return motion.skeleton.get_bone_global_pose(idx)

func slash(bone,side,strength):
	if strength<=.002: return
	var distance=[1.025,.996,.945,.988][id/4] if id!=14 else .702
	var blade=Vector3.DOWN.rotated(Vector3.RIGHT,-.27).rotated(Vector3.BACK,side*.421)*distance
	var duration=.163 if id!=14 else .158
	var strips=14 if hero else 9
	var prior=[]
	for k in range(strips+1):
		var u=float(k)/strips
		var t=pose(bone,qtime-duration*(1.-u))
		var v=t*blade
		var h=t.origin
		var end=v.lerp(h,.36+.52*u)
		var g=flash(tint,u*u*strength*.586)
		var light=flash(tip,u*strength)
		var none=flash(tint,0.)
		var start=v.lerp(h,.116)
		if k>0:
			quad(prior[0],v,end,prior[1],prior[3],g,none,none)
			quad(prior[0],v,start,prior[2],prior[4],light,none,none)
			beam(prior[0],v,.014*u,light)
			if k%4==0: glint(v.lerp(h,.066),.051*u,light)
		prior=[v,end,start,g,light]
		if k==strips:
			aura(v,.217,flash(tint,.796*strength))
			glint(v,.159*strength,flash(core,strength))
func pulse(a,b,c):
	return smoothstep(a,b,qtime)*(1.-smoothstep(b,c,qtime))

func bloom(p,force,r,swirl=true):
	if force<.01: return
	aura(p,r*.785,flash(tint,force*.679))
	aura(p,r*.387,flash(tip,force*.916))
	glint(p,.147*force,flash(core,force))
	if swirl:
		for i in 3:
			var angle=TAU*i/3+qtime*4.16
			var t=r*(.271+.554*force)
			circ(p,right,up,t,.008,flash(tint,force*.817),angle,1.097,17)
			glint(p+(right*cos(angle)+up*sin(angle))*t,.06*force,flash(tip,force))

func sparks(centre,amount,scale,k):
	if k<=.014: return
	for i in amount:
		var a=TAU*i/amount+qtime*.83
		var u=fposmod(i*.613+qtime*1.095,1.)
		var steep=sin(PI*u)
		var dim=scale*(.625+.357*sin(i*9.51+u*3.61))
		var pt=centre+Vector3(cos(a)*dim,scale*(u-.333)*1.51,sin(a)*dim)
		var size=(.033+.048*(.5+sin(i*4.87)*.5))*steep*k
		glint(pt,size,flash(tip if i%3 else tint,k*steep))
		if i%4==1:
			aura(pt,size*1.73,flash(tint,.339*k*steep))

func arrow(cast):
	var n=3 if cast and id==2 else 1
	var speed=1.8 if cast else 1.43
	for j in n:
		var beat=(18.+7.*j)/30. if cast else .3
		var t=qtime-beat
		if t<-.117 or t>.212: continue
		var basis=pose(L,beat)
		var local_axis=Vector3.RIGHT.rotated(Vector3.UP,.012 if id==6 else .332).rotated(Vector3.BACK,-.064 if id==6 else -.163)
		var axis=basis.basis*local_axis
		var origin=basis*(Vector3(-.019,.094,.009) if id==6 else Vector3(.028,-.063,.046))
		var glow=pulse(beat-.112,beat+.017,beat+.174)
		var start=origin+axis*.515
		bloom(start,glow,.381,false)
		if t>=0. and hero:
			var count=4 if cast and id==10 else 1
			for l in count:
				var direction=axis.rotated(Vector3.UP,(l-(count-1)*.5)*.312)
				var tip0=start+direction*speed*(.22+t*6.56)
				var track=start.lerp(tip0,clampf((t-.089)*8.,0.,1.))
				beam(track,tip0,.042,flash(tint,0.),flash(tint,glow))
				beam(track,tip0,.012,flash(core,0.),flash(tip,glow))
				glint(tip0,.097*glow,flash(core,glow))

func spell(cast):
	var k=joint(L)
	var pos=k.origin
	var palm=joint("Hand_R").origin
	var beat=.6 if cast else .3
	var glow=pulse(.02,beat,beat+(.471 if cast else .29))
	var strike=pulse(beat-.09,beat+.049,beat+.274)
	match id:
		5,9: pos=k*Vector3(.072,.884,-.156)
		13: pos=k*Vector3(-.018,.308,.029)
		1: pos=k*Vector3(.059,.223,.021)
		7: pos=k*Vector3(0,-.412,0)
		_: pos=k*Vector3(.073,-.247,.053)
	if not cast and id%4==3: pos=palm
	bloom(pos,glow,.394 if cast else .291)
	sparks(pos,15 if hero else 7,.435,glow)
	if cast:
		if id%4!=3:
			bloom(palm+Vector3(0,.045,.126),glow*.811,.271,false)
		if strike>.003:
			var n=Vector3(0,0,.116+maxf(0.,qtime-beat)*2.26)
			var r=.324+.162*(qtime-beat)+.143*strike
			seal(pos+n,Vector3.RIGHT,Vector3.UP,r,strike,qtime*1.56)
	if hero and strike>.02 and id%4!=3:
		for i in 5:
			var angle=TAU*i/5.+qtime*3.
			var p=pos+Vector3(.16*cos(angle),.16*sin(angle),.15)
			var dir=Vector3(cos(angle)*.245,sin(angle)*.245,.862)
			ray(p,p+dir*strike,.023,flash(tip,strike))

func update_pose():
	var clip=motion.clip
	if not enabled or clip not in ["Attack","Cast","Victory","Entry"] or (not hero and clip=="Entry"):
		visible=false
		return
	var camera=get_viewport().get_camera_3d()
	if not camera:
		visible=false
		return
	var axes=global_transform.basis.orthonormalized().inverse()*camera.global_basis
	right=axes.x
	up=axes.y
	forward=axes.z
	qtime=motion.elapsed
	var cast=clip=="Cast"
	vertices.clear()
	colours.clear()
	if clip=="Victory" or clip=="Entry":
		var k=pulse(.27,.682,1.623) if clip=="Victory" else pulse(.054,.337,.795)
		sparks(Vector3(0,1.545,0),26 if hero else 12,1.228,k)
	elif id==14:
		var t=.601 if cast else .3
		slash(R,-1,pulse(t*.47,t,t*1.583))
		slash(L,1,pulse(t*.923,t*1.414,t*1.983))
	elif id%4==0:
		if cast:
			var k=pulse(.176,.651,1.217)
			var g=joint(L)
			var at=g*Vector3(-.048,-.089,.305)
			seal(at,g.basis.x,g.basis.y,.636+.073*k,k,qtime*.97)
			sparks(at,16 if hero else 8,.758,k)
			bloom(at,k,.43,false)
		else:
			slash(R,-1,pulse(.151,.325,.618))
	elif id%4==2:
		arrow(cast)
	else:
		spell(cast)
	if cast:
		var s=pulse(.091,.619,1.197)
		var r=1.176*smoothstep(.01,.4,qtime)
		if s>.003 and hero:
			var floor_y=.021
			seal(Vector3(0,floor_y,0),Vector3.RIGHT,Vector3.BACK,r,.921*s,-qtime*1.532)
			sparks(Vector3(0,.411,0),21,1.274,s)
	if mesh.get_surface_count():
		mesh.clear_surfaces()
	visible=vertices.size()>0
	if visible:
		var a=[]
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX]=vertices
		a[Mesh.ARRAY_COLOR]=colours
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE)

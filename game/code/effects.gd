extends "res://code/session.gd"
## Combat events arrive in fixed-step order. Camera projection keeps particles anchored to the 3D actors.
func update_play(dt):
	tm+=dt
	tooltip_age+=dt
	notice_left=maxf(0.,notice_left-dt)
	benefit_timer=maxf(0.,benefit_timer-dt)
	if modal=="gallery" and gallery_mode==0:
		exhibit.tick(dt,(fixed_angle>=0 and not exhibit.showcase) or exhibit.closeup,auto_spin)
	if nav!="game" or modal!="":
		return
	inspect()
	if paused and fighting:
		return
	var elapsed=dt
	if fighting and not sim.done:
		var delta=minf(.18,dt)*cfg.speed
		bank+=delta
		while bank>=B.DT and not sim.done:
			sim.step()
			board.all_motions(sim)
			process_events()
			bank-=B.DT
		elapsed=delta
	elif fighting and sim.done:
		if finished_in==0. and sim.won:
			for actor in board.combatants:
				actor.celebrate()
		finished_in+=dt
		if finished_in>=.56:
			finish_battle()
	if preparing or fighting:
		board.tick(elapsed)
	shake=maxf(0.,shake-dt*4.)
	for i in range(fx.size()-1,-1,-1):
		fx[i].age+=elapsed
		if fx[i].age>fx[i].life:
			fx.remove_at(i)

func log_cast(a):
	var k=a.id
	var nameplate=C.SPELLS[k] if k<C.TOTAL else C.FOE_SPELLS[k-C.TOTAL]
	events_log.push_front({"id":k,"time":sim.ticks*B.DT,"text":nameplate})
	if events_log.size()>7:
		events_log.pop_back()

func process_events():
	var count=0
	for ev in sim.events:
		var a=board.combatants[ev.who] if ev.who>=0 else null
		var b=board.combatants[ev.to] if ev.to>=0 else null
		var pos=board.project(a.position+Vector3.UP*a.height*.50) if a else Vector2.ZERO
		var to=board.project(b.position+Vector3.UP*b.height*.59)
		var ground=board.project(b.position)
		var tint=a.color if a else MINT
		var spread=float(posmod(sim.ticks*83+ev.who*31+count*7,32))-16.
		match ev.kind:
			"jump":
				var landing=board.project(Stage.point(sim.units[ev.who].pos))
				add_fx("runes",landing,tint,ev.value*B.DT+.26,Vector2.ZERO,"",.79)
				add_fx("arc",pos,Color("ffd2ed"),ev.value*B.DT,landing)
			"passive":
				if sim.units[ev.who].procs==1 or ev.note in ["镜遁","掠潮","黑棘绽放"]:
					add_fx("name",board.project(a.position+Vector3.UP*a.height),MINT,.83,Vector2.ZERO,ev.note)
			"attack":
				if sim.units[ev.who].reach>1:
					var early=ev.value*B.DT*.60 if a.motion else 0.
					add_fx("bolt",pos,tint,ev.value*B.DT-early+.047,to)
					if early>0.:
						fx.back().age=-early
						fx.back()["source"]=a
				else:
					add_fx("cut",pos,tint,.235,to)
			"cast":
				sound.play("cast",.8)
				log_cast(a)
				var cap=board.project(a.position+Vector3.UP*a.height)
				var title=C.SPELLS[a.id] if a.id<C.TOTAL else C.FOE_SPELLS[a.id-C.TOTAL]
				if a.id<C.TOTAL or a.id>=C.TOTAL+6:
					add_fx("name",cap+Vector2(0,-33),tint,.98,Vector2.ZERO,title)
				add_fx("runes",board.project(a.position),tint,.626,Vector2.ZERO,"",1.05)
			"burst","echo":
				var aoe=1.25 if a.id in [0,1,4,5,9,18,20,21,26,29,31,33,34,36,37] else .73
				if a.id in [0,3,4,8,12,18,20,23,25,28,32,34]:
					ground=board.project(a.position)
					tint=MINT if a.id in [3,8,23,28,32] else ACCENT
				if a.id in [1,5,9,21,26,33,36,37,38]:
					add_fx("comet",ground,tint,.547,Vector2.ZERO,"",1.12 if a.id!=C.TOTAL+8 else 2.9)
				elif a.id in [2,6,10,13,14,15,16,17,19,22,24,27,29,30,35]:
					add_fx("lightning",pos,tint,.33,to)
				if a.id>=C.TOTAL+6 or a.id==5:
					shake=.83
				add_fx("nova",ground,tint,.671,Vector2.ZERO,"",aoe if ev.kind!="echo" else .82)
			"extra":
				add_fx("bolt",pos,tint,.212,to,"",1.25)
			"hurt":
				if count<3 and ev.note!="burn":
					sound.play("hit",.76)
				var crit=ev.note=="crit"
				var color=SHINE if not crit else GOLD
				if ev.note=="burn":
					color=Color("ffae69")
				elif b.id<C.TOTAL:
					color=Color("ffb7b1")
				if ev.note!="burn":
					add_fx("sparks",to,tint,.27,Vector2.ZERO,"",1.34 if crit else .75)
				if cfg.numbers:
					var drift=Vector2(22. if b.id<C.TOTAL else -24.,-6.-12.*(count%3))
					add_fx("number",to+drift+Vector2(spread,0),color,.705,Vector2(spread*.56,-49.),str(ev.value)+("!" if crit else ""),1.33 if crit else 1.)
				count+=1
			"guard","heal":
				var c=MINT if ev.kind=="heal" else ACCENT
				if cfg.numbers and ev.value>0:
					add_fx("number",to+Vector2(-28,5),c,.813,Vector2(-7,-41),("+" if ev.kind=="heal" else "◇")+str(ev.value))
				if ev.kind=="heal":
					sound.play("heal")
				add_fx(ev.kind,to,c,.586)
			"fall":
				sound.play("fall")
				add_fx("vanish",to,b.color,.617)
			"stun":
				add_fx("stun",to+Vector2(0,-30),GOLD,.85)

func ellipse(p,rx,ry,tint,thick=1.3,start=0.,end=TAU,steps=42):
	var points=PackedVector2Array()
	for i in steps+1:
		var a=lerpf(start,end,i/float(steps))
		points.append(p+Vector2(cos(a)*rx,sin(a)*ry))
	draw_polyline(points,tint,thick,true)

func spark_trail(a,b,tint,width=3.):
	ray(a,b,col(tint,.26),width*2.4)
	ray(a,b,col(tint,.77),width*1.32)
	ray(a,b,col(SHINE,.9),width*.38)

func clear_area(r:Rect2):
	for area in marker_boxes:
		if r.intersects(area):
			return false
	return true

func marker_position(p:Vector2,e,extent:Vector2):
	p.y=clampf(p.y,97.,613.)
	var shift=e.get("shift",Vector2.ZERO)
	if not e.has("shift"):
		var dir=-1. if e.a.x<800 else 1.
		for sx in [0,48,-48,80,-80,112,-112]:
			for sy in [0,-24,24,-48,48]:
				var off=Vector2(dir*sx,sy)
				var center=p+off
				if center.y<94 or center.x<282 or center.x>1317 or center.y>615:
					continue
				if clear_area(Rect2(center-extent*.5,extent)):
					shift=off
					e.shift=shift
					break
			if e.has("shift"):
				break
	var center=p+shift
	center.y=clampf(center.y,94.,615.)
	marker_boxes.append(Rect2(center-extent*.5,extent))
	return center

func draw_magic():
	for e in fx:
		if e.age<0.:
			continue
		if e.has("source"):
			var actor=e.source
			if is_instance_valid(actor) and actor.death<0.:
				var joint=actor.ribbons.joint("Hand_R" if C.ROLE[actor.id]==3 else "Grip_L")
				var launch=joint.origin
				if C.RIG[actor.id] in [5,9]: launch=joint*Vector3(.072,.884,-.156)
				if C.RIG[actor.id] in [2,6,10]: launch+=Vector3(0,0,.46)
				e.a=board.project(actor.model.global_transform*launch)
			e.erase("source")
		var u=clampf(e.age/e.life,0.,1.)
		var v=1.-u
		var p=e.a
		var alpha=1.-smoothstep(.38,1.,u)
		var color=col(e.c,alpha)
		var radius=e.scale
		var t=e.age
		match e.type:
			"number":
				p+=e.b*(1.-pow(1.-u,2.))
				p=marker_position(p,e,Vector2(9.+12.*e.text.length(),25.)*radius)
				middle(e.text,p.x,p.y,roundi((16+sin(PI*sqrt(u))*3)*radius),color,bold,96,4)
			"name":
				p.y=maxf(68.,p.y-u*28.)
				var w=word_size(e.text,15,bold)+19.
				p=marker_position(p,e,Vector2(w,26))
				rect(p.x-w*.5,p.y-12,w,24,col(OBSIDIAN,.81*alpha))
				stroke(p.x-w*.5,p.y+11,p.x+w*.5,p.y+11,color)
				middle(e.text,p.x,p.y-1,15,color,bold)
			"arc":
				for j in 6:
					var u1=clampf(u-.044*j,0.,1.)
					var u2=clampf(u1-.044,0.,1.)
					var a=p.lerp(e.b,u1)-Vector2.UP*(-280.*u1*(1.-u1))
					var b=p.lerp(e.b,u2)+Vector2.UP*280.*u2*(1.-u2)
					spark_trail(a,b,col(e.c,(1.-j*.15)*alpha),3.2-j*.39)
			"bolt":
				var tip=p.lerp(e.b,u)
				tip.y-=sin(PI*u)*21.
				var tail=p.lerp(e.b,maxf(.0,u-.242))
				tail.y-=sin(PI*maxf(.0,u-.242))*21.
				spark_trail(tail,tip,color,3.5*radius)
				glow(tip.x,tip.y,21*radius,21*radius,col(e.c,.67))
				draw_circle(tip,4.2*radius,SHINE)
				icon("spark",tip.x,tip.y,21.5*radius,Color.WHITE)
			"cut":
				var middle_point=p.lerp(e.b,.77)
				var a=(e.b-p).angle()
				draw_arc(middle_point,26.,a-1.28+1.54*u,a+1.34*u,14,color,5.1*alpha,true)
				draw_arc(middle_point,27.,a-1.1+1.59*u,a+1.23*u,14,col(SHINE,alpha),1.7,true)
			"comet":
				glow(p.x,p.y-32*radius,86*radius,116*radius,col(e.c,alpha*.34))
				for j in 4:
					var q=Vector2(p.x+radius*(j-1.5)*19,p.y+(j%2)*9-9)
					var top=q-Vector2(-4,v*181*radius)
					var w=(15. if j<3 else 7.)*radius*maxf(.02,v)
					gradient(Rect2(top.x-w*.5,top.y,w,q.y-top.y),col(e.c,0.),col(e.c,alpha*.86))
					if j<3:
						icon("spark",top.x,top.y,32*v,color)
			"runes","nova","merge":
				var r=radius*(32.+57.*(1.-v*v))
				var angle=2.1*u
				ellipse(p,r,.543*r,color,2.4)
				ellipse(p,r*.87,.465*r,col(e.c,alpha*.67),1.45)
				glow(p.x,p.y,r*1.22,r*.71,col(e.c,alpha*.36))
				for j in 8:
					var a=TAU*j/8.+angle
					var q=p+Vector2(cos(a)*r,sin(a)*r*.543)
					diamond(q.x,q.y,4.,color,1.43)
					if e.type!="runes":
						var high=q-Vector2(0,(27.+18*sin(5*j))*u+15.)
						icon("spark",high.x,high.y,13,color)
				if e.type=="merge":
					for j in 12:
						var q=p+Vector2(sin(j*2.)*62.*u,-u*(125.+52.*cos(j*5.)))
						icon("star",q.x,q.y,13,color)
			"sparks","vanish","heal":
				var scatter=1.58 if e.type=="vanish" else 1.
				glow(p.x,p.y,36*radius,39*radius,col(e.c,alpha*.53))
				for j in 7:
					var a=TAU*j/7.+p.x*.15
					var dir=Vector2(cos(a),sin(a))
					var q=p+dir*(8.+u*(24+7*sin(j*4.)))*radius*scatter
					if e.type=="sparks":
						ray(q,q-dir*9.*alpha,color,1.96)
					elif e.type=="heal":
						icon("plus",q.x,q.y-u*19.,13,color)
					else:
						icon("spark",q.x,q.y-u*37.,17,col(e.c,alpha))
			"stun":
				ellipse(p,18.,6.,color,1.2)
				for j in 3:
					var phase=j*TAU/3.+t*5.
					icon("star",p.x+19*cos(phase),p.y+6*sin(phase),13,color)
			"guard":
				glow(p.x,p.y,46,54,col(e.c,alpha*.39))
				icon("shield",p.x,p.y-21.*u,34*radius,color)
			"lightning":
				var done=p
				for j in 7:
					var q=p.lerp(e.b,(j+1)/7.)
					if j<6:
						q.y+=13*sin(j*41.+floorf(t*25.))
					ray(done,q,color,3.7*alpha)
					ray(done,q,col(SHINE,alpha),1.42*alpha)
					done=q

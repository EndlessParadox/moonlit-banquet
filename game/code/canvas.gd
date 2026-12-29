extends Control
## A fixed logical canvas scales with the window. All drawing and hit tests use the same coordinates.
const C=preload("res://code/codex.gd")
const E=preload("res://code/equipment.gd")
const P=preload("res://code/passives.gd")
const BRUSH=preload("res://fonts/MaShanZheng-Regular.ttf")
const COVER=preload("res://art/cover.png")
const TERRACE=preload("res://art/boards/terrace.png")
const SHEETS=[preload("res://art/units/squad_0.png"),preload("res://art/units/squad_1.png"),preload("res://art/units/squad_2.png"),preload("res://art/units/squad_3.png")]
const SCREEN=Rect2(0,0,1600,900)
const GOLD=Color("ffd591")
const SHINE=Color("fff0cd")
const COPPER=Color("b8905d")
const TEXT=Color("faf5ec")
const SOFT=Color("c4cde5")
const MUTED=Color("98a5c4")
const DIM=Color("737fa1")
const INK=Color("1b1b37")
const OBSIDIAN=Color("0c1024")
const FRAME=Color("526282")
const ACCENT=Color("91d9ff")
const MINT=Color("80e6c1")
const ROSE=Color("ff8996")
const LILAC=Color("c6aeff")
const PANEL=Color("121a35ee")
const PAPER=Color("f6eddf")
const NONE=-1000
var sans=SystemFont.new()
var bold=SystemFont.new()
var roman=SystemFont.new()
var ital=SystemFont.new()
var brush=BRUSH
var sigils={}
var styles={}
var gradients={}
var zones=[]
var cursor=Vector2(-100,-100)
var tip_text=""
var tip_id=""
var tooltip_age=0.
var input_block=false
var mouse_key=""
var mouse_arg=-1
var mist:GradientTexture2D
var tm=0.
var running_time=0.
var nav="title"
var modal=""
var hovered={}
var is_drag=false
var showing_tips=true

func initialize_canvas():
	sans.font_names=["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","SimHei"]
	bold.font_names=sans.font_names
	bold.font_weight=690
	roman.font_names=["Georgia","Times New Roman","Microsoft YaHei"]
	ital.font_names=roman.font_names
	ital.font_italic=true
	mist=GradientTexture2D.new()
	mist.width=192
	mist.height=192
	mist.gradient=Gradient.new()
	mist.gradient.offsets=PackedFloat32Array([0.,.27,.6,1.])
	mist.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.59),Color(1,1,1,.17),Color(1,1,1,0)])
	mist.fill=GradientTexture2D.FILL_RADIAL
	mist.fill_from=Vector2(.5,.5)
	mist.fill_to=Vector2(1.,.5)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func col(c,opacity=1.):
	return Color(c,opacity)

func word_size(s,n,font=null):
	if not font:
		font=sans
	return font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n).x

# Text positions always refer to the optical vertical middle. align 0/1/2 is left/center/right.
func txt(s,x,y,n=18,c=TEXT,font=null,align=0,width=-1,outline=0):
	if not font:
		font=sans
	var text=str(s)
	var w=word_size(text,n,font)
	if w>width and width>0:
		n=maxi(10,floori(n*width/w))
		w=word_size(text,n,font)
	var origin=Vector2(roundf(x-w*align*.5),roundf(y+(font.get_ascent(n)-font.get_descent(n))*.5))
	if outline>0:
		draw_string_outline(font,origin,text,HORIZONTAL_ALIGNMENT_LEFT,-1,n,outline,Color("0a0c20db"))
	draw_string(font,origin,text,HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)

func middle(s,x,y,n=18,c=TEXT,font=null,w=-1,outline=0):
	txt(s,x,y,n,c,font,1,w,outline)

func end_text(s,x,y,n=18,c=TEXT,font=null,w=-1):
	txt(s,x,y,n,c,font,2,w)

func lines_for(s,n,w,font=null):
	if not font:
		font=sans
	var rows=[]
	var current=""
	var cursor_pos=0
	while cursor_pos<s.length():
		var ch=s[cursor_pos]
		cursor_pos+=1
		# A decimal or percentage must stay intact, including in the narrow board inspector.
		if ch in "0123456789+−-":
			while cursor_pos<s.length() and s[cursor_pos] in "0123456789.%％":
				ch+=s[cursor_pos]
				cursor_pos+=1
		if ch=="\n":
			rows.append(current)
			current=""
			continue
		if word_size(current+ch,n,font)>w and current!="" and ch not in "，。！？、：％%）】〉”":
			rows.append(current)
			current=""
		if ch!=" " or current!="":
			current+=ch
	if current!="":
		rows.append(current)
	return rows

func paragraph(s,x,y,n,c,w,gap=0,font=null,align=0):
	var parts=lines_for(s,n,w,font)
	var h=gap if gap>0 else n+8
	for j in parts.size():
		txt(parts[j],x,y+h*j,n,c,font,align,w+5)
	return y+parts.size()*h

func stroke(x,y,u,v,c=FRAME,w=1.):
	draw_line(Vector2(x,y),Vector2(u,v),c,w,true)

func ray(a,b,c,w=1.):
	draw_line(a,b,c,w,true)

func diamond(x,y,r,c=GOLD,k=1.):
	draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r*k),Vector2(x+r,y),Vector2(x,y+r*k)]),c)

func rect(x,y,w,h,c):
	if w>0 and h>0:
		draw_rect(Rect2(x,y,w,h),c)

func style(fill,border=Color.TRANSPARENT,rounding=8,bw=1,shadow=0):
	var key=[fill,border,rounding,bw,shadow]
	if not styles.has(key):
		var st=StyleBoxFlat.new()
		st.bg_color=fill
		st.border_color=border
		st.set_corner_radius_all(rounding)
		st.set_border_width_all(bw if border.a>.001 else 0)
		st.corner_detail=6
		if shadow>0:
			st.shadow_color=Color("07081888")
			st.shadow_size=shadow
			st.shadow_offset=Vector2(0,shadow/3.)
		if styles.size()>440:
			styles.clear()
		styles[key]=st
	return styles[key]

func box(r,fill,border=Color.TRANSPARENT,rounding=8,bw=1,shadow=0):
	draw_style_box(style(fill,border,rounding,bw,shadow),r)

func gradient(r,a,b,vertical=true):
	var key=[a,b,vertical]
	if not gradients.has(key):
		var g=GradientTexture2D.new()
		g.width=4 if vertical else 96
		g.height=96 if vertical else 4
		g.fill_from=Vector2.ZERO
		g.fill_to=Vector2(0,1) if vertical else Vector2(1,0)
		g.gradient=Gradient.new()
		g.gradient.colors=PackedColorArray([a,b])
		gradients[key]=g
	draw_texture_rect(gradients[key],r,false)

func glow(x,y,w,h,c):
	draw_texture_rect(mist,Rect2(x-w,y-h,w*2.,h*2.),false,c)

func icon(key,x,y,n=22,c=TEXT):
	if not key:
		return
	if not sigils.has(key):
		sigils[key]=load("res://art/sigils/%s.svg"%key)
	if sigils[key]:
		draw_texture_rect(sigils[key],Rect2(roundf(x-n*.5),roundf(y-n*.5),n,n),false,c)

func jewel(x,y,n=15,c=GOLD):
	diamond(x,y,n*.17,c,3.1)
	diamond(x,y,n*.5,c,.34)
	draw_arc(Vector2(x,y),n*.29,0.,TAU,24,c,1.15,true)

func split(x,y,w,c=COPPER):
	gradient(Rect2(x-w*.5,y,w*.5-9,1.25),col(c,0),c,false)
	gradient(Rect2(x+9,y,w*.5-9,1.25),c,col(c,0),false)
	jewel(x,y,13,c)

func corners(r,c=COPPER,long_side=23):
	for k in [-1,1]:
		for j in [-1,1]:
			var p=r.get_center()+r.size*.5*Vector2(k,j)
			var a=Vector2(-k,0)
			var b=Vector2(0,-j)
			ray(p+a*long_side,p+a*5,c,1.45)
			ray(p+b*long_side,p+b*5,c,1.45)
			ray(p+a*5,p+b*5,c,1.45)
			diamond(p.x-k*6,p.y-j*6,2.3,c)
			ray(p+a*16,p+b*16,col(c,.46),1.)

func panel(r,bg=PANEL,border=Color("7d6e68"),ornate=false,shadow=9):
	box(r,bg,border,10,1,shadow)
	gradient(Rect2(r.position+Vector2(7,1),Vector2(r.size.x-14,56)),Color("b0ace615"),Color("b0ace600"))
	if ornate:
		box(r.grow(-5),Color.TRANSPARENT,Color("b399774a"),7)
		corners(r.grow(-6),Color("d4b17a"),28)

func ornament(x,y,n=62):
	var p=Vector2(x,y)
	glow(x,y,n,n,Color("fdb67022"))
	draw_arc(p,n*.62,0,TAU,80,col(COPPER,.75),1.2,true)
	draw_arc(p,n*.705,-.7,PI+.7,64,col(GOLD,.46),1.,true)
	for j in 8:
		var a=TAU*j/8.
		var q=p+Vector2(cos(a),sin(a))*n*.623
		diamond(q.x,q.y,3.4 if j%2==0 else 2.,GOLD)
	icon("moon",x,y,n*.81,SHINE)
	for side in [-1,1]:
		stroke(x+n*.74*side,y,x+n*1.56*side,y,col(COPPER,.72))
		diamond(x+n*1.65*side,y,3,GOLD)

func star_row(x,y,count,n=15,c=GOLD,back=false):
	if back:
		box(Rect2(x-(n+1)*count*.5-5,y-.5*n-2,(n+1)*count+10,n+4),Color("171128de"),Color("59415c"),6)
	for i in count:
		icon("star",x+(i-(count-1)*.5)*(n+1),y,n,c)

func gauge(r,v,c,track=Color("070c20aa")):
	box(r,track,Color.TRANSPARENT,roundi(r.size.y*.45))
	if v>0.:
		var d=r.grow(-1)
		d.size.x=maxf(2.,d.size.x*clampf(v,0.,1.))
		box(d,c,Color.TRANSPARENT,mini(roundi(d.size.y*.45),roundi(d.size.x*.42)))

func portrait(id,r,zoom=.51,offset=.012,shade=Color.WHITE):
	if id<0 or id>=C.TOTAL:
		return
	var pic=SHEETS[id/8]
	var cell=pic.get_size()/Vector2(4.,2.)
	var start=Vector2(id%4,(id%8)/4)*cell
	if zoom>.9:
		var scale_to=minf(r.size.x/cell.x,r.size.y/cell.y)
		var d=cell*scale_to
		draw_texture_rect_region(pic,Rect2(r.get_center()-d*.5,d),Rect2(start,cell),shade)
		return
	var w=minf(.993,zoom)
	var h=w*(r.size.y/r.size.x)*cell.x/cell.y
	if h>.992:
		w*=.992/h
		h=.992
	var min_x=clampf((.523 if id%2==0 else .477)-w*.5,.003,.997-w)
	var min_y=clampf(.349+offset-h*.5,.004,.996-h)
	draw_texture_rect_region(pic,r,Rect2(start+cell*Vector2(min_x,min_y),cell*Vector2(w,h)),shade)

func badge(id,r,rank=0,hot=false,fill=true):
	var c=Color(C.COLORS[C.COST[id]-1])
	if fill:
		box(r,INK.lerp(C.hue(C.HOUSE[id]),.24),c if hot else col(c,.49),6,2 if hot else 1)
		glow(r.get_center().x,r.get_center().y,r.size.x*.5,r.size.y*.5,col(c,.29))
	portrait(id,r.grow(-2),.487)
	if rank>0:
		star_row(r.get_center().x,r.end.y-3,rank,12,GOLD,true)

func region(r,key="",arg=-1,tip="",enabled=true):
	if input_block:
		return false
	var zone={"r":r,"key":key,"arg":arg,"tip":tip,"enabled":enabled}
	zones.append(zone)
	if not r.has_point(cursor):
		return false
	hovered=zone
	return true

func hit(point:Vector2):
	for i in range(zones.size()-1,-1,-1):
		if zones[i].r.has_point(point):
			return zones[i]
	return {}

func tile_button(r,label,key,arg=-1,variant="normal",symbol="",size_px=19,tip="",enabled=true):
	var hot=region(r,key,arg,tip,enabled) and enabled
	var center=r.get_center()
	var pressing=mouse_key==key and mouse_arg==arg
	if pressing and hot:
		r=r.grow(-1)
		center.y+=1
	var fill=Color("202947") if not hot else Color("374569")
	var border=Color("586689") if not hot else SHINE
	var foreground=SOFT if not hot else TEXT
	var prom=variant=="gold"
	if prom:
		fill=Color("eec079") if not hot else Color("ffdc8c")
		foreground=Color("352138")
		border=Color("fff0c1")
	elif variant=="choice":
		fill=Color("403448") if not hot else Color("52425a")
		border=GOLD
		foreground=SHINE
	elif variant=="sale":
		fill=Color("512a44") if not hot else Color("71394a")
		border=Color("bb6376") if not hot else ROSE
		foreground=Color("ffbec1")
	elif variant=="glass":
		fill=Color("0d1430c9") if not hot else Color("31385bee")
		border=Color("b3936a") if not hot else GOLD
		foreground=SHINE
	elif variant=="faint":
		fill=Color("2b3658b0") if hot else Color("1b25403d")
		border=Color("697899") if hot else Color("61719942")
	elif variant=="jade":
		fill=Color("183846") if not hot else Color("255665")
		foreground=MINT
		border=Color("458e93") if not hot else MINT
	if not enabled:
		fill=Color("1b233a")
		foreground=DIM
		border=Color("364362")
	if hot and prom:
		glow(center.x,center.y,r.size.x*.78,r.size.y*1.6,Color("ffbd6839"))
	box(r,fill,border,7,1,6 if prom else 0)
	if prom and enabled:
		gradient(Rect2(r.position+Vector2(5,1),r.size-Vector2(10,2)),Color("fff4c972"),Color("de7b3921"))
		box(r.grow(-4),Color.TRANSPARENT,Color("77452f73"),5)
		diamond(r.position.x+13,center.y,2.35,Color("874633"))
		diamond(r.end.x-13,center.y,2.35,Color("874633"))
	var offset=0.
	if symbol!="":
		var icon_size=size_px+2
		if label!="":
			offset=(icon_size+8)*.5
			icon(symbol,center.x-(word_size(label,size_px,bold)+8)*.5,center.y,icon_size,foreground)
		else:
			icon(symbol,center.x,center.y,icon_size,foreground)
	if label!="":
		middle(label,center.x+offset,center.y,size_px,foreground,bold,r.size.x-2*offset-12)
	return hot

func square(x,y,glyph,key,arg=-1,tooltip="",w=42,kind="normal"):
	return tile_button(Rect2(x-w*.5,y-w*.5,w,w),"",key,arg,kind,glyph,roundi(w*.474),tooltip)

func tag(x,y,text,c,n=16,glyph=""):
	var w=word_size(text,n,bold)+(n+8 if glyph else 0)+22
	box(Rect2(x,y-15,w,30),col(c,.117),col(c,.26),5)
	if glyph:
		icon(glyph,x+19,y,n+2,c)
	txt(text,x+(n+19 if glyph else 11),y,n,c,bold)
	return x+w

func bond_tag(x,y,k,n=16):
	return tag(x,y,C.BONDS[k],C.hue(k),n,C.SEALS[k])

func shine_fx(title_screen=false):
	var w=1600.
	for i in (64 if title_screen else 31):
		var phase=sin(i*519.25)
		var x=fposmod(i*93.133+phase*450.+16.*sin(tm*.4+i*.92),w)
		var y=855.-fposmod(i*317.4+tm*(6.+4.*phase),825.)
		if not title_screen and x>335 and x<1265 and y>120.:
			continue
		var pulse=.52+.45*sin(tm*(1.+.3*phase)+i)
		var c=col(GOLD if i%4!=0 else ACCENT,pulse*.84)
		var r=2.+maxf(.0,phase)*4.
		glow(x,y,r*2.2,r*2.2,col(c,pulse*.32))
		if i%3==0:
			icon("spark",x,y,r*1.73,c)
		else:
			draw_circle(Vector2(x,y),r*.245,c)

func hint(text):
	if text=="":
		return
	var split_text=text.split("|",true,1)
	var body=split_text[1] if split_text.size()>1 else ""
	var w=clampf(word_size(split_text[0],17,bold)+42,164,354) if body=="" else 348.
	var rows=lines_for(body,16,w-34)
	var h=47+25*rows.size()+4*int(rows.size()>0)
	var pos=cursor+Vector2(19,22)
	if pos.x+w>1588.:
		pos.x=cursor.x-w-15
	if pos.y+h>892.:
		pos.y=cursor.y-h-19
	pos.x=clampf(pos.x,12,1588.-w)
	pos.y=clampf(pos.y,12,888.-h)
	var r=Rect2(pos,Vector2(w,h))
	box(r,Color("0d132bf9"),Color("aa8e69"),8,1,10)
	txt(split_text[0],pos.x+16,pos.y+22,17,GOLD,bold,0,w-32)
	for j in rows.size():
		txt(rows[j],pos.x+16,pos.y+50+j*25,16,SOFT,sans,0,w-30)

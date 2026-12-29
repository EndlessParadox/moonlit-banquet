extends Node2D

const C = preload("res://code/codex.gd")
const BRUSH = preload("res://fonts/MaShanZheng-Regular.ttf")
const INK = Color("222136")
const DUST = Color("736f7b")
const PAPER = Color("faf7ef")
const GOLD = Color("b58d52")
const ACCENTS = ["b34531","355cb1","217254","764597","148883","ad6426"]
var index=5
var models:Texture2D
var normal=SystemFont.new()
var bold=SystemFont.new()
var roman=SystemFont.new()

func _init():
	normal.font_names=["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC"]
	bold.font_names=normal.font_names
	bold.font_weight=700
	roman.font_names=["Georgia","Times New Roman","SimSun"]

func label_at(s,x,y,sz,col=INK,font=null,align=0):
	if not font:
		font=normal
	var w=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	draw_string(font,Vector2(round(x-w*.5*align),round(y)),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func stroke(x,y,xx,yy,col=GOLD,w=2):
	draw_line(Vector2(x,y),Vector2(xx,yy),col,w,true)

func diamond(x,y,r,c=GOLD,k=1.0):
	draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r*k),Vector2(x+r,y),Vector2(x,y+r*k)]),c)

func flower(x,y,r,c=GOLD):
	diamond(x,y,r*.32,c,3.1)
	diamond(x,y,r,c,.32)
	draw_arc(Vector2(x,y),r*.664,0,TAU,48,c,2,true)

static func guide_x(id,side):
	# Nocked arrows extend to the side. Keep the same 336 px head unit
	# while giving the bow room inside each 930 px transparent cut.
	return 570+930*side+(side-1)*(42 if C.RIG[id] in [2,10] else 0)

func _draw():
	if index<0:
		poster()
		return
	var k=C.kinds(index)
	var hue=Color(ACCENTS[k[0]])
	draw_rect(Rect2(0,0,3000,1800),PAPER)
	draw_rect(Rect2(0,0,3000,12),hue)
	draw_rect(Rect2(0,1646,3000,154),Color("eee9e0"))
	draw_rect(Rect2(64,58,139,108),INK)
	label_at("%02d"%(index+1),133,136,70,PAPER,roman,1)
	label_at(C.NAMES[index],249,144,99,INK,BRUSH)
	var tx=249+99*C.NAMES[index].length()+42
	stroke(tx-1,78,tx-1,152,GOLD,2.4)
	label_at(C.ALIAS[index],tx+41,109,39,hue,bold)
	label_at(C.LATIN[index].to_upper(),tx+41,155,30,DUST,roman)
	label_at("魔女夜宴",2931,120,80,INK,BRUSH,2)
	label_at("M O O N L I T    C O V E N",2930,161,24,DUST,roman,2)
	flower(1499,111,44,hue)
	stroke(1180,111,1426,111,GOLD)
	stroke(1572,111,1818,111,GOLD)
	diamond(1171,111,7,hue)
	diamond(1827,111,7,hue)
	stroke(64,204,2936,204,Color("c2b4a3"))
	for i in 4:
		var y=1504-336*i
		draw_dashed_line(Vector2(153,y),Vector2(2914,y),Color("ded9d3"),1.9,16.0,true,true)
		stroke(95,y,139,y,hue)
		label_at(str(i),66,y+10,29,hue,roman,1)
		if i<3:
			stroke(116,y-3,116,y-333,Color("cabda9"))
			stroke(103,y-168,129,y-168,Color("cabda9"))
	for i in 3:
		var x=guide_x(index,i)
		draw_dashed_line(Vector2(x,245),Vector2(x,1504),Color("ece6dc"),2,10,true,true)
		draw_set_transform(Vector2(x,1504),0,Vector2(1,.097))
		draw_circle(Vector2(0,0),236,Color("ded8d3"))
		draw_set_transform(Vector2.ZERO)
		label_at(["正  面","侧  面","背  面"][i],x-28,1593,36,INK,bold,2)
		diamond(x,1580,6,GOLD,1.66)
		label_at(["FRONT","PROFILE","BACK"][i],x+28,1591,29,DUST,roman)
	if models:
		draw_texture(models,Vector2.ZERO)
	stroke(0,1646,3000,1646,Color("dcd1c3"))
	label_at(C.BONDS[k[0]]+"   /   "+C.BONDS[k[1]],82,1743,44,hue,bold)
	stroke(472,1698,472,1754,GOLD)
	label_at("专属魔法",533,1739,33,DUST)
	label_at(C.SPELLS[index],707,1743,44,INK,bold)
	label_at("三头身     ·     正交投影     ·     头饰不计入身高",2919,1740,36,DUST,normal,2)

func poster():
	draw_rect(Rect2(0,0,3200,4800),PAPER)
	draw_rect(Rect2(0,0,2560,223),INK)
	label_at("魔女夜宴",96,157,132,Color("ffe3a7"),BRUSH)
	label_at("月蚀之塔    /    魔女图鉴",714,145,52,Color("f1dfc5"),bold)
	label_at("M O O N L I T    C O V E N",3088,132,38,Color("ebcca0"),roman,2)
	for j in C.TOTAL:
		var i=C.MEMBERS[j/5][j%5]
		var col=Color(ACCENTS[C.HOUSE[i]])
		var x=360+(j%5)*620
		var y=868+(j/5)*749
		draw_rect(Rect2(x-299,y-602,598,722),col.lerp(PAPER,.938))
		draw_set_transform(Vector2(x,y),0,Vector2(1,.088))
		draw_circle(Vector2(0,0),173,col.lerp(PAPER,.802))
		draw_set_transform(Vector2.ZERO)
		label_at("%02d"%(i+1),x-266,y-543,36,col,roman)
		diamond(x+241,y-553,11,col,1.38)
		label_at(C.NAMES[i],x-24,y+76,51,INK,bold,2)
		label_at(C.BONDS[C.HOUSE[i]]+" · "+C.BONDS[C.GUARD+C.ROLE[i]],x+18,y+72,35,col)
	if models:
		draw_texture(models,Vector2.ZERO)
	for i in 6:
		draw_rect(Rect2(0+534*i,4783,534,17),Color(ACCENTS[i]))

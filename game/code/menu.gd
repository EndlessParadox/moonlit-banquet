extends "res://code/workshop.gd"

const MOTTO=["燃尽长夜","摘星引潮","万物复苏","暗影追猎","乘浪破阵","聚砂成星"]
const ADVICE=["攻守齐备，适合初次登塔","抢先施法，控制敌人","持续回复，拖入持久战","压低血线，快速收割","开局提速，抢先集火","守住前排，后程发力"]
const RANK_HINT=["敌人较弱，起始金币更多","常规强度，考验配队与运营","强敌环伺，烛火与金币更少"]
const ENGLISH=["CINDERS","MOONLIGHT","EVERGREEN","NIGHTFALL","RIPTIDE","STARDUST"]

func title_screen():
	draw_texture_rect(COVER,SCREEN,false)
	gradient(Rect2(0,0,762,900),Color("080c2259"),Color("080c2200"),false)
	gradient(Rect2(0,753,1600,147),Color("080d1b00"),Color("080b2096"))
	shine_fx(true)
	var x=346.
	ornament(x,149,46)
	glow(x,256,337,138,Color("6f88e527"))
	middle(C.TITLE,x+3,266,124,Color("462c4c"),BRUSH)
	middle(C.TITLE,x,260,124,SHINE,BRUSH,554,3)
	middle("M  O  O  N  L  I  T      C  O  V  E  N",x,341,18,GOLD,roman)
	split(x,375,414,col(COPPER,.91))
	var y=428
	if has_profile:
		var resume=store.data.run
		tile_button(Rect2(x-175,y,350,65),"继续旅程","continue",-1,"gold","next",24)
		middle("第 %d 层    ·    %s    ·    %s"%[resume.stage,C.STAGES[resume.stage-1],C.DIFFICULTY[resume.difficulty]],x,y+91,16,SHINE,bold,371,3)
		y+=124
		tile_button(Rect2(x-175,y,350,54),"新旅程","choose",-1,"glass","plus",20)
		y+=69
	else:
		tile_button(Rect2(x-175,y,350,69),"开启旅程","choose",-1,"gold","next",25)
		y+=88
	tile_button(Rect2(x-175,y,168,54),"魔女图鉴","gallery",-1,"glass","book",18)
	tile_button(Rect2(x+7,y,168,54),"玩法指引","guide",0,"glass","help",18)
	y+=76
	tile_button(Rect2(x-85,y,170,41),"设 置","settings",-1,"faint","settings",17)
	square(1492,51,"sound" if cfg.volume>0 else "mute","mute",-1,"音效开关  ·  M",43,"glass")
	square(1549,51,"exit","exit",-1,"退出游戏",43,"glass")
	if store.data.runs:
		var top=store.data.best.max()
		icon("trophy",56,858,22,GOLD)
		txt("最高分  %d   ·   通关  %d 次"%[top,store.data.complete[0]+store.data.complete[1]+store.data.complete[2]],78,858,16,SHINE,bold)
	else:
		icon("hat",54,861,24,SHINE)
		txt("3D 自走棋    /    单人闯关",76,861,16,SHINE)
	end_text("月蚀之塔    ·    1.2",1558,861,16,SHINE)

func choose_screen():
	draw_texture_rect(TERRACE,SCREEN,false)
	rect(0,0,1600,900,Color("070c24af"))
	shine_fx(true)
	tile_button(Rect2(41,34,124,44),"返回","back",-1,"glass","back",17)
	tile_button(Rect2(1403,34,151,44),"玩法指引","guide",0,"glass","help",17)
	middle("选择初始契约",800,82,60,SHINE,BRUSH,-1,3)
	middle("两位魔女将与你一同出发。途中可以招募所有流派的伙伴。",800,144,19,SOFT)
	for i in C.STARTS.size():
		var h=C.hue(i)
		var pair_ids=C.STARTS[i]
		var a=pair_ids[0]
		var b=pair_ids[1]
		var r=Rect2(50+252*i,187,240,348)
		var cx=r.get_center().x
		var cy=r.get_center().y
		var hover=region(r,"pair",i,C.BONDS[i]+"  ·  "+C.SHORT_BOND[i][0]+"|"+C.SYNERGY[i])
		var on=pair==i
		if on:
			glow(cx,cy,285,286,col(h,.19))
		panel(r,OBSIDIAN.lerp(h,.157 if on else .075),h if on else (GOLD if hover else FRAME),on)
		glow(cx,310,175,136,col(h,.30 if on else .18))
		draw_arc(Vector2(cx,310),93,PI*.9,2.1*PI,42,col(h,.36),1.1,true)
		portrait(a,Rect2(cx-117,233,135,177),.968,.15)
		portrait(b,Rect2(cx-14,233,135,177),.966,.15)
		gradient(Rect2(cx-114,375,228,35),col(OBSIDIAN,0.),col(OBSIDIAN,.76))
		icon(C.SEALS[i],cx-96,217,23,h)
		txt(ENGLISH[i],cx-79,217,14,h,roman)
		if on:
			draw_circle(Vector2(cx+92,218),12.,h)
			icon("check",cx+92,218,16,INK)
		else:
			end_text("0"+str(i+1),cx+101,217,16,MUTED,roman)
		middle(C.BONDS[i]+"  ·  "+MOTTO[i],cx,426,24,h,bold)
		middle(C.NAMES[a]+"   ×   "+C.NAMES[b],cx,467,19,TEXT,bold)
		middle(ADVICE[i],cx,501,16,SOFT)
	for d in 3:
		var x=328+320*d
		var r=Rect2(x,575,304,79)
		var on=level==d
		var hover=region(r,"difficulty",d,"%s难度|%d 点初始烛火，%d 枚起始金币。"%[C.DIFFICULTY[d],C.BASE_LIFE[d],C.START_GOLD[d]])
		box(r,Color("453744") if on else PANEL,GOLD if on or hover else FRAME,8)
		icon(["candle","moon","magic"][d],x+39,615,31,GOLD if on else SOFT)
		txt(C.DIFFICULTY[d]+("  ·  推荐" if d==0 else ""),x+69,600,21,SHINE if on else TEXT,bold)
		txt(RANK_HINT[d],x+69,632,15,SOFT,sans,0,219)
		if on:
			icon("check",x+276,598,21,GOLD)
	var msg="%d 点烛火      ·      %d 枚金币      ·      12 层高塔      ·      3 位首领"%[C.BASE_LIFE[level],C.START_GOLD[level]]
	middle(msg,800,700,18,SOFT)
	tile_button(Rect2(636,750,328,66),"踏入月蚀之塔","start",-1,"gold","cross",24)
	if has_profile:
		middle("出发前将确认是否替换当前旅程",800,848,15,GOLD)
	else:
		middle("游戏将自动保存进度",800,848,15,MUTED)

func modal_frame(r,title,sub="",close=true):
	rect(0,0,1600,900,DARKEN)
	panel(r,Color("101731fc"),Color("c19e68"),true,24)
	gradient(Rect2(r.position+Vector2(15,10),Vector2(r.size.x-30,113)),Color("756dab20"),Color("756dab00"))
	var x=r.position.x+44
	var y=r.position.y+54
	txt(title,x,y,40,SHINE,BRUSH)
	if sub!="":
		txt(sub,x+word_size(title,40,BRUSH)+24,y+5,15,COPPER,roman)
	stroke(x,y+43,r.end.x-44,y+43,Color("635a67"))
	if close:
		square(r.end.x-54,y,"close","back",-1,"关闭  ·  Esc",40,"faint")

func gallery():
	modal_frame(Rect2(48,36,1504,828),"魔女图鉴","C O L L E C T I O N")
	tile_button(Rect2(432,68,164,47),"实机模型","art",0,"choice" if gallery_mode==0 and not exhibit.showcase and not exhibit.closeup else "faint","cube",18)
	tile_button(Rect2(606,68,168,47),"动作演示","action_tab",-1,"choice" if gallery_mode==0 and exhibit.showcase and not exhibit.closeup else "faint","fast",18,"八段动作，可逐帧查看  ·  X")
	tile_button(Rect2(784,68,170,47),"全身三视图" if sample_unit>=16 else "原画三视图","art",1,"choice" if gallery_mode==1 else "faint","image",18)
	tile_button(Rect2(964,68,170,47),"建模参考","art",2,"choice" if gallery_mode==2 else "faint","magic",18)
	tile_button(Rect2(1144,68,151,47),"面部表情","portrait_tab",-1,"choice" if gallery_mode==0 and exhibit.closeup else "faint","heart",18,"近看脸型与表情  ·  Z")
	square(1336,91,"left","cycle",-1,"上一位  ·  ←",37,"faint")
	middle("%02d / %d"%[sample_unit+1,C.TOTAL],1391,91,17,SOFT,roman)
	square(1445,91,"right","cycle",1,"下一位  ·  →",37,"faint")
	var id=sample_unit
	var k=C.HOUSE[id]
	var color=C.hue(k)
	for j in C.MEMBERS.size():
		var y=146+j*113
		var hue=C.hue(j)
		icon(C.SEALS[j],101,y+12,22,hue)
		txt(C.BONDS[j],121,y+12,18,hue,bold)
		stroke(170,y+13,378,y+13,col(hue,.25))
		for u in C.MEMBERS[j].size():
			var n=C.MEMBERS[j][u]
			var r=Rect2(86+62*u,y+29,55,56)
			var hot=region(r.grow(3),"unit",n)
			badge(n,r,0,hot or id==n)
			if id==n:
				box(r.grow(2),Color.TRANSPARENT,GOLD,6,2)
				diamond(r.get_center().x,r.position.y,5,GOLD)
			middle(C.NAMES[n],r.get_center().x,y+97,15,GOLD if id==n else SOFT,bold if id==n else sans,58)
	stroke(407,161,407,809,Color("394665"))
	if gallery_mode==0:
		draw_model_gallery(id,color)
	elif gallery_mode==2:
		var img=current_art()
		var r=Rect2(436,152,1072,656)
		var scale_px=minf(r.size.x/img.get_width(),r.size.y/img.get_height())
		var d=img.get_size()*scale_px
		var pos=r.get_center()-d*.5
		box(Rect2(pos-Vector2(3,3),d+Vector2(6,6)),PAPER,GOLD,4)
		draw_texture_rect(img,Rect2(pos,d),false)
		middle("建模设定    /    "+C.NAMES[id]+("    ·    头部正侧背    ·    等比正交" if id>=16 else "    ·    上排头部    ·    下排全身"),r.get_center().x,833,16,SOFT)
	else:
		draw_art_gallery(id,color)

func draw_art_gallery(id,hue):
	var r=Rect2(436,194,1070,570)
	var title=C.ALIAS[id]+"   ·   "+C.NAMES[id]
	txt(title,447,165,24,hue,bold)
	end_text(("实机正交   /   %s" if id>=16 else "原画设定   /   %s")%C.LATIN[id],1498,165,16,SOFT)
	box(r,Color("ede8e1"),Color("dec394"),9)
	var img=current_art()
	var ratio=minf((r.size.x-28.)/img.get_width(),(r.size.y-35.)/img.get_height())
	var bounds=img.get_size()*ratio
	draw_texture_rect(img,Rect2(r.get_center()-bounds*.5,bounds),false)
	for j in 3:
		middle(["正面   /   FRONT","侧面   /   SIDE","背面   /   BACK"][j],r.position.x+r.size.x*(j+.5)/3.,798,17,SOFT)

func draw_model_gallery(id,hue):
	var center=Vector2(680,448)
	var pad=Vector2(677,619 if exhibit.elevated else 685)
	glow(center.x,center.y,290,336,col(hue,.275))
	glow(center.x,center.y,226,244,Color("8b97d02e"))
	for j in [0,1]:
		draw_arc(center,207+j*11,0.,TAU,100,col(hue,.23 if j==0 else .12),1.6,true)
	for j in 16:
		var a=TAU*j/16.+tm*.017
		var p=center+212*Vector2(cos(a),sin(a))
		if j%4==0:
			jewel(p.x,p.y,18,col(GOLD,.7))
		else:
			diamond(p.x,p.y,2.8,col(hue,.45))
	if not exhibit.closeup:
		var depth=3.25 if exhibit.elevated else 1.
		glow(pad.x,pad.y,205,50*depth,col(hue,.35))
		ellipse(pad,169,31*depth,col(hue,.63),1.4)
		ellipse(pad,154,28*depth,col(hue,.33),1.1)
	else:
		box(Rect2(445,147,470,568),Color("0f1627a0"),col(hue,.34),4)
	var r=Rect2(446,148,468,565.95)
	region(r,"drag_model")
	draw_texture_rect(exhibit.get_texture(),r,false)
	middle("左右拖动旋转   ·   滚轮切换角色    ·   Z "+("全身" if exhibit.closeup else "近看"),680,742,16,MUTED)
	for k in 3:
		tile_button(Rect2(435+72*k,773,65,42),["正面","侧面","背面"][k],"angle",k,"choice" if fixed_angle==k else "normal","",16,"正交视角  ·  "+str(k+1))
	tile_button(Rect2(651,773,88,42),"全身" if exhibit.closeup else "面部","zoom",-1,"choice" if exhibit.closeup else "normal","shrink" if exhibit.closeup else "expand",16,"切换面部与全身  ·  Z")
	tile_button(Rect2(746,773,83,42),"旋转","spin",-1,"choice" if auto_spin else "normal","rotate",16,"自动旋转")
	tile_button(Rect2(836,773,84,42),"施法","play_pose",-1,"normal","magic",16,"播放施法动作  ·  空格")
	stroke(946,161,946,809,Color("394665"))
	var x=989
	txt(C.ALIAS[id],x,194,21,hue,bold)
	txt(C.NAMES[id],x-3,262,64,SHINE,BRUSH)
	txt(C.LATIN[id],x+word_size(C.NAMES[id],64,BRUSH)+17,274,27,SOFT,ital)
	icon("coin",1456,199,24,GOLD)
	end_text(str(C.COST[id]),1496,199,25,GOLD,bold)
	var xx=bond_tag(x,334,C.HOUSE[id],17)
	xx=bond_tag(xx+10,334,C.GUARD+C.ROLE[id],17)
	end_text(C.style(id),1496,334,16,MUTED)
	if exhibit.closeup:
		draw_portrait_controls(hue)
		return
	if exhibit.showcase:
		draw_motion_lab(id,hue)
		return
	paragraph(C.STORY[id],x,373,16,SOFT,504,21)
	var q=C.profile(id,1)
	var stats=[["heart","生命",q.hp,ROSE],["sword","攻击",q.atk,GOLD],["target","射程",str(q.reach)+" 格",ACCENT],["zap","初始法力",q.mana,LILAC]]
	for j in 4:
		var p=x+j*132
		var stat=stats[j]
		box(Rect2(p,422,112,70),Color("1e2944"),Color("384668"),8)
		icon(stat[0],p+22,442,17,stat[3])
		txt(stat[1],p+39,442,15,SOFT,sans,0,70)
		middle(str(stat[2]),p+56,473,22,TEXT,bold)
	txt(C.attributes(q),x,516,16,SOFT,bold)
	end_text("一星基础",1496,516,15,MUTED)
	draw_gallery_loadout(id,x,554)
	stroke(x,582,1496,582,FRAME)
	icon(C.SEALS[C.GUARD+C.ROLE[id]],x+14,611,27,hue)
	txt(C.SPELLS[id],x+39,611,23,hue,bold)
	end_text("法力满 100 自动释放",1496,611,15,MUTED)
	paragraph(C.EFFECT[id],x,649,17,TEXT,507,25)
	if P.TRAITS.has(id):
		var passive=P.TRAITS[id]
		txt("被动  ·  "+passive[0],x,721,20,MINT,bold)
		paragraph(passive[1],x,759,17,SOFT,505,25)
	elif id in C.ASSASSINS:
		txt("刺客  ·  跃袭",x,721,20,MINT,bold)
		paragraph("开战时跳向敌方后排，优先寻找同侧的空位。刺客也能触发原职业的羁绊。",x,759,17,SOFT,506,25)
	else:
		txt("羁绊  ·  "+C.BONDS[C.HOUSE[id]],x,721,20,MINT,bold)
		paragraph(C.SYNERGY[C.HOUSE[id]],x,759,17,SOFT,505,25)

func draw_portrait_controls(hue):
	txt("表情",989,391,24,SHINE,bold)
	end_text("同一姿态，方便对照",1496,392,16,SOFT)
	for k in 6:
		var x=989+172*(k%3)
		var y=420+58*(k/3)
		var mark=["heart","sword","magic","hit","trophy","moon"][k]
		tile_button(Rect2(x,y,162,49),Stage.MOODS[k],"face_mood",k,"choice" if exhibit.mood==k else "normal",mark,18,"定格"+Stage.MOODS[k]+"表情")
	stroke(989,548,1496,548,FRAME)
	txt("观察角度",989,579,23,SHINE,bold)
	end_text("左右拖动模型可微调",1496,580,16,SOFT)
	for k in 5:
		var slot=[5,4,0,3,1][k]
		tile_button(Rect2(989+103*k,608,95,44),["−90°","−35°","正面","+35°","+90°"][k],"face_angle",slot,"choice" if fixed_angle==slot else "normal","",17)
	for k in 3:
		tile_button(Rect2(989+172*k,663,162,44),["平视","俯看 12°","仰看 10°"][k],"face_tilt",k,"choice" if exhibit.face_tilt==k else "normal","",17)
	stroke(989,731,1496,731,FRAME)
	var cycling=exhibit.cycle_faces
	tile_button(Rect2(989,756,208,52),"暂停轮播" if cycling else "轮播表情","face_loop",-1,"gold" if not cycling else "choice","pause" if cycling else "arrow",18,"播放或暂停表情轮播  ·  P")
	txt("Q / E   转至两侧 35°",1222,770,16,SOFT)
	txt("逗号 / 句号   切换表情",1222,795,16,hue)

func draw_motion_lab(id,hue):
	var a=exhibit.sample
	var driven=a.motion
	var current=exhibit.action
	var seconds=driven.duration
	var now=driven.elapsed
	var progress=driven.progress()
	var data=Motion.LABELS.duplicate()
	data[2]=["横剑斩","烛焰弹","挽弓射击","糖霜投掷","霜锋斩","新月挥杖","架弩射击","水花引路","木刃斩","花枝挥杖","风矢","飞孢","荆棘斩","翻书咏唱","双刃交击","幽火弹","焰刀疾斩","霜镜交击","荆刺挥剑","渡鸦离弦","白浪拍击","珊瑚水弹","短弩速射","珠光引路","刃鳍突刺","砂石斩","日轮挥杖","沙隼矢","绿洲瓶","砂舞回旋"][id]
	data[3]=C.SPELLS[id]
	for n in 8:
		var active=n==current
		var x=989+259*(n%2)
		var y=374+58*(n/2)
		var area=Rect2(x,y,248,49)
		var hot=region(area,"show_action",n,"循环播放  ·  "+data[n])
		var tint=GOLD if active else (SHINE if hot else hue)
		var ink=Color("413548") if active else (Color("2b3a60") if hot else Color("1d2845"))
		box(area,ink,tint if hot or active else Color("3c4a6a"),7)
		icon(Motion.SYMBOLS[n],x+25,y+24,20,tint)
		txt(Motion.LABELS[n],x+46,y+24,18,SHINE if active else TEXT,bold)
		end_text(("%.2f 秒"%driven.player.get_animation(Motion.NAMES[n]).length),x+229,y+25,15,tint if active else MUTED)
	stroke(990,616,1496,616,FRAME)
	var paused=exhibit.stopped
	txt(data[current],990,649,24,SHINE,bold)
	end_text("%.2f / %.2f 秒     ·     %02d / %02d 帧"%[now,seconds,roundi(now*30),roundi(seconds*30)],1496,650,16,SOFT)
	var over=region(Rect2(TRACK_LEFT-10.,667,TRACK_WIDTH+20.,37),"motion_track")
	box(Rect2(TRACK_LEFT,683,TRACK_WIDTH,5),Color("344061"),Color.TRANSPARENT,2)
	if progress>.0:
		box(Rect2(TRACK_LEFT,683,maxf(1.,TRACK_WIDTH*progress),5),hue,Color.TRANSPARENT,2)
	for i in 11:
		var pos=TRACK_LEFT+TRACK_WIDTH*.1*i
		stroke(pos,692,pos,697 if i%5==0 else 695,col(MUTED,.59))
	var at=Vector2(TRACK_LEFT+TRACK_WIDTH*progress,685)
	draw_circle(at,10 if over else 8,Color("212842"))
	draw_circle(at,8 if over else 6,SHINE)
	tile_button(Rect2(989,714,51,44),"","demo_frame",-1,"normal","left",17,"上一帧  ·  ，")
	tile_button(Rect2(1048,714,120,44),"继续" if paused else "暂停","demo_stop",-1,"gold" if paused else "normal","arrow" if paused else "pause",17,"暂停或继续  ·  P")
	tile_button(Rect2(1176,714,51,44),"","demo_frame",1,"normal","right",17,"下一帧  ·  。")
	tile_button(Rect2(1235,714,100,44),["1.0×","0.5×","0.25×","1.5×"][exhibit.rate_index],"demo_rate",-1,"choice" if exhibit.rate_index else "normal","fast",17,"切换播放速度  ·  R")
	tile_button(Rect2(1343,714,153,44),"全部连播" if exhibit.auto_list else "单段循环","all_actions",-1,"choice","refresh",17,"切换单段循环与全部连播")
	txt("拖动进度条可定格画面",989,793,16,MUTED)
	tile_button(Rect2(1216,775,146,36),"棋盘俯视" if not exhibit.elevated else "返回平视","demo_elevate",-1,"choice" if exhibit.elevated else "normal","cube",15,"38° 棋盘视角  ·  B")
	tile_button(Rect2(1374,775,122,36),"特效开" if exhibit.show_fx else "特效关","demo_fx",-1,"choice" if exhibit.show_fx else "normal","spark",15,"显示剑光与技能特效")

func settings_panel():
	modal_frame(Rect2(432,79,736,742),"设置","P R E F E R E N C E S")
	var x=490
	var end=1109
	icon("sound" if cfg.volume>0 else "mute",x+14,226,24,ACCENT)
	txt("音效音量",x+44,226,20,TEXT,bold)
	square(766,226,"minus","volume",-5,"降低音量",36)
	gauge(Rect2(799,220,170,13),cfg.volume*.01,ACCENT)
	square(1003,226,"plus","volume",5,"提高音量",36)
	end_text("%d%%"%cfg.volume,end,226,17,SOFT,bold)
	icon("cube",x+14,298,24,ACCENT)
	txt("画面质量",x+44,298,20,TEXT,bold)
	for i in 3:
		tile_button(Rect2(747+i*123,278,114,41),["流畅","均衡","精细"][i],"quality",i,"choice" if cfg.quality==i else "normal","",17)
	for i in 4:
		var row=[["fullscreen","全屏显示","expand","F11"],["numbers","战斗飘字","sword",""],["shake","首领与重击震动","hit",""],["tips","悬停提示","help",""]][i]
		var y=370+i*63
		icon(row[2],x+14,y,23,ACCENT)
		txt(row[1],x+44,y,19,TEXT,bold)
		end_text(row[3],960,y,16,MUTED)
		var flag=cfg[row[0]]
		tile_button(Rect2(989,y-19,120,39),"已开启" if flag else "已关闭","option",row[0],"jade" if flag else "normal","check" if flag else "",16)
	stroke(x,612,end,612,FRAME)
	if nav=="game":
		tile_button(Rect2(x,649,193,51),"返回主菜单","home",-1,"normal","home",17)
		tile_button(Rect2(702,649,193,51),"退出游戏","exit",-1,"normal","exit",17)
		tile_button(Rect2(914,649,194,51),"返回游戏","back",-1,"gold","back",17)
	else:
		tile_button(Rect2(x,649,294,51),"退出游戏","exit",-1,"normal","exit",18)
		tile_button(Rect2(814,649,294,51),"完成","back",-1,"gold","check",18)
	middle("设置即时生效    ·    M 静音    ·    Esc 返回",800,750,16,SOFT)
	middle("第 1.0 版    /    MOONLIT COVEN",800,782,14,DIM)

func confirm_panel():
	modal_frame(Rect2(492,283,616,335),confirm_heading,"",false)
	paragraph(confirm_body,800,432,20,SOFT,516,34,bold,1)
	tile_button(Rect2(548,517,231,58),"取消","back",-1,"normal","",20)
	tile_button(Rect2(821,517,231,58),"确认","accept",-1,"gold","",20)

func guide():
	modal_frame(Rect2(164,64,1272,772),"玩法指引","F I E L D   G U I D E")
	for i in 5:
		tile_button(Rect2(220+i*234,187,222,46),["登塔与战斗","招募与升级","羁绊一览","操作与快捷键","装备与刺客"][i],"help_tab",i,"choice" if help_tab==i else "normal",["cross","coin","magic","hand","gem"][i],18)
	if help_tab in [0,1,4]:
		var info=[
			[
				["flag","点亮塔顶","守住烛火，爬上 12 层并击败蚀月女皇。普通层落败扣除烛火后继续前进。第 4、8、12 层是首领战，失败后可重新备战，直到烛火耗尽。"],
				["shield","安排站位","下半区三排是你的阵地。把守誓放在最前排承伤，猎星与灵药放在后方。月辉格给站在上面的魔女增加 25 点开场法力。"],
				["magic","自动战斗","普攻和受击都会积攒法力，满 100 时自动施法。射程按格数计算，允许斜向移动。26 秒后双方伤害逐渐上升，45 秒未取胜则战败。"],
				["gem","沿途遗物","通过第 2、5、8、11 层后，各有一次从三件遗物中选择一件的机会。遗物持续整局，鼠标移到图标上可查看效果。"]
			],
			[
				["coin","购买与升星","点击商店卡牌即可招募，有空位时会自动上阵。三位同名同星的魔女自动合成高一星，最高三星。合成同时检查场上和候补席。"],
				["xp","升级队伍","等级决定上阵上限和招募概率。每场结束获得 2 点经验，也可花金币补充经验。每次购买至多 4 点，最高 8 级。"],
				["refresh","刷新与锁定","花 2 枚金币刷新 5 张卡。锁住商店，下层保留未购买的卡，随后自动解锁。出售魔女可收回所有用于招募她的金币。"],
				["star","回合收入","基础收入为 6 金币，星灯多 1 金币。胜利奖励 1 金币，每存 10 枚有 1 枚利息，最多 4 枚。每连续胜利或失败 2 场再多 1 枚，最多 3 枚。"]
			],
			[
				["gem","随机散件","开局有两件散件。每个普通层结算掉落一件，第 4、8 层首领首次击败时掉两件。挑战同一首领不会额外刷出散件。"],
				["cube","工坊  ·  B","选中魔女，点击顶部推荐装或按 1、2、3 查看配方和缺少的散件。背包成装可直接穿，点已穿戴装备可免费卸下。"],
				["book","21 种配方","两件散件可合成进阶装备，同种也可以。点选配方查看效果，再确认合成。保留基础属性，合成后不能拆解。单人不能穿重复成装。"],
				["sword","刺客与暴击","部分猎星和咒术会跳向同侧后排。备战时选中或拖动刺客可预览落点。普攻可暴击，暴伤 165% 表示造成 1.65 倍伤害。"]
			]
		][2 if help_tab==4 else help_tab]
		for i in 4:
			var row=info[i]
			var x=222+i%2*586
			var y=268+i/2*244
			var hue=[GOLD,ACCENT,LILAC,MINT][i]
			box(Rect2(x,y,567,220),Color("1b2540"),Color("374467"),10)
			icon(row[0],x+44,y+43,31,hue)
			txt(row[1],x+77,y+43,23,hue,bold)
			paragraph(row[2],x+30,y+92,18,TEXT,504,31)
	elif help_tab==2:
		for i in C.BONDS.size():
			var x=232+i/5*590
			var y=268+i%5*96
			var hue=C.hue(i)
			icon(C.SEALS[i],x+17,y,27,hue)
			txt(C.BONDS[i],x+44,y,21,hue,bold)
			txt(C.group_goal(i)+" 人",x+114,y,17,SOFT)
			paragraph(C.SYNERGY[i],x,y+32,16,TEXT,544,23)
			if i%5!=4:
				stroke(x,y+76,x+540,y+76,Color("344064"))
	else:
		var rows=[
			["左键 / 拖动","选中、换位或拖放棋子"],["右键","查看棋子或商店角色"],["1 – 5","购买对应商店卡牌"],["D / L","刷新 / 锁住商店"],["F","购买经验"],["E","出售悬停或选中的魔女"],["A","用候补席补齐空位"],
			["空格","开战、暂停或进入下一层"],["Tab","切换战斗速度 / 图鉴视图"],["G","打开魔女图鉴"],["← / →","切换图鉴角色或指引页"],["F1 / Esc","指引 / 返回、取消选择"],["M / F11","音效开关 / 全屏显示"],["滚轮","在图鉴内切换角色"]]
		for i in rows.size():
			var x=231+i/7*585
			var y=286+i%7*66
			box(Rect2(x,y-21,138,43),Color("263356"),Color("546586"),6)
			middle(rows[i][0],x+69,y,17,SHINE,bold)
			txt(rows[i][1],x+161,y,18,SOFT)
	split(800,756,560)
	middle(["每次备战自动保存。中途退出战斗可从该层备战重新开始。","在等级面板上悬停可查看商店各费用的出现概率。","只有上阵的不同魔女计入羁绊。同名和候补席角色不重复计算。","战斗中按 C 看动作特写，按 V 换边。图鉴中按 Z 看表情，X 看动作，P 暂停，空格施法。","攻速为每秒普攻次数。三、四费魔女拥有独立被动，按 G 查看详情。"][help_tab],800,793,17,GOLD)

func draw_modal():
	match modal:
		"workshop":
			modal_frame(Rect2(48,36,1504,828),"装备工坊")
			draw_workshop()
		"gallery": gallery()
		"settings": settings_panel()
		"guide": guide()
		"confirm": confirm_panel()

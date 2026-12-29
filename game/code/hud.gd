extends "res://code/menu.gd"

func game_screen():
	draw_texture_rect(TERRACE,SCREEN,false)
	gradient(Rect2(0,0,325,900),Color("070c227c"),Color("070c2200"),false)
	gradient(Rect2(1275,0,325,900),Color("070c2200"),Color("070c227c"),false)
	shine_fx(false)
	var r=board.screen_rect()
	if shake>0 and cfg.shake and not paused:
		r.position+=Vector2(sin(tm*151.),cos(tm*137.))*shake*4.3
	draw_texture_rect(board.get_texture(),r,false)
	var waiting=s.phase in ["result","reward","end"]
	if waiting:
		input_block=true
	marker_boxes.clear()
	if preparing:
		draw_ranks()
	elif fighting:
		draw_combat_bars()
	draw_magic()
	status_bar()
	bond_panel()
	if preparing:
		prep_panel()
		bench_and_shop()
	else:
		spell_panel()
		live_stats()
	if waiting and modal=="":
		input_block=false
		zones.clear()
		hovered={}
		draw_result()

func status_bar():
	panel(Rect2(18,16,560,65),Color("10172eea"),Color("97836b"),false,7)
	var cap=C.BASE_LIFE[s.difficulty]
	icon("candle",54,48,32,GOLD)
	txt("%d"%s.hp,82,42,24,TEXT,bold)
	txt("/ %d"%cap,120,45,16,SOFT)
	gauge(Rect2(81,61,98,8),s.hp/float(cap),ROSE if s.hp<cap*.4 else Color("ffb267"))
	region(Rect2(18,16,179,65),"",-1,"烛火  %d / %d|落败会损失烛火。烛火熄灭时，本次旅程结束。"%[s.hp,cap])
	stroke(199,29,199,68,FRAME)
	icon("coin",232,48,27,GOLD)
	txt(str(s.gold),256,47,25,GOLD,bold)
	txt("+"+str(run.interest()),316,50,15,MINT,bold)
	region(Rect2(200,16,143,65),"",-1,"持有 %d 金币  ·  利息 +%d|每存 10 枚金币，结算时多得 1 枚，上限为 4 枚。连胜或连败奖励另计。"%[s.gold,run.interest()])
	stroke(350,29,350,68,FRAME)
	icon("group",385,48,29,ACCENT)
	txt("上阵",412,48,18,SOFT,bold)
	var count=run.count_board()
	txt("%d / %d"%[count,s.level],473,47,23,ACCENT if count<s.level else TEXT,bold)
	region(Rect2(353,16,222,65),"",-1,"上阵 %d 位，最多 %d 位|升级可增加上阵人数。商店招募后会优先补进战场。"%[count,s.level])
	# Leave the skyline and the tallest boss unobstructed.
	if fighting:
		var elapsed=sim.ticks*B.DT
		box(Rect2(611,18,157,51),Color("10172ef3"),Color("986c68"),9)
		icon("timer",639,43,22,ROSE if elapsed>26 else GOLD)
		txt("%04.1f 秒"%(B.LIMIT-elapsed),662,43,20,TEXT,bold)
		if elapsed>26:
			tag(864,43,"伤害提升",ROSE,15,"flame")
	elif tm-saved_at<1.85 and modal=="":
		icon("save",607,47,19,MINT)
		txt("已保存",624,47,15,SHINE,bold,0,-1,3)
	var x=1122
	if preparing:
		var craftable=0
		for idx in range(E.PARTS,E.COUNT):
			craftable+=int(E.can_make(s.bag,idx))
		var note="装备  %d   [B]"%run.bag_size()
		tile_button(Rect2(862,24,199,48),note,"workshop",-1,"jade" if craftable else "glass","gem",18,"装备工坊  ·  B|背包中有 %d 件物品，可用 %d 种配方。选择魔女可查看三件推荐装。"%[run.bag_size(),craftable])
		if craftable:
			draw_circle(Vector2(1043,33),5.5,GOLD)
	if fighting:
		square(1036,48,"next" if paused else "pause","pause",-1,"继续战斗" if paused else "暂停  ·  空格",48,"choice" if paused else "glass")
	tile_button(Rect2(x-50,24,98,48),str(cfg.speed)+" 倍","speed",-1,"glass","fast",17,"切换 1 / 2 / 3 倍速  ·  Tab")
	tile_button(Rect2(1181,24,110,48),"图鉴","gallery",s.slots[selected].id if selected>=0 and s.slots[selected] else -1,"glass","book",17,"魔女图鉴  ·  G")
	tile_button(Rect2(1302,24,110,48),"指引","guide",0,"glass","help",17,"玩法指引  ·  F1")
	square(1451,48,"sound" if cfg.volume else "mute","mute",-1,"音效开关  ·  M",48,"glass")
	square(1510,48,"settings","settings",-1,"设置",48,"glass")
	square(1561,48,"home","home",-1,"返回主菜单",40,"glass")
	if paused and fighting:
		box(Rect2(618,300,364,125),Color("121933ee"),COPPER,12,1,18)
		middle("战斗暂停",800,339,32,SHINE,BRUSH)
		tile_button(Rect2(724,366,152,42),"继续","pause",-1,"gold","next",17)

func bond_panel():
	var counts=run.counts()
	var order=range(C.BONDS.size())
	order.sort_custom(func(a,b): return counts[a]>counts[b] or (counts[a]==counts[b] and a<b))
	var active=0
	for id in order:
		active+=int(C.tier(id,counts[id])>0)
	panel(Rect2(18,111,222,377),Color("101730e9"),Color("887965"))
	icon("magic",49,144,24,GOLD)
	txt("阵容羁绊",72,143,21,SHINE,bold)
	end_text("%d / %d"%[active,C.BONDS.size()],220,144,16,MUTED)
	stroke(38,171,219,171,FRAME)
	for row in C.BONDS.size():
		var i=order[row]
		var y=190+row*30.8
		var count=counts[i]
		var tier=C.tier(i,count)
		var steps=C.THRESHOLDS[i]
		var hue=C.hue(i)
		var goal=steps[mini(tier,steps.size()-1)]
		var rect_row=Rect2(27,y-14,204,28)
		var msg=C.BONDS[i]+"  ·  "+("%d / %d 人"%[count,goal] if tier==0 else C.SHORT_BOND[i][tier-1])
		var members=[]
		for id in C.TOTAL:
			if i in C.kinds(id):
				members.append(C.NAMES[id])
		var hint_body=C.SYNERGY[i]+"\n"+C.group_goal(i)+" 人"+"    "+"、".join(members)
		var hot=region(rect_row,"bond",i,msg+"|"+hint_body)
		var matches=hover_id in range(C.TOTAL) and i in C.kinds(hover_id)
		if tier or hot or matches:
			box(rect_row,col(hue,.183 if hot else .10),col(hue,.51 if matches or hot else .16),6)
		var tone=hue if count>0 or hot else Color("7585a4")
		icon(C.SEALS[i],49,y,22,tone)
		txt(C.BONDS[i],70,y,17,tone,bold)
		for j in steps.size():
			var xx=119+j*11
			diamond(xx,y,3.3,hue if count>=steps[j] else Color("45516e"),1.23)
		end_text("%d / %d"%[count,goal],216,y,16,hue if tier>0 else (SOFT if count else DIM),bold)
	panel(Rect2(18,502,222,124),Color("101730ed"),Color("887965"))
	icon("gem",49,532,23,GOLD)
	txt("遗物",72,531,19,SHINE,bold)
	end_text("%d / 4"%s.relics.size(),219,532,16,MUTED)
	if s.relics.is_empty():
		txt("第 2 层后选择首件遗物",37,581,15,SOFT)
	else:
		for j in 4:
			var x=54+j*50
			var r=Rect2(x-21,555,43,48)
			if j<s.relics.size():
				var item=C.RELICS[s.relics[j]]
				var hot=region(r,"relic_info",j,item[0]+"|"+item[2])
				box(r,Color("413649"),GOLD if hot else COPPER,7)
				icon(item[1],x,579,26,GOLD)
			else:
				box(r,Color("18223c"),FRAME,7)
				diamond(x,579,4,DIM)

func progress_dots(x,y):
	for j in 12:
		var cx=x+j*15.6
		var h=GOLD if j+1==s.stage else (Color("50607a") if j+1>s.stage else MINT)
		if j+1<s.stage:
			for record in s.ranks:
				if record[0]==j+1:
					h=MINT if record[1] else ROSE
		if j<11:
			stroke(cx,y,cx+15.6,y,FRAME)
		if j+1 in C.BOSS:
			icon("crown",cx,y,15,h)
		else:
			diamond(cx,y,5.2 if j+1==s.stage else 3.34,h)
		if j+1==s.stage:
			draw_arc(Vector2(cx,y),8.7,0,TAU,22,col(GOLD,.55),1.,true)

func draw_jump_route():
	var plan=predicted_jump()
	if plan.is_empty(): return
	var center=board.project(Stage.point(plan.land))
	var target=board.project(Stage.point(plan.target))
	var start=board.project(Stage.point(plan.from))
	var hue=Color("ffca89")
	var count=clampi(roundi(center.distance_to(start)/17.),8,35)
	for i in range(2,count):
		var t=i/float(count)
		var p=start.lerp(center,t)
		p.x+=(-1. if center.x>800. else 1.)*sin(PI*t)*32.
		var size=2.25+.7*sin(13.*t-6.*tm)
		draw_circle(p,size+1.35,Color("1a1120bd"))
		draw_circle(p,size,hue)
	var w=32.+1.6*sin(4.*tm)
	ellipse(center,w,w*.54,Color("1a1223"),5.)
	ellipse(center,w,w*.54,hue,2.3)
	glow(center.x,center.y,48,25,col(hue,.27))
	icon("sword",center.x,center.y,23,SHINE)
	box(Rect2(center.x-27,center.y-51,54,23),Color("171328ec"),COPPER,5)
	middle("落点",center.x,center.y-40,14,SHINE,bold)
	var dir=center.direction_to(target)
	var arrow=target-dir*31.
	var ortho=dir.orthogonal()
	for side in [-1,1]:
		var tail=arrow-dir*11.+ortho*7.*side
		ray(arrow,tail,OBSIDIAN,5.)
		ray(arrow,tail,ROSE,2.8)

func draw_ranks():
	draw_jump_route()
	for p in board.people.values():
		if not p.visible or p.hidden_by_drag:
			continue
		var at=board.project(p.position)
		if p.id<C.TOTAL:
			var slot=board.index[p.uid]
			if slot==selected or slot==hover_slot:
				var upper=board.project(p.position+Vector3.UP*p.height)
				var text=C.NAMES[p.id]
				var w=word_size(text,16,bold)+26
				box(Rect2(upper.x-w*.5,upper.y-34,w,26),Color("101327ec"),COPPER,6)
				middle(text,upper.x,upper.y-22,16,SHINE,bold)
			star_row(at.x,at.y+19,p.star,13,GOLD,true)
			var gear=s.slots[slot].gear
			for j in gear.size():
				var gx=at.x+21.+j*14
				draw_circle(Vector2(gx,at.y+21),7.7,OBSIDIAN)
				icon(E.icon_of(gear[j]),gx,at.y+21,11,E.color(gear[j]))
			if p.id in C.ASSASSINS: icon("sword",at.x-23,at.y+19,16,ROSE)
			if slot in s.moon:
				icon("moon",at.x-41,at.y+17,17,ACCENT)
		elif p.id>=C.TOTAL+6:
			var q=board.project(p.position+Vector3.UP*p.height)
			icon("crown",q.x,maxf(14.,q.y-12),24,GOLD)

func prep_panel():
	var base=Rect2(1360,111,222,432)
	panel(base,Color("101730ee"),Color("887965"))
	if selected>=0 and s.slots[selected]:
		selected_detail(selected)
	elif enemy>=0:
		enemy_detail(enemy)
	else:
		round_detail()
	tile_button(Rect2(1360,558,222,68),"开始战斗","battle",-1,"gold","cross",23,"开始战斗  ·  空格|棋子会自行寻找目标、移动和释放法术。")

func round_detail():
	var boss=s.stage in C.BOSS
	icon("crown" if boss else "flag",1390,146,23,GOLD)
	txt("第 %d 层"%s.stage,1410,145,21,SHINE,bold)
	end_text("/ 12",1560,145,16,MUTED)
	progress_dots(1385,189)
	middle(C.STAGES[s.stage-1],1471,239,29,GOLD if not boss else ROSE,BRUSH,192)
	middle("%s    ·    %d 名敌人"%[C.DIFFICULTY[s.difficulty],enemy_list.size()],1471,277,16,SOFT)
	stroke(1380,301,1563,301,FRAME)
	icon("moon",1391,335,20,ACCENT)
	txt("备战",1411,334,19,ACCENT,bold)
	if s.stage==1 and s.attempt==1:
		if run.count_board()<s.level:
			paragraph("点击下方卡牌招募第三位魔女。拖动棋子可调整站位。",1381,378,16,TEXT,179,25)
		else:
			paragraph("队伍已满员。可继续购买同名卡，凑齐三张会自动升星。",1381,378,16,TEXT,179,25)
	else:
		paragraph(C.LORE[s.stage-1],1381,378,16,TEXT,177,25)
	if s.attempt>1:
		middle("首领战  ·  第 %d 次挑战"%s.attempt,1471,471,16,ROSE,bold,188)
	elif s.streak!=0:
		middle("%d 连%s    +%d 金币"%[absi(s.streak),"胜" if s.streak>0 else "败",run.streak_bonus()],1471,471,16,GOLD,bold,180)
	else:
		middle("月辉格  ·  初始法力 +25",1471,471,15,ACCENT,bold,184)
	middle("B  装备工坊   ·   空格开战",1471,505,15,MINT,bold,190)

func selected_detail(slot):
	var u=s.slots[slot]
	var id=u.id
	var h=C.hue(C.HOUSE[id])
	badge(id,Rect2(1377,132,65,67),u.star)
	txt(C.NAMES[id],1454,148,21,SHINE,bold,0,111)
	txt(C.ALIAS[id],1454,181,16,SOFT,sans,0,111)
	bond_tag(bond_tag(1378,220,C.HOUSE[id],14)+7,220,C.GUARD+C.ROLE[id],14)
	var q=C.profile(id,u.star,u.gear)
	var metrics=[["heart",str(q.hp),ROSE],["sword",str(q.atk),GOLD],["target",str(q.reach)+" 格",SOFT]]
	for i in 3:
		var m=metrics[i]
		var x=1387+[0,72,135][i]
		icon(m[0],x,256,18,m[2])
		txt(m[1],x+13,256,15,TEXT,bold)
	middle("攻速 %.2f   暴击 %d%%   暴伤 %d%%"%[q.rate,q.crit,q.cdmg],1471,285,14,MINT,bold,194)
	stroke(1379,306,1563,306,FRAME)
	txt(C.SPELLS[id],1380,329,18,h,bold)
	end_text("刺客" if id in C.ASSASSINS else "主动",1562,329,14,ROSE if id in C.ASSASSINS else MUTED)
	paragraph(C.EFFECT[id],1380,354,14,SOFT,183,19)
	region(Rect2(1378,311,185,96),"gallery",id,unit_tooltip(id,u.star,u.gear))
	if P.TRAITS.has(id):
		var passive=P.TRAITS[id]
		middle("被动  ·  "+passive[0],1471,427,15,MINT,bold,186)
		region(Rect2(1378,413,185,29),"gallery",id,passive[0]+"|"+passive[1]+"\n点击查看图鉴")
	elif slot in s.moon:
		middle("月辉格  ·  法力 +25",1471,427,15,ACCENT,bold)
	elif slot>=21:
		middle("候补席  ·  未上阵",1471,427,15,MUTED)
	tile_button(Rect2(1379,445,184,35),"推荐装备   %d/3   [B]"%Builds.equipped_count(u),"workshop",-1,"normal","gem",15,"推荐装备  ·  "+C.NAMES[id]+"|"+Builds.summary(id)+"\n已穿推荐装 %d 件，已用装备位 %d / 3。\n打开工坊查看推荐理由和合成配方。"%[Builds.equipped_count(u),u.gear.size()])
	tile_button(Rect2(1379,488,184,39),"出售  +%d  [E]"%C.sell(id,u.star),"sell",slot,"sale","coin",16,"出售 %s|全额返还金币和装备，无法撤销。"%C.NAMES[id])

func enemy_detail(i):
	var f=enemy_list[i]
	icon("crown" if f.boss else "cross",1392,146,25,ROSE)
	txt("首领" if f.boss else "敌方棋子",1416,146,18,ROSE,bold)
	square(1546,146,"close","blank",-1,"取消选择",30,"faint")
	middle(C.FOES[f.id-C.TOTAL],1471,209,35,SHINE,BRUSH,182)
	stroke(1381,245,1561,245,FRAME)
	var items=[["heart","生命",f.hp],["sword","攻击",f.atk],["target","射程",str(f.reach)+" 格"],["zap","初始法力",f.mana]]
	for j in items.size():
		var y=277+39*j
		icon(items[j][0],1391,y,18,ROSE)
		txt(items[j][1],1411,y,16,SOFT)
		end_text(str(items[j][2]),1558,y,17,TEXT,bold)
	stroke(1380,429,1562,429,FRAME)
	middle("敌方技能",1471,458,16,MUTED)
	middle(C.FOE_SPELLS[f.id-C.TOTAL],1471,497,19,ROSE,bold,182)

func xp_tip():
	var odds=C.RECRUIT[s.level-3]
	return "队伍等级 %d   ·   招募概率|1 费  %d%%       2 费  %d%%\n3 费  %d%%       4 费  %d%%\n每场战斗后获得 2 点经验，等级越高越容易招募高费魔女。"%[s.level,odds[0],odds[1],odds[2],odds[3]]

func unit_tooltip(id,rank=1,gear=[]):
	var q=C.profile(id,rank,gear)
	var traits=C.BONDS[C.HOUSE[id]]+"   ·   "+C.BONDS[C.GUARD+C.ROLE[id]]
	var msg="%s   ·   %s   ·   %d 费|生命 %d    攻击 %d    射程 %d 格    法力 %d\n"%[C.ALIAS[id],C.NAMES[id],C.COST[id],q.hp,q.atk,q.reach,q.mana]
	msg+=C.attributes(q)+"\n"+traits+("   ·   近战刺客，开局跳后排" if id in C.ASSASSINS else "")+"\n"
	msg+=C.SPELLS[id]+"    "+C.EFFECT[id]
	if P.TRAITS.has(id):
		var info=P.TRAITS[id]
		msg+="\n被动  ·  "+info[0]+"    "+info[1]
	msg+="\n推荐  ·  "+Builds.summary(id)
	if gear:
		var labels=[]
		for item in gear: labels.append(E.name_of(item))
		msg+="\n装备  ·  "+"   ".join(labels)
	return msg

func bench_and_shop():
	gradient(Rect2(0,610,1600,142),Color("0c102500"),Color("0c1227f9"))
	rect(0,722,1600,178,Color("0e1429fb"))
	stroke(0,721,1600,721,Color("968268"),1.4)
	panel(Rect2(18,646,222,62),PANEL,Color("776a68"),false,5)
	icon("xp",47,675,22,ACCENT)
	txt("等级 %d"%s.level,67,665,17,SHINE,bold)
	var n=C.XP[s.level]
	end_text("%d / %d"%[s.xp,n] if n else "最高",221,665,15,ACCENT,bold)
	gauge(Rect2(67,686,151,8),float(s.xp)/n if n else 1.,ACCENT)
	region(Rect2(18,646,222,62),"",-1,xp_tip())
	draw_bench()
	tile_button(Rect2(1360,647,222,60),"一键补位  [A]","fill",-1,"normal","group",17,"一键补位  ·  A|有上阵空位时，从候补席优先挑选高星和能激活羁绊的魔女。",run.count_board()<s.level and s.slots.slice(21).count(null)<8)
	var price=run.xp_cost()
	var cost=run.reroll_price()
	tile_button(Rect2(18,735,222,45),"刷新  %d   [D]"%cost,"roll",-1,"jade" if s.free else "normal","refresh",17,"刷新商店   ·   %d 金币|重置当前的 5 张招募卡，解除商店锁定。"%cost)
	tile_button(Rect2(18,788,222,45),"买经验  %d   [F]"%price if price else "已到最高等级","xp",-1,"normal","xp",17,"购买 %d 点经验   ·   %d 金币|队伍每提升一级，可以多上阵一位魔女。"%[price,price],price>0)
	tile_button(Rect2(18,841,222,43),"已锁定  [L]" if s.locked else "锁定商店  [L]","lock",-1,"choice" if s.locked else "faint","lock" if s.locked else "unlock",16,"保留剩余卡牌  ·  L|下一层保留商店剩下的卡牌，随后自动解锁。")
	for i in 5:
		draw_card(i)
	if is_drag and drag_index>=0:
		var u=s.slots[drag_index]
		var sale=Rect2(261,735,1309,148)
		var over=region(sale,"sell_drop",drag_index)
		box(sale,Color("551c39f5") if over else Color("241629f5"),ROSE if over else Color("985379"),9,2)
		icon("sell",707,811,37,ROSE)
		middle("拖到此处出售 %s    +%d 金币"%[C.NAMES[u.id],C.sell(u.id,u.star)],926,809,22,Color("ffc2bf"),bold,405)

func draw_bench():
	middle("候",264,664,15,SOFT,bold)
	middle("补",264,688,15,SOFT,bold)
	for i in 8:
		var slot=i+21
		var unit=s.slots[slot]
		var r=Rect2(BENCH_X+i*BENCH_GAP,650,121,56)
		var x=r.position.x
		var hot=region(r,"slot",slot,unit_tooltip(unit.id,unit.star,unit.gear) if unit else "候补席|可拖入一位魔女。候补席不计入战斗与羁绊。")
		var picked=selected==slot
		var edge=GOLD if picked else (ACCENT if hot or is_drag else Color("617092"))
		box(r,Color("334468") if hot else Color("121a36dd"),edge,7,2 if picked else 1)
		if not unit:
			icon("plus" if hot or is_drag else "spark",x+60,678,20,ACCENT if hot else Color("7786a36b"))
		else:
			var rank=unit.star
			var id=unit.id
			var hue=Color(C.COLORS[C.COST[id]-1])
			box(Rect2(x+2,652,51,52),INK.lerp(C.hue(C.HOUSE[id]),.29),Color.TRANSPARENT,6)
			portrait(id,Rect2(x+3,653,50,50),.517)
			middle(C.NAMES[id],x+86,668,15,TEXT,bold,61)
			star_row(x+86,690,rank,13,GOLD)
			stroke(x+6,705,x+115,705,hue,2)

func draw_card(i):
	var r=Rect2(CARD_X+CARD_PITCH*i,CARD_Y,CARD_W,CARD_H)
	var x=r.position.x
	var y=r.position.y
	var id=s.shop[i]
	if id<0:
		box(r,Color("151b35"),Color("2d3755"),9)
		icon("check",x+124,y+57,31,Color("61708d"))
		middle("已招募",x+124,y+99,17,DIM,bold)
		region(r,"",-1)
		return
	var rank=run.next_star(id)
	var own=run.copies(id)
	var count=C.COST[id]
	var hue=Color(C.COLORS[count-1])
	var color=C.hue(C.HOUSE[id])
	var available=count<=s.gold and own<9
	var allow_merge=rank>1
	var hover=region(r,"card",i,unit_tooltip(id)+"\n右键查看图鉴")
	if hover and not is_drag:
		r.position.y-=5
		y-=5
		glow(x+125,y+70,170,112,col(hue,.18))
	var border=SHINE if hover or allow_merge else col(hue,.78)
	var bg=Color("18203a").lerp(color,.132 if available else .054)
	box(r,bg,border,9,2 if hover or allow_merge else 1,8)
	gradient(Rect2(x+4,y+3,r.size.x-8,77),col(hue,.122),col(hue,0.))
	glow(x+62,y+67,94,83,col(color,.28))
	var r2=Rect2(x+4,y+5,118,121)
	portrait(id,r2,.634,.044,Color.WHITE if available else Color("9c96a5"))
	gradient(Rect2(x+4,y+91,119,37),col(bg,.0),bg)
	gradient(Rect2(x+101,y+4,22,119),col(bg,.0),bg,false)
	gradient(Rect2(x+3,y+4,9,119),bg,col(bg,0.),false)
	var cx=x+127
	txt(C.NAMES[id],cx,y+29,22,TEXT if available else MUTED,bold,0,108)
	icon(C.SEALS[C.HOUSE[id]],cx+9,y+66,18,color)
	txt(C.BONDS[C.HOUSE[id]],cx+26,y+66,16,color,bold)
	icon(C.SEALS[C.GUARD+C.ROLE[id]],cx+9,y+96,18,C.hue(C.GUARD+C.ROLE[id]))
	txt(C.BONDS[C.GUARD+C.ROLE[id]],cx+26,y+96,16,SOFT)
	if id in C.ASSASSINS:
		txt("刺客",cx+72,y+96,15,ROSE,bold)
	box(Rect2(x+6,y+6,48,30),Color("13182bf5"),col(hue,.77),6)
	icon("coin",x+20,y+21,16,GOLD if available else ROSE)
	middle(str(count),x+39,y+21,17,GOLD if available else ROSE,bold)
	rect(x+3,y+120,243,25,Color("0b1025c2"))
	if allow_merge:
		gradient(Rect2(x+3,y+119,242,26),col(GOLD,.32),col(GOLD,.06),false)
		icon("star",x+19,y+132,16,GOLD)
		txt("可升%s星"%("二" if rank==2 else "三"),x+33,y+132,15,SHINE,bold)
	elif own>0:
		icon("group",x+19,y+132,16,MINT)
		txt("已拥有 %d 张"%own,x+33,y+132,14,MINT,bold)
	else:
		txt(C.ALIAS[id],x+14,y+132,14,MUTED)
	for j in count:
		diamond(x+230-j*11,y+132,3.65,hue,1.4)
	stroke(x+9,y+147,x+240,y+147,hue,2.)
	if not available:
		box(r.grow(-2),Color("0a102336"),Color.TRANSPARENT,8)
	if is_drag and drag_card==i:
		box(r.grow(-2),Color("10152f98"),GOLD,8,2)

func draw_drag():
	var id=s.shop[drag_card] if drag_card>=0 else s.slots[drag_index].id
	if id<0:
		return
	var r=Rect2(cursor-Vector2(41,77),Vector2(82,82))
	box(r.grow(4),OBSIDIAN,GOLD,10,2,14)
	badge(id,r,1 if drag_card>=0 else s.slots[drag_index].star,true)

func draw_combat_bars():
	for u in sim.units:
		if u.hp<=0:
			continue
		var actor=board.combatants[u.idx]
		var point=board.project(actor.position+Vector3.UP*(actor.height*.925+actor.model.position.y))
		var x=clampf(point.x,306,1294)
		var y=maxf(85,point.y-17)
		var w=96 if u.boss else 74
		var color=ROSE if u.side==1 else MINT
		var p=Rect2(x-w*.5,y,w,13)
		var reserved=p.grow_individual(26,2,17,3)
		for tries in 6:
			if clear_area(reserved):
				break
			reserved.position.y+=19
			p.position.y+=19
		marker_boxes.append(reserved)
		y=p.position.y
		box(p,Color("0b0e22f5"),Color("100921"),3)
		rect(p.position.x+2,y+2,(w-4)*u.hp/float(u.cap),5,color)
		if u.shield>0:
			rect(p.end.x-2-minf(1.,float(u.shield)/u.cap)*(w-4),y+2,minf(1.,float(u.shield)/u.cap)*(w-4),2.5,Color("edfaff"))
		rect(p.position.x+2,y+9,(w-4)*u.mana*.01,2.25,Color("79b4ff"))
		if u.boss:
			icon("crown",x-w*.5-12,y+5,20,GOLD)
		elif u.side==0:
			star_row(x-w*.5-9-(u.star-1)*5,y+6,u.star,10,GOLD,true)
		if u.stun>sim.ticks:
			icon("star",x+w*.5+10,y+6,17,GOLD)
		elif u.burn>0:
			icon("flame",x+w*.5+10,y+6,15,Color("ff773e"))
		elif u.curse>sim.ticks:
			icon("moon",x+w*.5+10,y+6,15,LILAC)

	# Keep floating text out of the eyes when looking at the front of either team.
	for actor in board.combatants:
		if actor.death>=0. or not actor.visible:
			continue
		var focus=board.project(actor.position+Vector3.UP*(actor.height*.635+actor.model.position.y))
		marker_boxes.append(Rect2(focus-Vector2(25,15),Vector2(50,30)))

func spell_panel():
	panel(Rect2(1360,111,222,431),Color("101730e9"),Color("887965"))
	middle("第 %d 层  ·  战斗"%s.stage,1471,147,20,SHINE,bold)
	var friends=B.survivors(sim.allies).size() if sim else 0
	var hostiles=B.survivors(sim.foes).size() if sim else 0
	middle(str(friends),1416,198,28,MINT,bold)
	icon("cross",1471,197,23,GOLD)
	middle(str(hostiles),1528,198,28,ROSE,bold)
	stroke(1380,232,1562,232,FRAME)
	var live=fighting and board.watching>=0
	if fighting:
		tile_button(Rect2(1371,243,96,34),"施法记录","close_log",-1,"faint" if live else "choice","",15,"查看最近五次施法")
		tile_button(Rect2(1476,243,95,34),"动作特写","follow_live",-1,"choice" if live else "faint","",15,"观看己方魔女的实时动作  ·  C|点击下方战斗统计中的头像可以换人。")
	else:
		txt("施法记录",1380,260,17,SOFT,bold)
	if live:
		close_view()
	else:
		if events_log.is_empty():
			middle("法力积攒中",1471,374,16,MUTED)
		for j in mini(5,events_log.size()):
			var row=events_log[j]
			var y=304+j*48
			var h=C.hue(C.HOUSE[row.id]) if row.id<C.TOTAL else ROSE
			icon(C.SEALS[C.HOUSE[row.id]] if row.id<C.TOTAL else "cross",1391,y,19,h)
			txt(row.text,1412,y,16,h,bold,0,143)
			txt(C.fullname(row.id),1412,y+21,13,MUTED)
			end_text("%.1fs"%row.time,1561,y+21,13,MUTED,roman)
	if fighting:
		tile_button(Rect2(1360,559,106,67),"换边","camera",-1,"choice" if mirror_combat else "glass","rotate",18,"切换观战视角  ·  V|从对面观看己方施法。换边不影响阵形和战斗结果。")
		tile_button(Rect2(1476,559,106,67),"继续" if paused else "暂停","pause",-1,"gold" if paused else "glass","next" if paused else "pause",18,"暂停或继续  ·  空格")

func close_view():
	var actor=board.combatants[board.watching]
	var id=actor.id
	var hue=C.hue(C.HOUSE[id])
	var port=board.feed
	var area=Rect2(1368,284,206,212)
	var hot=region(area,"lens_zoom",-1,"点击切换面部与全身|此处同步显示场上角色的实时动作。点击下方战斗统计的头像即可换人。")
	box(area,Color("17203b"),hue if hot else Color("3a4662"),5)
	glow(1471,396,93,93,col(hue,.31))
	draw_arc(Vector2(1471,392),89,0.,TAU,96,col(hue,.34),1.3,true)
	draw_texture_rect(port.get_texture(),area,false)
	box(Rect2(1540,462,30,30),Color("0c1628c9"),FRAME,4)
	icon("shrink" if port.portrait else "expand",1555,477,17,SHINE)
	var clip=Motion.NAMES.find(actor.motion.clip)
	var subtitle=C.SPELLS[id] if clip==3 else Motion.LABELS[maxi(0,clip)]
	txt(C.NAMES[id],1377,517,16,SHINE,bold)
	end_text(subtitle,1564,517,16,hue,bold)

func live_stats():
	if not sim:
		return
	gradient(Rect2(0,636,1600,70),Color("0b132d00"),Color("0b132df8"))
	rect(0,706,1600,194,Color("0b132dfb"))
	stroke(39,705,1561,705,Color("695e61"))
	txt("战斗统计",41,677,23,SHINE,bold)
	var keys=["damage","taken","healing","guarded","criticals","passives"]
	for j in keys.size():
		var key=keys[j]
		tile_button(Rect2(183+102*j,657,94,36),["伤害","承伤","治疗","护盾","暴击","被动"][j],"stats",key,"choice" if key==metric else "faint","",16)
	end_text("点头像看特写  ·  C 切换  　 空格 暂停    ·    V 换边    ·    Tab 切换倍速",1553,677,16,SOFT)
	var table=sim.leaderboard()
	table.sort_custom(func(a,b):return a[metric]>b[metric] or (a[metric]==b[metric] and a.idx<b.idx))
	var highest=maxi(1,table[0][metric]) if table else 1
	for j in table.size():
		var row=table[j]
		var x=52+j%4*386
		var y=728+j/4*78
		var h=C.hue(C.HOUSE[row.id])
		var frame=Rect2(x,y,57,56)
		var live=fighting and row.idx==board.watching
		var hot=false
		if fighting and sim.units[row.idx].hp>0:
			hot=region(frame.grow(4),"follow_live",row.idx,C.NAMES[row.id]+"  ·  点击查看实时动作|"+combat_detail(row))
		badge(row.id,frame,row.star,hot or live)
		if live: box(frame.grow(3),Color.TRANSPARENT,GOLD,7,2)
		txt(C.NAMES[row.id],x+78,y+13,17,TEXT,bold)
		end_text(str(row[metric]),x+331,y+13,19,h,bold)
		gauge(Rect2(x+77,y+37,254,12),row[metric]/float(highest),h)

func combat_detail(row):
	var desc="施法 %d 次   ·   击败 %d 名敌人"%[row.casts,row.kills]
	if row.has("criticals"):
		desc+="\n暴击 %d 次   ·   被动 %d 次   ·   跳跃 %d 次"%[row.criticals,row.passives,row.jumps]
	if P.TRAITS.has(row.id):
		var feature=P.TRAITS[row.id]
		desc+="\n"+feature[0]+"   "+feature[1]
	return desc

func draw_result():
	if s.phase=="reward":
		reward_screen()
		return
	rect(0,0,1600,900,Color("07081da9"))
	var ending=s.phase=="end"
	var won=s.last.won
	var hue=GOLD if won else ROSE
	var heading=("塔顶的夜宴" if won else "烛火熄灭") if ending else ("战斗胜利" if won else ("战斗超时" if s.last.timeout else "战斗失利"))
	var left=225
	var top=88
	var r=Rect2(left,top,1150,724)
	panel(r,Color("10172efb"),COPPER,true,23)
	glow(443,253,263,272,col(hue,.098))
	square(1323,137,"settings","settings",-1,"设置",40,"faint")
	middle("第 %d 层    /    %s"%( [s.stage,C.STAGES[s.stage-1]] ),443,151,19,SOFT,bold)
	middle(heading,443,231,61,hue,BRUSH,369)
	split(443,294,290,GOLD if won else Color("ba7580"))
	if ending:
		draw_end_info(443)
	else:
		draw_round_info(443)
	stroke(647,141,647,755,Color("49455c"))
	txt("战斗记录",697,150,25,SHINE,bold)
	txt("%.1f 秒"%s.last.time,838,152,17,MUTED)
	var rows=s.last.table
	var details=rows[0].has("criticals")
	var extra=details and detail_stats
	if details:
		tile_button(Rect2(1092,127,201,44),"查看伤害与治疗" if extra else "查看触发次数","breakdown",-1,"choice" if extra else "normal","target",16,"战斗明细|切换伤害与触发次数。悬停在魔女所在行可查看她的详细记录。")
	var labels=["暴击","被动","跳跃","施法"] if extra else ["伤害","承伤","治疗","护盾"]
	var keys=["criticals","passives","jumps","casts"] if extra else ["damage","taken","healing","guarded"]
	for j in 4:
		end_text(labels[j],990+j*104,218,16,[GOLD,ROSE,MINT,ACCENT][j],bold)
	txt("上阵魔女",699,218,16,SOFT)
	stroke(697,243,1303,243,FRAME)
	var height=52
	for i in rows.size():
		var row=rows[i]
		var y=273+height*i
		var line=Rect2(690,y-24,626,48)
		var hover=region(line,"",row.idx,C.NAMES[row.id]+"   ·   "+C.SPELLS[row.id]+"|"+combat_detail(row))
		if i%2==0 or hover:
			box(line,Color("7581c738") if hover else Color("7581c712"),Color.TRANSPARENT,4)
		badge(row.id,Rect2(698,y-20,41,41))
		txt(C.NAMES[row.id],752,y,17,TEXT,bold)
		star_row(853,y,row.star,12)
		for j in 4:
			var number=row.get(keys[j],0)
			end_text(str(number),990+j*104,y,17,(GOLD if not extra and i==0 and j==0 else SOFT) if number>0 else DIM,bold)
	if rows.size() and rows.size()<6:
		var row=rows[0]
		var y=290+height*rows.size()
		split(997,y,598,Color("a58460"))
		var xx=722
		icon("crown",xx,y+52,27,GOLD)
		txt("最高伤害   "+C.NAMES[row.id],xx+27,y+52,19,SHINE,bold)
		end_text("施法 %d 次    ·    击败 %d 名敌人"%[row.casts,row.kills],1291,y+52,17,SOFT)
	if ending:
		tile_button(Rect2(698,700,241,59),"返回主菜单","home",-1,"normal","home",18)
		tile_button(Rect2(957,700,351,59),"再次登塔","choose",-1,"gold","refresh",21)
	else:
		var button_label="再次挑战" if s.last.repeat else ("选择遗物" if s.stage in [2,5,8,11] else "前往第 %d 层"%(s.stage+1))
		tile_button(Rect2(698,700,610,59),button_label,"advance",-1,"gold","next",22,"继续旅程  ·  空格")

func draw_round_info(cx):
	var p=s.last
	if p.won:
		icon("coin",cx-53,352,31,GOLD)
		txt("+%d"%p.gold,cx-22,350,35,GOLD,bold)
	else:
		middle("烛火  −%d    ·    金币  +%d"%[p.damage,p.gold],cx,350,21,ROSE,bold)
	var parts=[["基础收入",p.base],["利息",p.interest],["连胜 / 连败",p.streak],["胜利奖励",p.bonus]]
	for j in parts.size():
		txt(parts[j][0],cx-130,415+42*j,18,SOFT)
		end_text("+%d"%parts[j][1],cx+124,415+42*j,19,GOLD if parts[j][1]>0 else DIM,bold)
	stroke(cx-136,575,cx+136,575,FRAME)
	middle("经验  +2"+"    ·    升至 %d 级"%s.level if p.level_up else ("经验  +2" if s.level<8 else "已达最高等级"),cx,620,19,ACCENT,bold)
	middle("剩余烛火  %d / %d"%[s.hp,C.BASE_LIFE[s.difficulty]],cx,671,17,TEXT,bold)
	gauge(Rect2(cx-128,698,256,11),s.hp/float(C.BASE_LIFE[s.difficulty]),ROSE if p.damage else GOLD)
	if p.get("loot",[]):
		var names=[]
		for item in p.loot: names.append(E.name_of(item))
		middle("散件掉落   ·   "+"  +  ".join(names),cx,739,18,MINT,bold,277)
		middle("备战时按 B 合成或穿戴",cx,769,15,SOFT)
	else:
		middle("首领未败，调整阵容再战" if p.repeat else ("已自动保存" if save_ok else "进度未保存"),cx,754,15,MUTED)

func draw_end_info(cx):
	icon("trophy" if s.hp>0 else "candle",cx,351,49,GOLD if s.hp>0 else ROSE)
	middle(str(s.score),cx,419,47,SHINE,bold)
	middle("本次得分   /   "+C.DIFFICULTY[s.difficulty],cx,467,17,MUTED)
	var lines=["抵达第 %d 层    ·    %d 胜 %d 负"%[s.stage,s.wins,s.losses],"最高连胜 %d 场    ·    升星 %d 次"%[s.best,s.merges]]
	for i in 2:
		middle(lines[i],cx,531+i*40,18,TEXT)
	split(cx,619,235)
	if s.best_unit>=0:
		middle("单场最高伤害",cx,666,17,MUTED)
		middle("%s    ·    %d"%[C.NAMES[s.best_unit],s.best_damage],cx,706,23,C.hue(C.HOUSE[s.best_unit]),bold)
	middle("最高分    %d"%store.data.best[s.difficulty],cx,756,16,SOFT)

func reward_screen():
	rect(0,0,1600,900,Color("090b21bf"))
	panel(Rect2(194,115,1212,660),Color("111833f9"),COPPER,true,22)
	middle("月下馈赠",800,196,56,SHINE,BRUSH)
	middle("选择一件遗物，效果持续至本次旅程结束",800,266,19,SOFT)
	for i in s.offers.size():
		var id=s.offers[i]
		var item=C.RELICS[id]
		var h=[GOLD,ACCENT,LILAC][i]
		var r=Rect2(260+i*367,323,346,347)
		var hot=region(r,"relic",id)
		var x=r.get_center().x
		panel(r,OBSIDIAN.lerp(h,.17 if hot else .084),h if hot else FRAME,hot)
		glow(x,423,140,114,col(h,.277 if hot else .163))
		draw_arc(Vector2(x,423),58.,0,TAU,64,col(h,.681),1.4,true)
		draw_arc(Vector2(x,423),64.,0,TAU,64,col(h,.238),1.4,true)
		for j in 8:
			var p=Vector2(x,423)+Vector2.from_angle(TAU*j/8.+tm*.13)*64
			diamond(p.x,p.y,3.1,h)
		icon(item[1],x,423,51,h)
		middle(item[0],x,528,26,h,bold)
		paragraph(item[2],x,583,18,TEXT,281,27,sans,1)
	square(1349,172,"settings","settings",-1,"设置",40,"faint")
	middle("点击卡牌领取    ·    即将进入第 %d 层"%(s.stage+1),800,721,17,MUTED)

func display_tip():
	var msg=hovered.get("tip","")
	if msg=="" and in_prep() and hover_slot!=NONE and hover_slot<21:
		if hover_slot>=0:
			var p=s.slots[hover_slot]
			if p:
				msg=unit_tooltip(p.id,p.star,p.gear)
			elif hover_slot in s.moon:
				msg="月辉格|此处的魔女开战时额外获得 25 点法力。"
				if 5 in s.relics:
					msg+="月光琥珀还使她的攻击力提高 15%。"
		else:
			var f=enemy_list[-hover_slot-1]
			msg="%s   ·   %s|生命 %d   攻击 %d   射程 %d 格\n点击查看详细情报。"%[C.FOES[f.id-C.TOTAL],C.FOE_SPELLS[f.id-C.TOTAL],f.hp,f.atk,f.reach]
	if msg!=tip_id:
		tooltip_age=0.
		tip_id=msg
	if is_drag:
		draw_drag()
	elif cfg.tips and tooltip_age>.43 and msg and not spin_drag:
		hint(msg)

func draw_feedback():
	if notice_left<=.0:
		return
	var y=102 if nav=="game" and modal=="" else 844
	var width=clampf(word_size(notice,17,bold)+80.,210.,746.)
	var px=800-width*.5
	box(Rect2(px,y-22,width,44),Color("0d142cf9"),col(notice_tint,.7),9,1,9)
	icon(notice_icon,px+25,y,21,notice_tint)
	middle(notice,812,y,17,notice_tint,bold,width-55.)

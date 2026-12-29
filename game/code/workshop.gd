extends "res://code/effects.gd"
## Inventory and recipes share E with the battle and save code. Item buttons operate on bag counts only.
func draw_gallery_loadout(id,x,y):
	icon("star",x+9,y,18,GOLD)
	txt("推荐装备",x+25,y,16,GOLD,bold)
	var choices=Builds.picks(id)
	for k in 3:
		var item=choices[k]
		var r=Rect2(x+108+135*k,y-16,129,32)
		var color=E.color(item)
		var hot=region(r,"",item,Builds.hint(id,item))
		box(r,INK.lerp(color,.15 if hot else .078),color if hot else col(color,.4),6)
		icon(E.icon_of(item),r.position.x+20,y,19,color)
		txt(E.name_of(item),r.position.x+37,y,16,TEXT,bold,0,87)

func draw_build(p):
	stroke(278,64,278,116,col(COPPER,.55))
	icon("star",311,77,19,GOLD)
	txt("推荐装备",329,77,21,SHINE,bold)
	txt(C.NAMES[p.id]+" · "+Builds.BUILDS[p.id][0],302,106,16,SOFT,bold,0,158)
	var picks=Builds.picks(p.id)
	for k in 3:
		var item=picks[k]
		var r=Rect2(478+k*330,55,319,68)
		var x=r.position.x
		var status=Builds.state(p,s.bag,item)
		var worn=item in p.gear
		var tint=E.color(item)
		var hot=region(r,"recommend",item,Builds.hint(p.id,item)+"\n点击或按 %d 定位配方。"%[k+1])
		var active=craft_item==item
		var color=GOLD if active or hot else (MINT if worn else tint)
		box(r,INK.lerp(tint,.17 if active else (.135 if hot else .071)),color if active or hot else col(color,.46),9,2 if active else 1)
		draw_circle(Vector2(x+28,89),18,INK.lerp(tint,.17))
		icon(E.icon_of(item),x+28,89,23,tint)
		draw_circle(Vector2(x+13,69),9,OBSIDIAN)
		middle(str(k+1),x+13,69,13,GOLD,bold)
		txt(E.name_of(item),x+56,76,18,SHINE if active else TEXT,bold)
		var available=worn or s.bag[item]>0 or E.can_make(s.bag,item)
		end_text(status,r.end.x-13,76,15,MINT if available else SOFT,bold,128)
		txt(Builds.reason(p.id,item),x+56,103,15,SOFT,sans,0,251)

func draw_receiver(p):
	var chosen=Builds.recipient(s.slots,craft_item,gear_slot)
	var target=s.slots[chosen] if chosen>=0 else null
	var text=E.name_of(craft_item)
	if chosen>=0 and chosen!=gear_slot:
		var rank=Builds.priority(target.id,craft_item)
		var where="上阵" if chosen<Run.FIELD else "候补"
		var why=Builds.reason(target.id,craft_item) if rank else C.style(target.id)
		txt(text+" · "+("优先搭配" if rank else "职业适合"),520,766,16,SOFT,bold,0,226)
		tile_button(Rect2(747,745,178,43),"选 "+C.NAMES[target.id]+"  ·  "+where,"suggest_owner",chosen,"jade","person",16,C.NAMES[target.id]+" · "+text+"|"+why+"\n仅切换人选，保留当前配方。")
	elif craft_item in p.gear:
		middle(C.NAMES[p.id]+" 已穿戴 "+text+"，同名成装限一件",722,766,15,MINT,bold,402)
	elif chosen==gear_slot:
		var note=Builds.reason(p.id,craft_item)
		if note=="": note="符合她的职业定位"
		middle(C.NAMES[p.id]+"  ·  "+note,722,766,16,MINT,bold,402)
	else:
		middle("点选顶部推荐装备，查看对应的材料和配方",722,766,15,SOFT,sans,402)

func draw_workshop():
	var p=gear_owner()
	if not p: return
	draw_build(p)
	var q=C.profile(p.id,p.star,p.gear)
	var c=C.hue(C.HOUSE[p.id])
	var can=E.can_make(s.bag,craft_item)
	var wear=E.allowed(p.gear,craft_item)
	var plans=workshop_order.filter(func(i):return E.can_make(s.bag,i))
	var columns=[Rect2(84,156,394,648),Rect2(496,156,452,648),Rect2(965,156,550,648)]
	for rect_item in columns:
		box(rect_item,Color("141f39"),Color("374767"),12)
	for squad in 2:
		var y=188+187*squad
		icon("group" if not squad else "person",116,y,21,c if not squad else SOFT)
		txt("上阵" if not squad else "候补",137,y,19,SHINE,bold)
		var roster=[]
		for i in range(0,21) if not squad else range(21,Run.SIZE):
			if s.slots[i]: roster.append(i)
		end_text("%d / %d"%[roster.size(),s.level if not squad else C.BENCH],454,y,16,SOFT)
		if roster.is_empty():
			middle("暂无魔女",280,y+76,16,MUTED)
		for j in roster.size():
			var slot=roster[j]
			var u=s.slots[slot]
			var r=Rect2(108+j%4*88,y+24+74*(j/4),77,65)
			var hover=region(r,"gear_owner",slot,C.NAMES[u.id]+"  ·  "+C.BONDS[C.GUARD+C.ROLE[u.id]]+"|"+C.style(u.id)+"\n已装备 %d / 3 件，点击选择。"%u.gear.size())
			badge(u.id,r,0,hover or slot==gear_slot)
			if slot==gear_slot: box(r.grow(2),Color.TRANSPARENT,GOLD,7,2)
			box(Rect2(r.position.x+2,r.end.y-16,r.size.x-4,16),Color("080d20d6"),Color.TRANSPARENT,3)
			star_row(r.get_center().x,r.end.y-8,u.star,11,GOLD)
			for k in u.gear.size():
				diamond(r.end.x-7-k*10,r.position.y+7,4.1,E.color(u.gear[k]))
	stroke(107,537,454,537,FRAME)
	txt(C.NAMES[p.id],109,569,31,c,BRUSH)
	end_text(C.BONDS[C.HOUSE[p.id]]+" · "+C.BONDS[C.GUARD+C.ROLE[p.id]]+(" · 刺客" if p.id in C.ASSASSINS else ""),454,570,17,SOFT,bold,218)
	var base=C.profile(p.id,p.star)
	var pairs=[["生命",q.hp,base.hp],["攻击",q.atk,base.atk],["法力",q.mana,base.mana],["攻速","%.2f"%q.rate,"%.2f"%base.rate],["暴击",str(q.crit)+"%",str(base.crit)+"%"],["暴伤",str(q.cdmg)+"%",str(base.cdmg)+"%"]]
	for k in pairs.size():
		var attr=pairs[k]
		var x=108+(k%3)*119
		var y=607+(k/3)*32
		txt(attr[0],x,y,15,MUTED)
		end_text(str(attr[1]),x+101,y,17,MINT if attr[1]!=attr[2] else TEXT,bold,63)
	txt("已穿戴  %d / 3"%p.gear.size(),108,681,18,SHINE,bold)
	end_text("点击卸下",452,681,15,MUTED)
	for n in E.LIMIT:
		var r=Rect2(108+118*n,704,107,81)
		if n>=p.gear.size():
			box(r,INK,FRAME,7)
			icon("plus",r.get_center().x,r.get_center().y,21,DIM)
		else:
			var i=p.gear[n]
			var hot=region(r,"unequip",n,E.hint(i)+"\n点击卸回背包。")
			var hue=E.color(i)
			box(r,INK.lerp(hue,.16),GOLD if hot else col(hue,.54),8)
			icon(E.icon_of(i),r.get_center().x,729,29,hue)
			middle(E.name_of(i),r.get_center().x,764,15,TEXT,bold,99)
	icon("cube",529,190,23,ACCENT)
	txt("散件",552,189,21,SHINE,bold)
	end_text("点击穿戴   ·   两件可合成",922,190,15,MUTED)
	for i in E.PARTS:
		var r=Rect2(516+i%3*139,221+93*(i/3),132,82)
		var active=s.bag[i]>0
		var h=E.color(i)
		var hot=region(r,"equip",i,E.hint(i)+"\n可直接穿戴。合成前需先将散件卸回背包。",active)
		box(r,INK.lerp(h,.13 if active else .027),GOLD if hot else (col(h,.67) if active else FRAME),8)
		icon(E.ICONS[i],r.position.x+22,r.position.y+26,22,h if active else DIM)
		txt(E.name_of(i),r.position.x+39,r.position.y+26,17,h if active else MUTED,bold)
		end_text("×%d"%s.bag[i],r.end.x-10,r.position.y+26,16,SHINE if active else DIM,bold)
		middle(E.LABELS[i],r.get_center().x,r.position.y+58,15,SOFT if active else DIM,sans,123)
	stroke(519,417,922,417,FRAME)
	icon("gem",530,449,23,GOLD)
	txt("进阶装备",552,449,21,SHINE,bold)
	end_text("点击穿戴   ·   同名限一件",922,449,15,MUTED)
	var stock=[]
	for i in range(E.PARTS,E.COUNT):
		if s.bag[i]>0: stock.append(i)
	if stock.is_empty():
		glow(722,565,98,88,col(LILAC,.10))
		draw_arc(Vector2(722,557),45.,0.,TAU,60,col(LILAC,.26),1.5,true)
		icon("gem",722,557,46,col(LILAC,.68))
		var next=Builds.next_pick(p,s.bag)
		if next>=0:
			var shortage=Builds.shortage(Builds.missing(s.bag,next))
			middle("建议先做  ·  "+E.name_of(next),722,635,20,SHINE,bold,397)
			middle("材料已齐，点顶部装备查看配方" if not shortage else "还缺 "+shortage+"，可先穿散件",722,671,16,MINT if not shortage else SOFT,bold,397)
		else:
			middle("三件推荐装备已穿齐",722,640,18,MINT,bold)
			middle("可选择其他魔女继续配装",722,674,16,SOFT)
	for j in mini(8,stock.size()):
		var i=stock[j]
		var r=Rect2(516+j%2*208,481+65*(j/2),201,57)
		var hot=region(r,"equip",i,E.hint(i))
		var hue=E.color(i)
		box(r,INK.lerp(hue,.09),GOLD if hot else col(hue,.56),8)
		icon(E.icon_of(i),r.position.x+23,r.get_center().y,26,hue)
		txt(E.name_of(i),r.position.x+48,r.position.y+19,17,TEXT,bold,0,113)
		txt(E.job(i),r.position.x+48,r.position.y+40,14,hue)
		end_text("×%d"%s.bag[i],r.end.x-14,r.get_center().y,17,GOLD,bold)
	draw_receiver(p)
	icon("book",998,189,24,GOLD)
	txt("合成配方",1022,189,21,SHINE,bold)
	txt("可合成 %d 种"%plans.size(),1134,190,16,MINT if plans else MUTED,bold)
	square(1364,190,"left","recipe_page",-1,"上一页  ·  ←",32,"faint")
	middle("%d / 3"%(craft_page+1),1421,190,17,SOFT,roman)
	square(1477,190,"right","recipe_page",1,"下一页  ·  →",32,"faint")
	for j in 7:
		var i=workshop_order[craft_page*7+j]
		var data=E.RECIPES[i-E.PARTS]
		var ready=E.can_make(s.bag,i)
		var hue=E.color(i)
		var r=Rect2(986,222+j*49,508,44)
		var y=r.get_center().y
		var hot=region(r,"plan",i,E.hint(i))
		var marked=craft_item==i
		box(r,INK.lerp(hue,.2 if marked else (.109 if hot else .036)),GOLD if marked else (SOFT if hot else Color("36405d")),6,2 if marked else 1)
		icon(data[4],1008,y,21,hue)
		txt(data[2],1029,y,16,TEXT if marked or ready else SOFT,bold,0,105)
		txt(E.job(i),1132,y,15,hue)
		if Builds.priority(p.id,i)>0: icon("star",1181,y,14,GOLD)
		for k in 2:
			var id=data[k]
			var enough=s.bag[id]>int(k==1 and id==data[0])
			icon(E.ICONS[id],1212+k*98,y,17,E.color(id) if enough else DIM)
			txt(E.name_of(id),1226+k*98,y,15,TEXT if enough else MUTED)
		txt("+",1272,y,16,SOFT)
		end_text("可合成" if ready else "缺材料",1478,y,15,MINT if ready else DIM,bold)
	var hue=E.color(craft_item)
	icon(E.icon_of(craft_item),1008,595,28,hue)
	txt(E.name_of(craft_item),1033,595,22,hue,bold)
	end_text(E.stats_line(craft_item),1490,596,16,TEXT,bold,280)
	paragraph(E.RECIPES[craft_item-E.PARTS][5],993,635,16,SOFT,493,24)
	var spare=s.bag[craft_item]>0
	var reason="合成保留两件材料的基础属性，无法拆解。"
	var give="合成并给 "+C.NAMES[p.id]
	if craft_item in p.gear:
		reason="她已穿戴这件装备。重复的成装可分给其他魔女。"
		give="已穿戴"
	elif spare:
		reason="背包已有成装，可直接穿戴，不消耗散件。"
		give="穿戴已有的"+E.name_of(craft_item)
	elif not can:
		var shortage=Builds.shortage(Builds.missing(s.bag,craft_item))
		reason="还缺 "+shortage+"。已穿戴的散件需先卸回背包。"
	if not wear and craft_item not in p.gear:
		reason="装备栏已满，点击左下方已穿戴的装备可以卸下。"
		give="装备栏已满"
	middle(reason,1240,697,15,SOFT,sans,500)
	tile_button(Rect2(986,725,200,54),"合成到背包","forge",craft_item,"normal","gem",17,"合成后无法拆解。已有成装不会被消耗。",can)
	tile_button(Rect2(1197,725,297,54),give,"equip_stock" if spare else "forge_wear",craft_item,"gold","gem" if spare else "spark",18,reason,(spare or can) and wear)
	if workshop_note:
		middle(workshop_note,800,832,18,ROSE if workshop_error else MINT,bold)
	else:
		middle("点击顶部推荐装备或按 1 / 2 / 3 查看配方    ·    ★ 为当前魔女推荐    ·    左右键翻页    ·    B 或 Esc 返回",800,832,16,SOFT)

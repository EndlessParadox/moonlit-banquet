extends SceneTree
const C=preload("res://code/codex.gd")
func _initialize():
	var root_path=ProjectSettings.globalize_path("res://../archive/").simplify_path()+"/"
	var errors=0
	var output=[]
	for i in C.TOTAL:
		var stem="%02d_%s"%[i+1,C.NAMES[i]]
		var im=Image.load_from_file(root_path+"透明底/"+stem+".png")
		var bounds=im.get_used_rect()
		if im.get_size()!=Vector2i(3000,1800) or im.get_pixel(0,0).a!=0 or bounds.position.x<1 or bounds.position.y<1 or bounds.end.x>=3000 or bounds.end.y>=1800:
			printerr("Unexpected bounds ",stem," ",bounds)
			errors+=1
		var centers=[570,1500,2430]
		var margins=[]
		for j in 3:
			var b=im.get_region(Rect2i(centers[j]-465,0,930,1800)).get_used_rect()
			if b.size.y<990 or b.position.x<=0 or b.end.x>=930 or b.end.y<1494 or b.end.y>1522:
				printerr("Check framing ",stem," view ",j," ",b)
				errors+=1
			margins.append(mini(b.position.x,930-b.end.x))
		for kind in ["三视图","头部三视图"]:
			var page=Image.load_from_file(root_path+kind+"/"+stem+".png")
			if page.get_size()!=Vector2i(3000,1800):
				errors+=1
		var detail=Image.load_from_file(root_path+"面部特写/"+stem+".png")
		if detail.get_size()!=Vector2i(3000,1440):
			errors+=1
		for set_name in ["面部表情","脸型对照"]:
			if i>=16 and set_name=="脸型对照": continue
			var img=Image.load_from_file(root_path+set_name+"/"+stem+".png")
			var target=Vector2i(2100,1680) if set_name=="面部表情" else Vector2i(1600,1226)
			if img.get_size()!=target:
				printerr("Incorrect dimensions: ",stem," ",set_name)
				errors+=1
		print(stem," margins=",margins)
		if i>=16:
			for source in ["art/portraits/study_","art/sculpts/sculpt_"]:
				var page=Image.load_from_file(ProjectSettings.globalize_path("res://"+source+"%02d.png"%i))
				if page.is_empty() or page.get_width()*3!=page.get_height()*5: errors+=1
			continue
		var reference=Image.load_from_file(root_path+"建模参考/"+stem+".png")
		var w=reference.get_width()
		var h=reference.get_height()
		var best=1e9
		var split=0
		var quiet=[]
		for y in range(roundi(.31*h),roundi(.449*h)):
			var score=0.
			for x in range(22,w-22,3):
				var c=reference.get_pixel(x,y)
				if c.r<.67 or c.g<.62 or c.b<.59 or maxf(maxf(c.r,c.g),c.b)-minf(minf(c.r,c.g),c.b)>.269:
					score+=1.
			if score<4:
				quiet.append(y)
			if score<best:
				best=score
				split=y
		if not quiet.is_empty():
			split=quiet[quiet.size()/2]
		output.append(snappedf(float(w)/maxi(1,split),.001))
	print("Reference aspect ",output)
	print("Audit: ",errors," errors")
	quit(errors)

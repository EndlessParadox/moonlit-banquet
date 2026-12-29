extends RefCounted
## Atomic, versioned saves. Read primitive variants only. Keep one complete generation as a backup.
const R=preload("res://code/run.gd")
const DEFAULT_SETTINGS={"volume":65,"quality":1,"numbers":true,"fullscreen":false,"speed":1,"tips":true,"shake":true}
const FORMAT=1
var directory=""
var data={}
var volatile_only=false
var restored_backup=false
var read_only=false
var fallback=false
var last_error=OK
var updated=0
const LIMIT=1048576

func fresh():
	return {"format":FORMAT,"settings":DEFAULT_SETTINGS.duplicate(),"run":{},"best":[0,0,0],"complete":[0,0,0],"runs":0}

func _init(test=false,custom=""):
	volatile_only=test
	data=fresh()
	if test:
		return
	if custom!="":
		directory=custom
	elif OS.has_feature("editor"):
		directory=ProjectSettings.globalize_path("res://../saves").simplify_path()
	else:
		directory=OS.get_executable_path().get_base_dir().path_join("saves")
	if not probe():
		fallback=true
		directory=ProjectSettings.globalize_path("user://saves").simplify_path()
		read_only=not probe()
	read_profile()

func probe():
	if DirAccess.make_dir_recursive_absolute(directory)!=OK:
		return false
	var check=directory.path_join(".writing-%d"%OS.get_process_id())
	var f=FileAccess.open(check,FileAccess.WRITE)
	if not f:
		return false
	f.store_8(1)
	f.close()
	DirAccess.remove_absolute(check)
	return true

func path(name="profile.sav"):
	return directory.path_join(name)

static func valid(d):
	if typeof(d)!=TYPE_DICTIONARY or d.get("format")!=FORMAT:
		return false
	if typeof(d.get("settings"))!=TYPE_DICTIONARY or typeof(d.get("run"))!=TYPE_DICTIONARY:
		return false
	if not d.run.is_empty() and not R.valid(d.run):
		return false
	for key in ["best","complete"]:
		if typeof(d.get(key))!=TYPE_ARRAY or d[key].size()!=3:
			return false
		for score in d[key]:
			if typeof(score)!=TYPE_INT or score<0:
				return false
	for k in DEFAULT_SETTINGS:
		if typeof(d.settings.get(k))!=typeof(DEFAULT_SETTINGS[k]):
			return false
	if d.settings.quality not in [0,1,2] or d.settings.speed not in [1,2,3] or d.settings.volume not in range(101):
		return false
	return typeof(d.get("runs"))==TYPE_INT and d.runs>=0

func load_file(filename):
	if not FileAccess.file_exists(filename):
		return null
	var f=FileAccess.open(filename,FileAccess.READ)
	if not f or f.get_length()>LIMIT or f.get_length()<8:
		return null
	var length=f.get_32()
	if length!=f.get_length()-4:
		f.close()
		return null
	f.seek(0)
	var d=f.get_var(false)
	f.close()
	return d if valid(d) else null

func read_profile():
	var value=load_file(path())
	if value==null:
		value=load_file(path("profile.bak"))
		restored_backup=value!=null
	if value!=null:
		data=value

func write():
	if volatile_only:
		return valid(data)
	if read_only:
		return false
	if not valid(data):
		last_error=ERR_INVALID_DATA
		return false
	var temp=path("profile.new")
	var bak=path("profile.bak")
	var f=FileAccess.open(temp,FileAccess.WRITE)
	if not f:
		last_error=FileAccess.get_open_error()
		return false
	f.store_var(data,false)
	f.flush()
	last_error=f.get_error()
	f.close()
	if last_error!=OK or not load_file(temp):
		return false
	if FileAccess.file_exists(path()):
		if restored_backup:
			last_error=DirAccess.remove_absolute(path())
		else:
			if FileAccess.file_exists(bak):
				DirAccess.remove_absolute(bak)
			last_error=DirAccess.rename_absolute(path(),bak)
		if last_error!=OK:
			return false
	last_error=DirAccess.rename_absolute(temp,path())
	if last_error!=OK:
		return false
	restored_backup=false
	updated+=1
	return true

func save_run(r):
	if r.s.phase=="end":
		var k=r.s.difficulty
		data.runs+=1
		if r.s.hp>0:
			data.complete[k]+=1
		data.best[k]=maxi(data.best[k],r.s.score)
		data.run={}
	else:
		data.run=r.pack()
	return write()

func has_run():
	return not data.run.is_empty() and R.valid(data.run) and data.run.phase!="end"

extends RefCounted

var rules=preload("res://defense.gd").new()
var path := ""
var database: Dictionary
var failed := ""
var save_failed := false
var trial := false
var prefix := ""
var memory := false
var journal := {}
var loaded_hash := ""
var stale := false

func open(testing: bool) -> Dictionary:
	memory = testing
	if OS.has_feature("editor"):
		path = ProjectSettings.globalize_path("res://dist/")
	else:
		path = OS.get_executable_path().get_base_dir().path_join("dist/")
	return connect_slot(false)

func connect_slot(as_author: bool) -> Dictionary:
	trial=as_author
	prefix="user://trial.save" if trial else "user://fortress.save"
	loaded_hash=""
	stale=false
	save_failed=false
	var save=journal.get(prefix,"")
	if not memory:
		if FileAccess.file_exists(prefix):
			save=FileAccess.get_file_as_string(prefix)
			loaded_hash=save.sha256_text()
			if save.is_empty():
				failed="本機存檔無法讀取，已保留原檔。"
				return {}
		elif FileAccess.file_exists(prefix+".old"):
			save=FileAccess.get_file_as_string(prefix+".old")
			if save.is_empty():
				failed="備份無法讀取，已保留原檔。"
				return {}
	var reply=exchange({"init":true,"trial":trial,"saved":save})
	if reply.has("db"):
		database=reply.db
		reply.erase("db")
	return reply

func store(raw: String) -> bool:
	if memory:
		journal[prefix]=raw
		return true
	var current=FileAccess.get_sha256(prefix) if FileAccess.file_exists(prefix) else ""
	if current!=loaded_hash:
		stale=true
		return false
	var file=FileAccess.open(prefix+".next",FileAccess.WRITE)
	if not file: return false
	file.store_string(raw)
	file.flush()
	file.close()
	if FileAccess.get_file_as_string(prefix+".next")!=raw:return false
	var dir=DirAccess.open("user://")
	var name=prefix.get_file()
	if dir.file_exists(name):
		if dir.file_exists(name+".old") and dir.remove(name+".old")!=OK:return false
		if dir.rename(name,name+".old")!=OK:return false
	if dir.rename(name+".next",name)!=OK:
		if not dir.file_exists(name) and dir.file_exists(name+".old"):
			dir.rename(name+".old",name)
		return false
	loaded_hash=raw.sha256_text()
	return true

func exchange(packet: Dictionary) -> Dictionary:
	if failed!="":return {}
	var data=rules.v_tick(packet)
	if rules.failure!="" or not data is Dictionary:
		failed=rules.failure if rules.failure!="" else "戰鬥狀態無效。"
		return {}
	if data.has("save"):
		save_failed=not store(data.save)
		data.erase("save")
	return data

func shutdown():
	if rules!=null:rules.release_run()
	rules=null

# Imports only the player's recovery record, not browser cookies or running code.
func can_import() -> bool:
	return not trial and failed=="" and not stale and rules.v_game==null and rules.v_slot==null and loaded_hash=="" and rules.v_paid.is_empty() and rules.v_academyProfile==rules.v_initialProfile() and (memory and not journal.has(prefix) or not memory and not FileAccess.file_exists(prefix) and not FileAccess.file_exists(prefix+".old"))

func web_profile(text:String) -> Dictionary:
	if not can_import() or text.length()>4194304:return {}
	var reader=JSON.new()
	if reader.parse(text.trim_prefix("\ufeff").strip_edges())!=OK:return {}
	var doc=reader.data
	if not doc is Dictionary or not doc.get("profile") is Dictionary or not doc.get("runs") is Array:return {}
	var p=doc.profile
	if not rules._integer(p.get("gold")) or p.gold<0 or not p.get("owned") is Array or not p.get("best") is Array or p.best.size()!=4:return {}
	var result=rules.v_initialProfile()
	result.gold=int(p.gold)
	for i in 4:
		if not rules._integer(p.best[i]) or p.best[i]<0 or p.best[i]>60:return {}
		result.best[i]=int(p.best[i])
	var allowed={}
	for item in database.studies:
		if not item.has("role"):allowed[item.id]=item
	for id in database.rolePurchases:
		if id:allowed[id]={}
	for id in p.owned:
		if not id is String or not allowed.has(id) or id in result.owned:return {}
		result.owned.append(id)
	if p.get("equipped")!=null:
		if not p.equipped in result.owned or not allowed[p.equipped].has("cd"):return {}
		result.equipped=p.equipped
	var paid=[]
	for key in doc.runs:
		if not key is String or not key.begins_with("run/") or key.length()<5:return {}
		paid.append(key.substr(4))
	return {"profile":result,"receipts":paid}

func import_web(text:String) -> bool:
	var data=web_profile(text)
	if data.is_empty():return false
	rules.v_paid=data.receipts
	rules.v_academyProfile=data.profile
	save_failed=not store(rules.v_persist())
	if save_failed:
		rules.v_academyProfile=rules.v_initialProfile()
		rules.v_paid=[]
		return false
	return true

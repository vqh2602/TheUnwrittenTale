extends RefCounted

var path: String
var completed: Array[String] = []
var writable := true
var intro_seen := false

func _init(file: String) -> void:
	path = file
	if not FileAccess.file_exists(path) and not FileAccess.file_exists(path+".bak"):
		return
	for candidate in [path,path+".bak"]:
		if not FileAccess.file_exists(candidate): continue
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(candidate)) != OK: continue
		var data = parser.data
		if not data is Dictionary: continue
		if data.has("version") and data.version != 1:
			writable = false
			return
		if not data.get("completed") is Array or data.get("version") != 1: continue
		if not data.completed.all(func(id): return id is String): continue
		completed.assign(data.completed)
		intro_seen = not completed.is_empty() or data.get("intro_seen",false) == true
		return
	writable = false

func mark(id: String) -> bool:
	if not writable: return false
	if id in completed: return true
	var updated := completed.duplicate()
	updated.append(id)
	return write_progress(updated)

func acknowledge_intro() -> bool:
	if intro_seen: return true
	if not writable: return false
	return write_progress(completed.duplicate())

func write_progress(updated: Array[String]) -> bool:
	var temp := path+".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if not file: return false
	file.store_string(JSON.stringify({"version":1,"completed":updated,"intro_seen":true}))
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK: return false
	if FileAccess.file_exists(path) and not FileAccess.file_exists(path+".bak"):
		if DirAccess.copy_absolute(path,path+".bak") != OK: return false
	if DirAccess.rename_absolute(temp,path) != OK: return false
	intro_seen = true
	completed.assign(updated)
	DirAccess.copy_absolute(path,path+".bak")
	return true

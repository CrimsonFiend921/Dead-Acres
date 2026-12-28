class_name SaveFile
extends RefCounted
## Reads and writes the save: one JSON file on the device. The previous save
## is kept as a backup in case the newest one is damaged.

const VERSION := 1

static var path := "user://farm.json"


static func write(data: Dictionary) -> void:
	data["version"] = VERSION
	# Write beside the save first, so a crash midway can't damage it.
	var temporary := path + ".new"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	var is_written := file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if not is_written:
		push_warning("Could not save: the device may be full.")
		return
	# Only a readable save may become the backup.
	if not _read_from(path).is_empty():
		DirAccess.rename_absolute(path, _backup())
	DirAccess.rename_absolute(temporary, path)


## Deletes the farm for good.
static func erase() -> void:
	for file: String in [path, _backup(), path + ".new"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)


## Returns the newest readable save, or an empty dictionary if there is none.
static func read() -> Dictionary:
	var data := _read_from(path)
	return data if not data.is_empty() else _read_from(_backup())


static func _backup() -> String:
	return path + ".bak"


static func _read_from(from: String) -> Dictionary:
	if not FileAccess.file_exists(from):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(from)) != OK or json.data is not Dictionary:
		return {}
	# A save from a newer version of the game could be misread.
	if int(json.data.get("version", 0)) > VERSION:
		return {}
	return json.data

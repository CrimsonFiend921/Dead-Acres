class_name SaveFile
extends RefCounted
## Reads and writes the save: one JSON file on the device. The previous save
## is kept as a backup in case the newest one is damaged.

const VERSION := 1

static var path := "user://farm.json"
## The last save this game wrote, and how long it is, so that it need not be read again.
static var _written := ""
static var _length := 0


## Returns whether the farm is safely on the device.
static func write(data: Dictionary) -> bool:
	data["version"] = VERSION
	# Write beside the save first, so a crash midway can't damage it.
	var temporary := path + ".new"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return false
	var text := JSON.stringify(data)
	var is_written := file.store_string(text)
	file.close()
	if not is_written:
		push_warning("Could not save: the device may be full.")
		return false
	# Only a readable save may become the backup.
	if _is_ours() or not _read_from(path).is_empty():
		DirAccess.rename_absolute(path, _backup())
	if DirAccess.rename_absolute(temporary, path) != OK:
		push_warning("Could not save: the new save can't take the old one's place.")
		return false
	_written = path
	_length = text.to_utf8_buffer().size()
	return true


static func _is_ours() -> bool:
	if _written != path or not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	return file != null and file.get_length() == _length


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

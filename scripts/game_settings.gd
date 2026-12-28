class_name GameSettings
extends RefCounted
## What the player chose in Settings. Kept apart from the farm, so starting over
## doesn't change it.

const PATH := "user://settings.cfg"
const SECTION := "volume"
## In percent.
const DEFAULTS: Dictionary[String, int] = {"Effects": 80, "Music": 60}

static var _file: ConfigFile


static func volume(bus: String) -> int:
	return clampi(int(_load().get_value(SECTION, bus, DEFAULTS[bus])), 0, 100)


static func set_volume(bus: String, percent: int) -> void:
	_load().set_value(SECTION, bus, clampi(percent, 0, 100))
	_file.save(PATH)


static func vibrates() -> bool:
	return _load().get_value("feel", "vibration", true)


static func set_vibrates(enabled: bool) -> void:
	_load().set_value("feel", "vibration", enabled)
	_file.save(PATH)


static func _load() -> ConfigFile:
	if _file == null:
		_file = ConfigFile.new()
		# A missing file just means the defaults.
		_file.load(PATH)
	return _file

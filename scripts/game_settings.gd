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


static func tutorials() -> bool:
	return _load().get_value("play", "tutorials", true)


## Turning them on again also brings back what was already explained.
static func set_tutorials(enabled: bool) -> void:
	if enabled and not tutorials():
		_file.set_value("play", "explain_again", true)
	_load().set_value("play", "tutorials", enabled)
	_file.save(PATH)


## Returns true once after the tutorials were turned on again.
static func take_explain_again() -> bool:
	if not _load().get_value("play", "explain_again", false):
		return false
	_file.set_value("play", "explain_again", false)
	_file.save(PATH)
	return true


static func keeps_screen_on() -> bool:
	return _load().get_value("play", "keep_screen_on", false)


static func set_keeps_screen_on(enabled: bool) -> void:
	_load().set_value("play", "keep_screen_on", enabled)
	_file.save(PATH)
	apply_screen()


static func apply_screen() -> void:
	DisplayServer.screen_set_keep_on(keeps_screen_on())


static func _load() -> ConfigFile:
	if _file == null:
		_file = ConfigFile.new()
		# A missing file just means the defaults.
		_file.load(PATH)
	return _file

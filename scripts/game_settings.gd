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


## Turning them on again skips what was missed meanwhile, see Guide.catch_up().
static func set_tutorials(enabled: bool) -> void:
	if enabled and not tutorials():
		_file.set_value("play", "catch_up", true)
	_load().set_value("play", "tutorials", enabled)
	_file.save(PATH)


## Returns true once after the tutorials were turned on again.
static func take_catch_up() -> bool:
	if not _load().get_value("play", "catch_up", false):
		return false
	_file.set_value("play", "catch_up", false)
	_file.save(PATH)
	return true


## "en" or one of Phrases.LANGUAGES. Starts with the phone's language.
static func language() -> String:
	var phone := OS.get_locale_language()
	return _load().get_value("play", "language", phone if Phrases.LANGUAGES.has(phone) else "en")


static func set_language(chosen: String) -> void:
	_load().set_value("play", "language", chosen)
	_file.save(PATH)
	Phrases.use(chosen)


## Off until the player wants them.
static func has_reminders() -> bool:
	return _load().get_value("play", "reminders", false)


static func set_reminders(enabled: bool) -> void:
	_load().set_value("play", "reminders", enabled)
	_file.save(PATH)


static func has_large_text() -> bool:
	return _load().get_value("play", "large_text", false)


static func set_large_text(enabled: bool) -> void:
	_load().set_value("play", "large_text", enabled)
	_file.save(PATH)


static func keeps_screen_on() -> bool:
	return _load().get_value("play", "keep_screen_on", false)


static func set_keeps_screen_on(enabled: bool) -> void:
	_load().set_value("play", "keep_screen_on", enabled)
	_file.save(PATH)
	apply_screen()


## Draws half as often and leaves out what only floats through the air.
static func saves_battery() -> bool:
	return _load().get_value("play", "save_battery", false)


static func set_saves_battery(enabled: bool) -> void:
	_load().set_value("play", "save_battery", enabled)
	_file.save(PATH)


## Whether the game offered to sign in with Google Play Games once.
static func offered_sign_in() -> bool:
	return _load().get_value("play", "offered_sign_in", false)


static func set_offered_sign_in() -> void:
	_load().set_value("play", "offered_sign_in", true)
	_file.save(PATH)


static func apply_screen() -> void:
	DisplayServer.screen_set_keep_on(keeps_screen_on())


static func _load() -> ConfigFile:
	if _file == null:
		_file = ConfigFile.new()
		# A missing file just means the defaults.
		_file.load(PATH)
	return _file

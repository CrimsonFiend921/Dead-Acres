class_name SettingsPanel
extends Dialog
## The settings, opened from the farm or the intro screen.

## The farm was deleted, so whatever shows it has to load again.
signal started_over

const STEP := 20
const NAMES: Dictionary[String, String] = {"Effects": "Sounds", "Music": "Music"}

var _levels: Dictionary[String, Label] = {}
var _restart := HudStyle.button("", Vector2(760, 92), 34, HudStyle.STOP)
var _vibration := HudStyle.button("", Vector2(760, 92), 38)
var _taps := 0


func _init() -> void:
	super("Settings")
	for bus in NAMES:
		rows.add_child(_make_volume(bus))
	_vibration.pressed.connect(func() -> void:
		GameSettings.set_vibrates(not GameSettings.vibrates())
		Sound.buzz()
		_show())
	rows.add_child(_vibration)
	rows.add_child(_restart)
	rows.add_child(HudStyle.label("Version %s" % ProjectSettings.get_setting("application/config/version"), 28))
	_restart.pressed.connect(_ask_restart)


func open() -> void:
	_taps = 0
	_restart.text = "Start a new farm"
	_show()
	popup()


func _make_volume(bus: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	var title := HudStyle.label(NAMES[bus], 42)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.custom_minimum_size.x = 260
	row.add_child(title)
	for step: int in [-STEP, STEP]:
		var button := HudStyle.button("-" if step < 0 else "+", Vector2(130, 100), 56)
		button.pressed.connect(func() -> void:
			GameSettings.set_volume(bus, GameSettings.volume(bus) + step)
			Sound.apply_volumes()
			_show())
		row.add_child(button)
		if step < 0:
			_levels[bus] = HudStyle.label("", 42)
			_levels[bus].custom_minimum_size.x = 170
			row.add_child(_levels[bus])
	return row


func _show() -> void:
	for bus in _levels:
		var volume := GameSettings.volume(bus)
		_levels[bus].text = "Off" if volume == 0 else "%d%%" % volume
	_vibration.text = "Vibration: %s" % ("on" if GameSettings.vibrates() else "off")
	HudStyle.style_button(_vibration, HudStyle.GO if GameSettings.vibrates() else HudStyle.PANEL)


## This can't be undone, so it takes three taps.
func _ask_restart() -> void:
	_taps += 1
	match _taps:
		1:
			_restart.text = "Your farm will be gone. Tap again"
		2:
			_restart.text = "Last chance! Tap to delete the farm"
		3:
			SaveFile.erase()
			dismiss()
			started_over.emit()

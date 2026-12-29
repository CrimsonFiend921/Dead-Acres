class_name SettingsPanel
extends Dialog
## The settings, opened from the farm or the intro screen.

## The farm was deleted, so whatever shows it has to load again.
signal started_over
signal farmer_chosen(person: StringName)

## The text size changed, and this panel should open again after a reload.
static var _is_reopening := false

const STEP := 20
const NAMES: Dictionary[String, String] = {"Effects": "Sounds", "Music": "Music"}

var _levels: Dictionary[String, Label] = {}
var _restart := HudStyle.button("", Vector2(760, 92), 34, HudStyle.STOP)
var _vibration := HudStyle.button("", Vector2(760, 92), 38)
var _tutorials := HudStyle.button("", Vector2(760, 92), 38)
var _reminders := HudStyle.button("", Vector2(760, 92), 38)
var _screen := HudStyle.button("", Vector2(760, 92), 38)
var _text := HudStyle.button("", Vector2(760, 92), 38)
var _language := HudStyle.button("Language: English", Vector2(760, 92), 38, HudStyle.PANEL)
var _farmer := FarmerChoice.new(Vector2(370, 128))
var _taps := 0


func _init() -> void:
	super("Settings")
	_farmer.chosen.connect(farmer_chosen.emit)
	_farmer.hide()
	rows.add_child(_farmer)
	for bus in NAMES:
		rows.add_child(_make_volume(bus))
	_vibration.pressed.connect(func() -> void:
		GameSettings.set_vibrates(not GameSettings.vibrates())
		Sound.buzz()
		_show())
	_tutorials.pressed.connect(func() -> void:
		GameSettings.set_tutorials(not GameSettings.tutorials())
		_show())
	_reminders.pressed.connect(func() -> void:
		GameSettings.set_reminders(not GameSettings.has_reminders())
		if GameSettings.has_reminders():
			Reminders.ask_permission()
		_show())
	_screen.pressed.connect(func() -> void:
		GameSettings.set_keeps_screen_on(not GameSettings.keeps_screen_on())
		_show())
	_text.pressed.connect(func() -> void:
		GameSettings.set_large_text(not GameSettings.has_large_text())
		_is_reopening = true
		get_tree().reload_current_scene())
	# The cards measure their texts, so this takes a reload too.
	_language.pressed.connect(func() -> void:
		var choices: Array = ["en"] + Phrases.LANGUAGES.keys()
		GameSettings.set_language(choices[(choices.find(GameSettings.language()) + 1) % choices.size()])
		_is_reopening = true
		get_tree().reload_current_scene())
	rows.add_child(_language)
	rows.add_child(_vibration)
	rows.add_child(_tutorials)
	rows.add_child(_reminders)
	rows.add_child(_screen)
	rows.add_child(_text)
	rows.add_child(_make_google_play())
	rows.add_child(_restart)
	rows.add_child(HudStyle.label("Version %s" % ProjectSettings.get_setting("application/config/version"), 28))
	_restart.pressed.connect(_ask_restart)


## Every text is made in its size, so a new size takes a reload.
func _ready() -> void:
	if _is_reopening:
		_is_reopening = false
		open()


## Lets the player switch the farmer. Without a farm there is none to switch.
func show_farmer(person: StringName) -> void:
	_farmer.show_chosen(person)
	_farmer.show()


func open() -> void:
	_taps = 0
	_restart.text = "Start a new farm"
	_show()
	popup()


## The place for the player's Google Play ID. There is no sign-in yet.
func _make_google_play() -> Control:
	var card := PanelContainer.new()
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 4)
	style.set_content_margin_all(16)
	card.add_theme_stylebox_override("panel", style)
	var words := VBoxContainer.new()
	words.add_child(HudStyle.label("Google Play ID", 38))
	words.add_child(HudStyle.label("Not signed in. Sign-in comes in a later version.", 28))
	card.add_child(words)
	return card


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
	_show_switch(_vibration, "Vibration", GameSettings.vibrates())
	_show_switch(_tutorials, "Tutorials", GameSettings.tutorials())
	_show_switch(_reminders, "Reminders on my phone", GameSettings.has_reminders())
	_show_switch(_screen, "Keep the screen on", GameSettings.keeps_screen_on())
	_show_switch(_text, "Larger text", GameSettings.has_large_text())


func _show_switch(button: Button, title: String, is_on: bool) -> void:
	button.text = "%s: %s" % [title, "on" if is_on else "off"]
	HudStyle.style_button(button, HudStyle.GO if is_on else HudStyle.PANEL)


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

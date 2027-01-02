class_name SettingsPanel
extends Dialog
## The settings, opened from the farm or the intro screen.

## The farm was deleted, so whatever shows it has to load again.
signal started_over
signal farmer_chosen(person: StringName)
signal code_entered(code: String)
## The player wants to begin again with a bonus, see Prestige.
signal prestige_wanted

## The text size changed, and this panel should open again after a reload.
static var _is_reopening := false

const STEP := 10
const ROUND_SIZE := 92.0
const LESS := preload("res://assets/sprites/stall/round_less.png")
const MORE := preload("res://assets/sprites/stall/round_more.png")
const SWITCH_ON := preload("res://assets/sprites/stall/switch_on.png")
const SWITCH_OFF := preload("res://assets/sprites/stall/switch_off.png")
const NAMES: Dictionary[String, String] = {"Effects": "Sounds", "Music": "Music"}

var _sliders: Dictionary[String, VolumeSlider] = {}
var _restart := HudStyle.button("", Vector2(370, 104), 32, HudStyle.STOP)
## Prestige is a secret until its level opens it. The farm sets this.
var has_prestige := false
var _prestige := make_switch("Prestige")
var _vibration := make_switch()
var _tutorials := make_switch()
var _reminders := make_switch()
var _screen := make_switch()
var _battery := HudStyle.button("", Vector2(760, 92), 32, HudStyle.PANEL)
var _text := make_switch()
var _language := make_switch("Language: English")
var _farmer := FarmerChoice.new(Vector2(370, 128))
var _credits := CreditsPanel.new()
var _how_to := HowToPanel.new()
var _privacy := PrivacyPanel.new()
var _code := LineEdit.new()
var _code_answer := HudStyle.label("", 28)
var _account := HudStyle.paragraph("", 28, 720.0)
var _sign_in := HudStyle.button("Sign in", Vector2(280, 84), 34)
var _taps := 0


func _init() -> void:
	super("Settings")
	_farmer.chosen.connect(farmer_chosen.emit)
	_farmer.hide()
	rows.add_child(_farmer)
	for bus in NAMES:
		rows.add_child(_make_volume(bus))
	# High up, so the phone's keyboard doesn't cover it.
	rows.add_child(_make_promo_code())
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
	_battery.pressed.connect(func() -> void:
		GameSettings.set_saves_battery(not GameSettings.saves_battery())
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
	var switches := GridContainer.new()
	switches.columns = 2
	switches.add_theme_constant_override("h_separation", 20)
	switches.add_theme_constant_override("v_separation", 16)
	for button: Button in [_language, _text, _vibration, _tutorials, _reminders, _screen]:
		switches.add_child(button)
	rows.add_child(switches)
	_battery.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(_battery)
	var how_to := HudStyle.button("How to play", Vector2(280, 92), 32)
	how_to.pressed.connect(_how_to.popup)
	add_child(_how_to)
	var credits := HudStyle.button("Credits", Vector2(220, 92), 32, HudStyle.PANEL)
	credits.pressed.connect(_credits.popup)
	add_child(_credits)
	var privacy := HudStyle.button("Privacy", Vector2(220, 92), 32, HudStyle.PANEL)
	privacy.pressed.connect(_privacy.popup)
	add_child(_privacy)
	var pages := HBoxContainer.new()
	pages.add_theme_constant_override("separation", 20)
	for button: Button in [how_to, credits, privacy]:
		pages.add_child(button)
	rows.add_child(pages)
	rows.add_child(_make_google_play())
	_prestige.pressed.connect(func() -> void:
		dismiss()
		prestige_wanted.emit())
	_prestige.custom_minimum_size.y = 104.0
	_prestige.hide()
	_restart.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_restart.size_flags_horizontal = SIZE_EXPAND_FILL
	var farms := HBoxContainer.new()
	farms.add_theme_constant_override("separation", 20)
	farms.add_child(_prestige)
	farms.add_child(_restart)
	rows.add_child(farms)
	rows.add_child(HudStyle.label("Version %s" % ProjectSettings.get_setting("application/config/version"), 28))
	_restart.pressed.connect(_ask_restart)


## Every text is made in its size, so a new size takes a reload.
func _ready() -> void:
	if _is_reopening:
		_is_reopening = false
		open()


## Lets the player switch the farmer. Without a farm there is
## none to switch.
func show_farmer(person: StringName) -> void:
	_farmer.show_chosen(person)
	_farmer.show()


func open() -> void:
	_taps = 0
	_restart.text = "Delete this farm"
	_code.text = ""
	answer_code("Got a promo code? Type it here.")
	_prestige.visible = _farmer.visible and has_prestige
	_show()
	popup()


## Says under the promo code what came of it.
func answer_code(text: String) -> void:
	_code_answer.text = text


func _make_promo_code() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	_code.placeholder_text = "Promo code"
	_code.max_length = 24
	_code.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_code.custom_minimum_size = Vector2(560, 92)
	_code.add_theme_font_size_override("font_size", HudStyle.text_size(38))
	for color: String in ["font_color", "caret_color"]:
		_code.add_theme_color_override(color, HudStyle.TEXT)
	_code.add_theme_color_override("font_placeholder_color", HudStyle.FADED_TEXT)
	for state: String in ["normal", "focus"]:
		_code.add_theme_stylebox_override(state, Stall.box(&"field", 26, 10))
	_code.text_submitted.connect(func(_text: String) -> void: _enter_code())
	row.add_child(_code)
	var use := HudStyle.button("Use", Vector2(184, 92), 38)
	use.pressed.connect(_enter_code)
	row.add_child(use)
	var parts := VBoxContainer.new()
	parts.add_child(row)
	parts.add_child(_code_answer)
	return parts


func _enter_code() -> void:
	_code.release_focus()
	var code := PromoCodes.clean(_code.text)
	if code.is_empty():
		answer_code("Type a code first.")
	else:
		code_entered.emit(code)


## Signing in with Google Play Games. Only phones with a build from Google Play can.
func _make_google_play() -> Control:
	var card := PanelContainer.new()
	var style := HudStyle.box(HudStyle.PANEL, HudStyle.BORDER, 4)
	style.set_content_margin_all(16)
	card.add_theme_stylebox_override("panel", style)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 10)
	words.add_child(HudStyle.label("Google Play Games", 38))
	words.add_child(_account)
	_sign_in.size_flags_horizontal = SIZE_SHRINK_CENTER
	_sign_in.pressed.connect(PlayGames.sign_in)
	words.add_child(_sign_in)
	card.add_child(words)
	PlayGames.changed.connect(_show_account)
	PlayGames.answered.connect(func(is_signed_in: bool) -> void:
		if not is_signed_in:
			_account.text = "That didn't work. Check your internet connection and try again.")
	return card


func _show_account() -> void:
	_sign_in.visible = PlayGames.is_available() and not PlayGames.is_signed_in
	_sign_in.disabled = PlayGames.is_busy
	if not PlayGames.is_available():
		_account.text = "Sign-in works in the version from Google Play."
	elif PlayGames.is_signed_in:
		_account.text = "You are signed in." if PlayGames.player_name.is_empty() else "Signed in as %s" % PlayGames.player_name
	else:
		_account.text = "You are not signed in. Your farm is saved on this phone either way."


## One of two in a row. A long name takes two lines.
static func make_switch(text := "", size := Vector2(370, 118)) -> Button:
	var button := HudStyle.button(text, size, 32, HudStyle.PANEL)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return button


func _make_volume(bus: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var title := HudStyle.label(NAMES[bus], 42)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.custom_minimum_size.x = 200
	row.add_child(title)
	var slider := VolumeSlider.new()
	_sliders[bus] = slider
	slider.moved.connect(_set_volume.bind(bus))
	for step: int in [-STEP, STEP]:
		var button := HudStyle.icon_button(LESS if step < 0 else MORE, ROUND_SIZE)
		HudStyle.squash(button)
		button.pressed.connect(func() -> void: _set_volume(GameSettings.volume(bus) + step, bus))
		row.add_child(button)
		if step < 0:
			row.add_child(slider)
	return row


func _set_volume(percent: int, bus: String) -> void:
	GameSettings.set_volume(bus, percent)
	Sound.apply_volumes()
	_show()


func _show() -> void:
	_show_account()
	for bus in _sliders:
		_sliders[bus].percent = GameSettings.volume(bus)
	show_switch(_vibration, "Vibration", GameSettings.vibrates())
	show_switch(_tutorials, "Tutorials", GameSettings.tutorials())
	show_switch(_reminders, "Reminders on my phone", GameSettings.has_reminders())
	show_switch(_screen, "Keep the screen on", GameSettings.keeps_screen_on())
	show_switch(_battery, "Save battery, with fewer effects", GameSettings.saves_battery())
	show_switch(_text, "Larger text", GameSettings.has_large_text())


static func show_switch(button: Button, title: String, is_on: bool) -> void:
	button.text = title
	button.icon = SWITCH_ON if is_on else SWITCH_OFF
	button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	button.add_theme_constant_override("icon_max_width", 104)
	for style_name in ["normal", "hover", "pressed"]:
		var style := button.get_theme_stylebox(style_name)
		style.content_margin_left = 20
		style.content_margin_right = 16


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

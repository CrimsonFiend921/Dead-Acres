class_name Intro
extends Control
## The first screen: the logo over the farm, and the way into the game.
## All of its art is in assets/intro/. The nodes set the sizes on screen, so a
## file can be replaced by a sharper one of the same shape without other changes.

const FARM_SCENE := "res://scenes/farm.tscn"

## From the top of the barn and silo to the bottom of the backdrop, as a part of
## the backdrop's width. The logo goes in the sky above that.
const FARM_HEIGHT := 1.255
## The words painted on the buttons: where, how large, and what is behind them.
const TITLES: Dictionary[String, Array] = {
	"Store": ["Store", Rect2(0.13, 0.67, 0.74, 0.18), 36, Color("995a31")],
	"Invasion": ["Invasion", Rect2(0.13, 0.67, 0.74, 0.18), 36, Color("995a31")],
	"Play": ["Play", Rect2(0.24, 0.34, 0.52, 0.38), 104, Color("f0b02f")],
	"HighScore": ["High Score", Rect2(0.26, 0.22, 0.65, 0.56), 36, Color("8b552f")],
}
## With the phone on its side: where the farm starts in the wide backdrop, as a part
## of its width. The logo and the buttons are left of it.
const WIDE := "res://assets/intro/backdrop_wide.webp"
const UPRIGHT := "res://assets/intro/backdrop.png"
const WIDE_FARM := 0.53
## How much of the wide sky may be cut off.
const WIDE_SKY := 0.14
const BUTTONS_HEIGHT := 480.0
const LOGO_WIDTHS := Vector2(800, 1000)

var _play_tween: Tween
var _settings_panel := SettingsPanel.new()
var _records_panel := RecordsPanel.new()

@onready var _backdrop: TextureRect = $Backdrop
@onready var _logo: TextureRect = $Logo
@onready var _buttons: Control = $Buttons
@onready var _play: TextureButton = $Buttons/Play
@onready var _store: TextureButton = $Buttons/Store
@onready var _invasion: TextureButton = $Buttons/Invasion
@onready var _settings: TextureButton = $Buttons/Settings
@onready var _high_score: TextureButton = $Buttons/HighScore
@onready var _version: Label = $Buttons/Version
@onready var _fade: ColorRect = $Fade


func _ready() -> void:
	Shape.follow(get_window())
	_version.text = "VERSION %s" % ProjectSettings.get_setting("application/config/version")
	add_child(_settings_panel)
	add_child(_records_panel)
	for button: TextureButton in _buttons.find_children("*", "TextureButton"):
		button.pivot_offset = button.size / 2.0
		button.button_down.connect(_squash.bind(button, 0.93))
		button.button_up.connect(_squash.bind(button, 1.0))
	for button: String in TITLES:
		var about: Array = TITLES[button]
		var picture: Control = _buttons.get_node(button)
		var board := HudStyle.box(about[3], about[3], 0)
		board.set_corner_radius_all(12)
		picture.add_child(TitlePlate.new(about[0], about[1], picture.size, about[2], board))
	_play.pressed.connect(_start_game)
	_store.pressed.connect(func() -> void:
		BottomMenu.opening = &"store"
		_start_game())
	_invasion.pressed.connect(func() -> void:
		BottomMenu.opening = &"invasion"
		_start_game())
	_settings.pressed.connect(_settings_panel.open)
	var saved := SaveFile.read()
	# For the page on how to play.
	Rewards.level = int(saved.get("level", 1))
	if not saved.is_empty():
		_settings_panel.show_farmer(StringName(saved.get("farmer", "")))
	_settings_panel.farmer_chosen.connect(func(person: StringName) -> void:
		var data := SaveFile.read()
		data["farmer"] = person
		SaveFile.write(data))
	_settings_panel.code_entered.connect(func(_typed: String) -> void:
		_settings_panel.answer_code("Tap Play first, then use it in the farm's Settings."))
	_high_score.pressed.connect(_show_records)
	Sound.play_music("farm")
	Sound.play_ambience("")
	resized.connect(_fit_to_screen)
	_fit_to_screen()
	_animate()
	Ground.load_ahead()


## Taller phones show more sky and get a bigger logo.
func _fit_to_screen() -> void:
	var is_wide := Shape.is_wide(self)
	var picture := WIDE if is_wide else UPRIGHT
	if _backdrop.texture.resource_path != picture:
		_backdrop.texture = load(picture)
	var art := _backdrop.texture.get_size()
	_backdrop.size = art * maxf(size.x / art.x, size.y / art.y)
	_backdrop.position = Vector2((size.x - _backdrop.size.x) / 2.0, size.y - _backdrop.size.y)
	_buttons.anchor_right = 1.0
	_buttons.offset_left = 0.0
	if is_wide:
		# A tablet cuts off some of the picture, the same on both sides.
		_backdrop.position = Vector2((size.x - _backdrop.size.x) / 2.0,
			-minf(_backdrop.size.y - size.y, _backdrop.size.y * WIDE_SKY))
		var left := Shape.insets(self).x
		var farm := maxf(_backdrop.position.x + _backdrop.size.x * WIDE_FARM, 950.0 + left)
		_buttons.offset_left = left
		_buttons.anchor_right = farm / size.x
		_place_logo(Rect2(left, 20, farm - left, size.y - BUTTONS_HEIGHT - 40))
		return
	var top := _notch_height()
	var sky := size.y - _backdrop.size.x * FARM_HEIGHT - top
	_place_logo(Rect2(0, top, size.x, sky))


func _place_logo(room: Rect2) -> void:
	var shape := _logo.texture.get_size()
	var width := clampf(room.size.y * shape.x / shape.y, LOGO_WIDTHS.x, LOGO_WIDTHS.y)
	_logo.size = Vector2(width, width * shape.y / shape.x)
	_logo.position = room.position + Vector2((room.size.x - width) / 2.0, maxf(room.size.y - _logo.size.y, 0.0) / 2.0)
	_logo.pivot_offset = _logo.size / 2.0


func _notch_height() -> float:
	if not OS.has_feature("mobile"):
		return 0.0
	return DisplayServer.get_display_safe_area().position.y * size.y / DisplayServer.window_get_size().y


func _animate() -> void:
	var sway := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	sway.tween_property(_logo, "rotation_degrees", 1.0, 2.2)
	sway.tween_property(_logo, "rotation_degrees", -1.0, 2.2)
	_play_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	_play_tween.tween_property(_play, "scale", Vector2.ONE * 1.03, 0.8)
	_play_tween.tween_property(_play, "scale", Vector2.ONE, 0.8)


func _squash(button: TextureButton, to: float) -> void:
	if button == _play:
		_play_tween.kill()
	create_tween().tween_property(button, "scale", Vector2.ONE * to, 0.08)


func _show_records() -> void:
	var data := SaveFile.read()
	var records := Records.new()
	records.restore(data)
	_records_panel.open(records, int(data.get("level", 1)))


func _start_game() -> void:
	_fade.show()
	# The farm takes a moment to load, and longer on an older phone.
	var wait := HudStyle.label("Waking the zombies...", 56)
	wait.add_theme_color_override("font_color", HudStyle.CARD)
	wait.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	wait.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fade.add_child(wait)
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, 0.25)
	tween.tween_callback(func() -> void: get_tree().change_scene_to_file(FARM_SCENE))

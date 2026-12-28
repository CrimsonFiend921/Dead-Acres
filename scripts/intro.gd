class_name Intro
extends Control
## The first screen: the logo over the farm, and the way into the game.
## All of its art is in assets/intro/. The nodes set the sizes on screen, so a
## file can be replaced by a sharper one of the same shape without other changes.

const FARM_SCENE := "res://scenes/farm.tscn"

## Buttons whose features don't exist yet, and what they say when tapped.
const COMING_SOON: Dictionary[StringName, String] = {
	&"Settings": "Settings are coming later!",
	&"HighScore": "High scores are coming later!",
}

## From the top of the barn and silo to the bottom of the backdrop, as a part of
## the backdrop's width. The logo goes in the sky above that.
const FARM_HEIGHT := 1.255
const LOGO_WIDTHS := Vector2(800, 1000)

var _notice_tween: Tween
var _play_tween: Tween

@onready var _backdrop: TextureRect = $Backdrop
@onready var _logo: TextureRect = $Logo
@onready var _buttons: Control = $Buttons
@onready var _play: TextureButton = $Buttons/Play
@onready var _store: TextureButton = $Buttons/Store
@onready var _invasion: TextureButton = $Buttons/Invasion
@onready var _notice: Label = $Buttons/Notice
@onready var _version: Label = $Buttons/Version
@onready var _fade: ColorRect = $Fade


func _ready() -> void:
	_version.text = "VERSION %s" % ProjectSettings.get_setting("application/config/version")
	_notice.add_theme_stylebox_override("normal", HudStyle.box(HudStyle.CARD, HudStyle.BORDER, 6))
	for button: TextureButton in _buttons.find_children("*", "TextureButton"):
		button.pivot_offset = button.size / 2.0
		button.button_down.connect(_squash.bind(button, 0.93))
		button.button_up.connect(_squash.bind(button, 1.0))
		if COMING_SOON.has(button.name):
			button.pressed.connect(_show_notice.bind(COMING_SOON[button.name]))
	_play.pressed.connect(_start_game)
	_store.pressed.connect(func() -> void:
		BottomMenu.opening = &"store"
		_start_game())
	_invasion.pressed.connect(func() -> void:
		BottomMenu.opening = &"invasion"
		_start_game())
	resized.connect(_fit_to_screen)
	_fit_to_screen()
	_animate()


## Taller phones show more sky and get a bigger logo.
func _fit_to_screen() -> void:
	var art := _backdrop.texture.get_size()
	_backdrop.size = art * maxf(size.x / art.x, size.y / art.y)
	_backdrop.position = Vector2((size.x - _backdrop.size.x) / 2.0, size.y - _backdrop.size.y)
	var top := _notch_height()
	var sky := size.y - _backdrop.size.x * FARM_HEIGHT - top
	var shape := _logo.texture.get_size()
	var width := clampf(sky * shape.x / shape.y, LOGO_WIDTHS.x, LOGO_WIDTHS.y)
	_logo.size = Vector2(width, width * shape.y / shape.x)
	_logo.position = Vector2((size.x - width) / 2.0, top + maxf(sky - _logo.size.y, 0.0) / 2.0)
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


func _show_notice(text: String) -> void:
	_notice.text = text
	_notice.show()
	if _notice_tween:
		_notice_tween.kill()
	_notice.modulate.a = 1.0
	_notice_tween = create_tween()
	_notice_tween.tween_property(_notice, "modulate:a", 0.0, 0.4).set_delay(1.8)
	_notice_tween.tween_callback(_notice.hide)


func _start_game() -> void:
	_fade.show()
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, 0.25)
	tween.tween_callback(func() -> void: get_tree().change_scene_to_file(FARM_SCENE))

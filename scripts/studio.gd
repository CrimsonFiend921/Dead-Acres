class_name Studio
extends Control
## The clip of Crimson Games, once each time the game opens, between Godot's own
## screen and the title screen. A tap skips it. If it can't play, the title screen
## comes right away.
##
## There are two clips in assets/studio/, for a phone held upright and on its side.
## Turning the phone goes on with the other one.

const INTRO_SCENE := "res://scenes/intro.tscn"
const UPRIGHT := "res://assets/studio/clip_upright.ogv"
const SIDEWAYS := "res://assets/studio/clip_sideways.ogv"
## The part of each that must always show, as a part of its width or height: the name
## of the studio. The rest may be cut off on some screens.
const SAFE_WIDTH := 0.95
const SAFE_HEIGHT := 0.6
const FADE_SECONDS := 0.25
## How long to wait for a clip that doesn't start, or doesn't end.
const LONGEST_START := 1.5
const LONGEST := 9.0

var is_leaving := false
## For tests of a phone that can't play it.
var has_clip := true
var _elapsed := 0.0
var _has_ended := false
var _intro: PackedScene
var _is_sideways := false
## A long phone is longer than the upright clip. Its mirror image goes on above and below.
var _mirrors: Array[TextureRect] = []

@onready var _back: ColorRect = $Back
@onready var _clip: VideoStreamPlayer = $Clip


func _ready() -> void:
	Shape.follow(get_window())
	# Godot's screen stays the background until there is a picture.
	_back.color = ProjectSettings.get_setting("application/boot_splash/bg_color", Color.BLACK)
	resized.connect(_fit_to_screen)
	_clip.finished.connect(func() -> void: _has_ended = true)
	# Loaded while Godot's screen still shows, so that nothing disturbs the clip. In the
	# background it would give errors when the game is closed before it is done.
	_intro = load(INTRO_SCENE)
	for index in 2:
		var mirror := TextureRect.new()
		mirror.flip_v = true
		mirror.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mirror.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(mirror)
		_mirrors.append(mirror)
	# The first frame after opening counts as a long one, and would skip the start.
	await get_tree().process_frame
	await get_tree().process_frame
	Pace.stay_awake()
	_clip.stream = _find_clip()
	if _clip.stream == null:
		leave()
		return
	_clip.play()
	_fit_to_screen()


func _find_clip() -> VideoStream:
	_is_sideways = Shape.is_wide(self)
	var path := SIDEWAYS if _is_sideways else UPRIGHT
	return load(path) if has_clip and ResourceLoader.exists(path) else null


func _process(delta: float) -> void:
	if is_leaving:
		return
	_elapsed += delta
	if _clip.stream_position > 0.0 or _has_ended:
		_back.color = Color.BLACK
	elif _elapsed > LONGEST_START:
		leave()
	# A phone that can't play the sound never says that the clip has ended.
	if _clip.stream_position > 0.0 and _clip.stream_position >= _clip.get_stream_length():
		_has_ended = true
	if _has_ended or _elapsed > LONGEST:
		leave()
	_fit_to_screen()


func _input(event: InputEvent) -> void:
	if event.is_pressed() and (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey):
		get_viewport().set_input_as_handled()
		leave()


## The phone was turned: goes on with the other clip from the same moment.
func _swap_clip() -> void:
	var moment := _clip.stream_position
	_clip.stream = _find_clip()
	_clip.play()
	_clip.stream_position = moment


## Fills the screen, unless that would cut into the name.
func _fit_to_screen() -> void:
	if _clip.is_playing() and not is_leaving and Shape.is_wide(self) != _is_sideways:
		_swap_clip()
	var picture := _clip.get_video_texture()
	if picture == null or picture.get_width() == 0:
		return
	var art := picture.get_size()
	var scales := size / art
	var most := scales.y / SAFE_HEIGHT if _is_sideways else scales.x / SAFE_WIDTH
	_clip.size = art * minf(maxf(scales.x, scales.y), most)
	_clip.position = (size - _clip.size) / 2.0
	for index in 2:
		var mirror := _mirrors[index]
		mirror.texture = picture
		mirror.size = _clip.size
		mirror.position = _clip.position + Vector2(0, _clip.size.y * (index * 2 - 1))


## Fades to black, and the title screen out of it.
func leave() -> void:
	if is_leaving:
		return
	is_leaving = true
	# It lies over both screens, so that nothing flashes in between.
	var layer := CanvasLayer.new()
	layer.layer = 100
	var cover := ColorRect.new()
	cover.color = Color(Color.BLACK, 0.0)
	cover.set_anchors_preset(PRESET_FULL_RECT)
	cover.mouse_filter = MOUSE_FILTER_IGNORE
	layer.add_child(cover)
	get_tree().root.add_child.call_deferred(layer)
	await layer.ready
	var tween := layer.create_tween()
	var intro := _intro
	tween.tween_property(cover, "color:a", 1.0, FADE_SECONDS)
	tween.parallel().tween_property(_clip, "volume", 0.0, FADE_SECONDS)
	tween.tween_callback(func() -> void:
		layer.get_tree().change_scene_to_packed(intro))
	# The title screen's first frames take longer, which would eat the fade.
	tween.tween_interval(0.1)
	tween.tween_property(cover, "color:a", 0.0, FADE_SECONDS)
	tween.tween_callback(layer.queue_free)

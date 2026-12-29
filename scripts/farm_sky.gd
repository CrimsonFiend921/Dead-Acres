class_name FarmSky
extends CanvasLayer
## Rain, snow or fog over the farm, under the buttons and menus.

const SHADERS: Dictionary[StringName, Shader] = {
	Weather.RAIN: preload("res://assets/shaders/rain.gdshader"),
	Weather.SNOW: preload("res://assets/shaders/snow.gdshader"),
	Weather.FOG: preload("res://assets/shaders/fog.gdshader"),
}
const FADE_SECONDS := 1.5
## How much snow lies around in winter, while it isn't snowing.
const WINTER_SNOW := 0.5
## How wet the ground still is after the rain.
const AFTER_RAIN := 0.6

## Everything on the farm that snow lies on shares this.
static var snow_caps: ShaderMaterial

var weather := Weather.CLEAR

var _view := ColorRect.new()
var _fade: Tween
var _drift := SeasonDrift.new()


func _init() -> void:
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.hide()
	add_child(_drift)
	add_child(_view)


func _ready() -> void:
	_view.resized.connect(_fit)


static func caps() -> ShaderMaterial:
	if snow_caps == null:
		snow_caps = ShaderMaterial.new()
		snow_caps.shader = preload("res://assets/shaders/snow_caps.gdshader")
	return snow_caps


## How much snow lies on the farm now, from 0 to 1.
static func snow() -> float:
	if Weather.now() == Weather.SNOW:
		return 1.0
	return WINTER_SNOW if Seasons.now() == &"winter" else 0.0


## How wet the ground is now, from 0 to 1.
static func puddles() -> float:
	if Weather.now() == Weather.RAIN:
		return 1.0
	return AFTER_RAIN if Weather.at(Time.get_unix_time_from_system() - Weather.SLOT_SECONDS) == Weather.RAIN else 0.0


## Shows the weather and the season on the farm itself.
func dress(ground: Ground, at_once := false) -> void:
	var season := Seasons.now()
	# Fireflies only come out when it gets dark.
	var floats := weather == Weather.CLEAR and (season != &"summer" or Daylight.is_night())
	_drift.season = season if floats else &""
	caps().set_shader_parameter("amount", snow())
	if at_once:
		ground.snow = snow()
		ground.puddles = puddles()
	elif ground.snow != snow() or ground.puddles != puddles():
		var change := create_tween().set_parallel()
		change.tween_property(ground, "snow", snow(), FADE_SECONDS * 2.0)
		change.tween_property(ground, "puddles", puddles(), FADE_SECONDS * 2.0)


## Fades from the last weather to this one.
func show_weather(next: StringName, at_once := false) -> void:
	if next == weather:
		return
	weather = next
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(_view, "modulate:a", 0.0, 0.0 if at_once or not _view.visible else FADE_SECONDS)
	_fade.tween_callback(_change)
	_fade.tween_property(_view, "modulate:a", 1.0, 0.0 if at_once else FADE_SECONDS)


func _change() -> void:
	_view.visible = SHADERS.has(weather)
	if not _view.visible:
		return
	var painted := ShaderMaterial.new()
	painted.shader = SHADERS[weather]
	_view.material = painted
	_fit()


func _fit() -> void:
	if _view.material:
		(_view.material as ShaderMaterial).set_shader_parameter("size", _view.size)

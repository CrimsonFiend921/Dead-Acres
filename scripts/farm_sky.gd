class_name FarmSky
extends CanvasLayer
## Rain, snow or fog over the farm, under the buttons and menus.

const SHADERS: Dictionary[StringName, Shader] = {
	Weather.RAIN: preload("res://assets/shaders/rain.gdshader"),
	Weather.SNOW: preload("res://assets/shaders/snow.gdshader"),
	Weather.FOG: preload("res://assets/shaders/fog.gdshader"),
}
const FADE_SECONDS := 1.5

var weather := Weather.CLEAR

var _view := ColorRect.new()
var _fade: Tween


func _init() -> void:
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.hide()
	add_child(_view)


func _ready() -> void:
	_view.resized.connect(_fit)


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

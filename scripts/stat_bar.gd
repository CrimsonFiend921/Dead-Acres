class_name StatBar
extends Control
## A bar at the top of the farm screen: a picture, a text, and a fill in a
## wooden frame.

signal tapped

const HEIGHT := 78.0
const TROUGH := Color("5a3826")
## The wood around the fill, at the sides and above and below.
const WOOD := Vector2(20, 17)
## The bar starts under the picture, which is taller than the bar.
const BAR_LEFT := 46.0
const BAR_INSET := 5.0
const PICTURE_SIZE := Vector2(84, 84)
## The round ends of the fill keep their shape.
const FILL_END := 18.0
const FILL_SECONDS := 0.35
const TEXT_SIZE := 34

@export var frame: Texture2D
@export var picture: Texture2D
## What fills the bar.
@export var fill: Texture2D

## How full the bar is, from 0 to 1.
var _filled := 0.0:
	set(value):
		_filled = value
		queue_redraw()

var _text := HudStyle.label("", TEXT_SIZE)
var _tween: Tween
var _is_shown := false


func _ready() -> void:
	custom_minimum_size.y = HEIGHT
	mouse_filter = MOUSE_FILTER_IGNORE
	HudStyle.outline(_text, 12)
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_text)
	_text.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_text.offset_left = PICTURE_SIZE.x - 8.0
	var icon := HudStyle.picture(picture, PICTURE_SIZE)
	add_child(icon)
	icon.position.y = (HEIGHT - PICTURE_SIZE.y) / 2.0
	resized.connect(_fit)


## Makes the text smaller when the bar is short.
func _fit() -> void:
	var room := size.x - PICTURE_SIZE.x - 14.0
	if room > 0.0:
		_text.add_theme_font_size_override("font_size", HudStyle.fitting_size(_text.text, TEXT_SIZE, room))


## Slides the fill to its new place, except the first time.
func show_value(text: String, filled: float) -> void:
	_text.text = text
	_fit()
	if _tween:
		_tween.kill()
	if _is_shown:
		_tween = create_tween()
		_tween.tween_property(self, "_filled", filled, FILL_SECONDS) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_filled = filled
		_is_shown = true


## A bar that something listens to can be tapped.
func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		tapped.emit()


func _draw() -> void:
	var bar := Rect2(BAR_LEFT, BAR_INSET, size.x - BAR_LEFT, HEIGHT - BAR_INSET * 2.0)
	WoodFrame.draw(self, frame, bar)
	if _filled <= 0.0:
		return
	var inside := bar.grow_individual(-WOOD.x, -WOOD.y, -WOOD.x, -WOOD.y)
	# The picture covers the left end, so the fill counts from its right edge.
	var hidden := PICTURE_SIZE.x - inside.position.x + 2.0
	inside.size.x = hidden + (inside.size.x - hidden) * _filled
	var style := StyleBoxTexture.new()
	style.texture = fill
	style.texture_margin_left = FILL_END
	style.texture_margin_right = FILL_END
	draw_style_box(style, inside)

class_name FloatingText
extends Node2D
## A few words that rise from a spot on the farm and fade, such as "+2 XP".

const SIZE := 52
const OUTLINE := 16
const RISE := 120.0
const SECONDS := 1.1
## Several at the same spot follow each other.
const LINE := 56.0

var _text := ""
var _coin_width := 0.0


## `line` counts up from 0 for texts that appear together.
func _init(text: String, at: Vector2, has_coin := false, line := 0) -> void:
	_text = text
	position = at - Vector2(0, line * LINE)
	z_index = 3
	if has_coin:
		_coin_width = SIZE
	var bright := CanvasItemMaterial.new()
	bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = bright


func _ready() -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position:y", position.y - RISE, SECONDS) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, SECONDS * 0.4).set_delay(SECONDS * 0.6)
	tween.chain().tween_callback(queue_free)


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x
	var corner := Vector2(-(width + _coin_width) / 2.0, 0)
	draw_string_outline(font, corner, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, OUTLINE, HudStyle.TEXT)
	draw_string(font, corner, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE, HudStyle.CARD)
	if _coin_width > 0.0:
		draw_texture_rect(HudStyle.COIN, Rect2(corner + Vector2(width + 6, -SIZE * 0.8), Vector2.ONE * SIZE), false)

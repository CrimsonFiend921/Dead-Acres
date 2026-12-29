class_name Message
extends PanelContainer
## A short message at the bottom of the screen, on a small panel. It goes away
## by itself, and waits while a window or the tutorial covers it.

const SECONDS := 7.0
const FADE_SECONDS := 0.4
const FONT_SIZE := 38
const WIDEST := 900.0

var text := "":
	set(value):
		text = value
		_left = SECONDS
		_fit()

## Instructions stay for as long as they are needed.
var stays := false
## Something covers it, so it waits.
var waits := false:
	set(value):
		waits = value
		_show()

var _label := HudStyle.label("", FONT_SIZE)
var _left := 0.0
var _bottom := 0.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_label.mouse_filter = MOUSE_FILTER_IGNORE
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var style := HudStyle.box(HudStyle.CARD, HudStyle.BORDER, 5)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 10
	style.content_margin_bottom = 12
	add_theme_stylebox_override("panel", style)
	add_child(_label)
	hide()


## Puts it in the middle, with its lower edge this far above the bottom.
func sit_above(bottom: float) -> void:
	_bottom = bottom
	set_anchors_preset(PRESET_CENTER_BOTTOM)
	grow_horizontal = GROW_DIRECTION_BOTH
	grow_vertical = GROW_DIRECTION_BEGIN
	offset_left = 0
	offset_right = 0
	offset_top = -bottom
	offset_bottom = -bottom


func _process(delta: float) -> void:
	if visible and not stays:
		_left -= delta
		_show()


func _show() -> void:
	visible = not text.is_empty() and not waits and (stays or _left > 0.0)
	modulate.a = 1.0 if stays else clampf(_left / FADE_SECONDS, 0.0, 1.0)


## As wide as the text, up to the width of the screen.
func _fit() -> void:
	_label.add_theme_font_size_override("font_size", HudStyle.text_size(FONT_SIZE))
	_label.text = text
	var size_needed := ThemeDB.fallback_font.get_multiline_string_size(TranslationServer.translate(text),
		HORIZONTAL_ALIGNMENT_LEFT, -1, HudStyle.text_size(FONT_SIZE))
	_label.custom_minimum_size.x = minf(ceilf(size_needed.x) + 4.0, WIDEST)
	sit_above(_bottom)
	_show()

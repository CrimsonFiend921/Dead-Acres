class_name TitlePlate
extends Label
## Covers a title that is painted on a picture, and writes it in the language of
## the game. In English the painted title shows. A picture without a painted title
## has its plate in every language.

var _room := Vector2.ZERO
var _largest := 0
var _is_painted := true


## `part` is where the painted title is, as a part of the picture's size.
func _init(title: String, part: Rect2, picture_size: Vector2, largest: int, style: StyleBox, is_painted := true) -> void:
	text = title
	_largest = largest
	_is_painted = is_painted
	mouse_filter = MOUSE_FILTER_IGNORE
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	position = part.position * picture_size
	_room = part.size * picture_size
	custom_minimum_size = _room
	add_theme_stylebox_override("normal", style)
	add_theme_color_override("font_color", HudStyle.CARD)
	add_theme_color_override("font_outline_color", HudStyle.TEXT)
	add_theme_constant_override("outline_size", 8)


func _ready() -> void:
	_refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh()


func _refresh() -> void:
	visible = not _is_painted or not TranslationServer.get_locale().begins_with("en")
	var font := ThemeDB.fallback_font
	var needed := font.get_string_size(tr(text), HORIZONTAL_ALIGNMENT_LEFT, -1, _largest).x
	add_theme_font_size_override("font_size", mini(_largest, floori(_largest * (_room.x - 16.0) / maxf(needed, 1.0))))
	size = _room

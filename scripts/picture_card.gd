class_name PictureCard
extends Button
## A card in the bottom menu: a picture on the left and a name beside it.

const CARD_SIZE := Vector2(324, 150)
const PICTURE_RECT := Rect2(16, 11, 112, 128)

var _picture := TextureRect.new()


func _init(title: String, texture: Texture2D) -> void:
	text = title
	custom_minimum_size = CARD_SIZE
	focus_mode = Control.FOCUS_NONE
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_theme_font_size_override("font_size", 34)
	HudStyle.color_text(self)
	for style_name in ["normal", "hover"]:
		add_theme_stylebox_override(style_name, _style(HudStyle.CARD, HudStyle.BORDER, 6))
	for style_name in ["pressed", "hover_pressed"]:
		add_theme_stylebox_override(style_name, _style(HudStyle.SELECTED, HudStyle.TEXT, 10))
	add_theme_stylebox_override("disabled", _style(Color(HudStyle.CARD, 0.5), Color(HudStyle.BORDER, 0.5), 6))
	_picture.texture = texture
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.position = PICTURE_RECT.position
	_picture.size = PICTURE_RECT.size
	add_child(_picture)


func set_enabled(enabled: bool) -> void:
	disabled = not enabled
	_picture.modulate.a = 1.0 if enabled else 0.4


func _style(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := HudStyle.box(fill, border, border_width)
	# Leave room for the picture left of the name.
	style.content_margin_left = 136
	return style

class_name HudStyle
extends RefCounted
## The look shared by the buttons and panels on the HUD.

const CARD := Color("fff3d6")
const PANEL := Color("f1d9a8")
const SELECTED := Color("ffe07a")
const GO := Color("b9e36c")
const STOP := Color("ffb199")
const BORDER := Color("a8743f")
const TEXT := Color("3b2417")
const FADED_TEXT := Color("3b241780")


static func box(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(30)
	return style


static func color_text(button: Button) -> void:
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(color_name, TEXT)
	button.add_theme_color_override("font_disabled_color", FADED_TEXT)


static func label(text: String, font_size: int) -> Label:
	var result := Label.new()
	result.text = text
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", TEXT)
	return result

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
## How much larger the text gets with the setting for it.
const LARGE := 1.18
const PRESSED_SCALE := 0.95
## Boxes with a border this wide are windows.
const FRAME_WIDTH := 10
const TALL_BUTTON := 106.0
const SHORT_BUTTON := 240.0
const PIECES: Dictionary[Color, StringName] = {CARD: &"slip_light", PANEL: &"slip", SELECTED: &"slip_gold"}
## What buttons in these colors are made of. The colored ones have white letters.
const BUTTONS: Dictionary[Color, StringName] = {
	CARD: &"plank_light", PANEL: &"plank_light", SELECTED: &"plank_gold", GO: &"button_go", STOP: &"button"}
const TAG := Color("3c8f2c")
const TAG_BORDER := Color("1f4d17")
const COIN := preload("res://assets/sprites/ui/gold_coin.png")


## A panel out of the pieces of the farm stand. A wide border makes it a window in a
## frame of beams, and the usual colors are boards of light, plain and golden wood.
static func box(fill: Color, border: Color, border_width: int) -> StyleBox:
	var solid := Color(fill, 1.0)
	if border_width >= FRAME_WIDTH:
		return Stall.box(&"window_small", border_width, border_width)
	if not PIECES.has(solid):
		return flat(fill, border, border_width)
	var style := Stall.box(PIECES[solid], border_width, border_width)
	style.modulate_color.a = fill.a
	return style


## A plain panel in one color, for what must not look like wood.
static func flat(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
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
	button.add_theme_constant_override("outline_size", 0)


## The size for a text that is normally this large. Settings can make all of them larger.
static func text_size(normal: int) -> int:
	return roundi(normal * LARGE) if GameSettings.has_large_text() else normal


static func text_width(text: String, letters: int) -> float:
	return ThemeDB.fallback_font.get_string_size(TranslationServer.translate(text), HORIZONTAL_ALIGNMENT_LEFT, -1, text_size(letters)).x


## The same, but never so large that the text is wider than `width`.
static func fitting_size(text: String, normal: int, width: float) -> int:
	var wanted := text_size(normal)
	var needed := ThemeDB.fallback_font.get_string_size(TranslationServer.translate(text), HORIZONTAL_ALIGNMENT_LEFT, -1, wanted).x
	return wanted if needed <= width else floori(wanted * width / needed)


## Large amounts get a mark between the thousands, as in 16,500.
static func number(amount: int) -> String:
	if amount < 10000:
		return str(amount)
	var mark := "." if TranslationServer.get_locale().begins_with("es") else ","
	var digits := str(amount)
	for at in range(digits.length() - 3, 0, -3):
		digits = digits.insert(at, mark)
	return digits


static func label(text: String, font_size: int) -> Label:
	var result := Label.new()
	result.text = text
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.add_theme_font_size_override("font_size", text_size(font_size))
	result.add_theme_color_override("font_color", TEXT)
	return result


## A small green tag with white letters, for something that is worth more now.
static func tag(text: String, font_size: int) -> PanelContainer:
	var result := PanelContainer.new()
	var style := flat(TAG, TAG_BORDER, 4)
	style.set_corner_radius_all(14)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	result.add_theme_stylebox_override("panel", style)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var words := label(text, font_size)
	words.add_theme_color_override("font_color", Color.WHITE)
	result.add_child(words)
	return result


## A label that wraps at `width`.
static func paragraph(text: String, font_size: int, width: float) -> Label:
	var result := label(text, font_size)
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.custom_minimum_size.x = width
	return result


## Makes a label readable on top of the farm or a picture.
static func outline(target: Label, width: int) -> void:
	target.add_theme_color_override("font_color", CARD)
	target.add_theme_color_override("font_outline_color", TEXT)
	target.add_theme_constant_override("outline_size", width)


## The gold coin that stands beside every amount of gold.
static func coin(size: float) -> TextureRect:
	return picture(COIN, Vector2(size, size))


## `texture` is a picture, or a Callable that gives one, see LazyPicture.
static func picture(texture: Variant, size: Vector2) -> TextureRect:
	var result := LazyPicture.new(texture)
	result.custom_minimum_size = size
	return result


## A round picture button without a frame of its own.
static func icon_button(texture: Texture2D, size: float) -> TextureButton:
	var button := TextureButton.new()
	button.texture_normal = texture
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.custom_minimum_size = Vector2(size, size)
	button.focus_mode = Control.FOCUS_NONE
	return button


static func button(text: String, minimum: Vector2, font_size: int, color := GO) -> Button:
	var result := Button.new()
	result.text = text
	result.custom_minimum_size = minimum
	result.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	result.focus_mode = Control.FOCUS_NONE
	result.add_theme_font_size_override("font_size", text_size(font_size))
	color_text(result)
	style_button(result, color)
	squash(result)
	return result


## Makes a button give way under the finger.
static func squash(button: Control) -> void:
	for down: bool in [true, false]:
		button.connect(&"button_down" if down else &"button_up", func() -> void:
			button.pivot_offset = button.size / 2.0
			button.create_tween().tween_property(button, "scale", Vector2.ONE * (PRESSED_SCALE if down else 1.0), 0.08))


static func style_button(button: Button, color: Color) -> void:
	var piece := BUTTONS[color]
	var is_colored := String(piece).begins_with("button")
	# Nails would stretch on a tall button, and leave no room on a short one.
	var room := button.custom_minimum_size
	if (room.y > TALL_BUTTON or (room.x > 0.0 and room.x < SHORT_BUTTON)) and Stall.ART.has(piece + "_plain"):
		piece += "_plain"
	if is_colored:
		Stall.whiten(button)
	else:
		color_text(button)
	for style_name in ["normal", "hover", "pressed", "disabled"]:
		var is_off: bool = style_name == "disabled"
		var style := Stall.box(&"button_off" if is_off and is_colored else piece)
		if color == PANEL:
			style.modulate_color = Color(0.93, 0.88, 0.8)
		if style_name == "pressed":
			style.modulate_color = Color(0.86, 0.84, 0.82)
		elif is_off and not is_colored:
			style.modulate_color = Color(0.88, 0.85, 0.81)
		button.add_theme_stylebox_override(style_name, style)

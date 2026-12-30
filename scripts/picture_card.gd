class_name PictureCard
extends Button
## A card in the bottom menu: a picture on the left and a name beside it, with
## room for a price or a short note under the name.

const CARD_SIZE := Vector2(324, 150)
const PICTURE_RECT := Rect2(16, 11, 112, 128)
## Left of the name and the note.
const TEXT_LEFT := 136.0
const NOTE_RECT := Rect2(TEXT_LEFT, 80, 180, 50)
const NOTE_SIZE := 30
## With a detail under it, the note moves up.
const HIGH_NOTE_TOP := 58.0
const DETAIL_RECT := Rect2(TEXT_LEFT, 100, 180, 36)
const STYLES: Array[StringName] = [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]

var _picture: LazyPicture
var _note := HBoxContainer.new()
var _note_text := HudStyle.label("", NOTE_SIZE)
var _coin := HudStyle.coin(38)
var _price := HudStyle.label("", NOTE_SIZE)
var _detail: Label
var _badge := HudStyle.label("", 36)


## `texture` is a picture, or a Callable that gives one, see LazyPicture.
func _init(title: String, texture: Variant) -> void:
	text = title
	custom_minimum_size = CARD_SIZE
	focus_mode = Control.FOCUS_NONE
	HudStyle.squash(self)
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_theme_font_size_override("font_size", HudStyle.fitting_size(title, 34, NOTE_RECT.size.x - 10.0))
	HudStyle.color_text(self)
	for style_name in ["normal", "hover"]:
		add_theme_stylebox_override(style_name, _style(HudStyle.CARD, HudStyle.BORDER, 6))
	for style_name in ["pressed", "hover_pressed"]:
		add_theme_stylebox_override(style_name, _style(HudStyle.SELECTED, HudStyle.TEXT, 10))
	add_theme_stylebox_override("disabled", _style(Color(HudStyle.CARD, 0.5), Color(HudStyle.BORDER, 0.5), 6))
	_picture = LazyPicture.new(texture)
	_picture.position = PICTURE_RECT.position
	_picture.size = PICTURE_RECT.size
	add_child(_picture)
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note.position = NOTE_RECT.position
	_note.size = NOTE_RECT.size
	_note.add_theme_constant_override("separation", 6)
	for part: Control in [_note_text, _coin, _price]:
		_note.add_child(part)
	_note.hide()
	add_child(_note)
	HudStyle.outline(_badge, 12)
	_badge.position = Vector2(20, 92)
	_badge.hide()
	add_child(_badge)


func set_enabled(enabled: bool) -> void:
	disabled = not enabled
	var alpha := 1.0 if enabled else 0.4
	_picture.modulate.a = alpha
	_note.modulate.a = alpha
	if _detail:
		_detail.modulate.a = alpha


## Paler, but it still can be tapped.
func set_pale(pale: bool) -> void:
	set_enabled(true)
	_note.modulate.a = 0.5 if pale else 1.0


## Another picture on the same card, given like the first one.
func show_picture(texture: Variant) -> void:
	_picture.show_picture(texture)


func tint_picture(color: Color) -> void:
	_picture.modulate = color


func paint_picture(painted: Material) -> void:
	_picture.material = painted


## Writes a few words under the name.
func set_note(note: String) -> void:
	_note_text.text = note
	_note_text.visible = not note.is_empty()
	_note_text.add_theme_font_size_override("font_size", HudStyle.fitting_size(note, NOTE_SIZE, NOTE_RECT.size.x))
	_coin.hide()
	_price.hide()
	_show_note()


## A third, smaller line.
func set_detail(detail: String) -> void:
	if _detail == null:
		_detail = HudStyle.label("", 24)
		_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_detail.position = DETAIL_RECT.position
		_detail.size = DETAIL_RECT.size
		add_child(_detail)
		_note.position.y = HIGH_NOTE_TOP
	_detail.text = detail
	_detail.add_theme_font_size_override("font_size", HudStyle.fitting_size(detail, 25, DETAIL_RECT.size.x))
	_show_note()


## Shows a price under the name, after an optional word or two.
func set_price(price: int, before := "") -> void:
	set_note(before)
	_price.text = HudStyle.number(price)
	_coin.show()
	_price.show()


## For something the player can't buy before this level.
func set_locked(level: int) -> void:
	set_note("Level %d" % level)
	set_enabled(false)


## Shows how many the player owns on the picture, or nothing for zero.
func set_badge(count: int) -> void:
	_badge.text = "x%d" % count
	_badge.visible = count > 0


## Moves the name up to make room.
func _show_note() -> void:
	_note.show()
	for style_name in STYLES:
		get_theme_stylebox(style_name).content_margin_bottom = CARD_SIZE.y - _note.position.y


func _style(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := HudStyle.box(fill, border, border_width)
	# Leave room for the picture left of the name.
	style.content_margin_left = TEXT_LEFT
	return style

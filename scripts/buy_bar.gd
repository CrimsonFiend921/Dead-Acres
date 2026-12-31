class_name BuyBar
extends HBoxContainer
## The board under the cards of a menu that sells things: what the chosen thing is and
## does, beside the Buy button. Nothing is paid until the player presses that.

signal pressed

const HEIGHT := 172.0
const BUTTON_WIDTH := 316.0
const BRAIN := preload("res://assets/sprites/ui/brain_icon.png")

var _board := PanelContainer.new()
var _name := HudStyle.label("", 36)
var _about := HudStyle.paragraph("", 29, 0)
var _side := VBoxContainer.new()
var _buy := Button.new()
var _words := ""
var _width := CardTabs.WIDTH


func _init() -> void:
	custom_minimum_size.y = HEIGHT
	add_theme_constant_override("separation", 12)
	_board.add_theme_stylebox_override("panel", Stall.box(&"board", 26.0, 12.0))
	_board.size_flags_horizontal = SIZE_EXPAND_FILL
	var rows := VBoxContainer.new()
	rows.alignment = BoxContainer.ALIGNMENT_CENTER
	rows.add_theme_constant_override("separation", -2)
	for part: Label in [_name, _about]:
		part.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		rows.add_child(part)
	_board.add_child(rows)
	add_child(_board)
	_side.custom_minimum_size.x = BUTTON_WIDTH
	_side.add_theme_constant_override("separation", 8)
	add_child(_side)
	_buy.name = "Buy"
	_buy.focus_mode = FOCUS_NONE
	_buy.size_flags_vertical = SIZE_EXPAND_FILL
	_buy.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_buy.expand_icon = true
	_buy.add_theme_constant_override("icon_max_width", 58)
	_buy.add_theme_constant_override("h_separation", 6)
	HudStyle.style_button(_buy, HudStyle.GO)
	for style_name in ["normal", "hover", "pressed"]:
		var paint := Stall.box(&"button_buy")
		paint.modulate_color = (_buy.get_theme_stylebox(style_name) as StyleBoxTexture).modulate_color
		_buy.add_theme_stylebox_override(style_name, paint)
	for style_name in ["normal", "hover", "pressed", "disabled"]:
		_buy.get_theme_stylebox(style_name).content_margin_right = 18.0
	HudStyle.squash(_buy)
	_buy.pressed.connect(pressed.emit)
	_side.add_child(_buy)
	explain("")


## A small button above Buy, such as how many packs.
func add_extra(button: Control) -> void:
	_side.add_child(button)
	_side.move_child(button, 0)


func say(about: String) -> void:
	_words = about


## Says something without anything to buy.
func explain(words: String) -> void:
	_name.hide()
	_side.hide()
	_about.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_write(words if _words.is_empty() else _words + "\n" + words, 34, _width - 52.0)


## Offers something for `price`, in gold or in brains. The button only works if
## the player `has` that much.
func offer(words: String, price: int, has: int, in_brains := false) -> void:
	_side.show()
	_name.show()
	var room := _width - BUTTON_WIDTH - 68.0
	_name.text = words
	_name.add_theme_font_size_override("font_size", HudStyle.fitting_size(words, 36, room))
	_about.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var lines := _words
	if has < price:
		lines = ("You need %s more brains." if in_brains else "You need %s more gold.") % HudStyle.number(price - has) + ("" if _words.is_empty() else "\n" + _words)
	_about.visible = not lines.is_empty()
	_write(lines, 29, room)
	_buy.text = "Buy for %s" % HudStyle.number(price)
	_buy.add_theme_font_size_override("font_size", HudStyle.fitting_size(_buy.text, 40, BUTTON_WIDTH - 110.0))
	_buy.icon = BRAIN if in_brains else HudStyle.COIN
	_buy.disabled = has < price


## Offers something for real money. `price` is written the way Google Play writes it.
func offer_for_money(words: String, price: String) -> void:
	offer(words, 0, 0)
	_buy.text = "Buy for %s" % price
	_buy.add_theme_font_size_override("font_size", HudStyle.fitting_size(_buy.text, 40, BUTTON_WIDTH - 50.0))
	_buy.icon = null


## Whoever calls this says again what is on the board.
func fit(width: float) -> void:
	_width = width


## In as many lines as there is room for, and smaller if that isn't enough.
func _write(words: String, largest: int, room: float) -> void:
	_about.custom_minimum_size.x = room
	_about.text = words
	_about.show()
	var tallest := HEIGHT - 28.0 - (_name.get_combined_minimum_size().y if _name.visible else 0.0)
	var letters := HudStyle.text_size(largest)
	while letters > 18 and ThemeDB.fallback_font.get_multiline_string_size(TranslationServer.translate(words),
			HORIZONTAL_ALIGNMENT_LEFT, room, letters).y > tallest:
		letters -= 1
	_about.add_theme_font_size_override("font_size", letters)


func spot() -> Rect2:
	return _buy.get_global_rect().grow(-10)

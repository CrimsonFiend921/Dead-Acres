class_name BuyBar
extends HBoxContainer
## The row under the cards of a menu that sells things. A tap on a card only
## chooses it. Nothing is paid until the player presses the button here.

signal pressed

const HEIGHT := 104.0
const BUTTON_SIZE := Vector2(400, HEIGHT)
const WORDS_WIDTH := CardTabs.WIDTH - BUTTON_SIZE.x - 20.0
const BRAIN := preload("res://assets/sprites/ui/brain_icon.png")

var _words := HudStyle.paragraph("", 32, WORDS_WIDTH)
var _buy := HudStyle.button("", BUTTON_SIZE, 38)


func _init() -> void:
	custom_minimum_size.y = HEIGHT
	add_theme_constant_override("separation", 20)
	_words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_words.size_flags_vertical = SIZE_FILL
	_words.max_lines_visible = 2
	add_child(_words)
	_buy.name = "Buy"
	_buy.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_buy.expand_icon = true
	_buy.add_theme_constant_override("icon_max_width", 54)
	_buy.add_theme_constant_override("h_separation", 12)
	for style_name: String in ["normal", "hover", "pressed", "disabled"]:
		_buy.get_theme_stylebox(style_name).content_margin_right = 26.0
	_buy.pressed.connect(pressed.emit)
	add_child(_buy)
	explain("")


## Says something without anything to buy.
func explain(words: String) -> void:
	_say(words)
	_words.custom_minimum_size.x = CardTabs.WIDTH
	_buy.hide()


## Offers something for `price`, in gold or in brains. The button only works if
## the player `has` that much.
func offer(words: String, price: int, has: int, in_brains := false) -> void:
	_words.custom_minimum_size.x = WORDS_WIDTH
	if has < price:
		words = ("You need %s more brains." if in_brains else "You need %s more gold.") % HudStyle.number(price - has)
	_say(words)
	_buy.text = "Buy for %s" % HudStyle.number(price)
	_buy.add_theme_font_size_override("font_size", HudStyle.fitting_size(_buy.text, 38, BUTTON_SIZE.x - 130.0))
	_buy.icon = BRAIN if in_brains else HudStyle.COIN
	_buy.disabled = has < price
	_buy.show()


func spot() -> Rect2:
	return _buy.get_global_rect().grow(-10)


func _say(words: String) -> void:
	_words.text = words
	# Long words in two lines.
	_words.add_theme_font_size_override("font_size", HudStyle.fitting_size(words, 32, WORDS_WIDTH * 1.7))

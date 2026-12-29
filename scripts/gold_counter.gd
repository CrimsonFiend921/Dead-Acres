class_name GoldCounter
extends PanelContainer
## How much gold or how many brains the player has, at the top right of the farm
## screen. The frame is drawn here until there is a blank counter to put behind
## the number: set that as the "panel" style.

@export var picture: Texture2D = HudStyle.COIN

var _amount := HudStyle.label("", 44)
var _shown := -1
var _bounce: Tween
var _count: Tween
## Counts up to the amount after gold comes in.
var _counted := 0:
	set(value):
		_counted = value
		_amount.text = HudStyle.number(value)

const COUNT_SECONDS := 0.6


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var style := HudStyle.box(HudStyle.CARD, HudStyle.BORDER, 6)
	style.set_corner_radius_all(40)
	style.content_margin_left = 14
	style.content_margin_right = 26
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	row.add_child(HudStyle.picture(picture, Vector2(60, 60)))
	row.add_child(_amount)
	add_child(row)


func show_amount(amount: int) -> void:
	if amount == _shown:
		return
	var is_first := _shown < 0
	_shown = amount
	if _count:
		_count.kill()
	if is_first or amount < _counted:
		_counted = amount
	else:
		_count = create_tween()
		_count.tween_property(self, "_counted", amount, COUNT_SECONDS).set_ease(Tween.EASE_OUT)
	if is_first:
		return
	if _bounce:
		_bounce.kill()
	pivot_offset = size / 2.0
	scale = Vector2.ONE * 1.15
	_bounce = create_tween()
	_bounce.tween_property(self, "scale", Vector2.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

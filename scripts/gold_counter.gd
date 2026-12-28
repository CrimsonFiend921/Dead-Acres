class_name GoldCounter
extends PanelContainer
## The player's gold, at the top right of the farm screen. The frame is drawn
## here until there is a blank counter to put behind the number: set that as
## the "panel" style.

const EDGE := 36.0
const TOP := 72.0

var _amount := HudStyle.label("", 44)
var _shown := -1
var _bounce: Tween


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
	row.add_child(HudStyle.coin(60))
	row.add_child(_amount)
	add_child(row)
	# Longer numbers make it wider to the left.
	grow_horizontal = GROW_DIRECTION_BEGIN
	set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	offset_left = -EDGE
	offset_right = -EDGE
	offset_top = TOP


func show_gold(gold: int) -> void:
	if gold == _shown:
		return
	var is_first := _shown < 0
	_shown = gold
	_amount.text = str(gold)
	if is_first:
		return
	if _bounce:
		_bounce.kill()
	pivot_offset = size / 2.0
	scale = Vector2.ONE * 1.15
	_bounce = create_tween()
	_bounce.tween_property(self, "scale", Vector2.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

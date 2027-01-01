class_name PrestigeBadge
extends Control
## How often the player has prestiged, as a number on a moon crest. Its metal gets better with
## the count, see Prestige.METALS.

signal tapped

const NUMBER_PART := 0.4

var _picture := HudStyle.picture(null, Vector2.ZERO)
var _number := HudStyle.label("", 30)


func _init(width: float) -> void:
	custom_minimum_size = Vector2(width, width)
	size = custom_minimum_size
	size_flags_horizontal = SIZE_SHRINK_CENTER
	size_flags_vertical = SIZE_SHRINK_CENTER
	mouse_filter = MOUSE_FILTER_IGNORE
	_picture.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_picture)
	HudStyle.outline(_number, roundi(width * 0.08))
	_number.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	# The night sky of the crest is to the right of the moon, and a little above the middle.
	_number.offset_left = width * 0.27
	_number.offset_bottom = width * -0.05
	_number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_number.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_number)
	hide()


## Hides it before the first time.
func show_count(count: int) -> void:
	visible = count > 0
	if count == 0:
		return
	_picture.texture = Prestige.badge(count)
	_number.text = str(count)
	_number.add_theme_font_size_override("font_size", roundi(custom_minimum_size.x * NUMBER_PART * (1.0 if count < 10 else 0.7 if count < 100 else 0.5)))


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		tapped.emit()

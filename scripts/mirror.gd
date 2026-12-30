class_name Mirror
extends Panel
## Shows the farmer beside the Closet, in what the player tries on.

const SIZE := Vector2(270, 350)

var _farmer := Farmer.new()


func _init() -> void:
	size = SIZE
	clip_contents = true
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", Stall.box("card", 0, 0))
	_farmer.position = Vector2(SIZE.x * 0.47, SIZE.y - 44.0)
	_farmer.scale = Vector2.ONE * 0.68
	add_child(_farmer)


func show_outfit(outfit: Outfit) -> void:
	_farmer.wear(outfit)

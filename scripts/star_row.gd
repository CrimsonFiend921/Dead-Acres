class_name StarRow
extends Control
## The rank of a zombie as small stars. A stand-in drawn by code.

const FILL := Color("ffd23f")
const POINTS := 5

var stars := 0:
	set(value):
		stars = value
		queue_redraw()
## Draws the stars still to earn as well.
var most := 0

var _star_size: float


func _init(star_size: float) -> void:
	_star_size = star_size
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size.y = star_size


func _draw() -> void:
	var count := maxi(stars, most)
	var x := (size.x - count * _star_size) / 2.0
	for index in count:
		_draw_star(Vector2(x + (index + 0.5) * _star_size, _star_size / 2.0), index < stars)


func _draw_star(center: Vector2, is_earned: bool) -> void:
	var corners := PackedVector2Array()
	for index in POINTS * 2:
		var far := _star_size * (0.46 if index % 2 == 0 else 0.22)
		corners.append(center + Vector2.UP.rotated(index * PI / POINTS) * far)
	draw_colored_polygon(corners, FILL if is_earned else Color(HudStyle.TEXT, 0.18))
	corners.append(corners[0])
	draw_polyline(corners, HudStyle.TEXT if is_earned else Color(HudStyle.TEXT, 0.3), _star_size * 0.07, true)

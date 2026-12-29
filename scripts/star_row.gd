class_name StarRow
extends Control
## The rank of a zombie as small stars.

const FILL := Color("ffd23f")
const EARNED := preload("res://assets/sprites/hud/rank_star.png")
const EMPTY := preload("res://assets/sprites/hud/rank_star_empty.png")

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
	var room := Vector2(1.0, EARNED.get_height() / float(EARNED.get_width())) * _star_size * 0.94
	draw_texture_rect(EARNED if is_earned else EMPTY, Rect2(center - room / 2.0, room), false)

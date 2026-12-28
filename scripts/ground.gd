class_name Ground
extends Node2D
## The lawn: mown grass inside the farm, rough grass everywhere around it.

const ROUGH := Color("6d9f3a")
const ROUGH_PATCH := Color("74a83f")
const TUFT := Color("57872e")
const LAWN: Array[Color] = [Color("93c44c"), Color("8abb45")]
const HIGHLIGHT := Color(1, 1, 0.75, 0.4)
## Rough grass reaches this far from the back corner in every direction.
const REACH := Vector2(2100, 3400)
const NO_CELL := Vector2i(-1, -1)

var farm_size := 0:
	set(value):
		farm_size = value
		queue_redraw()

## Cell under the player's finger, drawn brighter.
var highlighted := NO_CELL:
	set(value):
		highlighted = value
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-REACH, REACH * 2.0), ROUGH)
	# Fixed seed so the grass stays put across redraws.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 60:
		draw_ellipse(_random_spot(rng), rng.randf_range(90, 260), rng.randf_range(40, 110), ROUGH_PATCH)
	var blades := PackedVector2Array()
	for i in 600:
		var spot := _random_spot(rng)
		for tip: Vector2 in [Vector2(-12, -16), Vector2(12, -16), Vector2(0, -24)]:
			blades.append_array([spot, spot + tip])
	draw_multiline(blades, TUFT, 5.0)
	for col in farm_size:
		for row in farm_size:
			draw_colored_polygon(FarmMap.diamond(Vector2(col, row)), LAWN[(col + row) % 2])
	if highlighted != NO_CELL:
		draw_colored_polygon(FarmMap.diamond(highlighted), HIGHLIGHT)


func _random_spot(rng: RandomNumberGenerator) -> Vector2:
	return Vector2(rng.randf_range(-REACH.x, REACH.x), rng.randf_range(-REACH.y, REACH.y))

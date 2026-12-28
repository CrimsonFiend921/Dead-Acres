class_name Ground
extends Node2D
## The land under the farm: the backdrop, and a grid that only shows while the
## player places or moves something.

const BACKDROP := preload("res://assets/backdrops/grassland_night.webp")
## How many times wider than the farm the backdrop is. Its bright middle is then
## about as large as the farm.
const BACKDROP_SPAN := 4.0
const GRID_FILL: Array[Color] = [Color(0.8, 1.0, 0.7, 0.16), Color(0.8, 1.0, 0.7, 0.07)]
const GRID_LINE := Color(0.9, 1.0, 0.8, 0.4)
const HIGHLIGHT := Color(1, 1, 0.75, 0.3)
const NO_CELL := Vector2i(-1, -1)

var farm_size := 0:
	set(value):
		farm_size = value
		queue_redraw()

## The farm size the backdrop fits. It follows the farm's own size gradually.
var backdrop_size := 1.0:
	set(value):
		backdrop_size = value
		queue_redraw()

var shows_grid := false:
	set(value):
		if shows_grid != value:
			shows_grid = value
			queue_redraw()

## Cell under the player's finger, drawn brighter.
var highlighted := NO_CELL:
	set(value):
		highlighted = value
		queue_redraw()


func _ready() -> void:
	# The backdrop is painted as a night scene, so the evening doesn't darken it.
	var painted := CanvasItemMaterial.new()
	painted.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = painted


## Where the backdrop is. The view has to stay inside it.
func backdrop_rect() -> Rect2:
	var side := Vector2.ONE * FarmMap.TILE.x * backdrop_size * BACKDROP_SPAN
	return Rect2(FarmMap.middle(backdrop_size) - side / 2.0, side)


func _draw() -> void:
	draw_texture_rect(BACKDROP, backdrop_rect(), false)
	if shows_grid:
		_draw_grid()
	if highlighted != NO_CELL:
		draw_colored_polygon(FarmMap.diamond(highlighted), HIGHLIGHT)


func _draw_grid() -> void:
	for col in farm_size:
		for row in farm_size:
			draw_colored_polygon(FarmMap.diamond(Vector2(col, row)), GRID_FILL[(col + row) % 2])
	var last := farm_size - 0.5
	for line in farm_size + 1:
		var at := line - 0.5
		draw_line(FarmMap.to_world(Vector2(at, -0.5)), FarmMap.to_world(Vector2(at, last)), GRID_LINE, 3.0, true)
		draw_line(FarmMap.to_world(Vector2(-0.5, at)), FarmMap.to_world(Vector2(last, at)), GRID_LINE, 3.0, true)

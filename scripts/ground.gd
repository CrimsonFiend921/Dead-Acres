class_name Ground
extends Node2D
## The land under the farm: the backdrop, and a grid that only shows while the
## player places or moves something.

const NIGHT := "res://assets/backdrops/grassland_night.webp"
const DAY := "res://assets/backdrops/grassland_day.webp"
## How many times wider than the farm the backdrop is. Its bright middle is then
## about as large as the farm.
const BACKDROP_SPAN := 4.0
## On the largest farm it is only as wide as the screen needs, so that it blurs less.
const LEAST_SPAN := 2.8
const GRID_FILL: Array[Color] = [Color(0.8, 1.0, 0.7, 0.16), Color(0.8, 1.0, 0.7, 0.07)]
const GRID_LINE := Color(0.9, 1.0, 0.8, 0.4)
const HIGHLIGHT := Color(1, 1, 0.75, 0.3)
const CELL := preload("res://assets/sprites/terrain/cell.png")
## On a farm larger than this the backdrop is stretched so far that it blurs. Fine grass
## then comes over it, in tiles this large.
const SHARP_SIZE := 11.0
const GRASS := preload("res://assets/backdrops/grass_detail.webp")
const GRASS_TILE := 1500.0
const PUDDLES := 9
const PUDDLE := Color(0.5, 0.72, 0.95, 0.34)
const SHINE := Color(0.9, 0.97, 1.0, 0.4)
const SNOW_PATCHES := 46
## The size of a farm they were counted for. Larger ones have more.
const USUAL_SIZE := 10.0
const MOST_PUDDLES := 40
const SNOW := Color(0.9, 0.95, 1.0, 0.5)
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

## How wet it is and how much snow lies around, from 0 to 1.
var puddles := 0.0:
	set(value):
		puddles = value
		queue_redraw()
var snow := 0.0:
	set(value):
		snow = value
		queue_redraw()

## The light on the day backdrop.
var light := Color.WHITE:
	set(value):
		light = value
		queue_redraw()

## How dark it is, from 0 by day to 1 at night. In between, both backdrops show.
var darkness := -1.0:
	set(value):
		darkness = value
		# Only what shows stays in memory, because these pictures are large.
		_day = null if darkness >= 1.0 else _day if _day else _take(DAY)
		_night = null if darkness <= 0.0 else _night if _night else _take(NIGHT)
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

## The backdrops the first screen loads ahead.
static var _ahead: Array[String] = []

var _day: Texture2D
var _night: Texture2D


## Loads what the farm needs right now while the player still looks at the first screen.
static func load_ahead() -> void:
	for path: String in ([DAY] if Daylight.darkness() < 1.0 else []) + ([NIGHT] if Daylight.darkness() > 0.0 else []):
		if path not in _ahead and ResourceLoader.load_threaded_request(path) == OK:
			_ahead.append(path)


static func _take(path: String) -> Texture2D:
	if path in _ahead:
		_ahead.erase(path)
		return ResourceLoader.load_threaded_get(path)
	return load(path)


func _ready() -> void:
	# The night backdrop is painted dark already, so the evening doesn't darken it.
	var painted := CanvasItemMaterial.new()
	painted.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = painted
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	# Under the soil of the plots.
	z_index = Plot.SOIL_LAYER - 1


## Where the backdrop is. The view has to stay inside it.
func backdrop_rect() -> Rect2:
	var span := remap(clampf(backdrop_size, Land.FIT_SIZE, Land.MOST), Land.FIT_SIZE, Land.MOST, BACKDROP_SPAN, LEAST_SPAN)
	var side := Vector2.ONE * FarmMap.TILE.x * backdrop_size * span
	return Rect2(FarmMap.middle(backdrop_size) - side / 2.0, side)


func _draw() -> void:
	if _day:
		draw_texture_rect(_day, backdrop_rect(), false, light)
	if _night:
		draw_texture_rect(_night, backdrop_rect(), false, Color(1, 1, 1, darkness))
	var blur := clampf((backdrop_size - SHARP_SIZE) / SHARP_SIZE, 0.0, 1.0)
	if blur > 0.0:
		var land := backdrop_rect()
		draw_texture_rect_region(GRASS, land, Rect2(Vector2.ZERO, land.size / GRASS_TILE * GRASS.get_size()),
			Color(light if _day else Color.WHITE, blur * lerpf(0.6, 0.3, maxf(darkness, 0.0))))
	_draw_weather()
	if shows_grid:
		_draw_grid()
	if highlighted != NO_CELL:
		draw_colored_polygon(FarmMap.diamond(highlighted), HIGHLIGHT)


## Puddles and snow around and under the farm, always at the same spots.
func _draw_weather() -> void:
	var luck := RandomNumberGenerator.new()
	luck.seed = 9
	var reach := farm_size + 5.0
	var more := maxf(1.0, pow(reach / (USUAL_SIZE + 5.0), 2.0))
	if snow > 0.0:
		var soft := Plot.puff()
		for index in roundi(SNOW_PATCHES * more):
			var at := FarmMap.to_world(Vector2(luck.randf(), luck.randf()) * reach * 1.5 - Vector2.ONE * (2.5 + reach * 0.25))
			var size := Vector2(luck.randf_range(300, 620), luck.randf_range(120, 230))
			draw_texture_rect(soft, Rect2(at - size / 2.0, size), false, Color(SNOW, SNOW.a * snow))
	if puddles <= 0.0:
		return
	luck.seed = 4
	for index in mini(roundi(PUDDLES * more), MOST_PUDDLES):
		var at := FarmMap.to_world(Vector2(luck.randf(), luck.randf()) * reach - Vector2.ONE * 2.5)
		var size := Vector2(luck.randf_range(70, 120), luck.randf_range(24, 38)) * (0.5 + 0.5 * puddles)
		_draw_puddle(at, size, Color(PUDDLE, PUDDLE.a * puddles))
		_draw_puddle(at + size * Vector2(0.55, 0.45), size * 0.6, Color(PUDDLE, PUDDLE.a * puddles))
		draw_line(at + size * Vector2(-0.5, -0.35), at + size * Vector2(0.1, -0.5), Color(SHINE, SHINE.a * puddles), 5.0, true)


func _draw_puddle(at: Vector2, size: Vector2, color: Color) -> void:
	var edge := PackedVector2Array()
	for index in 24:
		edge.append(at + Vector2.from_angle(index * TAU / 24) * size)
	draw_colored_polygon(edge, color)


func _draw_grid() -> void:
	for col in farm_size:
		for row in farm_size:
			draw_texture_rect(CELL, Rect2(FarmMap.to_world(Vector2(col, row)) - FarmMap.TILE / 2.0, FarmMap.TILE), false, GRID_FILL[(col + row) % 2])
	var last := farm_size - 0.5
	for line in farm_size + 1:
		var at := line - 0.5
		draw_line(FarmMap.to_world(Vector2(at, -0.5)), FarmMap.to_world(Vector2(at, last)), GRID_LINE, 3.0, true)
		draw_line(FarmMap.to_world(Vector2(-0.5, at)), FarmMap.to_world(Vector2(last, at)), GRID_LINE, 3.0, true)

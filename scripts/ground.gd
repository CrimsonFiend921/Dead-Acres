class_name Ground
extends Node2D
## The land under the farm: grass in tiles, and a grid that only shows while the
## player places or moves something.

const NIGHT := "night"
const DAY := "day"
## How much land one tile covers, in world units. It repeats without a seam, so the grass
## is as sharp on the largest farm as on the first one. Each has a little more than one
## pixel per unit, for phones that show more than one.
const GRASS_SIZE := 1536.0
## The moon makes the dark night grass a little brighter, so that everything stands out.
const MOONLIGHT := 1.25
## How many cells wide the land is: the largest farm, with a bit of grass left.
const BACKDROP_CELLS := Land.MOST + 2.5
const GRID_FILL: Array[Color] = [Color(0.8, 1.0, 0.7, 0.16), Color(0.8, 1.0, 0.7, 0.07)]
const GRID_LINE := Color(0.9, 1.0, 0.8, 0.4)
const HIGHLIGHT := Color(1, 1, 0.75, 0.3)
const CELL := preload("res://assets/sprites/terrain/cell.png")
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

## The size of the farm in the middle of the backdrop. It follows the farm's own size gradually.
var centered_on := 1.0:
	set(value):
		centered_on = value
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

## A season can have its own grass, day and night. The others share the usual one.
var season: StringName = &"":
	set(value):
		if season == value:
			return
		var before := path_of(DAY, season)
		season = value
		if path_of(DAY, season) != before:
			_day = null
			_night = null
			darkness = darkness
		queue_redraw()

## The light on the grass by day.
var light := Color.WHITE:
	set(value):
		light = value
		queue_redraw()

## How dark it is, from 0 by day to 1 at night. In between, both pictures show.
var darkness := -1.0:
	set(value):
		darkness = value
		if darkness < 0.0:
			return
		# Only what shows stays in memory, because these pictures are large.
		_day = null if darkness >= 1.0 else _day if _day else _take(path_of(DAY, season))
		_night = null if darkness <= 0.0 else _night if _night else _take(path_of(NIGHT, season))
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

## Where the grass is: day or night, then nothing or "_winter" and so on.
static var art := "res://assets/backdrops/grass_%s%s.webp"
## The backdrops the first screen loads ahead.
static var _ahead: Array[String] = []

var _day: Texture2D
var _night: Texture2D


## Loads what the farm needs right now while the player still looks at the first screen.
static func load_ahead() -> void:
	for time: String in ([DAY] if Daylight.darkness() < 1.0 else []) + ([NIGHT] if Daylight.darkness() > 0.0 else []):
		var path := path_of(time, Seasons.now())
		if path not in _ahead and ResourceLoader.load_threaded_request(path) == OK:
			_ahead.append(path)


## The grass of this season, or the usual one until both its pictures are there: day fades
## into night, so one alone would jump.
static func path_of(time: String, of_season: StringName) -> String:
	return art % [time, "_" + of_season if has_own(of_season) else ""]


static func has_own(of_season: StringName) -> bool:
	return not of_season.is_empty() and [DAY, NIGHT].all(func(time: String) -> bool: return ResourceLoader.exists(art % [time, "_" + of_season]))


static func _take(path: String) -> Texture2D:
	if path in _ahead:
		_ahead.erase(path)
		return ResourceLoader.load_threaded_get(path)
	return load(path)


func _ready() -> void:
	# The night grass is painted dark already, so the evening doesn't darken it.
	var painted := CanvasItemMaterial.new()
	painted.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = painted
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Under the soil of the plots.
	z_index = Plot.SOIL_LAYER - 1


## Where the backdrop is. The view has to stay inside it.
func backdrop_rect() -> Rect2:
	return land_around(centered_on)


static func land_around(size: float) -> Rect2:
	var side := Vector2.ONE * FarmMap.TILE.x * BACKDROP_CELLS
	return Rect2(FarmMap.middle(size) - side / 2.0, side)


func _draw() -> void:
	if _day:
		_lay(_day, light)
	if _night:
		_lay(_night, Color(MOONLIGHT, MOONLIGHT, MOONLIGHT, darkness))
	_draw_weather()
	if shows_grid:
		_draw_grid()
	if highlighted != NO_CELL:
		draw_colored_polygon(FarmMap.diamond(highlighted), HIGHLIGHT)


func _lay(grass: Texture2D, color: Color) -> void:
	var land := backdrop_rect()
	# Cut from the same spot of the world however large the farm is, so that the grass
	# doesn't slide when the land grows.
	var part := grass.get_width() / GRASS_SIZE
	draw_texture_rect_region(grass, land, Rect2(land.position * part, land.size * part), color)


## Puddles and snow around and under the farm, always at the same spots.
func _draw_weather() -> void:
	var luck := RandomNumberGenerator.new()
	luck.seed = 9
	var reach := farm_size + 5.0
	var more := maxf(1.0, pow(reach / (USUAL_SIZE + 5.0), 2.0))
	# Painted winter grass has its snow already.
	if snow > 0.0 and not has_own(season):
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

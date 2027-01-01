class_name Forest
extends Node2D
## The wild forest on all the land that the player doesn't own. It is only a picture: nobody
## can tap it, and what grows on a piece of land is cleared when the player buys it.
## There are two of them, one behind the farm and one in front of it.

const ART := "res://assets/sprites/terrain/wild%s.png"
## Where each plant is in the picture, where it stands on the ground, and how large a pixel
## of it is. Made by art/forest/pack.py, which also makes the picture with snow.
const PLANTS: Dictionary[StringName, Dictionary] = {
	&"oak": {"part": Rect2(0, 0, 526, 509), "feet": Vector2(263, 461), "scale": 0.7407, "tall": 347},
	&"willow": {"part": Rect2(526, 0, 479, 511), "feet": Vector2(239.5, 463), "scale": 0.7403, "tall": 349},
	&"fir": {"part": Rect2(1005, 0, 411, 484), "feet": Vector2(205.5, 442), "scale": 0.7412, "tall": 329},
	&"dead": {"part": Rect2(1416, 0, 411, 431), "feet": Vector2(205.5, 384), "scale": 0.7412, "tall": 290},
	&"birch": {"part": Rect2(0, 511, 357, 527), "feet": Vector2(178.5, 488), "scale": 0.7413, "tall": 361},
	&"pine": {"part": Rect2(357, 511, 334, 547), "feet": Vector2(167, 502), "scale": 0.7415, "tall": 376},
	&"shrub": {"part": Rect2(691, 511, 303, 245), "feet": Vector2(151.5, 196), "scale": 0.7414, "tall": 152},
	&"berries": {"part": Rect2(994, 511, 270, 231), "feet": Vector2(135, 186), "scale": 0.7391, "tall": 141},
	&"fern": {"part": Rect2(1264, 511, 270, 218), "feet": Vector2(135, 170), "scale": 0.7391, "tall": 132},
	&"grass": {"part": Rect2(1534, 511, 222, 209), "feet": Vector2(111, 172), "scale": 0.7418, "tall": 125},
	&"stump": {"part": Rect2(1756, 511, 236, 210), "feet": Vector2(118, 159), "scale": 0.7398, "tall": 126},
	&"log": {"part": Rect2(0, 1058, 303, 208), "feet": Vector2(151.5, 151), "scale": 0.7414, "tall": 125},
	&"rocks": {"part": Rect2(303, 1058, 296, 213), "feet": Vector2(148, 158), "scale": 0.7422, "tall": 128},
	&"brambles": {"part": Rect2(599, 1058, 263, 189), "feet": Vector2(131.5, 145), "scale": 0.7399, "tall": 110},
}
## What grows where, most of it first. Right in front of the farm everything is low, so
## that nothing hides the player's plots.
const TREES: Array[StringName] = [&"oak", &"fir", &"birch", &"oak", &"pine", &"fir", &"willow", &"oak", &"birch", &"fir", &"pine", &"oak",
	&"dead", &"shrub", &"fir", &"oak", &"willow", &"berries", &"birch", &"stump", &"oak", &"fir", &"pine", &"log"]
const LOW: Array[StringName] = [&"shrub", &"fern", &"grass", &"berries", &"fern", &"log", &"brambles", &"grass", &"shrub", &"rocks", &"fern", &"stump"]
## The most that plants reach up in the first rows in front of the farm, in world units.
const FRONT_HEIGHTS: Array[float] = [105.0, 215.0, 300.0]
## So many cells in both directions are drawn as one, and only those in sight.
const PATCH := 6
## No plant reaches further than this from where it stands.
const REACH := 460.0
const CLEAR_SECONDS := 1.0
## A little darker than the farm, which should stand out.
const SHADE := Color(0.87, 0.89, 0.9)

## Whether this is the part in front of the farm.
var is_front := false
## A season can have its own picture.
var season: StringName = &"":
	set(value):
		if season == value and _art:
			return
		season = value
		var own := ART % ("_" + season)
		_art = load(own if not season.is_empty() and ResourceLoader.exists(own) else ART % "")
		for patch in _patches.values():
			patch.queue_redraw()

var _farm_size := 0
var _art: Texture2D
var _patches: Dictionary[Vector2i, Patch] = {}


func _init(in_front: bool) -> void:
	is_front = in_front
	name = "ForestInFront" if in_front else "ForestBehind"
	modulate = SHADE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## Grows on everything in `land` but the farm, and clears what the farm got bigger by.
func surround(farm_size: int, land: Rect2) -> void:
	if farm_size == _farm_size:
		return
	if is_front and _farm_size > 0 and farm_size > _farm_size:
		var cleared: Array[Array] = []
		for depth in farm_size * 2 - 1:
			for col in range(maxi(0, depth - farm_size + 1), mini(depth, farm_size - 1) + 1):
				if is_in_front(Vector2i(col, depth - col)):
					cleared.append(plant_on(Vector2i(col, depth - col)))
		_clear(cleared)
	_farm_size = farm_size
	var seen := land.grow(REACH)
	var corners := [land.position, land.end, Vector2(land.position.x, land.end.y), Vector2(land.end.x, land.position.y)].map(FarmMap.to_cell)
	var first: Vector2i = corners.reduce(func(one: Vector2i, other: Vector2i) -> Vector2i: return one.min(other)) / PATCH - Vector2i.ONE
	var last: Vector2i = corners.reduce(func(one: Vector2i, other: Vector2i) -> Vector2i: return one.max(other)) / PATCH + Vector2i.ONE
	var made := false
	for col in range(first.x, last.x + 1):
		for row in range(first.y, last.y + 1):
			var at := Vector2i(col, row)
			var patch: Patch = _patches.get(at)
			if patch == null:
				if not seen.has_point(FarmMap.center_of(Rect2i(at * PATCH, Vector2i.ONE * PATCH))):
					continue
				patch = Patch.new()
				patch.forest = self
				_patches[at] = patch
				made = true
			patch.grow(_plants_on(Rect2i(at * PATCH, Vector2i.ONE * PATCH)))
	if made:
		# From the back to the front.
		var order := _patches.keys()
		order.sort_custom(func(one: Vector2i, other: Vector2i) -> bool: return one.x + one.y < other.x + other.y)
		for index in order.size():
			var patch := _patches[order[index]]
			if patch.get_parent() == null:
				add_child(patch)
			move_child(patch, index)


## Every plant as [name, where, size, whether it is mirrored], from the back to the front.
func _plants_on(cells: Rect2i) -> Array[Array]:
	var plants: Array[Array] = []
	for depth in PATCH * 2 - 1:
		for col in range(maxi(0, depth - PATCH + 1), mini(depth, PATCH - 1) + 1):
			var cell := cells.position + Vector2i(col, depth - col)
			if is_in_front(cell) == is_front and not Rect2i(0, 0, _farm_size, _farm_size).has_point(cell):
				plants.append(plant_on(cell))
	return plants


func is_in_front(cell: Vector2i) -> bool:
	return maxi(cell.x, cell.y) >= _farm_size


## Always the same on the same cell, except that it is lower close to the front of the farm.
func plant_on(cell: Vector2i) -> Array:
	var luck := RandomNumberGenerator.new()
	luck.seed = hash(cell)
	var row := maxi(cell.x, cell.y) - _farm_size
	var is_low := row == 0
	var pick := luck.randf()
	var kinds := LOW if is_low else TREES
	var size := luck.randf_range(0.88, 1.14)
	var is_mirrored := luck.randf() < 0.5
	var away := Vector2(luck.randf_range(-0.26, 0.26), luck.randf_range(-0.26, 0.26))
	var kind := kinds[int(pick * kinds.size())]
	if row >= 0 and row < FRONT_HEIGHTS.size():
		size = minf(size, FRONT_HEIGHTS[row] / PLANTS[kind]["tall"])
	if row == 0 or mini(cell.x, cell.y) == -1:
		# A strip of grass stays free around the farm.
		away = away.abs() * (1.0 if row == 0 else -1.0)
	return [kind, FarmMap.to_world(Vector2(cell) + away), size, is_mirrored]


func paint(on: CanvasItem, plant: Array, part := 1.0) -> void:
	var look := PLANTS[plant[0]]
	var zoom: float = look["scale"] * plant[2]
	on.draw_set_transform(plant[1], 0.0, Vector2(-zoom if plant[3] else zoom, zoom * part))
	on.draw_texture_rect_region(_art, Rect2(-look["feet"], look["part"].size), look["part"], Color(1, 1, 1, minf(1.0, part * 3.0)))


## What stood on the new land sinks into the ground, one after the other.
func _clear(plants: Array[Array]) -> void:
	var clearing := Clearing.new()
	clearing.forest = self
	clearing.plants = plants
	add_child(clearing)
	var tween := clearing.create_tween()
	tween.tween_property(clearing, "done", 1.0, CLEAR_SECONDS)
	tween.tween_callback(clearing.queue_free)


## A few cells of forest, drawn only while they are in sight.
class Patch extends Node2D:
	var forest: Forest
	var _plants: Array[Array] = []

	func grow(plants: Array[Array]) -> void:
		if plants != _plants:
			_plants = plants
			queue_redraw()

	func _draw() -> void:
		for plant in _plants:
			forest.paint(self, plant)


## The plants that are being cleared right now.
class Clearing extends Node2D:
	var forest: Forest
	var plants: Array[Array] = []
	var done := 0.0:
		set(value):
			done = value
			queue_redraw()

	func _draw() -> void:
		for index in plants.size():
			var start := 0.6 * index / plants.size()
			var left := 1.0 - clampf((done - start) / 0.4, 0.0, 1.0)
			if left > 0.0:
				forest.paint(self, plants[index], left)

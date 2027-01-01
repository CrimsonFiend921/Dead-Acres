class_name Paths
extends RefCounted
## The ways around the farm for everyone who walks on it. Nobody walks through a
## building, a fence or a decoration, and nobody tramples a plot without need.
## Gates let everyone through. Someone with a job may jump over a fence.

## The farm has changed, so whoever is on the way somewhere has to look again.
signal changed

enum Step { WALK, HOP, DIVE }

## Points to walk on per cell, in both directions.
const PARTS := 4
## Buildings keep a quarter of a cell free around them.
const HALF := 2
## Across a plot is that much longer, in the middle and next to it.
const TRAMPLE := [15.0, 6.0]
const THROUGH_GATE := 1.5
const OVER_FENCE := 30.0
const GATE := &"gate"
const FENCE := &"fence"
const HOP_HEIGHT := 90.0
const DIVE_SECONDS := 0.18
## Nobody stops this close to someone else, in world units.
const ELBOW_ROOM := 110.0
## With more changes than this at once everything is made again.
const MOST_CELLS := 40
## Nobody looks further ahead than this for a straight way, in points.
const FAR_AHEAD := 24
const NOWHERE := Vector2i(-9999, -9999)

## The farm. Without its type, so that everything here also loads without it.
var farm: Node2D

## For strolls, and for those with a job.
var _stroll := AStarGrid2D.new()
var _work := AStarGrid2D.new()
var _seen := []
## What stood on every cell when the ways were made.
var _things: Dictionary[Vector2i, StringName] = {}
var _fences: Dictionary[Vector2i, bool] = {}


func _init(of: Node2D) -> void:
	farm = of


## Follows what the player builds, moves and deletes.
func refresh() -> void:
	var now := [farm.farm_size, farm.barn_cells, farm.layout, farm.plots.size(), farm.structures.size()]
	if now == _seen:
		return
	var is_same_land: bool = not _seen.is_empty() and _seen[0] == now[0] and _seen[1] == now[1]
	_seen = now
	var before := _things
	_things = {}
	for cell: Vector2i in farm.plots:
		_things[cell] = &"plot"
	for cell: Vector2i in farm.structures:
		var structure: Structure = farm.structures[cell]
		_things[cell] = structure.id if structure.id != GATE and structure.id != FENCE else StringName("%s %s" % [structure.id, structure.flipped])
	if not is_same_land:
		_build()
		changed.emit()
		return
	var cells: Dictionary[Vector2i, bool] = {}
	for cell in _things:
		if before.get(cell) != _things[cell]:
			cells[cell] = true
	for cell in before:
		if not _things.has(cell):
			cells[cell] = true
	if cells.size() > MOST_CELLS:
		_build()
	elif not cells.is_empty():
		_rebuild(cells)
	if not cells.is_empty():
		changed.emit()


## The steps from one place on the farm to another, as [where to, Step].
func route(from: Vector2, to: Vector2, has_job := false) -> Array[Array]:
	refresh()
	var grid := _work if has_job else _stroll
	var start := _free_near(grid, from)
	var end := _free_near(grid, to)
	if start == NOWHERE or end == NOWHERE:
		return [[to, Step.DIVE]]
	var points := grid.get_id_path(start, end)
	if points.is_empty() and not has_job:
		# Not worth the trouble.
		return [[_to_world(start), Step.WALK]]
	if points.is_empty():
		return [[to if end == _point(to) else _to_world(end), Step.DIVE]]
	var steps: Array[Array] = []
	var here := _to_points(from)
	if start != _point(from):
		here = Vector2(start)
		steps.append([_to_world(start), Step.WALK])
	var at := 0
	while at < points.size() - 1:
		var next := at + 1
		if _fences.has(points[next]):
			while _fences.has(points[next]):
				next += 1
			steps.append([_to_world(points[next]), Step.HOP])
		else:
			# Straight ahead as far as nothing is in the way.
			while next + 1 < points.size() and next - at < FAR_AHEAD and _is_clear(grid, here, points[next + 1]):
				next += 1
			steps.append([_to_world(points[next]), Step.WALK])
		at = next
		here = Vector2(points[at])
	if end == _point(to):
		if steps.is_empty() or steps[-1][1] == Step.HOP:
			steps.append([to, Step.WALK])
		else:
			steps[-1][0] = to
	return steps


## Adds the steps to a tween. `face` is told whether it goes to the left. Returns
## how long it takes.
static func walk(tween: Tween, figure: Node2D, steps: Array[Array], speed: float, face: Callable) -> float:
	# In case the last way ended in the middle of a jump.
	figure.scale.y = absf(figure.scale.x)
	figure.z_index = 0
	var seconds := 0.0
	var from := figure.position
	for step in steps:
		var to: Vector2 = step[0]
		var takes := maxf(0.01, from.distance_to(to) / speed)
		if absf(to.x - from.x) > 1.0:
			tween.tween_callback(face.bind(to.x < from.x))
		match step[1]:
			Step.WALK:
				tween.tween_property(figure, "position", to, takes)
			Step.HOP:
				takes = maxf(takes, 0.35)
				tween.tween_property(figure, "z_index", 1, 0.0)
				tween.tween_method(_hop.bind(figure, from, to), 0.0, 1.0, takes)
				tween.tween_property(figure, "z_index", 0, 0.0)
			Step.DIVE:
				# Walled in on all sides: into the ground here and out of it there.
				takes = DIVE_SECONDS * 2.0
				var height := absf(figure.scale.x)
				tween.tween_property(figure, "scale:y", 0.0, DIVE_SECONDS)
				tween.tween_property(figure, "position", to, 0.0)
				tween.tween_property(figure, "scale:y", height, DIVE_SECONDS)
		seconds += takes
		from = to
	return seconds


static func _hop(part: float, figure: Node2D, from: Vector2, to: Vector2) -> void:
	figure.position = from.lerp(to, part) - Vector2(0, sin(part * PI) * HOP_HEIGHT)


## Whether nobody should stand here.
func is_blocked(at: Vector2) -> bool:
	refresh()
	return not _is_free(_stroll, _point(at))


## The nearest place where someone can stand.
func free_near(at: Vector2) -> Vector2:
	refresh()
	var point := _free_near(_stroll, at)
	return at if point == NOWHERE or point == _point(at) else _to_world(point)


## Open grass somewhere on the farm. On a full farm it is between the plots.
func random_spot(luck: RandomNumberGenerator) -> Vector2:
	refresh()
	var spot := Vector2.ZERO
	# Enough tries that a farm with some open grass never ends up between its plots.
	for attempt in 40:
		spot = Vector2(luck.randf(), luck.randf()) * (farm.farm_size - 1)
		if _is_open(spot) and (attempt > 7 or not _is_crowded(FarmMap.to_world(spot))):
			return FarmMap.to_world(spot)
	return free_near(FarmMap.to_world(spot))


## Like random_spot(), but one that can be reached from here without jumping any
## fence. Gives `from` where there is no other.
func stroll_spot(from: Vector2, luck: RandomNumberGenerator) -> Vector2:
	refresh()
	var start := _free_near(_stroll, from)
	if start == NOWHERE:
		return from
	for attempt in 16:
		var spot := random_spot(luck)
		if attempt > 5:
			# Fenced in, so look nearby.
			var near := FarmMap.to_world(Vector2(luck.randf_range(-1.5, 1.5), luck.randf_range(-1.5, 1.5)))
			spot = _to_world(start) + near
			if not _is_open(_to_points(spot) / PARTS) and attempt < 12 or not _is_free(_stroll, _point(spot)):
				continue
		if not _stroll.get_id_path(start, _point(spot)).is_empty():
			return spot
	return free_near(from)


## Where to stand for a job on these cells, as [spot, whether to face left]: beside
## a plot, or next to a building.
func stand_by(cells: Rect2i, from: Vector2) -> Array:
	refresh()
	var is_building: bool = farm.structures.has(cells.position) or farm.barn_cells.has_point(cells.position)
	var middle := cells.position * PARTS + (cells.size - Vector2i.ONE) * HALF
	var out := cells.size.x * HALF + (1 if is_building else 0)
	# On the left in front, where the sprite faces its work.
	var best := Vector2i(-1 if cells.size.x == 1 else out - 1, out)
	var spots: Array[Vector2i] = []
	for x in range(-out, out + 1):
		for y in range(-out, out + 1):
			var away := maxi(absi(x), absi(y))
			if (away == out or away == 1 and not is_building) and _is_free(_work, middle + Vector2i(x, y)):
				spots.append(Vector2i(x, y))
	var price := func(spot: Vector2i) -> float:
		return _to_world(spot).distance_to(_to_world(best)) + (0.0 if maxi(absi(spot.x), absi(spot.y)) == out else 9999.0)
	spots.sort_custom(func(one: Vector2i, other: Vector2i) -> bool: return price.call(one) < price.call(other))
	var start := _free_near(_work, from)
	# With no room around it, still on the farm.
	var found := (middle + best).clamp(_work.region.position, _work.region.end - Vector2i.ONE) - middle if spots.is_empty() else spots[0]
	if start != NOWHERE:
		for spot in spots:
			if not _work.get_id_path(start, middle + spot).is_empty():
				found = spot
				break
	return [_to_world(middle + found), found.x - found.y > 0]


func _build() -> void:
	# Nobody leaves the land that the player owns.
	var edge := HALF
	for grid: AStarGrid2D in [_stroll, _work]:
		grid.clear()
		grid.region = Rect2i(Vector2i.ONE * -edge, Vector2i.ONE * ((farm.farm_size - 1) * PARTS + 2 * edge + 1))
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		grid.update()
	_fences.clear()
	_fill(_cells_of_barn() + farm.plots.keys() + farm.structures.keys(), farm.structures.keys())


## Only what is around the changed cells. The edge of a cell also belongs to the next
## one, and a gate looks at the cells before and behind it.
func _rebuild(cells: Dictionary[Vector2i, bool]) -> void:
	var cleared := _around(cells, 1)
	for cell: Vector2i in cleared:
		for x in range(-HALF, HALF + 1):
			for y in range(-HALF, HALF + 1):
				var point := cell * PARTS + Vector2i(x, y)
				if not _stroll.is_in_boundsv(point):
					continue
				_fences.erase(point)
				for grid: AStarGrid2D in [_stroll, _work]:
					grid.set_point_solid(point, false)
					grid.set_point_weight_scale(point, 1.0)
	_fill(_around(cells, 2), _around(cells, 3))


static func _around(cells: Dictionary[Vector2i, bool], reach: int) -> Array:
	var all: Dictionary[Vector2i, bool] = {}
	for cell in cells:
		for x in range(-reach, reach + 1):
			for y in range(-reach, reach + 1):
				all[cell + Vector2i(x, y)] = true
	return all.keys()


func _cells_of_barn() -> Array:
	var cells := []
	for col in range(farm.barn_cells.position.x, farm.barn_cells.end.x):
		for row in range(farm.barn_cells.position.y, farm.barn_cells.end.y):
			cells.append(Vector2i(col, row))
	return cells


## Puts what stands on these cells in the way, and then opens the gates and fences.
func _fill(cells: Array, gates: Array) -> void:
	for cell: Vector2i in cells:
		if not farm.plots.has(cell):
			continue
		for x in range(-1, 2):
			for y in range(-1, 2):
				var point := cell * PARTS + Vector2i(x, y)
				_stroll.set_point_solid(point)
				_work.set_point_weight_scale(point, TRAMPLE[mini(1, absi(x) + absi(y))])
	for cell: Vector2i in cells:
		if farm.structures.has(cell) or farm.barn_cells.has_point(cell):
			_block(cell)
	for cell: Vector2i in gates:
		var structure: Structure = farm.structures.get(cell)
		if structure and (structure.id == GATE or structure.id == FENCE):
			_open(cell, across(structure), structure.id == GATE)


## The direction that leads through a gate or over a fence.
static func across(structure: Structure) -> Vector2i:
	return Vector2i.DOWN if structure.flipped else Vector2i.RIGHT


func _block(cell: Vector2i) -> void:
	for x in range(-HALF, HALF + 1):
		for y in range(-HALF, HALF + 1):
			var point := cell * PARTS + Vector2i(x, y)
			_stroll.set_point_solid(point)
			_work.set_point_solid(point)


func _open(cell: Vector2i, way: Vector2i, is_gate: bool) -> void:
	for beyond: Vector2i in [cell + way, cell - way]:
		if farm.structures.has(beyond) or farm.barn_cells.has_point(beyond):
			return
	for part in range(-HALF, HALF + 1):
		var point := cell * PARTS + way * part
		_work.set_point_solid(point, false)
		_work.set_point_weight_scale(point, THROUGH_GATE if is_gate else OVER_FENCE)
		if is_gate:
			_stroll.set_point_solid(point, false)
			_stroll.set_point_weight_scale(point, THROUGH_GATE)
		else:
			_fences[point] = true


func _is_free(grid: AStarGrid2D, point: Vector2i) -> bool:
	return grid.is_in_boundsv(point) and not grid.is_point_solid(point) and not _fences.has(point)


func _free_near(grid: AStarGrid2D, at: Vector2) -> Vector2i:
	var middle := _point(at)
	if _is_free(grid, middle):
		return middle
	var best := NOWHERE
	var nearest := INF
	for reach in range(1, PARTS * 3):
		for x in range(-reach, reach + 1):
			for y in range(-reach, reach + 1):
				if maxi(absi(x), absi(y)) != reach or not _is_free(grid, middle + Vector2i(x, y)):
					continue
				var away := _to_world(middle + Vector2i(x, y)).distance_to(at)
				if away < nearest:
					nearest = away
					best = middle + Vector2i(x, y)
		if best != NOWHERE:
			return best
	return best


## Whether the straight way crosses nothing, not even a plot or a gate.
func _is_clear(grid: AStarGrid2D, from: Vector2, to: Vector2i) -> bool:
	var parts := ceili(from.distance_to(to) * 2.0)
	for part in range(1, parts + 1):
		var point := Vector2i(from.lerp(to, float(part) / parts).round())
		if not _is_free(grid, point) or grid.get_point_weight_scale(point) > 1.0:
			return false
	return true


## Whether this spot, in cells, is grass without anything on it.
func _is_open(spot: Vector2) -> bool:
	var cell := Vector2i(spot.round())
	var point := Vector2i((spot * PARTS).round())
	return not farm.plots.has(cell) and not farm.structures.has(cell) and _is_free(_stroll, point)


func _is_crowded(at: Vector2) -> bool:
	return farm.figures().any(func(figure: Node2D) -> bool: return figure.position.distance_to(at) < ELBOW_ROOM)


static func _to_points(at: Vector2) -> Vector2:
	var way := at / (FarmMap.TILE / 2.0)
	return Vector2(way.y + way.x, way.y - way.x) / 2.0 * PARTS


static func _point(at: Vector2) -> Vector2i:
	return Vector2i(_to_points(at).round())


static func _to_world(point: Vector2i) -> Vector2:
	return FarmMap.to_world(Vector2(point) / PARTS)

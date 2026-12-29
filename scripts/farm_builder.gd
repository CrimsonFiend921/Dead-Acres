class_name FarmBuilder
extends RefCounted
## Placing, moving, digging up and removing things on the farm.

## Where the farmer stands at a building of 2 x 2 cells, from its center.
const BUILDING_SPOT := Vector2(-40, 170)

var farm: Farm

var _is_flipped := false
## The old cells and direction of what is being moved, in case the player cancels.
var _moving_from := Rect2i()
var _moving_was_flipped := false


func _init(of: Farm) -> void:
	farm = of


## Something being moved doesn't stand in its own way.
func is_free(cells: Rect2i) -> bool:
	if not Rect2i(0, 0, farm.farm_size, farm.farm_size).encloses(cells):
		return false
	if cells.intersects(farm.barn_cells) and farm._moving != farm.barn:
		return false
	for col in range(cells.position.x, cells.end.x):
		for row in range(cells.position.y, cells.end.y):
			var cell := Vector2i(col, row)
			var standing: Node2D = farm.plots.get(cell, farm.structures.get(cell))
			if standing and standing != farm._moving:
				return false
	return true


## The cells of whatever stands on `cell`, or an empty area.
func cells_at(cell: Vector2i) -> Rect2i:
	if farm.plots.has(cell):
		return Rect2i(cell, Vector2i.ONE)
	if farm.structures.has(cell):
		return farm.structures[cell].cells
	return farm.barn_cells if farm.barn_cells.has_point(cell) else Rect2i()


## Moves the preview, or the thing being moved, to `cell`, kept on the farm.
func move_preview(cell: Vector2i) -> void:
	if farm.mode == Farm.Mode.MOVE:
		_carry_to(cell)
		return
	var span := _span_of(farm.placing)
	var cells := Rect2i(cell.clamp(Vector2i.ZERO, Vector2i.ONE * farm.farm_size - span), span)
	var free := is_free(cells)
	var color := Marker.FREE if free else Marker.BLOCKED
	var is_structure := false
	match farm.placing:
		BuildPicker.PLOT:
			farm._marker.mark(cells, color, Plot.SOIL, Plot.soil_rect())
		BuildPicker.BARN:
			farm._marker.mark(cells, color, Barn.texture(farm.barn_level), Barn.sprite_rect())
		_:
			is_structure = true
			farm._marker.mark(cells, color, Structure.texture(farm.placing), Structure.sprite_rect(farm.placing, _is_flipped))
	farm._marker.glowing = _helpful_cells(farm.placing, cells.position)
	farm._ask("Place", HudStyle.GO, free, is_structure)
	if not free:
		farm._hint.text = "Something is in the way. Try another spot."
	elif farm.placing == BuildPicker.PLOT:
		farm._hint.text = "Tap again to place a plot here." + _describe_help(cells.position)
	elif farm._placed_in_a_row > 0:
		farm._hint.text = "Placed! You have %d more, or tap Done." % farm.inventory.amount(farm.placing)
	else:
		farm._hint.text = "Drag the %s where you want it." % BuildPicker.title(farm.placing).to_lower()


## The cells to light up while something is on its way to `cell`: whatever helps
## a plot there, or everything a well or scarecrow there would reach.
func _helpful_cells(id: StringName, cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if id in Neighbors.HELPERS:
		cells = Neighbors.in_reach(cell).filter(farm._is_on_farm)
	elif id == BuildPicker.PLOT:
		cells = Neighbors.beside(cell).filter(func(near: Vector2i) -> bool:
			return farm.plots.has(near) and farm.plots[near] != farm._moving)
		for helper in Neighbors.HELPERS:
			var near := Neighbors.find_helper(farm.structures, cell, helper)
			if near != Ground.NO_CELL:
				cells.append(near)
	return cells


func _describe_help(cell: Vector2i) -> String:
	var help: Array[String] = []
	if Neighbors.find_helper(farm.structures, cell, &"well") != Ground.NO_CELL:
		help.append("faster crops")
	if Neighbors.find_helper(farm.structures, cell, &"scarecrow") != Ground.NO_CELL:
		help.append("extra gold")
	if help.is_empty() and Neighbors.beside(cell).any(func(near: Vector2i) -> bool: return farm.plots.has(near)):
		return "\nMatching crops side by side pay 10% more."
	return "" if help.is_empty() else "\nBonus here: %s." % " and ".join(help)


func _span_of(id: StringName) -> Vector2i:
	match id:
		BuildPicker.PLOT:
			return Vector2i.ONE
		BuildPicker.BARN:
			return Barn.SPAN
	return Structure.span(id)


func start_placing(id: StringName) -> void:
	farm.mode = Farm.Mode.PLACE
	farm.placing = id
	_is_flipped = false
	farm._view.center_view()
	# With no room anywhere, the preview shows what is in the way.
	move_preview(find_spot(_span_of(id)).max(Vector2i.ZERO))


func flip() -> void:
	if farm._moving is Structure:
		farm._moving.flipped = not farm._moving.flipped
	_is_flipped = not _is_flipped
	move_preview(farm._marker.cells.position)


## The free spot of this size nearest to the back of the farm, where it hides
## the least. Returns Ground.NO_CELL if there is none.
func find_spot(span: Vector2i) -> Vector2i:
	var best := Ground.NO_CELL
	var best_depth := INF
	for col in farm.farm_size:
		for row in farm.farm_size:
			var cell := Vector2i(col, row)
			if col + row < best_depth and is_free(Rect2i(cell, span)):
				best = cell
				best_depth = col + row
	return best


func place_barn(cells: Rect2i) -> void:
	add_barn(cells)
	Sound.play("place")
	farm._farmer.work_at(farm.barn.position + BUILDING_SPOT, &"celebrate")
	var cell := farm._waiting_harvest
	farm._stop()
	farm._hint.text = "Barn built! Tap it to sell what you harvest."
	farm._saver.save_soon()
	if farm.plots.has(cell) and farm.plots[cell].state == Plot.State.READY:
		farm._work(cell)


func add_barn(cells: Rect2i) -> void:
	farm.barn = Barn.new()
	farm.barn.name = "Barn"
	farm.barn.position = FarmMap.center_of(cells)
	farm.barn.level = farm.barn_level
	farm.barn_cells = cells
	farm._plots.add_child(farm.barn)
	_count_silos()


func _count_silos() -> void:
	if farm.barn:
		farm.barn.silos = farm.structures.values().filter(
			func(structure: Structure) -> bool: return structure.id == &"silo").size()


## Small things often come in rows, so the next one is offered right away,
## running the way a fence does.
func place_structure(cells: Rect2i) -> void:
	add_structure(farm.placing, cells, _is_flipped)
	farm.inventory.use(farm.placing)
	Sound.play("place")
	var spot := Farm.WORK_SPOT if cells.size == Vector2i.ONE else BUILDING_SPOT
	farm._farmer.work_at(FarmMap.center_of(cells) + spot, &"celebrate")
	farm._saver.save_soon()
	var next := cells.position + (Vector2i.RIGHT if _is_flipped else Vector2i.DOWN)
	if not is_free(Rect2i(next, Vector2i.ONE)):
		next = find_spot(Vector2i.ONE)
	var left := farm.inventory.amount(farm.placing)
	if left == 0 or next == Ground.NO_CELL or cells.size != Vector2i.ONE:
		farm._stop()
		farm._hint.text = "%s placed!" % Structure.title(farm.placing)
		if left == 0:
			farm._hint.text += " Buy more in the Store."
		return
	farm._placed_in_a_row += 1
	move_preview(next)


func add_structure(id: StringName, cells: Rect2i, is_flipped: bool) -> void:
	var structure: Structure
	match id:
		Grave.ID:
			structure = Grave.new(cells, is_flipped)
		Kitchen.ID:
			structure = Kitchen.new(cells, is_flipped)
		Greenhouse.ID:
			structure = Greenhouse.new(cells, is_flipped)
		_:
			structure = Structure.new(id, cells, is_flipped)
	farm._plots.add_child(structure)
	structure.glow(Daylight.darkness())
	_cover(structure)


func _cover(structure: Structure) -> void:
	var cells := structure.cells
	for col in range(cells.position.x, cells.end.x):
		for row in range(cells.position.y, cells.end.y):
			farm.structures[Vector2i(col, row)] = structure
	_count_silos()


func _lift_structure(structure: Structure) -> void:
	for covered: Vector2i in farm.structures.keys():
		if farm.structures[covered] == structure:
			farm.structures.erase(covered)
	_count_silos()


func place_plot(cell: Vector2i) -> void:
	Sound.play("place")
	add_plot(cell).wobble()
	farm._send_farmer(cell, &"idle")
	farm._stop()
	farm._hint.text = "New plot! Tap it to plow."
	farm._saver.save_soon()


func add_plot(cell: Vector2i) -> Plot:
	var plot := Plot.new()
	plot.name = "Plot_%d_%d" % [cell.x, cell.y]
	plot.position = FarmMap.to_world(cell)
	farm._plots.add_child(plot)
	farm.plots[cell] = plot
	return plot


func start_moving() -> void:
	farm.mode = Farm.Mode.MOVE
	farm._moving = null
	farm._marker.clear()
	farm._ask("")
	farm._hint.text = "Drag something to a new spot."


func tap_moving(cell: Vector2i) -> void:
	var there := cells_at(cell)
	if farm._marker.cells.has_point(cell):
		farm._confirm()
	elif there.has_area() and (farm._moving == null or farm._marker.cells == _moving_from):
		if farm._moving:
			put_back()
		pick_up(cell)
	elif farm._moving and farm._is_on_farm(cell):
		_carry_to(cell)


func pick_up(cell: Vector2i) -> void:
	_moving_from = cells_at(cell)
	farm._moving = farm.plots.get(cell, farm.structures.get(cell, farm.barn))
	_moving_was_flipped = farm._moving is Structure and farm._moving.flipped
	_carry_to(_moving_from.position)


func _carry_to(cell: Vector2i) -> void:
	var span := _moving_from.size
	var cells := Rect2i(cell.clamp(Vector2i.ZERO, Vector2i.ONE * farm.farm_size - span), span)
	var free := is_free(cells)
	farm._moving.position = FarmMap.center_of(cells)
	# Faint, because it lies over the thing itself.
	farm._marker.mark(cells, Color(Marker.FREE if free else Marker.BLOCKED, 0.3))
	var id: StringName = farm._moving.id if farm._moving is Structure else BuildPicker.PLOT if farm._moving is Plot else BuildPicker.BARN
	farm._marker.glowing = _helpful_cells(id, cells.position)
	farm._ask("Move here", HudStyle.GO, free, farm._moving is Structure)
	if not free:
		farm._hint.text = "Something is in the way. Try another spot."
	else:
		farm._hint.text = "Drag the %s where you want it." % _moving_title().to_lower()


func _moving_title() -> String:
	if farm._moving is Structure:
		return Structure.title(farm._moving.id)
	return BuildPicker.title(BuildPicker.PLOT if farm._moving is Plot else BuildPicker.BARN)


## Leaves the thing on its new cells, and lets the player move another.
func put_down() -> void:
	var cells := farm._marker.cells
	if farm._moving is Plot:
		farm.plots.erase(_moving_from.position)
		farm.plots[cells.position] = farm._moving
	elif farm._moving is Structure:
		_lift_structure(farm._moving)
		farm._moving.cells = cells
		_cover(farm._moving)
	else:
		farm.barn_cells = cells
	Sound.play("place")
	var moved := _moving_title()
	start_moving()
	farm._ask("", HudStyle.GO, true, false, true)
	farm._hint.text = "%s moved! Drag another, or tap Done." % moved
	farm._saver.save_soon()


func put_back() -> void:
	farm._moving.position = FarmMap.center_of(_moving_from)
	if farm._moving is Structure:
		farm._moving.flipped = _moving_was_flipped
	farm._moving = null


func start_digging() -> void:
	farm.mode = Farm.Mode.DIG
	farm._marker.clear()
	farm._ask("")
	farm._hint.text = "Tap a growing crop to dig it up."


func choose_digging(cell: Vector2i) -> void:
	if not farm.plots.has(cell) or not farm.plots[cell].is_growing():
		start_digging()
		if farm.plots.has(cell) and farm.plots[cell].state == Plot.State.READY:
			farm._hint.text = "This one is ripe. Harvest it instead!"
		return
	farm._marker.mark(Rect2i(cell, Vector2i.ONE), Marker.BLOCKED)
	farm._ask("Dig up", HudStyle.STOP)
	farm._hint.text = "Dig up this %s? You get the seed back." % Farm.CROPS[farm.plots[cell].crop_id].to_lower()


## Gives the seed back, so a mistake costs only time.
func dig_up(cell: Vector2i) -> void:
	var plot := farm.plots[cell]
	# It may have ripened while the player was deciding.
	if not plot.is_growing():
		choose_digging(cell)
		return
	var crop_id := plot.crop_id
	plot.dig_up()
	Sound.play("remove")
	if crop_id != Prices.FREE_SEED:
		farm.inventory.add(crop_id)
	farm.crops_planted = maxi(0, farm.crops_planted - 1)
	farm._send_farmer(cell, &"plant")
	farm._marker.clear()
	farm._ask("", HudStyle.GO, true, false, true)
	farm._hint.text = "%s seed saved! Ready to plant again." % Farm.CROPS[crop_id]
	farm._saver.save_soon()


func start_removing() -> void:
	farm.mode = Farm.Mode.REMOVE
	farm._ask("")
	farm._hint.text = "Tap what you want to remove."


func choose_removal(cell: Vector2i) -> void:
	if farm.plots.has(cell):
		var crop: String = Farm.CROPS.get(farm.plots[cell].crop_id, "")
		farm._marker.mark(Rect2i(cell, Vector2i.ONE), Marker.BLOCKED)
		farm._hint.text = "Remove this plot?" if crop.is_empty() else "Remove this plot and its %s?" % crop.to_lower()
	elif farm.barn_cells.has_point(cell):
		farm._marker.mark(farm.barn_cells, Marker.BLOCKED)
		var stored := farm.barn.stored()
		farm._hint.text = "Remove the barn?" if stored == 0 else "Remove the barn and the %d crops in it?" % stored
	elif farm.structures.has(cell):
		farm._marker.mark(farm.structures[cell].cells, Marker.BLOCKED)
		farm._hint.text = "Remove the %s?" % Structure.title(farm.structures[cell].id).to_lower()
		if farm.structures[cell] is Grave and not farm.structures[cell].is_empty():
			farm._hint.text = "Remove the grave? You lose the %s in it." % ZombieTypes.title(farm.structures[cell].type)
		elif farm.structures[cell] is Workshop and not farm.structures[cell].is_empty():
			farm._hint.text = "Remove the %s? You lose the %s in it." % [
				Structure.title(farm.structures[cell].id).to_lower(), farm.structures[cell].product_title().to_lower()]
	else:
		farm._marker.clear()
		start_removing()
		return
	farm._ask("Remove", HudStyle.STOP)


func remove(cell: Vector2i) -> void:
	Sound.play("remove")
	if farm.plots.has(cell):
		farm.plots[cell].queue_free()
		farm.plots.erase(cell)
		farm._hint.text = "Plot removed."
	elif farm.structures.has(cell):
		var structure := farm.structures[cell]
		_lift_structure(structure)
		structure.queue_free()
		farm.inventory.add(structure.id)
		farm._hint.text = "%s removed. It's back in Building." % Structure.title(structure.id)
	else:
		farm.barn.queue_free()
		farm.barn = null
		farm.barn_cells = Rect2i()
		farm._hint.text = "Barn removed."
	farm._stop()
	farm._saver.save_soon()

class_name FarmBuilder
extends RefCounted
## Placing, moving, digging up and removing things on the farm.

## A second one of these on the farm does nothing more.
## Several plots at once, for large farms.
const FIELD_SPAN := Vector2i(4, 4)
const ONE_IS_ENOUGH: Array[StringName] = [&"windmill", &"wheelbarrow", SentryFence.ID, Structure.HOTEL, &"dog_house", &"cat_house"]

var farm: Farm

## The player is asked whether to delete what is picked up.
var is_deleting := false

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


## Whether what is in the player's hand can go here. A field leaves out what is taken.
func can_place(cells: Rect2i) -> bool:
	return is_free(cells) if farm.placing != BuildPicker.FIELD else not free_in(cells).is_empty()


func free_in(cells: Rect2i) -> Array[Vector2i]:
	var free: Array[Vector2i] = []
	for col in range(cells.position.x, cells.end.x):
		for row in range(cells.position.y, cells.end.y):
			if is_free(Rect2i(col, row, 1, 1)):
				free.append(Vector2i(col, row))
	return free


## Whether anything still fits on the farm, without looking at every cell.
func has_room() -> bool:
	return farm.plots.size() + farm.structures.size() + farm.barn_cells.get_area() < farm.farm_size * farm.farm_size


## The free cells nearest to `cell` for something of this size, or an empty area without any.
func room_near(cell: Vector2i, span: Vector2i) -> Rect2i:
	var nearest := Rect2i()
	for col in farm.farm_size:
		for row in farm.farm_size:
			var cells := Rect2i(Vector2i(col, row), span)
			if (not nearest.has_area() or (cells.position - cell).length_squared() < (nearest.position - cell).length_squared()) \
					and is_free(cells):
				nearest = cells
	return nearest


## The cells of whatever stands on `cell`, or an empty area.
func cells_at(cell: Vector2i) -> Rect2i:
	if farm.plots.has(cell):
		return Rect2i(cell, Vector2i.ONE)
	if farm.structures.has(cell):
		return farm.structures[cell].cells
	return farm.barn_cells if farm.barn_cells.has_point(cell) else Rect2i()


## Moves the preview, or the thing being moved, to `cell`, kept on the farm.
func move_preview(cell: Vector2i) -> void:
	if farm.mode == Farm.Mode.EDIT:
		_carry_to(cell)
		return
	var span := _span_of(farm.placing)
	var cells := Rect2i(cell.clamp(Vector2i.ZERO, Vector2i.ONE * farm.farm_size - span), span)
	var free := can_place(cells)
	var color := Marker.FREE if free else Marker.BLOCKED
	var can_rotate := false
	match farm.placing:
		BuildPicker.PLOT:
			farm._marker.mark(cells, color, Plot.SOIL, Plot.soil_rect())
		BuildPicker.FIELD:
			var size := FarmMap.TILE * Vector2(FIELD_SPAN)
			farm._marker.mark(cells, color, BuildPicker.FIELD_PICTURE, Rect2(-size / 2.0, size))
		BuildPicker.BARN:
			can_rotate = true
			farm._marker.mark(cells, color, Barn.texture(farm.barn_level), Barn.sprite_rect(farm.barn_level, _is_flipped))
		_:
			can_rotate = true
			farm._marker.mark(cells, color, Structure.texture(farm.placing, _level_in_hand()), Structure.sprite_rect(farm.placing, _is_flipped, _level_in_hand()))
	farm._marker.glowing = _helpful_cells(farm.placing, cells.position)
	farm._ask("Place", HudStyle.GO, free, can_rotate)
	if not free:
		farm._hint.text = "Something is in the way. Try another spot."
	elif farm.placing == BuildPicker.PLOT:
		farm._hint.text = ("Tap every spot where you want a plot." if farm._placed_in_a_row == 0
				else "Plots placed: %d. Tap more spots, or tap Done." % farm._placed_in_a_row) + _describe_help(cells.position)
	elif farm.placing == BuildPicker.FIELD:
		farm._hint.text = "Tap Place for %d new plots. What stands here already stays." % free_in(cells).size()
	elif farm._placed_in_a_row > 0:
		farm._hint.text = "Placed! You have %d more, or tap Done." % farm.inventory.amount(farm.placing)
	else:
		farm._hint.text = "Drag the %s where you want it." % BuildPicker.title(farm.placing).to_lower()


## Follows the finger, also where the player owns no land yet.
func drag_to(cell: Vector2i) -> void:
	move_preview(cell)
	if farm._marker.cells.position != cell:
		tell_about_land()


## Only said while something is on its way to a spot outside of the farm.
func tell_about_land() -> void:
	if is_deleting:
		return
	farm._hint.text = "This land isn't yours yet. Buy more under Upgrade in the menu." if Land.after(farm.farm_size) > 0 \
			else "Your farm ends here. Try another spot."


## The cells to light up while something is on its way to `cell`: whatever helps
## a plot there, or everything a well or scarecrow there would reach.
func _helpful_cells(id: StringName, cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if id in Neighbors.HELPERS:
		cells = Neighbors.in_reach(cell, Neighbors.reach_of(id, _level_in_hand())).filter(farm._is_on_farm)
	elif id == BuildPicker.PLOT:
		cells = Neighbors.beside(cell).filter(func(near: Vector2i) -> bool:
			return farm.plots.has(near) and farm.plots[near] != farm._moving)
		for helper in Neighbors.HELPERS:
			var near := Neighbors.find_helper(farm.structures, cell, helper)
			if near != Ground.NO_CELL:
				cells.append(near)
	return cells


## The level of the building that is on its way to a spot.
func _level_in_hand() -> int:
	if farm.mode == Farm.Mode.EDIT:
		return farm._moving.level if farm._moving is Structure else 0
	if Pets.HOUSES.has(farm.placing):
		return farm.pets.house_look(Pets.HOUSES[farm.placing])
	if farm.placing == Structure.MONUMENT:
		return Prestige.monument_look
	return farm.inventory.next_level(farm.placing)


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
		BuildPicker.FIELD:
			return FIELD_SPAN
	return Structure.span(id, _is_flipped)


func start_placing(id: StringName) -> void:
	farm.mode = Farm.Mode.PLACE
	farm.placing = id
	_is_flipped = false
	# With no room anywhere, the preview shows what is in the way.
	move_preview((_find_field() if id == BuildPicker.FIELD else _find_near(_span_of(id))).max(Vector2i.ZERO))
	farm._view.center_view(farm._marker.cells)


## Everything is drawn from one side, so turning it means mirroring it.
func rotate() -> void:
	if farm._moving:
		farm._moving.flipped = not farm._moving.flipped
	_is_flipped = not _is_flipped
	farm.layout += 1
	move_preview(farm._marker.cells.position)


## On a large farm, the free spot nearest to where the player looks.
func _find_near(span: Vector2i) -> Vector2i:
	if not farm._view.is_large():
		return find_spot(span)
	var middle := FarmMap.to_cell(farm._camera.position - FarmMap.center_of(Rect2i(Vector2i.ZERO, span)))
	for reach in farm.farm_size:
		for col in range(-reach, reach + 1):
			for row in range(-reach, reach + 1):
				var cell := middle + Vector2i(col, row)
				if maxi(absi(col), absi(row)) == reach and is_free(Rect2i(cell, span)):
					return cell
	return find_spot(span)


## Where the most new plots fit, in steps of a whole field.
func _find_field() -> Vector2i:
	var best := Vector2i.ZERO
	var most := 0
	for col in range(0, farm.farm_size, FIELD_SPAN.x):
		for row in range(0, farm.farm_size, FIELD_SPAN.y):
			var cell := Vector2i(col, row).min(Vector2i.ONE * farm.farm_size - FIELD_SPAN)
			var count := free_in(Rect2i(cell, FIELD_SPAN)).size()
			if count > most:
				best = cell
				most = count
	return best


## The free spot of this size nearest to the back of the farm, where it hides
## the least. Returns Ground.NO_CELL if there is none.
func find_spot(span: Vector2i) -> Vector2i:
	if not has_room():
		return Ground.NO_CELL
	for depth in farm.farm_size * 2 - 1:
		for col in range(maxi(0, depth - farm.farm_size + 1), mini(depth, farm.farm_size - 1) + 1):
			if is_free(Rect2i(Vector2i(col, depth - col), span)):
				return Vector2i(col, depth - col)
	return Ground.NO_CELL


func place_barn(cells: Rect2i) -> void:
	add_barn(cells, _is_flipped)
	Sound.play("place")
	farm._farmer.work_by(cells, &"celebrate")
	var cell := farm._waiting_harvest
	farm._stop()
	farm._hint.text = "Barn built! Tap it to sell what you harvest."
	farm._saver.save_soon()
	if farm.plots.has(cell) and farm.plots[cell].state == Plot.State.READY:
		farm._line_up(cell)


func add_barn(cells: Rect2i, is_flipped := false) -> void:
	farm.barn = Barn.new()
	farm.barn.name = "Barn"
	farm.barn.position = FarmMap.center_of(cells)
	farm.barn.level = farm.barn_level
	farm.barn.glow(Daylight.darkness())
	farm.barn.flipped = is_flipped
	farm.barn_cells = cells
	farm._plots.add_child(farm.barn)
	farm._apply_perks()
	_count_silos()


func _count_silos() -> void:
	if farm.barn:
		# Each one stands on several cells.
		farm.barn.silos = farm.structures.keys().filter(func(cell: Vector2i) -> bool:
			return farm.structures[cell].id == &"silo" and farm.structures[cell].cells.position == cell).size()


## Small things often come in rows, so the next one is offered right away,
## running the way a fence does.
func place_structure(cells: Rect2i) -> void:
	add_structure(farm.placing, cells, _is_flipped)
	farm.structures[cells.position].level = farm.inventory.take_level(farm.placing)
	farm.dress_houses()
	farm.inventory.use(farm.placing)
	if farm.placing in [SentryFence.ID, &"wheelbarrow", Structure.HOTEL]:
		farm._guide.suggest(farm.placing)
	Sound.play("place")
	farm._farmer.work_by(cells, &"celebrate")
	farm._saver.save_soon()
	var next := cells.position + (Vector2i.RIGHT if _is_flipped else Vector2i.DOWN)
	if not is_free(Rect2i(next, Vector2i.ONE)):
		next = _find_near(Vector2i.ONE)
	var left := farm.inventory.amount(farm.placing)
	if left == 0 or next == Ground.NO_CELL or cells.size != Vector2i.ONE:
		farm._stop()
		farm._hint.text = "%s placed!" % Structure.title(farm.placing)
		if farm.placing == BuildPicker.SHOP:
			farm._hint.text = "Your shop is open! Tap it to buy seeds and buildings."
		if Pets.HOUSES.has(farm.placing):
			farm._move_in(Pets.HOUSES[farm.placing])
		if left == 0 and farm.placing not in Structure.WON and farm.placing not in ONE_IS_ENOUGH and farm.placing != BuildPicker.SHOP:
			farm._hint.text += " Buy more in the shop."
		return
	farm._placed_in_a_row += 1
	move_preview(next)
	farm._view.center_view(farm._marker.cells)


func add_structure(id: StringName, cells: Rect2i, is_flipped: bool) -> void:
	var structure: Structure
	match id:
		Grave.ID:
			structure = Grave.new(cells, is_flipped)
		Kitchen.ID:
			structure = Kitchen.new(cells, is_flipped)
		Greenhouse.ID:
			structure = Greenhouse.new(cells, is_flipped)
		SentryFence.ID:
			structure = SentryFence.new(cells, is_flipped)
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
	farm.layout += 1
	if structure.id == &"silo":
		_count_silos()


func _lift_structure(structure: Structure) -> void:
	for covered: Vector2i in farm.structures.keys():
		if farm.structures[covered] == structure:
			farm.structures.erase(covered)
	farm.layout += 1
	_count_silos()


## Plots are free, so a tap puts one down right away while the player is placing them.
func tap_plot(cell: Vector2i) -> void:
	if is_free(Rect2i(cell, Vector2i.ONE)):
		place_plot(cell)
	else:
		farm._hint.text = "Something is in the way. Try another spot."


## The next plot is offered right away, until the player taps Done.
func place_plot(cell: Vector2i) -> void:
	Sound.play("place")
	var plot := _add_new_plot(cell)
	farm._send_farmer(cell, &"idle")
	farm._saver.save_soon()
	var next := _next_plot(cell)
	if next == Ground.NO_CELL:
		farm._stop()
		farm._hint.text = "New plots! Your farm is full now."
		return
	farm._placed_in_a_row += 1
	move_preview(next)
	if plot.soil > Soil.PLAIN:
		farm._hint.text = "New plot, with the soil you kept: %s." % Soil.TITLES[plot.soil]


## A free spot beside this one, or else any other.
func _next_plot(cell: Vector2i) -> Vector2i:
	for way: Vector2i in [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT]:
		if is_free(Rect2i(cell + way, Vector2i.ONE)):
			return cell + way
	return _find_near(Vector2i.ONE)


## Fills these cells with plots, and offers the ones beside them next.
func place_field(cells: Rect2i) -> void:
	var free := free_in(cells)
	Sound.play("place")
	for cell in free:
		_add_new_plot(cell)
	farm._send_farmer(free[0], &"idle")
	farm._saver.save_soon()
	if not has_room():
		farm._stop()
		farm._hint.text = "New plots! Your farm is full now."
		return
	farm._placed_in_a_row += 1
	var next := Rect2i(cells.position + Vector2i(0, FIELD_SPAN.y), FIELD_SPAN)
	if free_in(next).size() < FIELD_SPAN.y:
		next.position = _find_field()
	move_preview(next.position)
	farm._view.center_view(farm._marker.cells)


## The best soil that was kept from deleted plots goes first.
func _add_new_plot(cell: Vector2i) -> Plot:
	var plot := add_plot(cell)
	plot.soil = farm.inventory.take_level(Soil.KEPT)
	plot.wobble()
	return plot


func add_plot(cell: Vector2i) -> Plot:
	var plot := Plot.new()
	plot.name = "Plot_%d_%d" % [cell.x, cell.y]
	plot.cell = cell
	plot.position = FarmMap.to_world(cell)
	farm._plots.add_child(plot)
	farm.plots[cell] = plot
	farm.layout += 1
	return plot


## Every thing on the farm can be moved, rotated and deleted, except that plots
## look the same from every side.
func start_editing() -> void:
	farm.mode = Farm.Mode.EDIT
	farm._moving = null
	is_deleting = false
	farm._marker.clear()
	farm._ask("", HudStyle.GO, true, false, true)
	farm._hint.text = "Tap or drag what you want to edit."


func tap_editing(cell: Vector2i) -> void:
	var there := cells_at(cell)
	if is_deleting:
		return
	if farm._marker.cells.has_point(cell):
		farm._confirm()
	elif there.has_area() and (farm._moving == null or not _is_changed()):
		if farm._moving:
			put_back()
		pick_up(cell)
	elif farm._moving and farm._is_on_farm(cell):
		_carry_to(cell)
	elif farm._moving:
		tell_about_land()


func _is_changed() -> bool:
	return farm._marker.cells != _moving_from or _is_flipped_now() != _moving_was_flipped


func _is_flipped_now() -> bool:
	return not farm._moving is Plot and farm._moving.flipped


## The cell of the building whose picture is at `point` of the farm, for taps on
## a roof or a treetop. Without one, returns `cell`.
func picture_at(point: Vector2, cell: Vector2i) -> Vector2i:
	var best := cell
	var best_depth := -INF
	for near: Vector2i in farm.structures:
		var structure := farm.structures[near]
		if Structure.sprite_rect(structure.id, false, structure.level).has_point(point - structure.position) and structure.position.y > best_depth:
			best = near
			best_depth = structure.position.y
	if farm.barn and Barn.sprite_rect(farm.barn_level).has_point(point - farm.barn.position) and farm.barn.position.y > best_depth:
		best = farm.barn_cells.position
	return best


func pick_up(cell: Vector2i) -> void:
	_moving_from = cells_at(cell)
	farm._moving = farm.plots.get(cell, farm.structures.get(cell, farm.barn))
	_moving_was_flipped = _is_flipped_now()
	_carry_to(_moving_from.position)


func _carry_to(cell: Vector2i) -> void:
	if is_deleting:
		return
	var span: Vector2i = Structure.span(farm._moving.id, farm._moving.flipped) if farm._moving is Structure else _moving_from.size
	var cells := Rect2i(cell.clamp(Vector2i.ZERO, Vector2i.ONE * farm.farm_size - span), span)
	var free := is_free(cells)
	farm._moving.position = FarmMap.center_of(cells)
	# Faint, because it lies over the thing itself.
	farm._marker.mark(cells, Color(Marker.FREE if free else Marker.BLOCKED, 0.3))
	farm._marker.glowing = _helpful_cells(_moving_id(), cells.position)
	# Without a shop, nobody could buy anything.
	farm._ask("Place", HudStyle.GO, free, not farm._moving is Plot, false, _moving_id() != BuildPicker.SHOP)
	if not free:
		farm._hint.text = "Something is in the way. Try another spot."
	else:
		farm._hint.text = "Drag the %s where you want it." % _moving_title().to_lower()


func _moving_id() -> StringName:
	if farm._moving is Structure:
		return farm._moving.id
	return BuildPicker.PLOT if farm._moving is Plot else BuildPicker.BARN


func _moving_title() -> String:
	return Structure.title(farm._moving.id) if farm._moving is Structure else BuildPicker.title(_moving_id())


## Leaves the thing on its new cells, and lets the player edit another.
func put_down() -> void:
	var cells := farm._marker.cells
	if farm._moving is Plot:
		farm.plots.erase(_moving_from.position)
		farm.plots[cells.position] = farm._moving
		farm._moving.cell = cells.position
		farm.layout += 1
	elif farm._moving is Structure:
		_lift_structure(farm._moving)
		farm._moving.cells = cells
		_cover(farm._moving)
	else:
		farm.barn_cells = cells
	Sound.play("place")
	var moved := _moving_title()
	start_editing()
	farm._hint.text = "%s placed! Edit something else, or tap Done." % moved
	farm._saver.save_soon()


func put_back() -> void:
	farm._moving.position = FarmMap.center_of(_moving_from)
	if not farm._moving is Plot:
		farm._moving.flipped = _moving_was_flipped
	farm._moving = null
	farm.layout += 1


## Cancel goes back one step: out of the question, or out of the change.
func back_out() -> void:
	if is_deleting:
		is_deleting = false
		_carry_to(farm._marker.cells.position)
		return
	put_back()
	start_editing()


## Deletes what is picked up. Asks first if something would be lost for good.
func delete() -> void:
	var question := _what_is_lost()
	if question.is_empty():
		remove()
		return
	is_deleting = true
	farm._marker.mark(farm._marker.cells, Color(Marker.BLOCKED, 0.3))
	farm._ask("Delete", HudStyle.STOP)
	farm._hint.text = question


func _what_is_lost() -> String:
	var thing := farm._moving
	if thing is Plot:
		var crop: String = Farm.CROPS.get(thing.crop_id, "")
		return "" if crop.is_empty() else "Delete this plot and its %s?" % crop.to_lower()
	if thing is Grave and not thing.is_empty():
		return "Delete the grave? You lose the %s in it." % ZombieTypes.title(thing.type)
	if thing is SentryFence and not thing.is_ready():
		return ""
	if thing is Workshop and not thing.is_empty():
		return "Delete the %s? You lose the %s in it." % [
			Structure.title(thing.id).to_lower(), thing.product_title().to_lower()]
	if thing is Barn and thing.stored() > 0:
		return "Delete the barn and the %d crops in it?" % thing.stored()
	return ""


func remove() -> void:
	Sound.play("remove")
	var thing := farm._moving
	var news := "Plot deleted."
	if thing is Plot:
		farm.plots.erase(_moving_from.position)
		farm.layout += 1
		farm.inventory.keep_level(Soil.KEPT, thing.soil)
		if thing.soil > Soil.PLAIN:
			news = "Plot deleted. Your next plot gets its soil."
	elif thing is Structure:
		_lift_structure(thing)
		farm.inventory.keep_level(thing.id, thing.level)
		farm.inventory.add(thing.id)
		news = "%s deleted. You can place it again from Building." % Structure.title(thing.id)
	else:
		farm.barn = null
		farm.barn_cells = Rect2i()
		news = "Barn deleted. You can place it again from Building."
	thing.queue_free()
	start_editing()
	farm._hint.text = news
	farm._saver.save_soon()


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
	farm._send_farmer(cell, &"dig")
	farm._marker.clear()
	farm._ask("", HudStyle.GO, true, false, true)
	farm._hint.text = "%s seed saved! Ready to plant again." % Farm.CROPS[crop_id]
	farm._saver.save_soon()

extends Node2D
## The farm: open grass where the player places plots, buildings and
## decorations, works the plots by tapping, and stores what they harvest. Everything standing on the
## farm was put there by the player. Drag to look around.
## The farm saves itself after every change.

enum Mode { WORK, PLACE, REMOVE }

const CROPS: Dictionary[StringName, String] = {
	&"carrot": "Carrot",
	&"pumpkin": "Pumpkin",
	&"corn": "Corn",
	&"tomato": "Tomato",
	&"potato": "Potato",
	&"sunflower": "Sunflower",
}
## Short stand-in times until the crop table in the design doc is filled in.
const GROW_SECONDS: Dictionary[StringName, float] = {
	&"carrot": 20.0,
	&"sunflower": 30.0,
	&"corn": 40.0,
	&"tomato": 50.0,
	&"potato": 60.0,
	&"pumpkin": 75.0,
}

const START_SIZE := 5
## Every expansion the player buys adds one column and one row.
static var max_size := START_SIZE + Prices.LAND.size()

## Changes made within this many seconds are saved together.
const SAVE_DELAY := 0.5

## How far a finger may slide, in pixels, and still count as a tap.
const TAP_SLOP := 24.0
## Shifts the view so the farm is centered between the top and bottom icons.
const VIEW_OFFSET := Vector2(0, 40)
## Where the farmer stands to work a cell, from its center.
const WORK_SPOT := Vector2(-112, 14)
## Where the farmer stands at a building of 2 x 2 cells, from its center.
const BUILDING_SPOT := Vector2(-40, 170)

var farm_size := START_SIZE
## Only counted, for the player's records.
var crops_planted := 0
var inventory := Inventory.new()
var experience := Experience.new()
var energy := Energy.new()
var plots: Dictionary[Vector2i, Plot] = {}
var barn: Barn
var barn_cells := Rect2i()
## Everything else the player placed, under each cell it covers.
var structures: Dictionary[Vector2i, Structure] = {}
var mode := Mode.WORK
## What is being placed: BuildPicker.PLOT, BuildPicker.BARN or a structure's id.
var placing: StringName = &""

var _is_flipped := false
## Structures placed since the player picked one from the Building menu.
var _placed_in_a_row := 0

var _press_position := Vector2.ZERO
var _is_pressing := false
var _is_dragging := false
## While the player drags a preview: the pressed cell within it.
var _grab := Ground.NO_CELL
var _camera_tween: Tween
var _is_save_due := false

@onready var _ground: Ground = $Ground
@onready var _plots: Node2D = $World/Plots
@onready var _farmer: Farmer = $World/Farmer
@onready var _marker: Marker = $Marker
@onready var _camera: Camera2D = $Camera
@onready var _hint: Label = $HUD/Hint
@onready var _actions: ActionBar = $HUD/Actions
@onready var _icons: MenuIcons = $HUD/Icons
@onready var _menu: BottomMenu = $HUD/Menu
@onready var _seeds: SeedPicker = _menu.seeds
@onready var _building: BuildPicker = _menu.building
@onready var _tools: ToolPicker = _menu.tools
@onready var _store: StorePicker = _menu.store
@onready var _gold: GoldCounter = $HUD/TopBar/Gold
@onready var _level: StatBar = $HUD/TopBar/Level
@onready var _energy: StatBar = $HUD/TopBar/Energy
@onready var _barn_panel: BarnPanel = $HUD/BarnPanel


func _ready() -> void:
	get_tree().quit_on_go_back = false
	_seeds.setup(CROPS)
	_seeds.seed_selected.connect(func(id: StringName) -> void:
		_menu.close()
		_icons.show_seed(id)
		_hint.text = "%s seeds ready. Tap a plowed plot!" % CROPS[id])
	_icons.show_seed(_seeds.selected)
	_seeds.store_wanted.connect(_open_store)
	_store.setup(CROPS)
	_store.buy_pressed.connect(_buy)
	_store.land_pressed.connect(_expand)
	_barn_panel.setup(CROPS)
	_barn_panel.sold.connect(_sell)
	_barn_panel.sold_everything.connect(_sell_everything)
	inventory.changed.connect(_show_inventory)
	experience.changed.connect(_show_level)
	energy.changed.connect(_show_energy)
	_icons.icon_pressed.connect(_toggle_menu)
	_building.build_pressed.connect(_start_placing)
	_building.store_wanted.connect(_open_store)
	_tools.remove_pressed.connect(_start_removing)
	_actions.confirmed.connect(_confirm)
	_actions.cancelled.connect(_cancel)
	_actions.flipped.connect(_flip)
	_farmer.position = FarmMap.to_world(Vector2(1, 1))
	_load_save()
	_show_inventory()
	_show_level()
	_show_energy()
	_camera.position = _farm_center()
	_show_farm()
	_stop()
	if not BottomMenu.opening.is_empty():
		_toggle_menu(BottomMenu.opening)
		BottomMenu.opening = &""


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_go_back()
		# Android can end a paused app without warning.
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_EXIT_TREE:
			_save_now()


## The phone's back button backs out of what is open before it quits.
func _go_back() -> void:
	if _barn_panel.visible:
		_barn_panel.hide()
	elif not _menu.current.is_empty():
		_menu.close()
	elif mode != Mode.WORK:
		_cancel()
	else:
		get_tree().quit()


## Opens the menu behind an icon, or closes it if it is already open.
func _toggle_menu(menu: StringName) -> void:
	if _menu.current == menu:
		_menu.close()
		return
	_show_inventory()
	_tools.refresh(barn != null or not plots.is_empty() or not structures.is_empty())
	_menu.open(menu)


## Opens the Store where it sells `id`.
func _open_store(id: StringName) -> void:
	_store.show_item(id)
	_menu.open(&"store")


## Updates every place that shows gold or what the player owns.
func _show_inventory() -> void:
	_gold.show_gold(inventory.gold)
	_seeds.refresh(inventory)
	_building.refresh(inventory, _find_spot(Vector2i.ONE) != Ground.NO_CELL, barn != null)
	_store.refresh(inventory, _land_price())


func _show_level() -> void:
	_level.show_value("Level %d" % experience.level, experience.progress())


func _show_energy() -> void:
	_energy.show_value("Energy", float(energy.amount) / Energy.FULL)


func _buy(id: StringName) -> void:
	if not inventory.buy(id):
		return
	if CROPS.has(id):
		_menu.say("You have %d %s seeds!" % [inventory.amount(id), CROPS[id].to_lower()])
	else:
		_menu.say("Bought! Place it from Building.")
	_save_soon()


func _sell(crop_id: StringName, amount: int) -> void:
	inventory.earn(barn.take(crop_id, amount) * Prices.CROPS[crop_id])
	_barn_panel.refresh(barn)
	_save_soon()


func _sell_everything() -> void:
	var worth := barn.worth()
	barn.crops.clear()
	inventory.earn(worth)
	_barn_panel.refresh(barn)
	_hint.text = "Sold everything for %d gold!" % worth
	_save_soon()


## Saves shortly, so a burst of taps writes the file once.
func _save_soon() -> void:
	if _is_save_due:
		return
	_is_save_due = true
	get_tree().create_timer(SAVE_DELAY).timeout.connect(_save_now)


func _save_now() -> void:
	if not _is_save_due:
		return
	_is_save_due = false
	var saved_plots: Array[Dictionary] = []
	for cell in plots:
		var plot := plots[cell]
		saved_plots.append({
			"col": cell.x, "row": cell.y,
			"state": Plot.State.find_key(plot.state),
			"crop": plot.crop_id, "planted_at": plot.planted_at,
		})
	var saved_structures: Array[Dictionary] = []
	for cell in structures:
		var structure := structures[cell]
		if cell == structure.cells.position:
			saved_structures.append({
				"id": structure.id, "col": cell.x, "row": cell.y, "flipped": structure.flipped,
			})
	var data := {
		"farm_size": farm_size, "crops_planted": crops_planted,
		"plots": saved_plots, "structures": saved_structures,
	}
	data.merge(inventory.to_save())
	data.merge(experience.to_save())
	data.merge(energy.to_save())
	if barn:
		data["barn"] = {
			"col": barn_cells.position.x, "row": barn_cells.position.y,
			"level": barn.level, "crops": barn.crops,
		}
	SaveFile.write(data)


## Puts the saved farm back. Crops kept growing while the game was closed.
## Anything in the save that doesn't fit the farm is left out.
func _load_save() -> void:
	var data := SaveFile.read()
	if data.is_empty():
		return
	farm_size = clampi(int(data.get("farm_size", 0)), START_SIZE, max_size)
	crops_planted = int(data.get("crops_planted", 0))
	inventory.restore(data)
	experience.restore(data)
	energy.restore(data)
	if data.has("barn"):
		var saved: Dictionary = data["barn"]
		var cells := Rect2i(Vector2i(int(saved["col"]), int(saved["row"])), Barn.SPAN)
		if _is_free(cells):
			_add_barn(cells)
			barn.level = clampi(int(saved["level"]), 0, Barn.CAPACITY.size() - 1)
			for id: String in saved["crops"]:
				if CROPS.has(id):
					barn.crops[StringName(id)] = int(saved["crops"][id])
	for saved: Dictionary in data.get("plots", []):
		var cell := Vector2i(int(saved["col"]), int(saved["row"]))
		if _is_free(Rect2i(cell, Vector2i.ONE)):
			_restore_plot(_add_plot(cell), saved)
	for saved: Dictionary in data.get("structures", []):
		var id := StringName(saved["id"])
		if not Structure.CATALOG.has(id):
			continue
		var cells := Rect2i(Vector2i(int(saved["col"]), int(saved["row"])), Structure.span(id))
		if _is_free(cells):
			_add_structure(id, cells, saved["flipped"])
	_hint.text = "Welcome back to your farm!"


func _restore_plot(plot: Plot, saved: Dictionary) -> void:
	var state: Plot.State = Plot.State.get(saved["state"], Plot.State.EMPTY)
	var crop_id := StringName(saved["crop"])
	if state >= Plot.State.PLANTED:
		if not CROPS.has(crop_id):
			state = Plot.State.EMPTY
		else:
			plot.grow_seconds = GROW_SECONDS[crop_id]
			# A clock that was set back must not leave a crop waiting for days.
			plot.planted_at = minf(saved["planted_at"], Time.get_unix_time_from_system())
	plot.set_state(state, crop_id)


func _show_farm() -> void:
	_ground.farm_size = farm_size


## What the next farm size costs, or 0 once the farm is as big as it gets.
func _land_price() -> int:
	return Prices.LAND[farm_size - START_SIZE] if farm_size < max_size else 0


## Touches arrive here as mouse events (Godot emulates them by default).
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _is_pressing:
		_drag(event)
		return
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if click.pressed:
		_is_pressing = true
		_is_dragging = false
		_press_position = click.position
		var cell := _cell_at(click.position)
		_grab = Ground.NO_CELL
		if mode == Mode.PLACE and _marker.cells.has_point(cell):
			_grab = cell - _marker.cells.position
		var is_working := mode == Mode.WORK and _menu.current.is_empty()
		_ground.highlighted = cell if is_working and _is_on_farm(cell) else Ground.NO_CELL
		if is_working and plots.has(cell):
			plots[cell].pressed = true
	elif _is_pressing:
		_is_pressing = false
		_release_highlight()
		if _is_dragging:
			return
		if not _menu.current.is_empty():
			_menu.close()
		else:
			_tap(_cell_at(_press_position))


func _drag(motion: InputEventMouseMotion) -> void:
	if not _is_dragging:
		if motion.position.distance_to(_press_position) < TAP_SLOP:
			return
		_is_dragging = true
		_release_highlight()
		if _camera_tween:
			_camera_tween.kill()
	if _grab != Ground.NO_CELL:
		_move_preview(_cell_at(motion.position) - _grab)
		return
	var center := _farm_center()
	var reach := FarmMap.TILE * farm_size / 2.0
	_camera.position = (_camera.position - motion.relative / _camera.zoom) \
		.clamp(center - reach, center + reach)


func _release_highlight() -> void:
	_ground.highlighted = Ground.NO_CELL
	for plot: Plot in plots.values():
		if plot.pressed:
			plot.pressed = false


func _cell_at(screen_point: Vector2) -> Vector2i:
	return FarmMap.to_cell(get_canvas_transform().affine_inverse() * screen_point)


func _is_on_farm(cell: Vector2i) -> bool:
	return Rect2i(0, 0, farm_size, farm_size).has_point(cell)


func _farm_center() -> Vector2:
	return FarmMap.to_world(Vector2.ONE * (farm_size - 1) / 2.0) + VIEW_OFFSET


func _tap(cell: Vector2i) -> void:
	match mode:
		Mode.PLACE when placing == BuildPicker.PLOT and (plots.has(cell) or barn_cells.has_point(cell)):
			_stop()
			_tap(cell)
		Mode.PLACE:
			if _marker.cells.has_point(cell):
				_confirm()
			elif _is_on_farm(cell):
				_move_preview(cell)
		Mode.REMOVE:
			_choose_removal(cell)
		Mode.WORK when plots.has(cell):
			_work(cell)
		Mode.WORK when barn_cells.has_point(cell):
			_barn_panel.open(barn)
		Mode.WORK when structures.has(cell):
			_hint.text = "%s. Remove it with Tools." % Structure.title(structures[cell].id)
		Mode.WORK when _is_on_farm(cell):
			mode = Mode.PLACE
			placing = BuildPicker.PLOT
			_move_preview(cell)
		Mode.WORK when farm_size < max_size:
			_hint.text = "Buy more land in the Store to use this spot."


## Goes back to working the farm, dropping any preview or removal.
func _stop() -> void:
	mode = Mode.WORK
	_placed_in_a_row = 0
	_marker.clear()
	_actions.hide()
	_icons.show()


## Swaps the icons for Cancel and a confirm button, so the farm stays clear.
func _ask(confirm_text: String, color := HudStyle.GO, enabled := true, can_flip := false) -> void:
	_menu.close()
	_icons.hide()
	_actions.show_choice(confirm_text, color, enabled, can_flip,
		"Done" if mode == Mode.PLACE and _placed_in_a_row > 0 else "Cancel")


func _cancel() -> void:
	if mode == Mode.REMOVE:
		_hint.text = "Nothing was removed."
	elif _placed_in_a_row > 0:
		_hint.text = "Your farm looks great!"
	else:
		_hint.text = "Placement cancelled."
	_stop()


func _confirm() -> void:
	match mode:
		Mode.PLACE when _is_free(_marker.cells):
			match placing:
				BuildPicker.PLOT:
					_place_plot(_marker.cells.position)
				BuildPicker.BARN:
					_place_barn(_marker.cells)
				_:
					_place_structure(_marker.cells)
		Mode.REMOVE when _marker.cells.has_area():
			_remove(_marker.cells.position)


func _is_free(cells: Rect2i) -> bool:
	if not Rect2i(0, 0, farm_size, farm_size).encloses(cells) or cells.intersects(barn_cells):
		return false
	for col in range(cells.position.x, cells.end.x):
		for row in range(cells.position.y, cells.end.y):
			var cell := Vector2i(col, row)
			if plots.has(cell) or structures.has(cell):
				return false
	return true


## Moves the preview to `cell`, kept on the farm.
func _move_preview(cell: Vector2i) -> void:
	var span := _span_of(placing)
	var cells := Rect2i(cell.clamp(Vector2i.ZERO, Vector2i.ONE * farm_size - span), span)
	var free := _is_free(cells)
	var color := Marker.FREE if free else Marker.BLOCKED
	var is_structure := false
	match placing:
		BuildPicker.PLOT:
			_marker.mark(cells, color, Plot.SOIL, Plot.soil_rect())
		BuildPicker.BARN:
			_marker.mark(cells, color, Barn.TEXTURE, Barn.sprite_rect())
		_:
			is_structure = true
			_marker.mark(cells, color, Structure.texture(placing), Structure.sprite_rect(placing, _is_flipped))
	_ask("Place", HudStyle.GO, free, is_structure)
	if not free:
		_hint.text = "Something is in the way. Try another spot."
	elif placing == BuildPicker.PLOT:
		_hint.text = "Tap again to place a plot here."
	elif _placed_in_a_row > 0:
		_hint.text = "Placed! You have %d more, or tap Done." % inventory.amount(placing)
	else:
		_hint.text = "Drag the %s where you want it." % BuildPicker.title(placing).to_lower()


func _span_of(id: StringName) -> Vector2i:
	match id:
		BuildPicker.PLOT:
			return Vector2i.ONE
		BuildPicker.BARN:
			return Barn.SPAN
	return Structure.span(id)


func _start_placing(id: StringName) -> void:
	mode = Mode.PLACE
	placing = id
	_is_flipped = false
	_center_view()
	# With no room anywhere, the preview shows what is in the way.
	_move_preview(_find_spot(_span_of(id)).max(Vector2i.ZERO))


func _flip() -> void:
	_is_flipped = not _is_flipped
	_move_preview(_marker.cells.position)


## The free spot of this size nearest to the back of the farm, where it hides
## the least. Returns Ground.NO_CELL if there is none.
func _find_spot(span: Vector2i) -> Vector2i:
	var best := Ground.NO_CELL
	var best_depth := INF
	for col in farm_size:
		for row in farm_size:
			var cell := Vector2i(col, row)
			if col + row < best_depth and _is_free(Rect2i(cell, span)):
				best = cell
				best_depth = col + row
	return best


func _place_barn(cells: Rect2i) -> void:
	_add_barn(cells)
	_farmer.work_at(barn.position + BUILDING_SPOT, &"celebrate")
	_stop()
	_hint.text = "Barn built! Tap it to sell what you harvest."
	_save_soon()


func _add_barn(cells: Rect2i) -> void:
	barn = Barn.new()
	barn.name = "Barn"
	barn.position = FarmMap.center_of(cells)
	barn_cells = cells
	_plots.add_child(barn)


## Small things often come in rows, so the next one is offered right away,
## running the way a fence does.
func _place_structure(cells: Rect2i) -> void:
	_add_structure(placing, cells, _is_flipped)
	inventory.use(placing)
	var spot := WORK_SPOT if cells.size == Vector2i.ONE else BUILDING_SPOT
	_farmer.work_at(FarmMap.center_of(cells) + spot, &"celebrate")
	_save_soon()
	var next := cells.position + (Vector2i.RIGHT if _is_flipped else Vector2i.DOWN)
	if not _is_free(Rect2i(next, Vector2i.ONE)):
		next = _find_spot(Vector2i.ONE)
	var left := inventory.amount(placing)
	if left == 0 or next == Ground.NO_CELL or cells.size != Vector2i.ONE:
		_stop()
		_hint.text = "%s placed!" % Structure.title(placing)
		if left == 0:
			_hint.text += " Buy more in the Store."
		return
	_placed_in_a_row += 1
	_move_preview(next)


func _add_structure(id: StringName, cells: Rect2i, is_flipped: bool) -> void:
	var structure := Structure.new(id, cells, is_flipped)
	_plots.add_child(structure)
	for col in range(cells.position.x, cells.end.x):
		for row in range(cells.position.y, cells.end.y):
			structures[Vector2i(col, row)] = structure


func _place_plot(cell: Vector2i) -> void:
	_add_plot(cell).wobble()
	_send_farmer(cell, &"idle")
	_stop()
	_hint.text = "New plot! Tap it to plow."
	_save_soon()


func _add_plot(cell: Vector2i) -> Plot:
	var plot := Plot.new()
	plot.name = "Plot_%d_%d" % [cell.x, cell.y]
	plot.position = FarmMap.to_world(cell)
	_plots.add_child(plot)
	plots[cell] = plot
	return plot


func _start_removing() -> void:
	mode = Mode.REMOVE
	_ask("")
	_hint.text = "Tap what you want to remove."


func _choose_removal(cell: Vector2i) -> void:
	if plots.has(cell):
		var crop: String = CROPS.get(plots[cell].crop_id, "")
		_marker.mark(Rect2i(cell, Vector2i.ONE), Marker.BLOCKED)
		_hint.text = "Remove this plot?" if crop.is_empty() else "Remove this plot and its %s?" % crop.to_lower()
	elif barn_cells.has_point(cell):
		_marker.mark(barn_cells, Marker.BLOCKED)
		var stored := barn.stored()
		_hint.text = "Remove the barn?" if stored == 0 else "Remove the barn and the %d crops in it?" % stored
	elif structures.has(cell):
		_marker.mark(structures[cell].cells, Marker.BLOCKED)
		_hint.text = "Remove the %s?" % Structure.title(structures[cell].id).to_lower()
	else:
		_marker.clear()
		_start_removing()
		return
	_ask("Remove", HudStyle.STOP)


func _remove(cell: Vector2i) -> void:
	if plots.has(cell):
		plots[cell].queue_free()
		plots.erase(cell)
		_hint.text = "Plot removed."
	elif structures.has(cell):
		var structure := structures[cell]
		for covered: Vector2i in structures.keys():
			if structures[covered] == structure:
				structures.erase(covered)
		structure.queue_free()
		inventory.add(structure.id)
		_hint.text = "%s removed. It's back in Building." % Structure.title(structure.id)
	else:
		barn.queue_free()
		barn = null
		barn_cells = Rect2i()
		_hint.text = "Barn removed."
	_stop()
	_save_soon()


func _work(cell: Vector2i) -> void:
	var plot := plots[cell]
	var before := plot.state
	var crop_id := plot.crop_id
	var crop_name: String = CROPS.get(crop_id, "")
	if before == Plot.State.READY and not _store_crop(plot.crop_id):
		plot.wobble()
		return
	if before == Plot.State.PLOWED:
		plot.grow_seconds = GROW_SECONDS[_seeds.selected]
	plot.tap(_seeds.selected)
	match before:
		Plot.State.EMPTY:
			_send_farmer(cell, &"plant")
			_hint.text = "Plowed! Tap again to plant."
		Plot.State.PLOWED:
			_send_farmer(cell, &"plant")
			_hint.text = "%s planted!" % CROPS[plot.crop_id]
			_use_seed(plot.crop_id)
			crops_planted += 1
		Plot.State.PLANTED, Plot.State.GROWING:
			_hint.text = "%s will be ready in %d seconds." % [crop_name, plot.seconds_left()]
		Plot.State.READY:
			_send_farmer(cell, &"celebrate")
			var earned := Experience.CROPS[crop_id]
			if experience.earn(earned):
				_hint.text = "You reached level %d!" % experience.level
			else:
				_hint.text = "%s stored! +%d XP. Barn: %d / %d" % [crop_name, earned, barn.stored(), barn.capacity()]
	_save_soon()


## Goes back to the free seed after the last one of another kind.
func _use_seed(crop_id: StringName) -> void:
	inventory.use_seed(crop_id)
	if not inventory.has_seed(crop_id):
		_seeds.select(Prices.FREE_SEED)
		_icons.show_seed(Prices.FREE_SEED)
		_hint.text = "Last %s seed planted. %s seeds are next." % [
			CROPS[crop_id].to_lower(), CROPS[Prices.FREE_SEED]]


## Puts a ripe crop in the barn, or tells the player why it has to wait.
func _store_crop(crop_id: StringName) -> bool:
	if barn == null:
		_hint.text = "Build a barn to store your harvest."
		return false
	if not barn.store(crop_id):
		_hint.text = "Your barn is full. Tap it to sell."
		return false
	return true


func _send_farmer(cell: Vector2i, pose: StringName) -> void:
	_farmer.work_at(FarmMap.to_world(cell) + WORK_SPOT, pose)


func _expand() -> void:
	if farm_size == max_size or not inventory.spend(_land_price()):
		return
	farm_size += 1
	_show_farm()
	_show_inventory()
	_menu.close()
	_save_soon()
	_hint.text = "Your farm grew to %d x %d!" % [farm_size, farm_size]
	_center_view()


func _center_view() -> void:
	if _camera_tween:
		_camera_tween.kill()
	_camera_tween = create_tween()
	_camera_tween.tween_property(_camera, "position", _farm_center(), 0.8) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

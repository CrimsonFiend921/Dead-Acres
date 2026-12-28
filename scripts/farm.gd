extends Node2D
## The farm: open grass where the player places plots, buildings and
## decorations, works the plots by tapping or swiping, and stores what they
## harvest. Everything standing on the farm was put there by the player.
## Dragging looks around, unless it starts on a plot with work to do.
## The farm saves itself after every change.

enum Mode { WORK, PLACE, MOVE, DIG, REMOVE }

const CROPS: Dictionary[StringName, String] = {
	&"carrot": "Carrot",
	&"pumpkin": "Pumpkin",
	&"corn": "Corn",
	&"tomato": "Tomato",
	&"potato": "Potato",
	&"sunflower": "Sunflower",
}
## Quick crops for playing now, slow ones for coming back later.
const GROW_SECONDS: Dictionary[StringName, float] = {
	&"carrot": 30.0,
	&"sunflower": 2 * 60.0,
	&"corn": 5 * 60.0,
	&"tomato": 15 * 60.0,
	&"potato": 45 * 60.0,
	&"pumpkin": 2 * 60 * 60.0,
}
## No crop took longer than this in saves that don't say how long theirs take.
const OLD_GROW_SECONDS := 75.0

const START_SIZE := 5
## Every expansion the player buys adds one column and one row.
static var max_size := START_SIZE + Prices.LAND.size()

## Changes made within this many seconds are saved together.
const SAVE_DELAY := 0.5

## How far a finger may slide, in pixels, and still count as a tap.
const TAP_SLOP := 24.0
## A swipe is checked for plots this often along its way, in pixels, so a quick
## finger skips none.
const SWIPE_STEP := 16.0
## The plot states a swipe can work on.
const SWIPEABLE: Array[Plot.State] = [Plot.State.EMPTY, Plot.State.PLOWED, Plot.State.READY]
const MIN_ZOOM := 0.45
const MAX_ZOOM := 1.5
## How much one notch of a mouse wheel zooms, for playing on a computer.
const WHEEL_ZOOM := 1.1
const INTRO_SCENE := "res://scenes/intro.tscn"
## Shifts the view so the farm is centered between the top and bottom icons.
const VIEW_OFFSET := Vector2(0, 40)
const CORNER_BUTTON_SIZE := 88.0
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
## While the player swipes over plots: the job, which is the state of the first
## plot, the chosen seed, how many plots are done, and the player's level before.
var _is_swiping := false
var _swipe_state := Plot.State.EMPTY
var _swipe_seed: StringName = &""
var _swipe_count := 0
var _swipe_xp := 0
var _swipe_level := 1
## The plot, barn or structure being moved. It follows the marker, and its old
## cells and direction are kept in case the player cancels.
var _moving: Node2D
var _moving_from := Rect2i()
var _moving_was_flipped := false
var _camera_tween: Tween
## Where each finger is, while two of them zoom and move the view.
var _fingers: Dictionary[int, Vector2] = {}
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
@onready var _corner: HBoxContainer = $HUD/Corner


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
	_tools.move_pressed.connect(_start_moving)
	_tools.dig_pressed.connect(_start_digging)
	_tools.remove_pressed.connect(_start_removing)
	_actions.confirmed.connect(_confirm)
	_actions.cancelled.connect(_cancel)
	_actions.flipped.connect(_flip)
	_add_corner_button(preload("res://assets/sprites/menus/icon_home.png"), _go_home)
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


func _add_corner_button(picture: Texture2D, action: Callable) -> void:
	var button := HudStyle.icon_button(picture, CORNER_BUTTON_SIZE)
	button.pressed.connect(action)
	_corner.add_child(button)


## Back to the intro screen. Leaving the farm saves it.
func _go_home() -> void:
	get_tree().change_scene_to_file(INTRO_SCENE)


## Opens the menu behind an icon, or closes it if it is already open.
func _toggle_menu(menu: StringName) -> void:
	if _menu.current == menu:
		_menu.close()
		return
	_show_inventory()
	_tools.refresh(barn != null or not plots.is_empty() or not structures.is_empty(),
		plots.values().any(func(plot: Plot) -> bool: return plot.is_growing()))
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
			"grow_seconds": plot.grow_seconds,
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
			plot.grow_seconds = saved.get("grow_seconds", minf(GROW_SECONDS[crop_id], OLD_GROW_SECONDS))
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
	if event is InputEventScreenTouch:
		_touch(event)
		return
	if event is InputEventScreenDrag:
		_pinch(event)
		return
	if event is InputEventMouseMotion and _is_pressing:
		if _fingers.size() < 2:
			_drag(event)
		return
	var click := event as InputEventMouseButton
	if click == null:
		return
	if click.pressed and click.button_index == MOUSE_BUTTON_WHEEL_UP:
		_zoom_at(click.position, WHEEL_ZOOM)
	elif click.pressed and click.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_zoom_at(click.position, 1.0 / WHEEL_ZOOM)
	if click.button_index != MOUSE_BUTTON_LEFT:
		return
	if click.pressed:
		_is_pressing = true
		_is_dragging = false
		_press_position = click.position
		var cell := _cell_at(click.position)
		_grab = Ground.NO_CELL
		if mode in [Mode.PLACE, Mode.MOVE] and _marker.cells.has_point(cell):
			_grab = cell - _marker.cells.position
		_is_swiping = false
		var is_working := mode == Mode.WORK and _menu.current.is_empty()
		_ground.highlighted = cell if is_working and _is_on_farm(cell) else Ground.NO_CELL
		if is_working and plots.has(cell):
			plots[cell].pressed = true
			if plots[cell].state in SWIPEABLE:
				_is_swiping = true
				_swipe_state = plots[cell].state
				_swipe_seed = _seeds.selected
				_swipe_count = 0
				_swipe_xp = 0
				_swipe_level = experience.level
	elif _is_pressing:
		_is_pressing = false
		_release_highlight()
		if _is_dragging:
			return
		if not _menu.current.is_empty():
			_menu.close()
		else:
			_tap(_cell_at(_press_position))


func _touch(touch: InputEventScreenTouch) -> void:
	if not touch.pressed:
		_fingers.erase(touch.index)
		return
	_fingers[touch.index] = touch.position
	if _fingers.size() < 2:
		return
	# A second finger always looks around, even on a field full of work.
	_is_swiping = false
	_grab = Ground.NO_CELL
	# So lifting the first finger isn't taken for a tap.
	_is_dragging = true
	_release_highlight()
	if _camera_tween:
		_camera_tween.kill()


## Two fingers zoom by spreading or closing, and move the view along.
func _pinch(drag: InputEventScreenDrag) -> void:
	if not _fingers.has(drag.index):
		return
	var before := _fingers.values()
	_fingers[drag.index] = drag.position
	if before.size() != 2:
		return
	var after := _fingers.values()
	var middle: Vector2 = (after[0] + after[1]) / 2.0
	var moved: Vector2 = middle - (before[0] + before[1]) / 2.0
	_camera.position -= moved / _camera.zoom
	var spread: float = before[0].distance_to(before[1])
	if spread > 1.0:
		_zoom_at(middle, after[0].distance_to(after[1]) / spread)
	_keep_in_view()


## Zooms while the spot at `screen_point` stays where it is.
func _zoom_at(screen_point: Vector2, factor: float) -> void:
	var from_center := screen_point - get_viewport_rect().size / 2.0
	var before := _camera.zoom.x
	var after := clampf(before * factor, MIN_ZOOM, MAX_ZOOM)
	_camera.zoom = Vector2.ONE * after
	_camera.position += from_center / before - from_center / after
	_keep_in_view()


func _keep_in_view() -> void:
	var center := _farm_center()
	var reach := FarmMap.TILE * farm_size / 2.0
	_camera.position = _camera.position.clamp(center - reach, center + reach)


func _drag(motion: InputEventMouseMotion) -> void:
	if not _is_dragging:
		if motion.position.distance_to(_press_position) < TAP_SLOP:
			return
		_is_dragging = true
		_release_highlight()
		if _camera_tween:
			_camera_tween.kill()
		if _is_swiping:
			_swipe(_press_position, motion.position)
			return
		var pressed_cell := _cell_at(_press_position)
		if mode == Mode.MOVE and _moving == null and _cells_at(pressed_cell).has_area():
			_pick_up(pressed_cell)
			_grab = pressed_cell - _marker.cells.position
	if _is_swiping:
		_swipe(motion.position - motion.relative, motion.position)
		return
	if _grab != Ground.NO_CELL:
		_move_preview(_cell_at(motion.position) - _grab)
		return
	_camera.position -= motion.relative / _camera.zoom
	_keep_in_view()


## Does the swipe's job on every plot between two points on the screen. Plots
## in another state are left alone, so one swipe never plows and plants at once.
func _swipe(from: Vector2, to: Vector2) -> void:
	var steps := maxi(1, ceili(from.distance_to(to) / SWIPE_STEP))
	for step in steps + 1:
		var cell := _cell_at(from.lerp(to, float(step) / steps))
		if not plots.has(cell) or plots[cell].state != _swipe_state:
			continue
		# The chosen seed ran out. Planting another kind is up to the player.
		if _swipe_state == Plot.State.PLOWED and _seeds.selected != _swipe_seed:
			return
		var crop_id := plots[cell].crop_id
		if not _work(cell):
			_is_swiping = false
			# Nothing left to do, but the view shouldn't jump either.
			_is_pressing = false
			return
		_swipe_count += 1
		if _swipe_state == Plot.State.READY:
			_swipe_xp += Experience.CROPS[crop_id]
		if _swipe_count > 1:
			_show_swipe()


func _show_swipe() -> void:
	match _swipe_state:
		Plot.State.EMPTY:
			_hint.text = "%d plots plowed! Swipe again to plant." % _swipe_count
		Plot.State.PLOWED when _seeds.selected == _swipe_seed:
			_hint.text = "%s planted in %d plots!" % [CROPS[_swipe_seed], _swipe_count]
		# Reaching a level is the bigger news, so that message stays.
		Plot.State.READY when experience.level == _swipe_level:
			_hint.text = "%d crops stored! +%d XP. Barn: %d / %d" % [
				_swipe_count, _swipe_xp, barn.stored(), barn.capacity()]
		Plot.State.READY:
			_hint.text = "You reached level %d!" % experience.level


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
		Mode.MOVE:
			_tap_moving(cell)
		Mode.DIG:
			_choose_digging(cell)
		Mode.REMOVE:
			_choose_removal(cell)
		Mode.WORK when plots.has(cell):
			_work(cell)
		Mode.WORK when barn_cells.has_point(cell):
			_barn_panel.open(barn)
		Mode.WORK when structures.has(cell):
			_hint.text = "%s. Move or remove it with Tools." % Structure.title(structures[cell].id)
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
func _ask(confirm_text: String, color := HudStyle.GO, enabled := true, can_flip := false,
		is_done := false) -> void:
	_menu.close()
	_icons.hide()
	_actions.show_choice(confirm_text, color, enabled, can_flip,
		"Done" if is_done or mode == Mode.PLACE and _placed_in_a_row > 0 else "Cancel")


func _cancel() -> void:
	if _moving:
		_put_back()
		_hint.text = "Moving cancelled."
	elif mode == Mode.MOVE or mode == Mode.DIG:
		_hint.text = "Your farm looks great!"
	elif mode == Mode.REMOVE:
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
		Mode.MOVE when _moving and _is_free(_marker.cells):
			_put_down()
		Mode.DIG when _marker.cells.has_area():
			_dig_up(_marker.cells.position)
		Mode.REMOVE when _marker.cells.has_area():
			_remove(_marker.cells.position)


## Something being moved doesn't stand in its own way.
func _is_free(cells: Rect2i) -> bool:
	if not Rect2i(0, 0, farm_size, farm_size).encloses(cells):
		return false
	if cells.intersects(barn_cells) and _moving != barn:
		return false
	for col in range(cells.position.x, cells.end.x):
		for row in range(cells.position.y, cells.end.y):
			var cell := Vector2i(col, row)
			var standing: Node2D = plots.get(cell, structures.get(cell))
			if standing and standing != _moving:
				return false
	return true


## The cells of whatever stands on `cell`, or an empty area.
func _cells_at(cell: Vector2i) -> Rect2i:
	if plots.has(cell):
		return Rect2i(cell, Vector2i.ONE)
	if structures.has(cell):
		return structures[cell].cells
	return barn_cells if barn_cells.has_point(cell) else Rect2i()


## Moves the preview, or the thing being moved, to `cell`, kept on the farm.
func _move_preview(cell: Vector2i) -> void:
	if mode == Mode.MOVE:
		_carry_to(cell)
		return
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
	if _moving is Structure:
		_moving.flipped = not _moving.flipped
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
	_cover(structure)


func _cover(structure: Structure) -> void:
	var cells := structure.cells
	for col in range(cells.position.x, cells.end.x):
		for row in range(cells.position.y, cells.end.y):
			structures[Vector2i(col, row)] = structure


func _lift_structure(structure: Structure) -> void:
	for covered: Vector2i in structures.keys():
		if structures[covered] == structure:
			structures.erase(covered)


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


func _start_moving() -> void:
	mode = Mode.MOVE
	_moving = null
	_marker.clear()
	_ask("")
	_hint.text = "Drag something to a new spot."


func _tap_moving(cell: Vector2i) -> void:
	var there := _cells_at(cell)
	if _marker.cells.has_point(cell):
		_confirm()
	elif there.has_area() and (_moving == null or _marker.cells == _moving_from):
		if _moving:
			_put_back()
		_pick_up(cell)
	elif _moving and _is_on_farm(cell):
		_carry_to(cell)


func _pick_up(cell: Vector2i) -> void:
	_moving_from = _cells_at(cell)
	_moving = plots.get(cell, structures.get(cell, barn))
	_moving_was_flipped = _moving is Structure and _moving.flipped
	_carry_to(_moving_from.position)


func _carry_to(cell: Vector2i) -> void:
	var span := _moving_from.size
	var cells := Rect2i(cell.clamp(Vector2i.ZERO, Vector2i.ONE * farm_size - span), span)
	var free := _is_free(cells)
	_moving.position = FarmMap.center_of(cells)
	# Faint, because it lies over the thing itself.
	_marker.mark(cells, Color(Marker.FREE if free else Marker.BLOCKED, 0.3))
	_ask("Move here", HudStyle.GO, free, _moving is Structure)
	if not free:
		_hint.text = "Something is in the way. Try another spot."
	else:
		_hint.text = "Drag the %s where you want it." % _moving_title().to_lower()


func _moving_title() -> String:
	if _moving is Structure:
		return Structure.title(_moving.id)
	return BuildPicker.title(BuildPicker.PLOT if _moving is Plot else BuildPicker.BARN)


## Leaves the thing on its new cells, and lets the player move another.
func _put_down() -> void:
	var cells := _marker.cells
	if _moving is Plot:
		plots.erase(_moving_from.position)
		plots[cells.position] = _moving
	elif _moving is Structure:
		_lift_structure(_moving)
		_moving.cells = cells
		_cover(_moving)
	else:
		barn_cells = cells
	var moved := _moving_title()
	_start_moving()
	_ask("", HudStyle.GO, true, false, true)
	_hint.text = "%s moved! Drag another, or tap Done." % moved
	_save_soon()


func _put_back() -> void:
	_moving.position = FarmMap.center_of(_moving_from)
	if _moving is Structure:
		_moving.flipped = _moving_was_flipped
	_moving = null


func _start_digging() -> void:
	mode = Mode.DIG
	_marker.clear()
	_ask("")
	_hint.text = "Tap a growing crop to dig it up."


func _choose_digging(cell: Vector2i) -> void:
	if not plots.has(cell) or not plots[cell].is_growing():
		_start_digging()
		if plots.has(cell) and plots[cell].state == Plot.State.READY:
			_hint.text = "This one is ripe. Harvest it instead!"
		return
	_marker.mark(Rect2i(cell, Vector2i.ONE), Marker.BLOCKED)
	_ask("Dig up", HudStyle.STOP)
	_hint.text = "Dig up this %s? You get the seed back." % CROPS[plots[cell].crop_id].to_lower()


## Gives the seed back, so a mistake costs only time.
func _dig_up(cell: Vector2i) -> void:
	var plot := plots[cell]
	# It may have ripened while the player was deciding.
	if not plot.is_growing():
		_choose_digging(cell)
		return
	var crop_id := plot.crop_id
	plot.dig_up()
	if crop_id != Prices.FREE_SEED:
		inventory.add(crop_id)
	crops_planted = maxi(0, crops_planted - 1)
	_send_farmer(cell, &"plant")
	_marker.clear()
	_ask("", HudStyle.GO, true, false, true)
	_hint.text = "%s seed saved! Ready to plant again." % CROPS[crop_id]
	_save_soon()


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
		_lift_structure(structure)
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


## Does the next job on a plot. Returns false if a ripe crop couldn't be stored.
func _work(cell: Vector2i) -> bool:
	var plot := plots[cell]
	var before := plot.state
	var crop_id := plot.crop_id
	var crop_name: String = CROPS.get(crop_id, "")
	if before == Plot.State.READY and not _store_crop(plot.crop_id):
		plot.wobble()
		return false
	if before == Plot.State.PLOWED:
		plot.grow_seconds = GROW_SECONDS[_seeds.selected]
	plot.tap(_seeds.selected)
	match before:
		Plot.State.EMPTY:
			_send_farmer(cell, &"plant")
			_hint.text = "Plowed! Tap to plant, or swipe over several."
		Plot.State.PLOWED:
			_send_farmer(cell, &"plant")
			_hint.text = "%s planted!" % CROPS[plot.crop_id]
			_use_seed(plot.crop_id)
			crops_planted += 1
		Plot.State.PLANTED, Plot.State.GROWING:
			_hint.text = "%s ripe in %s. Dig it up with Tools." % [
				crop_name, PlotSign.brief_time(plot.seconds_left())]
		Plot.State.READY:
			_send_farmer(cell, &"celebrate")
			var earned := Experience.CROPS[crop_id]
			if experience.earn(earned):
				_hint.text = "You reached level %d!" % experience.level
			else:
				_hint.text = "%s stored! +%d XP. Barn: %d / %d" % [crop_name, earned, barn.stored(), barn.capacity()]
	_save_soon()
	return true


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

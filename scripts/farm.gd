extends Node2D
## The farm: the player places plots on its grass, works them by tapping, and
## the farm grows as they plant. Drag to look around.
## Growth timers, saving, and gold come in the next milestones.

const CROPS: Dictionary[StringName, String] = {
	&"carrot": "Carrot",
	&"pumpkin": "Pumpkin",
	&"corn": "Corn",
	&"tomato": "Tomato",
	&"potato": "Potato",
	&"sunflower": "Sunflower",
}

const START_SIZE := 4
## Crops planted in total before each expansion. Every expansion adds one
## column and one row, so the last size is START_SIZE + EXPANSIONS.size().
const EXPANSIONS: Array[int] = [10, 22, 33, 45]

## How far a finger may slide, in pixels, and still count as a tap.
const TAP_SLOP := 24.0
## Shifts the view so the farm is centered above the seed cards.
const VIEW_OFFSET := Vector2(0, 150)
## Where the farmer stands to work a cell, from its center.
const WORK_SPOT := Vector2(-112, 14)

var farm_size := START_SIZE
var crops_planted := 0
var plots: Dictionary[Vector2i, Plot] = {}

var _press_position := Vector2.ZERO
var _is_pressing := false
var _is_dragging := false
var _camera_tween: Tween

@onready var _ground: Ground = $Ground
@onready var _scenery: Scenery = $World/Scenery
@onready var _plots: Node2D = $World/Plots
@onready var _farmer: Farmer = $World/Farmer
@onready var _camera: Camera2D = $Camera
@onready var _progress: Label = $HUD/Progress
@onready var _hint: Label = $HUD/Hint
@onready var _seeds: SeedPicker = $HUD/Seeds


func _ready() -> void:
	_seeds.setup(CROPS)
	_seeds.seed_selected.connect(func(id: StringName) -> void:
		_hint.text = "%s seeds ready. Tap a plowed plot!" % CROPS[id])
	_farmer.position = FarmMap.to_world(Vector2(1, 1))
	_camera.position = _farm_center()
	_show_farm()


func _show_farm() -> void:
	_ground.farm_size = farm_size
	_scenery.surround(farm_size)
	_show_progress()


func _show_progress() -> void:
	var step := farm_size - START_SIZE
	if step >= EXPANSIONS.size():
		_progress.text = "Your farm is as big as it gets!"
	else:
		_progress.text = "Bigger farm: %d / %d crops planted" % [crops_planted, EXPANSIONS[step]]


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
		_ground.highlighted = cell if _is_on_farm(cell) else Ground.NO_CELL
		if plots.has(cell):
			plots[cell].pressed = true
	elif _is_pressing:
		_is_pressing = false
		_release_highlight()
		if not _is_dragging:
			_tap(_cell_at(_press_position))


func _drag(motion: InputEventMouseMotion) -> void:
	if not _is_dragging:
		if motion.position.distance_to(_press_position) < TAP_SLOP:
			return
		_is_dragging = true
		_release_highlight()
		if _camera_tween:
			_camera_tween.kill()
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
	if plots.has(cell):
		_work(cell)
	elif _is_on_farm(cell):
		_place_plot(cell)
	elif cell.x >= 0 and cell.y >= 0 and farm_size < START_SIZE + EXPANSIONS.size():
		_hint.text = "Plant more crops to clear this land."


func _place_plot(cell: Vector2i) -> void:
	var plot := Plot.new()
	plot.name = "Plot_%d_%d" % [cell.x, cell.y]
	plot.position = FarmMap.to_world(cell)
	_plots.add_child(plot)
	plots[cell] = plot
	plot.wobble()
	_send_farmer(cell, &"idle")
	_hint.text = "New plot! Tap it to plow."


func _work(cell: Vector2i) -> void:
	var plot := plots[cell]
	var before := plot.state
	var crop_name: String = CROPS.get(plot.crop_id, "")
	plot.tap(_seeds.selected)
	match before:
		Plot.State.EMPTY:
			_send_farmer(cell, &"plant")
			_hint.text = "Plowed! Tap again to plant."
		Plot.State.PLOWED:
			_send_farmer(cell, &"plant")
			_hint.text = "%s planted!" % CROPS[plot.crop_id]
			_count_planted_crop()
		Plot.State.PLANTED, Plot.State.GROWING:
			_hint.text = "%s is still growing." % crop_name
		Plot.State.READY:
			_send_farmer(cell, &"celebrate")
			_hint.text = "%s harvested!" % crop_name


func _send_farmer(cell: Vector2i, pose: StringName) -> void:
	_farmer.work_at(FarmMap.to_world(cell) + WORK_SPOT, pose)


func _count_planted_crop() -> void:
	crops_planted += 1
	var step := farm_size - START_SIZE
	if step < EXPANSIONS.size() and crops_planted >= EXPANSIONS[step]:
		_expand()
	else:
		_show_progress()


func _expand() -> void:
	farm_size += 1
	_show_farm()
	_hint.text = "Your farm grew to %d x %d!" % [farm_size, farm_size]
	if _camera_tween:
		_camera_tween.kill()
	_camera_tween = create_tween()
	_camera_tween.tween_property(_camera, "position", _farm_center(), 0.8) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

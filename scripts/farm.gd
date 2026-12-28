extends Node2D
## The farm: scenery, the isometric plot grid, and tap handling.
## Growth timers, saving, and gold come in the next milestones.

const PLOT_COLS := 4
const PLOT_ROWS := 3
const HORIZON := 0.27  # Fraction of the screen height.
const GRID_CENTER := 0.52
## Where the farmer stands, from the center of the grid.
const FARMER_SPOT := Vector2(-330, 330)

const CROPS: Dictionary[StringName, String] = {
	&"carrot": "Carrot",
	&"pumpkin": "Pumpkin",
	&"corn": "Corn",
	&"tomato": "Tomato",
	&"potato": "Potato",
	&"sunflower": "Sunflower",
}

const SKY := Color("8fdcf5")
const CLOUD := Color("f4fdff")
const HILL := Color("8ed15a")
const GRASS := Color("74c044")
const GRASS_DARK := Color("60ab38")

const PROP_SCALE := 1.9
## Props behind the field, back to front. Each is a sprite, how far across the
## screen it stands (0 to 1), and how far below the horizon.
const PROPS: Array[Array] = [
	[preload("res://assets/sprites/decorations/oak_tree.png"), 0.46, 24.0],
	[preload("res://assets/sprites/decorations/dead_spooky_tree.png"), 0.12, 44.0],
	[preload("res://assets/sprites/buildings/silo.png"), 0.64, 40.0],
	[preload("res://assets/sprites/buildings/barn.png"), 0.83, 84.0],
	[preload("res://assets/sprites/decorations/hay_bale.png"), 0.58, 104.0],
	[preload("res://assets/sprites/buildings/scarecrow.png"), 0.29, 110.0],
]

var plots: Array[Plot] = []
var _pressed_plot: Plot

@onready var _grid: Node2D = $Grid
@onready var _farmer: Farmer = $Farmer
@onready var _hint: Label = $HUD/Hint
@onready var _seeds: SeedPicker = $HUD/Seeds


func _ready() -> void:
	_build_grid()
	_seeds.setup(CROPS)
	_seeds.seed_selected.connect(func(id: StringName) -> void:
		_hint.text = "%s seeds ready. Tap a plowed plot!" % CROPS[id])
	get_viewport().size_changed.connect(_layout)
	_layout()


func _build_grid() -> void:
	# Row by row is also back to front, so nearer plots draw on top.
	var half := Plot.TILE / 2.0
	var middle := Vector2(PLOT_COLS - PLOT_ROWS, PLOT_COLS + PLOT_ROWS - 2) / 2.0
	for row in PLOT_ROWS:
		for col in PLOT_COLS:
			var plot := Plot.new()
			plot.name = "Plot_%d_%d" % [col, row]
			plot.position = (Vector2(col - row, col + row) - middle) * half
			_grid.add_child(plot)
			plots.append(plot)


func _layout() -> void:
	var screen := get_viewport_rect().size
	_grid.position = Vector2(screen.x / 2.0, screen.y * GRID_CENTER)
	_farmer.position = _grid.position + FARMER_SPOT
	queue_redraw()


## Touches arrive here as mouse events (Godot emulates them by default).
## A tap counts when press and release land on the same plot.
func _unhandled_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	var plot := _plot_at(click.position)
	if click.pressed:
		_pressed_plot = plot
		if plot:
			plot.pressed = true
	elif _pressed_plot:
		_pressed_plot.pressed = false
		if plot == _pressed_plot:
			_tap(plot)
		_pressed_plot = null


func _plot_at(screen_point: Vector2) -> Plot:
	var point := _grid.to_local(screen_point)
	for plot in plots:
		if plot.contains(point):
			return plot
	return null


func _tap(plot: Plot) -> void:
	var before := plot.state
	var crop_name: String = CROPS.get(plot.crop_id, "")
	plot.tap(_seeds.selected)
	match before:
		Plot.State.EMPTY:
			_farmer.pose(&"plant")
			_hint.text = "Plowed! Tap again to plant."
		Plot.State.PLOWED:
			_farmer.pose(&"plant")
			_hint.text = "%s planted!" % CROPS[plot.crop_id]
		Plot.State.PLANTED, Plot.State.GROWING:
			_hint.text = "%s is still growing." % crop_name
		Plot.State.READY:
			_farmer.pose(&"celebrate")
			_hint.text = "%s harvested!" % crop_name


## Placeholder sky, hills, and grass until the painted backgrounds arrive.
func _draw() -> void:
	var screen := get_viewport_rect().size
	var horizon := screen.y * HORIZON
	draw_rect(Rect2(Vector2.ZERO, screen), SKY)
	_draw_cloud(Vector2(screen.x * 0.16, horizon * 0.62), 1.0)
	_draw_cloud(Vector2(screen.x * 0.6, horizon * 0.55), 0.7)
	draw_ellipse(Vector2(screen.x * 0.2, horizon + 60), screen.x * 0.5, 150, HILL)
	draw_ellipse(Vector2(screen.x * 0.85, horizon + 70), screen.x * 0.5, 190, HILL)
	draw_rect(Rect2(0, horizon, screen.x, screen.y - horizon), GRASS)
	_draw_tufts(screen, horizon)
	for prop in PROPS:
		var sprite: Texture2D = prop[0]
		var drawn := sprite.get_size() * PROP_SCALE
		var base := Vector2(screen.x * prop[1], horizon + prop[2])
		draw_texture_rect(sprite, Rect2(base - Vector2(drawn.x / 2.0, drawn.y), drawn), false)


func _draw_cloud(center: Vector2, s: float) -> void:
	for puff: Vector3 in [Vector3(-60, 10, 38), Vector3(0, -8, 54), Vector3(62, 8, 42)]:
		draw_circle(center + Vector2(puff.x, puff.y) * s, puff.z * s, CLOUD, true, -1.0, true)


func _draw_tufts(screen: Vector2, horizon: float) -> void:
	# Fixed seed so the grass stays put across redraws.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 46:
		var spot := Vector2(rng.randf() * screen.x, rng.randf_range(horizon + 60, screen.y))
		for tip: Vector2 in [Vector2(-12, -16), Vector2(12, -16), Vector2(0, -24)]:
			draw_line(spot, spot + tip, GRASS_DARK, 6.0, true)

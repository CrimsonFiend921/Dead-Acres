extends Node2D
## The farm: scenery, the isometric plot grid, and tap handling.
## Growth timers, saving, and gold come in the next milestones.

const PLOT_COLS := 4
const PLOT_ROWS := 3
const HORIZON := 0.27  # Fraction of the screen height.
const GRID_CENTER := 0.535

const CROPS: Dictionary[StringName, String] = {
	&"carrot": "Carrot",
	&"pumpkin": "Pumpkin",
	&"corn": "Corn",
}

const SKY := Color("8fdcf5")
const CLOUD := Color("f4fdff")
const HILL := Color("8ed15a")
const GRASS := Color("74c044")
const GRASS_DARK := Color("60ab38")
const WOOD := Color("d9a05b")
const BARN := Color("e2503f")
const BARN_ROOF := Color("8f3a3a")
const STONE := Color("b9c3cc")

var plots: Array[Plot] = []
var _pressed_plot: Plot

@onready var _grid: Node2D = $Grid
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
			_hint.text = "Plowed! Tap again to plant."
		Plot.State.PLOWED:
			_hint.text = "%s planted!" % CROPS[plot.crop_id]
		Plot.State.PLANTED, Plot.State.GROWING:
			_hint.text = "%s is still growing." % crop_name
		Plot.State.READY:
			_hint.text = "%s harvested!" % crop_name
		Plot.State.WITHERED:
			_hint.text = "Cleared the withered crop."


func _draw() -> void:
	var screen := get_viewport_rect().size
	var horizon := screen.y * HORIZON
	draw_rect(Rect2(Vector2.ZERO, screen), SKY)
	_draw_cloud(Vector2(screen.x * 0.16, horizon * 0.66), 1.0)
	_draw_cloud(Vector2(screen.x * 0.6, horizon * 0.58), 0.7)
	FarmArt.oval(self, Vector2(screen.x * 0.2, horizon + 60), Vector2(screen.x * 0.5, 150), HILL, false)
	FarmArt.oval(self, Vector2(screen.x * 0.85, horizon + 70), Vector2(screen.x * 0.5, 190), HILL, false)
	draw_rect(Rect2(0, horizon, screen.x, screen.y - horizon), GRASS)
	_draw_tufts(screen, horizon)
	_draw_fence(horizon + 14, screen.x)
	_draw_barn(Vector2(screen.x - 210, horizon + 60))
	_draw_gravestone(Vector2(110, horizon + 130), 1.0)
	_draw_gravestone(Vector2(235, horizon + 90), 0.8)


func _draw_cloud(center: Vector2, s: float) -> void:
	for puff: Vector3 in [Vector3(-60, 10, 38), Vector3(0, -8, 54), Vector3(62, 8, 42)]:
		draw_circle(center + Vector2(puff.x, puff.y) * s, puff.z * s, CLOUD, true, -1.0, true)


func _draw_fence(y: float, width: float) -> void:
	for rail: float in [-44.0, -14.0]:
		FarmArt.limb(self, Vector2(-20, y + rail), Vector2(width + 20, y + rail), 12.0, WOOD)
	var posts := int(width / 120.0) + 1
	for i in posts + 1:
		var x := i * width / posts
		FarmArt.limb(self, Vector2(x, y - 66), Vector2(x, y + 8), 22.0, WOOD)


## `base` is the middle of the barn's bottom edge.
func _draw_barn(base: Vector2) -> void:
	var wall := PackedVector2Array([
		Vector2(-120, 0), Vector2(-120, -140), Vector2(-75, -215), Vector2(0, -255),
		Vector2(75, -215), Vector2(120, -140), Vector2(120, 0),
	])
	var placed := PackedVector2Array()
	for point in wall:
		placed.append(base + point)
	FarmArt.shape(self, placed, BARN)
	FarmArt.limb(self, placed[0], placed[6], 6.0, FarmArt.OUTLINE, false)
	FarmArt.limb(self, placed[0], placed[1], 6.0, FarmArt.OUTLINE, false)
	FarmArt.limb(self, placed[6], placed[5], 6.0, FarmArt.OUTLINE, false)
	# Roof: outline pass first so the joints stay clean.
	for outlined: bool in [true, false]:
		for i in range(1, 5):
			FarmArt.limb(self, placed[i], placed[i + 1], 34.0 if outlined else 24.0,
				FarmArt.OUTLINE if outlined else BARN_ROOF, false)
	var door := Rect2(base + Vector2(-52, -104), Vector2(104, 104))
	draw_rect(door, BARN_ROOF)
	for line: Array in [
		[door.position, door.end],
		[Vector2(door.end.x, door.position.y), Vector2(door.position.x, door.end.y)],
	]:
		draw_line(line[0], line[1], CLOUD, 9.0, true)
	draw_rect(door, CLOUD, false, 9.0)
	FarmArt.oval(self, base + Vector2(0, -160), Vector2(24, 24), Color("ffe07a"))


func _draw_gravestone(base: Vector2, s: float) -> void:
	FarmArt.limb(self, base + Vector2(0, -62) * s, base + Vector2(0, -20) * s, 64.0 * s, STONE)
	FarmArt.limb(self, base + Vector2(0, -76) * s, base + Vector2(0, -36) * s, 8.0 * s, FarmArt.OUTLINE, false)
	FarmArt.limb(self, base + Vector2(-14, -62) * s, base + Vector2(14, -62) * s, 8.0 * s, FarmArt.OUTLINE, false)
	FarmArt.oval(self, base + Vector2(0, 8) * s, Vector2(56, 18) * s, GRASS_DARK, false)


func _draw_tufts(screen: Vector2, horizon: float) -> void:
	# Fixed seed so the grass stays put across redraws.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 46:
		var spot := Vector2(rng.randf() * screen.x, rng.randf_range(horizon + 60, screen.y))
		for tip: Vector2 in [Vector2(-12, -16), Vector2(12, -16), Vector2(0, -24)]:
			draw_line(spot, spot + tip, GRASS_DARK, 6.0, true)

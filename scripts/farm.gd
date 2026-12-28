extends Node2D
## Dead Acres placeholder farm scene.
## Draws a grass field with a grid of empty dirt plots and a title.
## Tappable plots, planting, and growth come in the next milestones.

const PLOT_COLS := 4
const PLOT_ROWS := 3
const PLOT_SIZE := Vector2(220, 160)
const PLOT_GAP := 24

const GRASS_COLOR := Color(0.35, 0.62, 0.25)
const DIRT_COLOR := Color(0.45, 0.30, 0.16)
const DIRT_EDGE_COLOR := Color(0.32, 0.20, 0.10)


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	var vp := get_viewport_rect().size
	# Grass background.
	draw_rect(Rect2(Vector2.ZERO, vp), GRASS_COLOR)
	# Dirt plot grid, centered below the title labels.
	var grid_w := PLOT_COLS * PLOT_SIZE.x + (PLOT_COLS - 1) * PLOT_GAP
	var origin := Vector2((vp.x - grid_w) / 2.0, 560.0)
	for row in PLOT_ROWS:
		for col in PLOT_COLS:
			var pos := origin + Vector2(
				col * (PLOT_SIZE.x + PLOT_GAP),
				row * (PLOT_SIZE.y + PLOT_GAP)
			)
			draw_rect(Rect2(pos, PLOT_SIZE), DIRT_COLOR)
			draw_rect(Rect2(pos, PLOT_SIZE), DIRT_EDGE_COLOR, false, 6.0)

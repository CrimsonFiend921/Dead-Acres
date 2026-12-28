class_name Pointer
extends Control
## A bouncing arrow that points down at what the player should tap next. A
## stand-in drawn by code.

const COLOR := Color("ffd23f")
const SHAPE: Array[Vector2] = [Vector2(0, 0), Vector2(-46, -52), Vector2(-20, -52), Vector2(-20, -104),
	Vector2(20, -104), Vector2(20, -52), Vector2(46, -52)]
const BOUNCE := 22.0
const BOUNCES_PER_SECOND := 1.4


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


## Points at a spot on the screen, or hides for Vector2.INF.
func point_at(spot: Vector2) -> void:
	visible = spot.is_finite()
	if visible:
		position = spot


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var beat := absf(sin(Time.get_ticks_msec() / 1000.0 * PI * BOUNCES_PER_SECOND))
	var corners := PackedVector2Array(SHAPE)
	for index in corners.size():
		corners[index].y -= 8.0 + beat * BOUNCE
	draw_colored_polygon(corners, COLOR)
	corners.append(corners[0])
	draw_polyline(corners, HudStyle.TEXT, 9.0, true)
	draw_circle(corners[0], 4.5, HudStyle.TEXT)

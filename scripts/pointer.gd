class_name Pointer
extends Control
## A bouncing zombie hand that points down at what the player should tap next.

const HAND := preload("res://assets/icons/tutorial_hand.png")
const HAND_SIZE := Vector2(89, 200)
## Where the fingertip is in the picture, at the size above.
const FINGERTIP := Vector2(57, 200)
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
	draw_texture_rect(HAND, Rect2(-FINGERTIP - Vector2(0, 8.0 + beat * BOUNCE), HAND_SIZE), false)

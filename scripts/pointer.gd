class_name Pointer
extends Control
## A bouncing zombie hand that points at what the player should tap next. It
## comes from above, or from another side if it would cover something there.

const HAND := preload("res://assets/icons/tutorial_hand.png")
const HAND_SIZE := Vector2(89, 200)
## Where the fingertip is in the picture, at the size above.
const FINGERTIP := Vector2(57, 200)
const BOUNCE := 22.0
const BOUNCES_PER_SECOND := 1.4
const GAP := 8.0
## From above, from the right, from the left, and from below.
const TURNS: Array[float] = [0.0, PI / 2.0, -PI / 2.0, PI]

const NOWHERE := Rect2(Vector2.INF, Vector2.ZERO)

## Returns the parts of the screen the hand should stay off, as Rect2.
var keep_clear := Callable()
## What the player should tap.
var target := Rect2()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


## Points at a spot or a Rect2 on the screen, or hides for
## Vector2.INF or NOWHERE.
func point_at(goal: Variant) -> void:
	target = goal if goal is Rect2 else Rect2(goal, Vector2.ZERO)
	visible = target.position.is_finite()
	if not visible:
		return
	var taken: Array = keep_clear.call() if keep_clear.is_valid() else []
	var screen := get_viewport_rect()
	var least := INF
	for turn in TURNS:
		var tip := _tip(turn)
		var hand := Transform2D(turn, tip) * Rect2(-FINGERTIP - Vector2(0, GAP + BOUNCE), HAND_SIZE + Vector2(0, BOUNCE))
		var covered := hand.get_area() - hand.intersection(screen).get_area()
		for part: Rect2 in taken:
			covered += hand.intersection(part).get_area()
		if covered < least - 1.0:
			least = covered
			position = tip
			rotation = turn


## The middle of the side of the target that this turn points at.
func _tip(turn: float) -> Vector2:
	return target.get_center() + Vector2.UP.rotated(turn) * target.size / 2.0


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var beat := absf(sin(Time.get_ticks_msec() / 1000.0 * PI * BOUNCES_PER_SECOND))
	draw_texture_rect(HAND, Rect2(-FINGERTIP - Vector2(0, GAP + beat * BOUNCE), HAND_SIZE), false)

class_name Workshop
extends Structure
## A building that makes one thing at a time and shows how long it still takes.
## What is done floats over it until the player taps it.

const BUBBLE_SIZE := Vector2(110, 110)

## What it is making, or empty.
var making: StringName = &""
var started_at := 0.0
var ready_at := 0.0

## Whether the time is in sight without a tap.
var _shows_time := true
var _bubble_center := Vector2(0, -205)
var _sign := PlotSign.new()
var _was_ready := false


func _ready() -> void:
	add_child(_sign)


func _process(_delta: float) -> void:
	if making.is_empty():
		return
	if is_ready() != _was_ready:
		_was_ready = is_ready()
		queue_redraw()
	if _was_ready or not _shows_time:
		_sign.hide()
	else:
		_sign.show_time(seconds_left(), clampf(
			inverse_lerp(started_at, ready_at, Time.get_unix_time_from_system()), 0.0, 1.0))


## The name of what it is making, for the player.
func product_title() -> String:
	return ""


func product_picture() -> Texture2D:
	return null


func is_empty() -> bool:
	return making.is_empty()


func is_ready() -> bool:
	return not is_empty() and seconds_left() == 0


func seconds_left() -> int:
	return maxi(0, ceili(ready_at - Time.get_unix_time_from_system()))


func finish_now() -> void:
	ready_at = Time.get_unix_time_from_system()
	started_at = minf(started_at, ready_at - 1.0)
	wobble()


## Empties the building and returns what was in it.
func take_out() -> StringName:
	var done := making
	making = &""
	_was_ready = false
	_sign.hide()
	_pop(preload("res://assets/sprites/effects/harvest_sparkle.png"))
	wobble()
	queue_redraw()
	return done


func _start(thing: StringName, seconds: float) -> void:
	making = thing
	started_at = Time.get_unix_time_from_system()
	ready_at = started_at + seconds
	_was_ready = false
	wobble()


## A clock that was set back must not keep something in there for days.
func _go_on(thing: StringName, saved: Dictionary, longest: float) -> void:
	making = thing
	var now := Time.get_unix_time_from_system()
	started_at = minf(saved["started_at"], now)
	ready_at = minf(saved["ready_at"], now + longest)


func _draw() -> void:
	super()
	if not is_ready():
		return
	draw_circle(_bubble_center, BUBBLE_SIZE.x * 0.66, HudStyle.TEXT, true, -1.0, true)
	draw_circle(_bubble_center, BUBBLE_SIZE.x * 0.66 - 6.0, HudStyle.CARD, true, -1.0, true)
	var picture := product_picture()
	var size := picture.get_size() * minf(BUBBLE_SIZE.x / picture.get_width(), BUBBLE_SIZE.y / picture.get_height())
	draw_texture_rect(picture, Rect2(_bubble_center - size / 2.0, size), false)

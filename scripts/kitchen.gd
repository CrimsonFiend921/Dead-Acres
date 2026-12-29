class_name Kitchen
extends Structure
## A kitchen on the farm. It cooks one dish at a time from crops in the barn.

const ID := &"kitchen"
## A windmill grinds the flour, so every dish takes this much of its normal time.
const MILL_TIME := 0.75
const DISH_SIZE := Vector2(110, 110)
const DISH_CENTER := Vector2(0, -205)

## What is cooking, or empty.
var dish: StringName = &""
var started_at := 0.0
var ready_at := 0.0

var _sign := PlotSign.new()
var _was_ready := false


func _init(covered: Rect2i, is_flipped: bool) -> void:
	super(ID, covered, is_flipped)


func _ready() -> void:
	add_child(_sign)


func _process(_delta: float) -> void:
	if dish.is_empty():
		return
	if is_ready() != _was_ready:
		_was_ready = is_ready()
		queue_redraw()
	if _was_ready:
		_sign.hide()
	else:
		_sign.show_time(seconds_left(), clampf(
			inverse_lerp(started_at, ready_at, Time.get_unix_time_from_system()), 0.0, 1.0))


func is_empty() -> bool:
	return dish.is_empty()


func is_ready() -> bool:
	return not is_empty() and seconds_left() == 0


func seconds_left() -> int:
	return maxi(0, ceili(ready_at - Time.get_unix_time_from_system()))


func cook(recipe: StringName, part_of_time := 1.0) -> void:
	dish = recipe
	started_at = Time.get_unix_time_from_system()
	ready_at = started_at + Recipes.ALL[recipe]["seconds"] * part_of_time
	_was_ready = false
	wobble()


func finish_now() -> void:
	ready_at = Time.get_unix_time_from_system()
	started_at = minf(started_at, ready_at - 1.0)
	wobble()


## Empties the kitchen and returns the dish that was in it.
func take_out() -> StringName:
	var done := dish
	dish = &""
	_was_ready = false
	_sign.hide()
	_pop(preload("res://assets/sprites/effects/harvest_sparkle.png"))
	wobble()
	queue_redraw()
	return done


func to_save() -> Dictionary:
	return {"dish": dish, "started_at": started_at, "ready_at": ready_at}


func restore(saved: Dictionary) -> void:
	if not Recipes.ALL.has(saved.get("dish", "")):
		return
	dish = StringName(saved["dish"])
	# A clock that was set back must not keep a dish in the oven for days.
	var now := Time.get_unix_time_from_system()
	started_at = minf(saved["started_at"], now)
	ready_at = minf(saved["ready_at"], now + Recipes.ALL[dish]["seconds"])


## A finished dish floats over the kitchen, so it is clear what is waiting.
func _draw() -> void:
	super()
	if not is_ready():
		return
	draw_circle(DISH_CENTER, DISH_SIZE.x * 0.66, HudStyle.TEXT, true, -1.0, true)
	draw_circle(DISH_CENTER, DISH_SIZE.x * 0.66 - 6.0, HudStyle.CARD, true, -1.0, true)
	draw_texture_rect(Recipes.picture(dish), Rect2(DISH_CENTER - DISH_SIZE / 2.0, DISH_SIZE), false)

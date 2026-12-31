class_name SeasonDial
extends Control
## A round clock with a quarter for each season. Its hand goes around once a year.
## The pictures are Jon's. It is small on the farm, and large in the window about the seasons.

signal season_tapped(season: StringName)

const FACE := preload("res://assets/sprites/hud/season_clock.png")
const FACE_SMALL := preload("res://assets/sprites/hud/season_clock_small.png")
const BONE := preload("res://assets/sprites/hud/season_hand.png")
const SHADE := Color("2b1a0e")
const BRASS := Color("ffd76a")
const LOOK_SECONDS := 20.0
## How far from the middle things are, as parts of the radius.
const BOARDS := 0.79
const EMBLEM := 0.47
const HAND := 0.44
## On the farm the hand is this much larger, to be seen from afar.
const FARM_HAND := 1.45
## The brass button of the hand, from the top of its picture. It turns around it.
const PIVOT := 0.875
## A clock smaller than this uses the small picture.
const SMALL := 200.0

## The season in the window. Its quarter stands out. Empty on the farm.
var chosen: StringName = &"":
	set(value):
		chosen = value
		queue_redraw()

var _look_in := LOOK_SECONDS


func _init(width: float) -> void:
	custom_minimum_size = Vector2(width, width)
	size_flags_horizontal = SIZE_SHRINK_CENTER
	size_flags_vertical = SIZE_SHRINK_CENTER


func _process(delta: float) -> void:
	_look_in -= delta
	if _look_in <= 0.0:
		_look_in = LOOK_SECONDS
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if not click.pressed and Rect2(Vector2.ZERO, size).has_point(click.position):
		season_tapped.emit(season_at(click.position))


## The season whose quarter is at this spot.
func season_at(spot: Vector2) -> StringName:
	var around := fposmod((spot - size / 2.0).angle() + PI / 2.0, TAU)
	return Seasons.ORDER[mini(floori(around / (PI / 2.0)), 3)]


## The middle of a quarter.
func spot_of(season: StringName) -> Vector2:
	return size / 2.0 + _toward(Seasons.ORDER.find(season) + 0.5) * minf(size.x, size.y) / 2.0 * EMBLEM


## Spring begins at the top, and the year goes the way of a clock.
static func _toward(turn: float) -> Vector2:
	return Vector2.UP.rotated(turn * PI / 2.0)


func _draw() -> void:
	var middle := size / 2.0
	var radius := minf(size.x, size.y) / 2.0
	var is_small := size.x < SMALL
	var time := Time.get_unix_time_from_system()
	var bright := Seasons.at(time) if chosen.is_empty() else chosen
	draw_texture_rect(FACE_SMALL if is_small else FACE, Rect2(middle - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false)
	for season in Seasons.ORDER:
		if season != bright:
			_shade(season, middle, radius * BOARDS, 0.2 if is_small else 0.35)
	if not chosen.is_empty():
		var from := (Seasons.ORDER.find(chosen) - 1) * PI / 2.0
		draw_arc(middle, radius * BOARDS, from, from + PI / 2.0, 32, BRASS, radius * 0.035, true)
	_draw_hand(middle, radius * (HAND * FARM_HAND if chosen.is_empty() else HAND), Seasons.turn(time))


func _shade(season: StringName, middle: Vector2, radius: float, depth: float) -> void:
	var points := PackedVector2Array([middle])
	for step in 17:
		points.append(middle + _toward(Seasons.ORDER.find(season) + step / 16.0) * radius)
	draw_colored_polygon(points, Color(SHADE, depth))


func _draw_hand(middle: Vector2, length: float, turn: float) -> void:
	var shown := BONE.get_size() * length / (BONE.get_height() * PIVOT)
	draw_set_transform(middle, turn * PI / 2.0)
	draw_texture_rect(BONE, Rect2(Vector2(-shown.x / 2.0, -length), shown), false)
	draw_set_transform(Vector2.ZERO)

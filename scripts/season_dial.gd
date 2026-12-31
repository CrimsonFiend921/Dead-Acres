class_name SeasonDial
extends Control
## A round clock with a quarter for each season. Its hand goes around once a year.
## It is drawn at any size: small on the farm, large in the window about the seasons.

signal season_tapped(season: StringName)

const COLORS: Dictionary[StringName, Color] = {
	&"spring": Color("f2a3b5"), &"summer": Color("ffd257"), &"autumn": Color("e8822a"), &"winter": Color("a9d8ee"),
}
const LINE := Color("2b1a0e")
const WOOD := Color("966e46")
const WOOD_LIGHT := Color("bd9160")
const BRASS := Color("ffd76a")
const PETAL := preload("res://assets/sprites/drift/petal_pink.png")
const LEAF := preload("res://assets/sprites/drift/leaf_maple.png")
const LOOK_SECONDS := 20.0
## How far from the middle things are, as parts of the radius.
const FACE := 0.86
const EMBLEM := 0.56
const HAND := 0.4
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
	var line := maxf(radius * 0.035, 3.0)
	var time := Time.get_unix_time_from_system()
	var bright := Seasons.at(time) if chosen.is_empty() else chosen
	draw_circle(middle, radius, LINE, true, -1.0, true)
	draw_circle(middle, radius - line, WOOD, true, -1.0, true)
	draw_arc(middle, radius - line * 2.0, PI * 0.95, PI * 1.75, 32, WOOD_LIGHT, line, true)
	draw_circle(middle, radius * FACE, LINE, true, -1.0, true)
	for season in Seasons.ORDER:
		_draw_quarter(season, middle, radius * FACE - line, season == bright)
	for index in 4:
		draw_line(middle, middle + _toward(index) * radius * FACE, LINE, line, true)
	if size.x >= SMALL:
		# A nail for each day.
		for day in Seasons.DAYS * 4:
			draw_circle(middle + _toward(float(day) / Seasons.DAYS) * radius * 0.925, radius * (0.022 if day % Seasons.DAYS else 0.036), BRASS, true, -1.0, true)
	if not chosen.is_empty():
		var from := Seasons.ORDER.find(chosen) * PI / 2.0 - PI / 2.0
		draw_arc(middle, radius * FACE - line, from, from + PI / 2.0, 32, BRASS, line * 1.5, true)
	_draw_hand(middle, radius, Seasons.turn(time), line)


func _draw_quarter(season: StringName, middle: Vector2, radius: float, is_bright: bool) -> void:
	var index := Seasons.ORDER.find(season)
	var points := PackedVector2Array([middle])
	for step in 17:
		points.append(middle + _toward(index + step / 16.0) * radius)
	draw_colored_polygon(points, COLORS[season] if is_bright else COLORS[season].darkened(0.2))
	var spot := spot_of(season)
	var room := size.x * 0.19
	var tint := Color.WHITE if is_bright else Color(0.86, 0.86, 0.86)
	match season:
		&"summer":
			for ray in 8:
				var way := Vector2.RIGHT.rotated(ray * TAU / 8.0)
				draw_line(spot + way * room * 0.36, spot + way * room * 0.62, LINE, room * 0.2, true)
				draw_line(spot + way * room * 0.36, spot + way * room * 0.56, Color("fff3b0") * tint, room * 0.09, true)
			draw_circle(spot, room * 0.38, LINE, true, -1.0, true)
			draw_circle(spot, room * 0.3, Color("fff3b0") * tint, true, -1.0, true)
		&"winter":
			for pass_index in 2:
				var paint := LINE if pass_index == 0 else Color.WHITE * tint
				var wide := room * (0.21 if pass_index == 0 else 0.09)
				var end := room * (0.6 if pass_index == 0 else 0.56)
				for arm in 6:
					var way := Vector2.UP.rotated(arm * TAU / 6.0)
					draw_line(spot, spot + way * end, paint, wide, true)
					for side: float in [-0.8, 0.8]:
						draw_line(spot + way * room * 0.32, spot + way * room * 0.32 + way.rotated(side) * room * 0.2, paint, wide, true)
		_:
			var art := PETAL if season == &"spring" else LEAF
			var shown := art.get_size() * room * 1.35 / maxf(art.get_width(), art.get_height())
			draw_texture_rect(art, Rect2(spot - shown / 2.0, shown), false, tint)


func _draw_hand(middle: Vector2, radius: float, turn: float, line: float) -> void:
	var way := _toward(turn)
	var side := way.orthogonal() * radius * 0.09
	for edge: float in [line, 0.0]:
		var paint := LINE if edge > 0.0 else Color("fff3d6")
		var grown := side + side.normalized() * edge
		draw_colored_polygon(PackedVector2Array([middle + grown, middle + way * (radius * HAND + edge * 2.0), middle - grown]), paint)
	draw_circle(middle, radius * 0.13 + line, LINE, true, -1.0, true)
	draw_circle(middle, radius * 0.13, BRASS, true, -1.0, true)

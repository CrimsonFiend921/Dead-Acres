class_name FarmView
extends RefCounted
## What part of the farm the player sees: zooming, pinching and staying on the land.

## The view never opens or fits closer than this, where the grass is at its sharpest.
const MAX_ZOOM := 0.95
## With two fingers the player comes this close, just before the pictures would blur.
const CLOSEST_ZOOM := 1.7
## A farm of Land.FIT_SIZE with this much room beside it fills the width of the screen.
const VIEW_MARGIN := 1.04
## Screens taller than this shape show the farm up to this much larger.
const USUAL_SHAPE := 16.0 / 9.0
const CLOSEST := 1.16
## The game opens this much closer than that, on the farmer.
const OPENING := 1.35
## The player can zoom out until a farm of this size shows, with some more room around.
const WIDEST_SIZE := 10
const ZOOM_OUT := 0.8
## On a phone on its side the farm fits the height: this much is taken by the bars
## at the top, and the buildings in the back stand this much higher than their tiles.
const BARS := 200.0
const ROOFS := 260.0
const ZOOM_SECONDS := 1.2
## How long the new land shows after the farm grew.
const LOOK_SECONDS := 1.0
const PAN_SECONDS := 0.5
## Something this close to the edge of the screen counts as out of sight.
const SIDE_EDGE := 90.0
const TOP_EDGE := 330.0
const BOTTOM_EDGE := 380.0
## Shifts the view so the farm is centered between the top and bottom icons.
const VIEW_OFFSET := Vector2(0, 40)

var farm: Farm

## The zoom that fitted the last time, to keep the view when the phone turns.
var _fitted := 0.0


func _init(of: Farm) -> void:
	farm = of


func screen_spot(point: Vector2) -> Vector2:
	return farm.get_canvas_transform() * point


## Whether the whole farm is too large to work on at once.
func is_large() -> bool:
	return farm.farm_size > Land.FIT_SIZE


## How the game opens: close to the farmer, who is in the middle of the screen.
func open_on(farmer: Node2D) -> void:
	farm._ground.centered_on = farm.farm_size
	farm._camera.zoom = Vector2.ONE * minf(_fitting_zoom() * OPENING, MAX_ZOOM)
	farm._camera.position = farmer.position + Vector2(0, -Stature.FARMER / 2.0)
	keep_in_view()


## Shows the farm in the middle of the screen, or the barn of a large one.
func fit_view() -> void:
	farm._ground.centered_on = farm.farm_size
	farm._camera.zoom = Vector2.ONE * _fitting_zoom()
	farm._camera.position = farm.barn.position if is_large() and farm.barn else _farm_center()
	keep_in_view()


## Keeps what the player looks at in the middle when the screen changes its shape.
func fit_screen() -> void:
	if farm._camera_tween:
		farm._camera_tween.kill()
	var closer := farm._camera.zoom.x / _fitted if _fitted > 0.0 else 1.0
	farm._ground.centered_on = farm.farm_size
	farm._camera.zoom = Vector2.ONE * clampf(_fitting_zoom() * closer, _widest_zoom(), CLOSEST_ZOOM)
	keep_in_view()


func _fitting_zoom() -> float:
	_fitted = _zoom_for(Land.FIT_SIZE)
	return _fitted


## Not so far out that things get too small to tap, and never past the edge of the backdrop.
func _widest_zoom() -> float:
	var land := farm._ground.backdrop_rect().size
	var screen := farm.get_viewport_rect().size
	return maxf(_zoom_for(clampi(farm.farm_size, Land.FIT_SIZE, WIDEST_SIZE)) * ZOOM_OUT, maxf(screen.x / land.x, screen.y / land.y))


func _zoom_for(size: int) -> float:
	var screen := farm.get_viewport_rect().size
	if screen.x > screen.y:
		return minf(MAX_ZOOM, minf((screen.y - BARS) / (FarmMap.TILE.y * size + ROOFS), screen.x / (FarmMap.TILE.x * size * VIEW_MARGIN)))
	# Tall screens come closer, which leaves less empty grass above and below.
	var closer := clampf(screen.y / screen.x / USUAL_SHAPE, 1.0, CLOSEST)
	return screen.x / (FarmMap.TILE.x * size * VIEW_MARGIN) * closer


## Two fingers zoom by spreading or closing, and move the view along.
func pinch(drag: InputEventScreenDrag) -> void:
	if not farm._fingers.has(drag.index):
		return
	var before := farm._fingers.values()
	farm._fingers[drag.index] = drag.position
	if before.size() != 2:
		return
	var after := farm._fingers.values()
	var middle: Vector2 = (after[0] + after[1]) / 2.0
	var moved: Vector2 = middle - (before[0] + before[1]) / 2.0
	farm._camera.position -= moved / farm._camera.zoom
	var spread: float = before[0].distance_to(before[1])
	if spread > 1.0:
		zoom_at(middle, after[0].distance_to(after[1]) / spread)
	keep_in_view()


## Zooms while the spot at `screen_point` stays where it is.
func zoom_at(screen_point: Vector2, factor: float) -> void:
	var from_center := screen_point - farm.get_viewport_rect().size / 2.0
	var before := farm._camera.zoom.x
	var after := clampf(before * factor, _widest_zoom(), CLOSEST_ZOOM)
	farm._camera.zoom = Vector2.ONE * after
	farm._camera.position += from_center / before - from_center / after
	keep_in_view()


func keep_in_view() -> void:
	var center := _farm_center()
	var reach := FarmMap.TILE * farm.farm_size / 2.0
	farm._camera.position = farm._camera.position.clamp(center - reach, center + reach)
	# Never past the edge of the backdrop, however tall the screen is.
	var land := farm._ground.backdrop_rect()
	var seen := (farm.get_viewport_rect().size / farm._camera.zoom / 2.0).min(land.size / 2.0)
	farm._camera.position = farm._camera.position.clamp(land.position + seen, land.end - seen)


func _farm_center() -> Vector2:
	return FarmMap.middle(farm.farm_size) + VIEW_OFFSET


## Moves to these cells if they are out of sight, and stays as close as it is.
func center_view(cells: Rect2i) -> void:
	bring_into_view(FarmMap.center_of(cells))


func bring_into_view(point: Vector2) -> void:
	var screen := farm.get_viewport_rect()
	var clear := screen.grow_individual(-SIDE_EDGE, -TOP_EDGE, -SIDE_EDGE, -BOTTOM_EDGE)
	if screen.size.x > screen.size.y:
		clear = screen.grow(-screen.size.y / 4.0)
	if not clear.has_point(screen_spot(point)):
		_move_to(point, farm._camera.zoom.x, PAN_SECONDS)


## After buying land the view stays as close as it was. On a large farm it takes a look at
## the new corner in front and comes back.
func show_new_land() -> void:
	var from := farm._camera.position
	var zoom := farm._camera.zoom.x
	if is_large():
		_move_to(_farm_center() + Vector2(0, FarmMap.TILE.y * (farm.farm_size - Land.FIT_SIZE) / 2.0), zoom, ZOOM_SECONDS)
		farm._camera_tween.chain().tween_interval(LOOK_SECONDS)
		farm._camera_tween.chain().tween_property(farm._camera, "position", from, ZOOM_SECONDS)
	else:
		_move_to(_farm_center(), zoom, ZOOM_SECONDS)
	# On its own, so a touch that stops the view doesn't stop the backdrop.
	farm.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT) \
		.tween_property(farm._ground, "centered_on", float(farm.farm_size), ZOOM_SECONDS)


func _move_to(position: Vector2, zoom: float, seconds: float) -> void:
	if farm._camera_tween:
		farm._camera_tween.kill()
	farm._camera_tween = farm.create_tween().set_parallel() \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	farm._camera_tween.tween_property(farm._camera, "position", position, seconds)
	farm._camera_tween.tween_property(farm._camera, "zoom", Vector2.ONE * zoom, seconds)

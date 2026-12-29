class_name FarmView
extends RefCounted
## What part of the farm the player sees: zooming, pinching and staying on the land.

const MAX_ZOOM := 1.5
## The farm with this much room beside it fills the width of the screen, so the
## view zooms out as the farm grows.
const VIEW_MARGIN := 1.04
## Screens taller than this shape show the farm up to this much larger.
const USUAL_SHAPE := 16.0 / 9.0
const CLOSEST := 1.16
## How much further out than that the player can zoom.
const ZOOM_OUT := 0.8
## On a phone on its side the farm fits the height: this much is taken by the bars
## at the top, and the buildings in the back stand this much higher than their tiles.
const BARS := 200.0
const ROOFS := 260.0
const ZOOM_SECONDS := 1.2
## Shifts the view so the farm is centered between the top and bottom icons.
const VIEW_OFFSET := Vector2(0, 40)

var farm: Farm

## The zoom that fitted the last time, to keep the view when the phone turns.
var _fitted := 0.0


func _init(of: Farm) -> void:
	farm = of


func screen_spot(point: Vector2) -> Vector2:
	return farm.get_canvas_transform() * point


## Shows the whole farm in the middle of the screen, on a backdrop that fits it.
func fit_view() -> void:
	farm._ground.backdrop_size = farm.farm_size
	farm._camera.zoom = Vector2.ONE * _fitting_zoom()
	farm._camera.position = _farm_center()


## Keeps what the player looks at in the middle when the screen changes its shape.
func fit_screen() -> void:
	if farm._camera_tween:
		farm._camera_tween.kill()
	var closer := farm._camera.zoom.x / _fitted if _fitted > 0.0 else 1.0
	farm._ground.backdrop_size = farm.farm_size
	farm._camera.zoom = Vector2.ONE * clampf(_fitting_zoom() * closer, _fitting_zoom() * ZOOM_OUT, MAX_ZOOM)
	keep_in_view()


func _fitting_zoom() -> float:
	_fitted = _find_fitting_zoom()
	return _fitted


func _find_fitting_zoom() -> float:
	var screen := farm.get_viewport_rect().size
	if screen.x > screen.y:
		return minf(MAX_ZOOM, minf((screen.y - BARS) / (FarmMap.TILE.y * farm.farm_size + ROOFS), screen.x / (FarmMap.TILE.x * farm.farm_size * VIEW_MARGIN)))
	# Tall screens come closer, which leaves less empty grass above and below.
	var closer := clampf(screen.y / screen.x / USUAL_SHAPE, 1.0, CLOSEST)
	return screen.x / (FarmMap.TILE.x * farm.farm_size * VIEW_MARGIN) * closer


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
	var after := clampf(before * factor, _fitting_zoom() * ZOOM_OUT, MAX_ZOOM)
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


## Moves back to the whole farm. After buying land that zooms out, and the
## backdrop stretches along with it.
func center_view() -> void:
	if farm._camera_tween:
		farm._camera_tween.kill()
	farm._camera_tween = farm.create_tween().set_parallel() \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	farm._camera_tween.tween_property(farm._camera, "position", _farm_center(), ZOOM_SECONDS)
	farm._camera_tween.tween_property(farm._camera, "zoom", Vector2.ONE * _fitting_zoom(), ZOOM_SECONDS)
	# On its own, so a touch that stops the view doesn't stop the backdrop.
	farm.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT) \
		.tween_property(farm._ground, "backdrop_size", float(farm.farm_size), ZOOM_SECONDS)

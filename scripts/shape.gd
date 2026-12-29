class_name Shape
extends RefCounted
## Whether the phone is held upright or on its side. The game is laid out for a
## screen of one of these sizes, and stretched to fill the real one.

const UPRIGHT := Vector2i(1080, 1920)
const SIDEWAYS := Vector2i(2000, 1200)

## For tests without a screen: 1 upright, 2 sideways.
static var forced := 0


## Keeps the layout in step with how the phone is turned.
static func follow(window: Window) -> void:
	var fit := Callable(Shape, "_fit").bind(window)
	if not window.size_changed.is_connected(fit):
		window.size_changed.connect(fit)
	_fit(window)


static func _fit(window: Window) -> void:
	var is_wide := window.size.x > window.size.y if forced == 0 else forced == 2
	var wanted := SIDEWAYS if is_wide else UPRIGHT
	if window.content_scale_size != wanted:
		window.content_scale_size = wanted


static func is_wide(node: Node) -> bool:
	var size := node.get_viewport().get_visible_rect().size
	return size.x > size.y


## What the camera hole or the rounded corners take on the left and on the right
## of a phone on its side.
static func insets(node: Node) -> Vector2:
	if not OS.has_feature("mobile") or not is_wide(node):
		return Vector2.ZERO
	var window := Vector2(DisplayServer.window_get_size())
	var safe := DisplayServer.get_display_safe_area()
	var scale := node.get_viewport().get_visible_rect().size.x / window.x
	return Vector2(safe.position.x, window.x - safe.end.x).max(Vector2.ZERO) * scale

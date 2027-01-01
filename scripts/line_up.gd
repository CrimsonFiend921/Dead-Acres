class_name LineUp
extends Control
## The marching order of an invasion: zombies enter from left to right. The
## player drags a portrait to another place, or taps it to leave it at home.

signal changed

const MOST := 8
const SLOT := Vector2(108, 122)
const GAP := 6.0
const TAP_SLOP := 20.0

var zombies: Array[Zombie] = []:
	set(value):
		zombies = value
		_arts.clear()
		queue_redraw()

## Held here, because a drawn picture has to stay loaded.
var _arts: Dictionary[Zombie, Texture2D] = {}
var _dragged := -1
var _pressed_at := Vector2.ZERO
var _finger := Vector2.ZERO
var _has_moved := false


func _init() -> void:
	custom_minimum_size = Vector2((SLOT.x + GAP) * MOST - GAP, SLOT.y)
	size_flags_horizontal = SIZE_SHRINK_CENTER


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT:
		if click.pressed:
			var index := _slot_at(click.position)
			_dragged = index if index < zombies.size() else -1
			_pressed_at = click.position
			_finger = click.position
			_has_moved = false
		elif _dragged >= 0:
			if not _has_moved:
				zombies.remove_at(_dragged)
			_dragged = -1
			changed.emit()
		queue_redraw()
	elif event is InputEventMouseMotion and _dragged >= 0:
		_finger = event.position
		_has_moved = _has_moved or _finger.distance_to(_pressed_at) > TAP_SLOP
		if _has_moved:
			var target := mini(_slot_at(_finger), zombies.size() - 1)
			if target != _dragged:
				zombies.insert(target, zombies.pop_at(_dragged))
				_dragged = target
		queue_redraw()


func _slot_at(point: Vector2) -> int:
	return clampi(floori(point.x / (SLOT.x + GAP)), 0, MOST - 1)


func _draw() -> void:
	var font := ThemeDB.fallback_font
	for index in MOST:
		var slot := Rect2(Vector2(index * (SLOT.x + GAP), 0), SLOT)
		var is_filled := index < zombies.size()
		draw_style_box(Stall.box(&"slot_chosen" if is_filled else &"slot_empty"), slot)
		if is_filled and not (index == _dragged and _has_moved):
			_draw_zombie(zombies[index], slot.position)
		var corner := slot.position + Vector2(12, 34)
		draw_string_outline(font, corner, str(index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, 10, HudStyle.TEXT)
		draw_string(font, corner, str(index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, HudStyle.CARD)
	if _dragged >= 0 and _has_moved:
		_draw_zombie(zombies[_dragged], Vector2(_finger.x - SLOT.x / 2.0, -26))


func _draw_zombie(zombie: Zombie, corner: Vector2) -> void:
	if not _arts.has(zombie):
		_arts[zombie] = zombie.portrait()
	var art := _arts[zombie]
	var size := Vector2(96, 102)
	if not zombie.mutation.is_empty():
		size = art.get_size() * minf(size.x / art.get_width(), size.y / art.get_height())
	draw_texture_rect(art, Rect2(corner + Vector2(54, 63) - size / 2.0, size), false)
	if not zombie.meal.is_empty():
		var meal := Sprites.crop(zombie.meal)
		draw_texture_rect(meal, Rect2(corner + Vector2(64, 4), Vector2(42, 42)), false)

class_name VolumeSlider
extends Control
## A groove in a rail with a pumpkin that slides in it. Drag it or tap anywhere.

signal moved(percent: int)

const RAIL := preload("res://assets/sprites/stall/rail.png")
const KNOB := preload("res://assets/sprites/stall/knob.png")
const ROOM := Vector2(340, 92)
const RAIL_HEIGHT := 60.0
const KNOB_SIZE := Vector2(76, 77)
## The wood around the groove.
const WOOD := Vector2(18, 15)
const STEP := 5

var percent := 0:
	set(value):
		percent = clampi(value, 0, 100)
		queue_redraw()


func _init() -> void:
	custom_minimum_size = ROOM


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	var drag := event as InputEventMouseMotion
	if click and click.button_index == MOUSE_BUTTON_LEFT and click.pressed or drag and drag.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var part: float = (event.position.x - KNOB_SIZE.x / 2.0) / (size.x - KNOB_SIZE.x)
		var wanted := clampi(roundi(part * 100.0 / STEP) * STEP, 0, 100)
		if wanted != percent:
			moved.emit(wanted)
	if click or drag:
		accept_event()


func _draw() -> void:
	var rail := Rect2(0, (size.y - RAIL_HEIGHT) / 2.0, size.x, RAIL_HEIGHT)
	WoodFrame.draw(self, RAIL, rail)
	var at := (size.x - KNOB_SIZE.x) * percent / 100.0
	if percent > 0:
		draw_style_box(Stall.box(&"fill_green"), Rect2(rail.position + WOOD, Vector2(maxf(at + KNOB_SIZE.x / 2.0 - WOOD.x, 36.0), rail.size.y - WOOD.y * 2.0)))
	draw_texture_rect(KNOB, Rect2(Vector2(at, (size.y - KNOB_SIZE.y) / 2.0 - 4.0), KNOB_SIZE), false)

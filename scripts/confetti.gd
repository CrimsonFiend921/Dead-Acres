class_name Confetti
extends Control
## Paper that flies up and rains down over the whole screen, for something to
## celebrate. It removes itself.

const PIECES := 90
const SECONDS := 2.6
const GRAVITY := 1500.0
## Paper falls no faster than this.
const FALL := 520.0
const COLORS: Array[Color] = [Color("ffcf3f"), Color("b9e36c"), Color("ff8a65"), Color("8fd3ff"), Color("f29bd0"), Color("fff3d6")]

var _at: PackedVector2Array = []
var _speed: PackedVector2Array = []
var _age := 0.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func _ready() -> void:
	var screen := get_viewport_rect().size
	for index in PIECES:
		# Half of it from each lower corner of the upper part of the screen.
		var side := index % 2
		_at.append(Vector2(side * screen.x, screen.y * 0.55))
		_speed.append(Vector2(randf_range(80, 900) * (1 - 2 * side), randf_range(-1700, -800)))


func _process(delta: float) -> void:
	_age += delta
	if _age > SECONDS:
		queue_free()
		return
	for index in PIECES:
		_speed[index].y = minf(_speed[index].y + GRAVITY * delta, FALL)
		_speed[index].x *= 1.0 - 0.9 * delta
		_at[index] += _speed[index] * delta
	queue_redraw()


func _draw() -> void:
	var fade := clampf((SECONDS - _age) / 0.5, 0.0, 1.0)
	for index in _at.size():
		# Turning paper gets narrow and wide again.
		var turn := _age * (4.0 + index % 5) + index
		draw_set_transform(_at[index], turn * 0.6, Vector2(maxf(0.15, absf(sin(turn))), 1.0))
		draw_rect(Rect2(-11, -8, 22, 16), Color(COLORS[index % COLORS.size()], fade))

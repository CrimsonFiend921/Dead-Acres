class_name GoldenShine
extends Node2D
## What stands behind a golden crop: rays that turn slowly, and three sparkles that
## come and go. It stays bright at night.

const RAYS := preload("res://assets/sprites/effects/golden_shine.png")
const SPARKLE := preload("res://assets/sprites/effects/golden_sparkle.png")
const SIZE := 250.0
const CENTER := Vector2(0, -46)
const TURN := preload("res://assets/shaders/shine.gdshader")
## Where the sparkles are, and when each one shows, in parts of a turn.
const SPARKLES: Array[Vector3] = [Vector3(-66, -112, 0.0), Vector3(74, -70, 0.35), Vector3(-78, -22, 0.7)]
const SPARKLE_SIZE := 44.0
const SPARKLE_SECONDS := 2.4

var _rays := _layer()
var _sparkles := _layer()


func _init() -> void:
	_rays.position = CENTER
	var turning := ShaderMaterial.new()
	turning.shader = TURN
	_rays.material = turning
	_rays.draw.connect(func() -> void:
		_rays.draw_texture_rect(RAYS, Rect2(Vector2.ONE * -SIZE / 2.0, Vector2.ONE * SIZE), false))
	_sparkles.draw.connect(_draw_sparkles)


func _process(_delta: float) -> void:
	_sparkles.queue_redraw()


func _layer() -> Node2D:
	var layer := Node2D.new()
	var bright := CanvasItemMaterial.new()
	bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	layer.material = bright
	add_child(layer)
	return layer


func _draw_sparkles() -> void:
	var now := Time.get_ticks_msec() / 1000.0 / SPARKLE_SECONDS
	for sparkle in SPARKLES:
		var drawn := SPARKLE_SIZE * maxf(0.0, sin((now + sparkle.z) * TAU))
		_sparkles.draw_texture_rect(SPARKLE, Rect2(Vector2(sparkle.x, sparkle.y) - Vector2.ONE * drawn / 2.0, Vector2.ONE * drawn), false)

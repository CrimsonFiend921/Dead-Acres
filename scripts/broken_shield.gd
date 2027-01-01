class_name BrokenShield
extends Node2D
## A shield that bursts: a short flash, and then its pieces fly apart, turn, fall and
## fade. It is gone by itself afterwards.

const PIECES := 7
const SECONDS := 0.75
const FLASH := 0.12
const GRAVITY := 620.0

var _texture: Texture2D
var _width := 44.0
var _time := 0.0
## Each piece: its corners around its own middle, where they are in the picture, its
## middle, how it flies and how it turns.
var _pieces: Array[Dictionary] = []


func _init(texture: Texture2D, width: float) -> void:
	_texture = texture
	_width = width
	z_index = 1
	var height := width * texture.get_height() / texture.get_width()
	var turn := randf() * TAU
	var angles: Array[float] = []
	for index in PIECES:
		angles.append(turn + (index + randf_range(-0.25, 0.25)) * TAU / PIECES)
	angles.append(angles[0] + TAU)
	for index in PIECES:
		# From the middle to beyond the corners, where nothing is drawn.
		var corners := PackedVector2Array([Vector2.ZERO])
		for step in 3:
			var way := Vector2.from_angle(lerpf(angles[index], angles[index + 1], step / 2.0))
			corners.append(way * Vector2(width, height) * 0.65)
		var uvs := PackedVector2Array()
		var middle := Vector2.ZERO
		for corner in corners:
			uvs.append(Vector2(corner.x / width, corner.y / height) + Vector2(0.5, 0.5))
			middle += corner / corners.size()
		var shape := PackedVector2Array()
		for corner in corners:
			shape.append(corner - middle)
		_pieces.append({"shape": shape, "uvs": uvs, "middle": middle,
			"speed": middle.normalized() * randf_range(110.0, 190.0) + Vector2(0, -130), "turn": randf_range(-7.0, 7.0)})


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _time >= SECONDS:
		queue_free()


func _draw() -> void:
	var flash := clampf(1.0 - _time / FLASH, 0.0, 1.0)
	if flash > 0.0:
		draw_circle(Vector2.ZERO, _width * (1.1 - flash * 0.4), Color(1.0, 0.95, 0.75, flash * 0.8))
	var flight := maxf(0.0, _time - FLASH / 2.0)
	# The pieces jump out of the shield a little larger, and shrink while they fade.
	var left := clampf((SECONDS - _time) / (SECONDS * 0.5), 0.0, 1.0)
	for piece in _pieces:
		var at: Vector2 = piece["middle"] + piece["speed"] * flight + Vector2(0, GRAVITY * flight * flight / 2.0)
		draw_set_transform(at, piece["turn"] * flight, Vector2.ONE * (0.6 + 0.6 * left))
		draw_colored_polygon(piece["shape"], Color(1, 1, 1, left), piece["uvs"], _texture)
	draw_set_transform(Vector2.ZERO)

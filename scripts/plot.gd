class_name Plot
extends Node2D
## One isometric farm plot: its state, its crop, and how it looks.
## The node's position is the center of the plot's top face.

signal state_changed(plot: Plot)

enum State { EMPTY, PLOWED, PLANTED, GROWING, READY, WITHERED }

const TILE := Vector2(284, 190)
const FACE_SCALE := 0.93
const DEPTH := 26.0
const PRESSED_OFFSET := 8.0

const DRY_SOIL := Color("c99a5b")
const DRY_SIDE := Color("9c6f3d")
const RICH_SOIL := Color("8a5530")
const RICH_SIDE := Color("643a20")
const FURROW := Color("6f4123")

## Plant spots on the face, as fractions of TILE, ordered back to front.
const PLANT_SPOTS: Array[Vector2] = [
	Vector2(0, -0.22), Vector2(-0.22, 0.03), Vector2(0.22, 0.03), Vector2(0, 0.28),
]

var state := State.EMPTY
var crop_id: StringName = &""

var pressed := false:
	set(value):
		pressed = value
		queue_redraw()

var _puff := 1.0  # 0..1 progress of the dust puff; 1 means finished.
var _bounce: Tween


## Applies a tap and returns true if it changed the plot.
## Planted and growing plots only wobble: they have to ripen first.
func tap(seed_id: StringName) -> bool:
	match state:
		State.EMPTY:
			set_state(State.PLOWED)
		State.PLOWED:
			set_state(State.PLANTED, seed_id)
		State.READY, State.WITHERED:
			set_state(State.EMPTY)
		_:
			_animate(false)
			return false
	_animate(true)
	return true


func set_state(new_state: State, new_crop: StringName = crop_id) -> void:
	state = new_state
	crop_id = &"" if state in [State.EMPTY, State.PLOWED] else new_crop
	queue_redraw()
	state_changed.emit(self)


## True if a point, in the parent's coordinates, is on this plot's diamond.
func contains(point: Vector2) -> bool:
	var offset := (point - position).abs() / (TILE / 2.0)
	return offset.x + offset.y <= 1.0


func _animate(with_puff: bool) -> void:
	if _bounce:
		_bounce.kill()
	scale = Vector2(1.08, 0.88)
	_bounce = create_tween().set_parallel()
	_bounce.tween_property(self, "scale", Vector2.ONE, 0.45) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if with_puff:
		_bounce.tween_method(_set_puff, 0.0, 1.0, 0.4)
	else:
		_set_puff(1.0)


func _set_puff(value: float) -> void:
	_puff = value
	queue_redraw()


func _draw() -> void:
	if pressed:
		draw_set_transform(Vector2(0, PRESSED_OFFSET))
	var is_dry := state == State.EMPTY
	_draw_slab(FarmArt.OUTLINE_WIDTH, FarmArt.OUTLINE, FarmArt.OUTLINE)
	_draw_slab(0.0, DRY_SOIL if is_dry else RICH_SOIL, DRY_SIDE if is_dry else RICH_SIDE)
	if is_dry:
		_draw_weeds()
	else:
		_draw_furrows()
	for spot in PLANT_SPOTS:
		_draw_plant(spot * TILE)
	if _puff < 1.0:
		_draw_puff()


func _draw_slab(grow: float, top: Color, side: Color) -> void:
	var half := TILE * FACE_SCALE / 2.0 + Vector2(grow * 1.5, grow)
	var face := _rounded_diamond(half)
	var lower := PackedVector2Array()
	for point in face:
		lower.append(point + Vector2(0, DEPTH))
	FarmArt.shape(self, lower, side)
	var reach := 0.0
	for point in face:
		reach = maxf(reach, point.x)
	draw_rect(Rect2(-reach, 0, reach * 2.0, DEPTH), side)
	FarmArt.shape(self, face, top)


static func _rounded_diamond(half: Vector2) -> PackedVector2Array:
	var corners: Array[Vector2] = [
		Vector2(0, -half.y), Vector2(half.x, 0), Vector2(0, half.y), Vector2(-half.x, 0),
	]
	var points := PackedVector2Array()
	for i in 4:
		var corner := corners[i]
		var enter := corner.lerp(corners[(i + 3) % 4], 0.16)
		var leave := corner.lerp(corners[(i + 1) % 4], 0.16)
		for step in 7:
			var t := step / 6.0
			points.append(enter.lerp(corner, t).lerp(corner.lerp(leave, t), t))
	return points


func _draw_weeds() -> void:
	for spot: Vector2 in [Vector2(-58, -6), Vector2(38, -34), Vector2(24, 40)]:
		for tip: Vector2 in [Vector2(-13, -18), Vector2(13, -18), Vector2(0, -26)]:
			draw_line(spot, spot + tip, FarmArt.LEAF_DARK, 7.0, true)
	for spot: Vector2 in [Vector2(-18, 28), Vector2(72, 8), Vector2(-22, -44)]:
		FarmArt.shape(self, FarmArt.ellipse_points(spot, Vector2(12, 7)), DRY_SIDE)


func _draw_furrows() -> void:
	# Lines parallel to one tile edge, spaced along the other.
	var across := TILE * FACE_SCALE / 4.0
	var along := Vector2(across.x, -across.y) * 0.78
	for i: float in [-0.66, -0.22, 0.22, 0.66]:
		FarmArt.limb(self, across * i - along, across * i + along, 11.0, FURROW, false)


func _draw_plant(base: Vector2) -> void:
	match state:
		State.PLANTED:
			FarmArt.shape(self, FarmArt.ellipse_points(base, Vector2(24, 12)), RICH_SIDE)
			FarmArt.sprout(self, base, 0.8)
		State.GROWING:
			FarmArt.crop(self, crop_id, base, 1.0, false)
		State.READY:
			FarmArt.crop(self, crop_id, base, 1.15, true)
		State.WITHERED:
			FarmArt.withered(self, base, 1.0)


func _draw_puff() -> void:
	var color := Color("f3dfb8", 1.0 - _puff)
	for i in 8:
		var direction := Vector2.from_angle(TAU * i / 8.0) * TILE * 0.5
		draw_circle(direction * (0.4 + 0.6 * _puff), 22.0 * (1.0 - _puff * 0.5), color, true, -1.0, true)

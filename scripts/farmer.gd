class_name Farmer
extends AnimatedSprite2D
## The player's farmer, a man or a woman. Walks to where the player taps and
## acts out the job, in the clothes from the Closet.

const POSE_SECONDS := 0.8
const WALK_SPEED := 700.0  # World units per second.
## Jumping for joy.
const HOPS := 2
const HOP_HEIGHT := 46.0

## A walk without a job.
const STROLL_SPEED := 150.0
const REST := Vector2(4.0, 9.0)

## Where to stroll with nothing to do: gives a random spot on the farm. Without it
## the farmer stays put.
var find_spot: Callable
var may_stroll := false

var _errand: Tween
var _is_strolling := false
var _rest_left := REST.x
## Its own, so strolling changes nothing that happens by chance on the farm.
var _luck := RandomNumberGenerator.new()
var _clothes := Clothes.new(self)


func _ready() -> void:
	if sprite_frames == null:
		sprite_frames = Sprites.character(String(Outfit.PEOPLE[0]))
	centered = false
	offset = -Sprites.FEET
	add_child(_clothes)
	play(&"idle")


func wear(outfit: Outfit) -> void:
	var frames := Sprites.character(String(outfit.person_shown()))
	if sprite_frames != frames:
		sprite_frames = frames
		play(&"idle")
	_clothes.wear(outfit)


func _process(delta: float) -> void:
	if not find_spot.is_valid():
		return
	if not may_stroll:
		if _is_strolling:
			_errand.kill()
			_rest()
		return
	if _errand and _errand.is_running():
		return
	_rest_left -= delta
	if _rest_left <= 0.0:
		_stroll(find_spot.call(_luck))


func _stroll(target: Vector2) -> void:
	_is_strolling = true
	_face_left(target.x < position.x)
	play(&"walk", 0.6)
	_errand = create_tween()
	_errand.tween_property(self, "position", target, maxf(0.05, position.distance_to(target) / STROLL_SPEED))
	_errand.tween_callback(_rest)


func _rest() -> void:
	_is_strolling = false
	_rest_left = _luck.randf_range(REST.x, REST.y)
	play(&"idle")


## Walks to `target`, holds a pose ("idle", "dig", "plant", "pick" or "celebrate"), then idles.
## A new errand replaces the one in progress. Returns how long the walk takes.
func work_at(target: Vector2, pose: StringName) -> float:
	if _errand:
		_errand.kill()
	_is_strolling = false
	_rest_left = REST.x
	var distance := position.distance_to(target)
	_errand = create_tween()
	if distance > 1.0:
		_face_left(target.x < position.x)
		play(&"walk")
		_errand.tween_property(self, "position", target, distance / WALK_SPEED)
	_errand.tween_callback(func() -> void:
		_face_left(false)
		play(pose))
	if pose == &"celebrate":
		for hop in HOPS:
			_errand.tween_property(self, "position:y", target.y - HOP_HEIGHT, POSE_SECONDS / HOPS / 2.0) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			_errand.tween_property(self, "position:y", target.y, POSE_SECONDS / HOPS / 2.0) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	else:
		_errand.tween_interval(POSE_SECONDS)
	_errand.tween_callback(play.bind(&"idle"))
	return distance / WALK_SPEED


## The frames face right. Mirrors them around the feet.
func _face_left(left: bool) -> void:
	scale.x = -absf(scale.x) if left else absf(scale.x)

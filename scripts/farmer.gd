class_name Farmer
extends AnimatedSprite2D
## The player's farmer, a man or a woman. Walks to where the player taps and
## acts out the job, in the clothes from the Closet.

const POSE_SECONDS := 0.8
const WALK_SPEED := 700.0  # World units per second.
## Jumping for joy.
const HOPS := 2
const HOP_HEIGHT := 28.0

## A walk without a job.
const STROLL_SPEED := 110.0
const REST := Vector2(4.0, 9.0)

## The ways around the farm. Without them the farmer never strolls.
## Above 1 while a booster for quick hands is on, see Boosters.
var pace := 1.0
## Better boots, see Knacks.
var walk_pace := 1.0
var paths: Paths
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
	var frames := Sprites.character(Costumes.character(outfit.costume, outfit.person_shown()))
	if sprite_frames != frames:
		sprite_frames = frames
		play(&"idle")
	_clothes.wear(outfit)


func _process(delta: float) -> void:
	if paths == null:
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
		_stroll(paths.stroll_spot(position, _luck))


func _stroll(target: Vector2) -> void:
	_walk_to(target)
	_is_strolling = true


func _walk_to(target: Vector2) -> void:
	var steps := _way_to(target, false)
	if _errand:
		_errand.kill()
	play(&"walk", 0.6)
	_errand = create_tween()
	Paths.walk(_errand, self, steps, STROLL_SPEED, _face_left)
	_errand.tween_callback(_rest)


func _way_to(target: Vector2, has_job: bool) -> Array[Array]:
	if paths:
		return paths.route(position, target, has_job)
	return [[target, Paths.Step.WALK]]


## The farm has changed: gets out of what was just built here.
func make_way() -> void:
	var is_working := _errand != null and _errand.is_running() and not _is_strolling
	if is_working:
		return
	if paths.is_blocked(position):
		_is_strolling = false
		_walk_to(paths.free_near(position))
	elif _is_strolling:
		_errand.kill()
		_rest()


func _rest() -> void:
	_is_strolling = false
	_rest_left = _luck.randf_range(REST.x, REST.y)
	play(&"idle")


## Walks to `target`, holds a pose ("idle", "dig", "plant", "pick" or "celebrate"), then idles.
## A new errand replaces the one in progress. Returns how long the walk takes.
func work_at(target: Vector2, pose: StringName, faces_left := false) -> float:
	var steps: Array[Array] = []
	if position.distance_to(target) > 1.0:
		steps = _way_to(target, true)
	if _errand:
		_errand.kill()
	_is_strolling = false
	_rest_left = REST.x
	_errand = create_tween()
	if not steps.is_empty():
		play(&"walk")
		target = steps[-1][0]
	var seconds := Paths.walk(_errand, self, steps, WALK_SPEED * pace * walk_pace, _face_left)
	_errand.tween_callback(func() -> void:
		_face_left(faces_left)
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
	return seconds


## The same beside a plot or a building, on the side that is free.
func work_by(cells: Rect2i, pose: StringName) -> float:
	var stand := paths.stand_by(cells, position)
	return work_at(stand[0], pose, stand[1])


## The frames face right. Mirrors them around the feet.
func _face_left(left: bool) -> void:
	scale.x = -absf(scale.x) if left else absf(scale.x)

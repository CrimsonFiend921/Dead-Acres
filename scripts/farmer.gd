class_name Farmer
extends AnimatedSprite2D
## The player's farmer, a man or a woman. Walks to where the player taps and
## acts out the job, in the clothes from the Closet.

const POSE_SECONDS := 0.8
const WALK_SPEED := 700.0  # World units per second.
## Jumping for joy.
const HOPS := 2
const HOP_HEIGHT := 46.0

var _errand: Tween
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


## Walks to `target`, holds a pose ("idle", "plant" or "celebrate"), then idles.
## A new errand replaces the one in progress. Returns how long the walk takes.
func work_at(target: Vector2, pose: StringName) -> float:
	if _errand:
		_errand.kill()
	var distance := position.distance_to(target)
	_errand = create_tween()
	if distance > 1.0:
		_face_left(target.x < position.x)
		play(&"walk")
		_errand.tween_property(self, "position", target, distance / WALK_SPEED)
	_errand.tween_callback(func() -> void:
		_face_left(false)
		play(&"idle" if pose == &"celebrate" else pose))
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

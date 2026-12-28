class_name Farmer
extends AnimatedSprite2D
## The zombie farmer. Walks to where the player taps and acts out the job.

const POSE_SECONDS := 0.8
const WALK_SPEED := 700.0  # World units per second.

var _errand: Tween


func _ready() -> void:
	sprite_frames = Sprites.character("farmer")
	centered = false
	offset = -Sprites.FEET
	play(&"idle")


## Walks to `target`, holds a pose ("idle", "plant" or "celebrate"), then idles.
## A new errand replaces the one in progress.
func work_at(target: Vector2, pose: StringName) -> void:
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
		play(pose))
	_errand.tween_interval(POSE_SECONDS)
	_errand.tween_callback(play.bind(&"idle"))


## The frames face right. Mirrors them around the feet.
func _face_left(left: bool) -> void:
	scale.x = -absf(scale.x) if left else absf(scale.x)

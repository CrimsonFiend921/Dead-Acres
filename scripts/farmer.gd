class_name Farmer
extends AnimatedSprite2D
## The zombie farmer. Idles beside the field and reacts to what the player does.

const POSE_SECONDS := 0.8

var _pose_timer := Timer.new()


func _ready() -> void:
	sprite_frames = Sprites.character("farmer")
	centered = false
	offset = -Sprites.FEET
	_pose_timer.one_shot = true
	_pose_timer.timeout.connect(play.bind(&"idle"))
	add_child(_pose_timer)
	play(&"idle")


## Holds a pose ("plant" or "celebrate") briefly, then goes back to idling.
func pose(animation_name: StringName) -> void:
	play(animation_name)
	_pose_timer.start(POSE_SECONDS)

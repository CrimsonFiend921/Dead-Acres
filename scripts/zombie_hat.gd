class_name ZombieHat
extends Sprite2D
## A hat from the Closet on a zombie, or the hat of the crop that changed it. Follows
## the head through every picture of the animation it is added to.

## Width of each kind's head, compared with a person's.
const SIZES: Dictionary[StringName, float] = {
	&"shambo": 0.70, &"drizzle": 0.70, &"pip": 0.70, &"shroomy": 0.74, &"brutus": 0.65,
	&"farmhand": 0.79, &"sprig": 0.70,
}
## Middle of the top of the head in each picture, in its pixels, and how much the
## head is turned.
const HEADS: Dictionary[String, Vector3] = {
	"shambo_idle": Vector3(33, 6, 0),
	"shambo_walk_1": Vector3(63, 5, 0),
	"shambo_walk_2": Vector3(67, 5, 0),
	"shambo_walk_3": Vector3(72, 5, 0),
	"shambo_walk_4": Vector3(68, 5, 0),
	"shambo_attack_1": Vector3(78, 5, 0),
	"shambo_attack_2": Vector3(79, 5, 0),
	"drizzle_idle": Vector3(33, 6, 0),
	"drizzle_walk_1": Vector3(63, 5, 0),
	"drizzle_walk_2": Vector3(67, 5, 0),
	"drizzle_walk_3": Vector3(72, 5, 0),
	"drizzle_walk_4": Vector3(68, 5, 0),
	"drizzle_attack_1": Vector3(78, 5, 0),
	"drizzle_attack_2": Vector3(79, 5, 0),
	"pip_idle": Vector3(33, 6, 0),
	"pip_walk_1": Vector3(63, 5, 0),
	"pip_walk_2": Vector3(67, 5, 0),
	"pip_walk_3": Vector3(72, 5, 0),
	"pip_walk_4": Vector3(68, 5, 0),
	"pip_attack_1": Vector3(78, 5, 0),
	"pip_attack_2": Vector3(79, 5, 0),
	"shroomy_idle": Vector3(64, 1, 0),
	"shroomy_walk_1": Vector3(59, 3, 0),
	"shroomy_walk_2": Vector3(59, 3, 0),
	"shroomy_walk_3": Vector3(62, 3, 0),
	"shroomy_walk_4": Vector3(64, 2, 0),
	"shroomy_attack_1": Vector3(89, 1, 4),
	"shroomy_attack_2": Vector3(110, 2, 10),
	"brutus_idle": Vector3(66, 3, 0),
	"brutus_walk_1": Vector3(110, 3, 0),
	"brutus_walk_2": Vector3(120, 3, 0),
	"brutus_walk_3": Vector3(122, 3, 0),
	"brutus_walk_4": Vector3(118, 3, 0),
	"brutus_attack_1": Vector3(120, 27, 0),
	"brutus_attack_2": Vector3(146, 11, 10),
	"farmhand_idle": Vector3(53, 7, 0),
	"farmhand_walk_1": Vector3(65, 7, 0),
	"farmhand_walk_2": Vector3(70, 7, 0),
	"farmhand_walk_3": Vector3(66, 7, 0),
	"farmhand_walk_4": Vector3(65, 7, 0),
	"farmhand_attack_1": Vector3(64, 7, 0),
	"farmhand_attack_2": Vector3(90, 7, 0),
	"sprig_idle": Vector3(57, 52, 0),
	"sprig_walk_1": Vector3(87, 51, 0),
	"sprig_walk_2": Vector3(91, 51, 0),
	"sprig_walk_3": Vector3(96, 51, 0),
	"sprig_walk_4": Vector3(92, 51, 0),
	"sprig_attack_1": Vector3(102, 51, 0),
	"sprig_attack_2": Vector3(103, 51, 0),
}

var _wearer: AnimatedSprite2D
var _zombie: Zombie
## The far side of the hat, behind the head.
var _back := Sprite2D.new()


func _init(of: Zombie, wearer: AnimatedSprite2D) -> void:
	_zombie = of
	_wearer = wearer
	_back.show_behind_parent = true
	wearer.add_child.call_deferred(_back)
	wearer.frame_changed.connect(follow)
	wearer.animation_changed.connect(follow)
	of.hat_changed.connect(follow)
	follow()


func follow() -> void:
	var shown := _wearer.sprite_frames.get_frame_texture(_wearer.animation, _wearer.frame) as AtlasTexture
	var pose := shown.atlas.resource_path.get_file().get_basename() if shown else ""
	var about: Dictionary = Outfit.CLOTHES.get(_zombie.hat, Outfit.CLOTHES.get(Outfit.crop_hat(_zombie.mutation), {}))
	visible = not about.is_empty() and HEADS.has(pose)
	_back.hide()
	if visible:
		var head := HEADS[pose]
		Clothes.set_hat(self, _back, about, shown.margin.position - Sprites.FEET + Vector2(head.x, head.y), \
				SIZES[_zombie.type], head.z)

class_name ZombieHat
extends Sprite2D
## A hat from the Closet on a zombie, or the hat of the crop that changed it. Follows
## the head through every picture of the animation it is added to.

## Width of each kind's head, compared with a person's.
const SIZES: Dictionary[StringName, float] = {
	&"shambo": 0.70, &"tommy": 0.85, &"corny": 0.52, &"punkin": 0.88, &"shroomy": 0.74, &"brutus": 0.65,
	&"farmhand": 0.79, &"rooty": 0.67, &"cobb": 0.58, &"sprig": 0.82, &"beamer": 0.85, &"wisp": 0.83,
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
	"tommy_idle": Vector3(49, 20, 0),
	"tommy_walk_1": Vector3(64, 20, 0),
	"tommy_walk_2": Vector3(69, 20, 0),
	"tommy_walk_3": Vector3(67, 19, 0),
	"tommy_walk_4": Vector3(69, 20, 0),
	"tommy_attack_1": Vector3(100, 18, 5),
	"tommy_attack_2": Vector3(106, 16, 5),
	"corny_idle": Vector3(59, 12, 0),
	"corny_walk_1": Vector3(58, 10, 0),
	"corny_walk_2": Vector3(55, 12, 0),
	"corny_walk_3": Vector3(50, 12, 0),
	"corny_walk_4": Vector3(56, 10, 0),
	"corny_attack_1": Vector3(96, 18, 12),
	"corny_attack_2": Vector3(114, 18, 16),
	"punkin_idle": Vector3(49, 18, 0),
	"punkin_walk_1": Vector3(73, 18, 0),
	"punkin_walk_2": Vector3(75, 18, 0),
	"punkin_walk_3": Vector3(75, 20, 0),
	"punkin_walk_4": Vector3(75, 18, 0),
	"punkin_attack_1": Vector3(132, 17, 20),
	"punkin_attack_2": Vector3(122, 16, 15),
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
	"rooty_idle": Vector3(64, 47, -14),
	"rooty_walk_1": Vector3(66, 47, -14),
	"rooty_walk_2": Vector3(71, 54, -9),
	"rooty_walk_3": Vector3(64, 48, -14),
	"rooty_walk_4": Vector3(59, 47, -14),
	"rooty_attack_1": Vector3(72, 54, -25),
	"rooty_attack_2": Vector3(105, 62, 0),
	"cobb_idle": Vector3(46, 3, -20),
	"cobb_walk_1": Vector3(49, 4, -20),
	"cobb_walk_2": Vector3(59, 3, -10),
	"cobb_walk_3": Vector3(49, 3, -18),
	"cobb_walk_4": Vector3(40, 4, -18),
	"cobb_attack_1": Vector3(33, 13, -35),
	"cobb_attack_2": Vector3(115, 4, 0),
	"sprig_idle": Vector3(63, 42, 3),
	"sprig_walk_1": Vector3(64, 42, 3),
	"sprig_walk_2": Vector3(78, 52, 5),
	"sprig_walk_3": Vector3(67, 44, 3),
	"sprig_walk_4": Vector3(56, 42, 3),
	"sprig_attack_1": Vector3(80, 44, -8),
	"sprig_attack_2": Vector3(109, 63, 10),
	"beamer_idle": Vector3(74, 27, 0),
	"beamer_walk_1": Vector3(80, 26, 0),
	"beamer_walk_2": Vector3(86, 28, 5),
	"beamer_walk_3": Vector3(77, 26, 0),
	"beamer_walk_4": Vector3(62, 28, 0),
	"beamer_attack_1": Vector3(83, 21, -8),
	"beamer_attack_2": Vector3(123, 28, 14),
	"wisp_idle": Vector3(80, 31, 0),
	"wisp_walk_1": Vector3(99, 40, 3),
	"wisp_walk_2": Vector3(92, 33, -4),
	"wisp_walk_3": Vector3(70, 14, -8),
	"wisp_walk_4": Vector3(88, 40, 0),
	"wisp_attack_1": Vector3(82, 13, -6),
	"wisp_attack_2": Vector3(101, 37, 4),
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

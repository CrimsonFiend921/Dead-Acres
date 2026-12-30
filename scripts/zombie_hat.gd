class_name ZombieHat
extends Sprite2D
## A hat from the Closet on a zombie, or the hat of the crop that changed it. Follows
## the head through every picture of the animation it is added to.

## Width of each kind's head, compared with the one the hats were drawn for.
const SIZES: Dictionary[StringName, float] = {
	&"shambo": 0.72, &"tommy": 0.85, &"corny": 0.5, &"punkin": 0.8, &"shroomy": 0.95, &"brutus": 0.72,
	&"farmhand": 0.68, &"sprig": 0.85, &"rooty": 0.7, &"cobb": 0.6, &"beamer": 0.75, &"wisp": 0.75,
}
## Middle of the top of the head in each picture, in its pixels.
const HEADS: Dictionary[String, Vector2] = {
	"shambo_idle": Vector2(36, 11),
	"shambo_walk_1": Vector2(66, 11),
	"shambo_walk_2": Vector2(68, 11),
	"shambo_walk_3": Vector2(71, 11),
	"shambo_walk_4": Vector2(68, 11),
	"shambo_attack_1": Vector2(78, 11),
	"shambo_attack_2": Vector2(83, 11),
	"tommy_idle": Vector2(49, 21),
	"tommy_walk_1": Vector2(61, 21),
	"tommy_walk_2": Vector2(66, 17),
	"tommy_walk_3": Vector2(64, 15),
	"tommy_walk_4": Vector2(68, 19),
	"tommy_attack_1": Vector2(99, 21),
	"tommy_attack_2": Vector2(107, 21),
	"corny_idle": Vector2(60, 17),
	"corny_walk_1": Vector2(57, 15),
	"corny_walk_2": Vector2(57, 17),
	"corny_walk_3": Vector2(54, 17),
	"corny_walk_4": Vector2(60, 15),
	"corny_attack_1": Vector2(88, 15),
	"corny_attack_2": Vector2(110, 15),
	"punkin_idle": Vector2(48, 25),
	"punkin_walk_1": Vector2(71, 25),
	"punkin_walk_2": Vector2(71, 25),
	"punkin_walk_3": Vector2(72, 27),
	"punkin_walk_4": Vector2(73, 25),
	"punkin_attack_1": Vector2(129, 21),
	"punkin_attack_2": Vector2(105, 25),
	"shroomy_idle": Vector2(60, 6),
	"shroomy_walk_1": Vector2(56, 8),
	"shroomy_walk_2": Vector2(60, 8),
	"shroomy_walk_3": Vector2(60, 8),
	"shroomy_walk_4": Vector2(67, 10),
	"shroomy_attack_1": Vector2(83, 8),
	"shroomy_attack_2": Vector2(102, 10),
	"brutus_idle": Vector2(69, 23),
	"brutus_walk_1": Vector2(105, 23),
	"brutus_walk_2": Vector2(109, 8),
	"brutus_walk_3": Vector2(110, 8),
	"brutus_walk_4": Vector2(111, 10),
	"brutus_attack_1": Vector2(92, 34),
	"brutus_attack_2": Vector2(166, 10),
	"farmhand_idle": Vector2(49, 11),
	"farmhand_walk_1": Vector2(63, 11),
	"farmhand_walk_2": Vector2(67, 11),
	"farmhand_walk_3": Vector2(63, 11),
	"farmhand_walk_4": Vector2(62, 11),
	"farmhand_attack_1": Vector2(64, 11),
	"farmhand_attack_2": Vector2(89, 11),
	"rooty_idle": Vector2(62, 32),
	"rooty_walk_1": Vector2(65, 32),
	"rooty_walk_2": Vector2(74, 39),
	"rooty_walk_3": Vector2(62, 33),
	"rooty_walk_4": Vector2(60, 33),
	"rooty_attack_1": Vector2(63, 32),
	"rooty_attack_2": Vector2(122, 47),
	"cobb_idle": Vector2(43, -15),
	"cobb_walk_1": Vector2(47, -14),
	"cobb_walk_2": Vector2(58, -15),
	"cobb_walk_3": Vector2(47, -15),
	"cobb_walk_4": Vector2(38, -14),
	"cobb_attack_1": Vector2(27, -5),
	"cobb_attack_2": Vector2(126, -14),
	"sprig_idle": Vector2(51, 32),
	"sprig_walk_1": Vector2(54, 32),
	"sprig_walk_2": Vector2(72, 39),
	"sprig_walk_3": Vector2(56, 34),
	"sprig_walk_4": Vector2(47, 32),
	"sprig_attack_1": Vector2(54, 40),
	"sprig_attack_2": Vector2(115, 50),
	"beamer_idle": Vector2(66, 9),
	"beamer_walk_1": Vector2(72, 8),
	"beamer_walk_2": Vector2(84, 8),
	"beamer_walk_3": Vector2(71, 8),
	"beamer_walk_4": Vector2(61, 10),
	"beamer_attack_1": Vector2(56, 11),
	"beamer_attack_2": Vector2(141, 12),
	"wisp_idle": Vector2(82, 39),
	"wisp_walk_1": Vector2(104, 49),
	"wisp_walk_2": Vector2(88, 48),
	"wisp_walk_3": Vector2(68, 23),
	"wisp_walk_4": Vector2(91, 46),
	"wisp_attack_1": Vector2(76, 17),
	"wisp_attack_2": Vector2(103, 44),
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
	var about: Dictionary = Outfit.CLOTHES.get(_zombie.hat, ZombieTypes.CROP_HATS.get(_zombie.mutation, {}))
	visible = not about.is_empty() and HEADS.has(pose)
	_back.hide()
	if visible:
		Clothes.set_hat(self, _back, about, shown.margin.position - Sprites.FEET + HEADS[pose], SIZES[_zombie.type])

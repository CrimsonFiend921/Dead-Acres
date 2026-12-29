class_name ZombieHat
extends Sprite2D
## A hat from the Closet on a zombie. Follows the head through every picture of
## the animation it is added to.

## Width of each kind's head, compared with the farmer's.
const SIZES: Dictionary[StringName, float] = {
	&"shambo": 0.72, &"tommy": 0.85, &"corny": 0.5, &"punkin": 0.8, &"shroomy": 0.95, &"brutus": 0.72,
}
## Middle of the top of the head in each picture, in its pixels.
const HEADS: Dictionary[String, Vector2] = {
	"shambo_idle": Vector2(20, 6),
	"shambo_walk_1": Vector2(38, 6),
	"shambo_walk_2": Vector2(38, 6),
	"shambo_walk_3": Vector2(40, 6),
	"shambo_walk_4": Vector2(38, 6),
	"shambo_attack_1": Vector2(42, 6),
	"shambo_attack_2": Vector2(42, 6),
	"tommy_idle": Vector2(27, 11),
	"tommy_walk_1": Vector2(33, 11),
	"tommy_walk_2": Vector2(35, 9),
	"tommy_walk_3": Vector2(35, 8),
	"tommy_walk_4": Vector2(37, 10),
	"tommy_attack_1": Vector2(52, 11),
	"tommy_attack_2": Vector2(41, 11),
	"corny_idle": Vector2(32, 9),
	"corny_walk_1": Vector2(31, 8),
	"corny_walk_2": Vector2(31, 9),
	"corny_walk_3": Vector2(29, 9),
	"corny_walk_4": Vector2(32, 8),
	"corny_attack_1": Vector2(46, 8),
	"corny_attack_2": Vector2(34, 8),
	"punkin_idle": Vector2(26, 13),
	"punkin_walk_1": Vector2(38, 13),
	"punkin_walk_2": Vector2(38, 13),
	"punkin_walk_3": Vector2(39, 14),
	"punkin_walk_4": Vector2(39, 13),
	"punkin_attack_1": Vector2(60, 11),
	"punkin_attack_2": Vector2(42, 13),
	"shroomy_idle": Vector2(32, 3),
	"shroomy_walk_1": Vector2(30, 4),
	"shroomy_walk_2": Vector2(32, 4),
	"shroomy_walk_3": Vector2(32, 4),
	"shroomy_walk_4": Vector2(36, 5),
	"shroomy_attack_1": Vector2(46, 4),
	"shroomy_attack_2": Vector2(39, 5),
	"brutus_idle": Vector2(36, 12),
	"brutus_walk_1": Vector2(55, 12),
	"brutus_walk_2": Vector2(57, 4),
	"brutus_walk_3": Vector2(58, 4),
	"brutus_walk_4": Vector2(58, 5),
	"brutus_attack_1": Vector2(49, 18),
	"brutus_attack_2": Vector2(28, 5),
}
## The point of the hats' pictures that sits on that spot, and how much the
## pictures are turned for the farmer.
const SEAT := Vector2(48, 28)
const TILT := 14.0

var _wearer: AnimatedSprite2D
var _zombie: Zombie


func _init(of: Zombie, wearer: AnimatedSprite2D) -> void:
	_zombie = of
	_wearer = wearer
	centered = false
	scale = Vector2.ONE * Farmer.HAT_SCALE * SIZES[of.type]
	offset = (Farmer.HAT_CORNER - SEAT) / Farmer.HAT_SCALE
	rotation_degrees = TILT
	wearer.frame_changed.connect(follow)
	wearer.animation_changed.connect(follow)
	of.hat_changed.connect(follow)
	follow()


func follow() -> void:
	var shown := _wearer.sprite_frames.get_frame_texture(_wearer.animation, _wearer.frame) as AtlasTexture
	var pose := shown.atlas.resource_path.get_file().get_basename() if shown else ""
	visible = not _zombie.hat.is_empty() and HEADS.has(pose)
	if visible:
		texture = Outfit.CLOTHES[_zombie.hat]["art"]
		position = shown.margin.position - Sprites.FEET + HEADS[pose]

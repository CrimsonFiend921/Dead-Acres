class_name ZombieHat
extends Sprite2D
## A hat from the Closet on a zombie. Follows
## the head through every picture of the animation it is added to.

## Width of each kind's head, compared with a person's.
const SIZES: Dictionary[StringName, float] = {
	&"shambo": 0.99, &"drizzle": 0.89, &"pip": 1.38, &"mort": 0.93, &"brutus": 1.04,
	&"farmhand": 0.79, &"sprig": 1.16,
}
## Middle of the top of the head in each picture, in its pixels, and how much the
## head is turned.
const HEADS: Dictionary[String, Vector3] = {
	"shambo_idle": Vector3(114, 6, 0),
	"shambo_walk_1": Vector3(122, 6, 0),
	"shambo_walk_2": Vector3(124, 8, 0),
	"shambo_walk_3": Vector3(118, 7, 0),
	"shambo_walk_4": Vector3(119, 8, 0),
	"shambo_attack_1": Vector3(129, 8, -3),
	"shambo_attack_2": Vector3(170, 8, 3),
	"drizzle_idle": Vector3(110, 2, 0),
	"drizzle_walk_1": Vector3(126, 3, 0),
	"drizzle_walk_2": Vector3(112, 3, 0),
	"drizzle_walk_3": Vector3(116, 3, 0),
	"drizzle_walk_4": Vector3(126, 3, 0),
	"drizzle_attack_1": Vector3(203, 2, 0),
	"drizzle_attack_2": Vector3(135, 3, 0),
	"pip_idle": Vector3(95, 32, 0),
	"pip_walk_1": Vector3(118, 32, 0),
	"pip_walk_2": Vector3(88, 32, 0),
	"pip_walk_3": Vector3(117, 32, 0),
	"pip_walk_4": Vector3(115, 32, 0),
	"pip_attack_1": Vector3(120, 30, -6),
	"pip_attack_2": Vector3(148, 29, 0),
	"mort_idle": Vector3(138, 1, 0),
	"mort_walk_1": Vector3(143, 1, 0),
	"mort_walk_2": Vector3(139, 1, 0),
	"mort_walk_3": Vector3(146, 1, 0),
	"mort_walk_4": Vector3(142, 1, 0),
	"mort_attack_1": Vector3(203, 17, -3),
	"mort_attack_2": Vector3(162, 2, 3),
	"brutus_idle": Vector3(169, 6, 0),
	"brutus_walk_1": Vector3(171, 46, 0),
	"brutus_walk_2": Vector3(179, 46, 0),
	"brutus_walk_3": Vector3(176, 44, 0),
	"brutus_walk_4": Vector3(181, 46, 0),
	"brutus_attack_1": Vector3(242, 71, -3),
	"brutus_attack_2": Vector3(207, 5, 4),
	"farmhand_idle": Vector3(53, 7, 0),
	"farmhand_walk_1": Vector3(65, 7, 0),
	"farmhand_walk_2": Vector3(70, 7, 0),
	"farmhand_walk_3": Vector3(66, 7, 0),
	"farmhand_walk_4": Vector3(65, 7, 0),
	"farmhand_attack_1": Vector3(64, 7, 0),
	"farmhand_attack_2": Vector3(90, 7, 0),
	"sprig_idle": Vector3(111, 59, 0),
	"sprig_walk_1": Vector3(114, 57, 0),
	"sprig_walk_2": Vector3(113, 59, 0),
	"sprig_walk_3": Vector3(113, 58, 0),
	"sprig_walk_4": Vector3(110, 59, 0),
	"sprig_attack_1": Vector3(151, 57, -6),
	"sprig_attack_2": Vector3(142, 58, 0),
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
	var file := shown.atlas.resource_path.get_file().get_basename() if shown else ""
	var is_mixed := not _zombie.mutation.is_empty()
	var pose := "%s_%s" % [_zombie.type, file.trim_prefix(_zombie.mutation + "_")] if is_mixed else file
	var about: Dictionary = Outfit.CLOTHES.get(_zombie.hat, {})
	visible = not about.is_empty() and HEADS.has(pose)
	_back.hide()
	if visible:
		var head := HEADS[pose]
		var at := shown.margin.position - Sprites.FEET + Vector2(head.x, head.y)
		var larger := 1.0
		if is_mixed:
			# The head is at the same place above the feet as that of the plain one.
			var feet: Array = Sprites.manifest()["feet"]["zombies/%s.png" % pose]
			larger = Stature.MIXED / Stature.DRAWN[_zombie.type]
			at = Vector2(head.x - feet[0], head.y - feet[1]) * larger
		Clothes.set_hat(self, _back, about, at, SIZES[_zombie.type] * larger, head.z)

class_name Clothes
extends Node2D
## Clothes from the Closet on a person: layers over the pictures of the man or
## the woman, who are bareheaded in a plaid shirt and denim. Other shirts, overalls
## and forks are grey shapes to color. Follows every picture of the animation it is added to.

const LAYERS := "res://assets/sprites/farmer/layers/%s_%s_%s.png"
const HAT_SCALE := 0.25 / Sprites.SHARP
## Where the hats' pictures start, compared with the head they were drawn on,
## the point of them that sits on top of a head, and how much they are turned.
const HAT_CORNER := Vector2(-19, -76)
const HAT_SEAT := Vector2(92, 53)
const HAT_TILT := 14.0
## The size of a person's hats, next to the one they were drawn for.
const HEAD_SIZE := 0.86
## Middle of the top of the head in each picture, and how much the head is turned.
const HEADS: Dictionary[String, Vector3] = {
	"man_idle": Vector3(86.1, 6.3, 0),
	"man_jab_1": Vector3(75.1, 4.4, -7),
	"man_jab_2": Vector3(139.8, 7.3, 7),
	"man_walk_1": Vector3(97.9, 6.1, 0),
	"man_walk_2": Vector3(95.8, 6.3, 0),
	"man_walk_3": Vector3(99.4, 6.3, 0),
	"man_walk_4": Vector3(100.4, 6.1, 0),
	"man_dig_1": Vector3(173.1, 15.9, 9),
	"man_dig_2": Vector3(179.4, 14.8, 9),
	"man_plant_1": Vector3(176.8, 15.7, 8),
	"man_plant_2": Vector3(191.1, 18.1, 10),
	"man_joy_1": Vector3(178.9, 70.0, -7),
	"man_joy_2": Vector3(156.6, 65.7, -14),
	"woman_idle": Vector3(94.3, 8.3, 0),
	"woman_jab_1": Vector3(87.5, 6.8, -7),
	"woman_jab_2": Vector3(140.0, 8.3, 7),
	"woman_walk_1": Vector3(98.3, 8.3, 0),
	"woman_walk_2": Vector3(93.8, 8.7, 0),
	"woman_walk_3": Vector3(97.2, 8.3, 0),
	"woman_walk_4": Vector3(99.2, 8.3, 0),
	"woman_dig_1": Vector3(158.2, 17.7, 4),
	"woman_dig_2": Vector3(151.1, 19.1, 1),
	"woman_plant_1": Vector3(186.0, 18.6, 4),
	"woman_plant_2": Vector3(190.7, 20.5, 8),
	"woman_joy_1": Vector3(123.3, 73.6, -4),
	"woman_joy_2": Vector3(160.9, 74.8, -11),
}
## Size of one repeat of a pattern on the clothes.
const FABRIC_CELL := 25.0

var _wearer: AnimatedSprite2D
var _outfit: Outfit
var _layers: Dictionary[StringName, Sprite2D] = {}
var _hat := Sprite2D.new()
## The far side of the hat.
var _hat_back := Sprite2D.new()


func _init(wearer: AnimatedSprite2D) -> void:
	_wearer = wearer
	for part: StringName in [&"body", &"overalls", &"shirt", &"tool", &"cap"]:
		var layer := Sprite2D.new()
		layer.centered = false
		_layers[part] = layer
		add_child(layer)
	add_child(_hat)
	_hat_back.show_behind_parent = true
	wearer.add_child(_hat_back)
	wearer.frame_changed.connect(_follow)
	wearer.animation_changed.connect(_follow)
	wearer.sprite_frames_changed.connect(_follow)


func wear(outfit: Outfit) -> void:
	_outfit = outfit
	_follow()


## Sets a hat on a head: `front` over the head, and `back` behind it. `at` is the
## top of the head, `size` its size and `tilt` how far it is turned, in degrees.
static func set_hat(front: Sprite2D, back: Sprite2D, id: StringName, at: Vector2, size: float, tilt := 0.0) -> void:
	var about := Outfit.CLOTHES[id]
	front.visible = about.has("art")
	back.visible = about.has("front")
	if not front.visible:
		return
	front.texture = about.get("front", about["art"])
	back.texture = about["art"]
	for part: Sprite2D in [front, back]:
		part.centered = false
		part.scale = Vector2.ONE * HAT_SCALE * size * about.get("size", 1.0)
		part.offset = -about["seat"] if about.has("seat") else (HAT_CORNER - HAT_SEAT) / HAT_SCALE
		# The first hats were drawn for a head without hair.
		part.position = at + Vector2(0, 0.0 if about.has("seat") else 12.0 * size).rotated(deg_to_rad(tilt))
		part.rotation_degrees = HAT_TILT + tilt


## Lays the clothes over the picture that is showing.
func _follow() -> void:
	if _outfit == null or not _wearer.sprite_frames.has_animation(_wearer.animation):
		return
	var shown := _wearer.sprite_frames.get_frame_texture(_wearer.animation, _wearer.frame) as AtlasTexture
	if shown == null:
		return
	# Such as "man_walk_1".
	var picture := shown.atlas.resource_path.get_file().get_basename()
	var who := picture.get_slice("_", 0)
	var pose := picture.trim_prefix(who + "_")
	var corner := shown.margin.position - Sprites.FEET
	var is_bare := _outfit.worn[&"overalls"] == &"overalls_none"
	var has_shirt := _outfit.worn[&"shirt"] != &"shirt_none"
	for part in _layers:
		var layer := _layers[part]
		var file := String(part)
		match part:
			&"body":
				file = "johns" if is_bare else "bib"
				layer.visible = is_bare or not has_shirt
			&"cap":
				layer.visible = _outfit.worn[&"hat"] == &"hat_farm"
			_:
				var id := _outfit.worn[part]
				layer.visible = id != Outfit.of_kind(part)[0] and not (is_bare and part != &"tool") \
						and (has_shirt or part != &"shirt")
				layer.modulate = Outfit.CLOTHES[id].get("color", Color.WHITE)
				layer.material = Outfit.fabric(id, FABRIC_CELL)
		if layer.visible:
			layer.texture = load(LAYERS % [who, file, pose])
			layer.position = corner
	# The body without a shirt or overalls takes the place of the whole picture.
	_wearer.self_modulate.a = 0.0 if _layers[&"body"].visible else 1.0
	var head: Vector3 = HEADS.get(picture, Vector3.ZERO)
	set_hat(_hat, _hat_back, _outfit.worn[&"hat"], corner + Vector2(head.x, head.y), HEAD_SIZE, head.z)

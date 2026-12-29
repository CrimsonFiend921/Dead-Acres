class_name Clothes
extends Node2D
## Clothes from the Closet on a person: layers over the pictures of the man or
## the woman. The shirt, overalls and fork are grey shapes to color, and a hat
## sits on a bare head. Follows every picture of the animation it is added to.

const LAYERS := "res://assets/standins/farmer/%s_%s_%s.png"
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
	"man_idle": Vector3(86.1, 11.1, 0),
	"man_jab_1": Vector3(74.6, 11.1, -7),
	"man_jab_2": Vector3(139.3, 11.0, 7),
	"man_walk_1": Vector3(97.9, 11.2, 0),
	"man_walk_2": Vector3(95.8, 11.1, 0),
	"man_walk_3": Vector3(98.9, 11.2, 0),
	"man_walk_4": Vector3(100.4, 11.2, 0),
	"woman_idle": Vector3(93.8, 11.2, 0),
	"woman_jab_1": Vector3(87.0, 12.1, -7),
	"woman_jab_2": Vector3(140.0, 11.5, 7),
	"woman_walk_1": Vector3(97.8, 11.5, 0),
	"woman_walk_2": Vector3(93.8, 11.2, 0),
	"woman_walk_3": Vector3(97.2, 11.2, 0),
	"woman_walk_4": Vector3(99.2, 12.0, 0),
}
## Size of one repeat of a pattern on the clothes.
const FABRIC_CELL := 25.0

var _wearer: AnimatedSprite2D
var _outfit: Outfit
var _layers: Dictionary[StringName, Sprite2D] = {}
var _hat := Sprite2D.new()


func _init(wearer: AnimatedSprite2D) -> void:
	_wearer = wearer
	for part: StringName in [&"head", &"overalls", &"shirt", &"tool"]:
		var layer := Sprite2D.new()
		layer.centered = false
		_layers[part] = layer
		add_child(layer)
	_hat.scale = Vector2.ONE * HAT_SCALE * HEAD_SIZE
	_hat.centered = false
	_hat.offset = (HAT_CORNER - HAT_SEAT) / HAT_SCALE
	add_child(_hat)
	wearer.frame_changed.connect(_follow)
	wearer.animation_changed.connect(_follow)
	wearer.sprite_frames_changed.connect(_follow)


func wear(outfit: Outfit) -> void:
	_outfit = outfit
	_follow()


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
	var hat_art: Texture2D = Outfit.CLOTHES[_outfit.worn[&"hat"]].get("art")
	var has_hat := hat_art != null and HEADS.has(picture)
	for part in _layers:
		var layer := _layers[part]
		if part == &"head":
			layer.visible = has_hat
		else:
			var id := _outfit.worn[part]
			layer.visible = not Outfit.is_free(id)
			layer.modulate = Outfit.CLOTHES[id]["color"]
			layer.material = Outfit.fabric(id, FABRIC_CELL)
		if layer.visible:
			layer.texture = load(LAYERS % [who, part, pose])
			layer.position = corner
	# The picture with the painted cap makes way for the bare head.
	_wearer.self_modulate.a = 0.0 if has_hat else 1.0
	_hat.visible = has_hat
	if has_hat:
		var head := HEADS[picture]
		_hat.texture = hat_art
		_hat.position = corner + Vector2(head.x, head.y)
		_hat.rotation_degrees = HAT_TILT + head.z

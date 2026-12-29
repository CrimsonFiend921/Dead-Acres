class_name Farmer
extends AnimatedSprite2D
## The zombie farmer. Walks to where the player taps and acts out the job, in
## the clothes from the Closet.

const POSE_SECONDS := 0.8
const WALK_SPEED := 700.0  # World units per second.

## The Closet's clothes are layers over the farmer's own pictures: the shirt,
## overalls and tool as grey shapes to color, and a hat on a bare head.
const LAYERS := "res://assets/standins/farmer/%s_%s.png"
const HAT_SCALE := 0.25 / Sprites.SHARP
## Where the hats' pictures start, compared with the head they were drawn on.
const HAT_CORNER := Vector2(-19, -76)
## Turning point on that head.
const HAT_CENTER := Vector2(92, 65)
## How far the head is from there in each picture, and how much it is turned.
## The celebrating farmer carries a brain on the head, so there is no hat.
const HEADS: Dictionary[String, Vector3] = {
	"idle_1": Vector3(54, 0, 0), "idle_2": Vector3(0, 0, 0),
	"walk_1": Vector3(1, 0, 0), "walk_2": Vector3(29, 0, 0),
	"walk_3": Vector3(2, 0, 0), "walk_4": Vector3(25, 0, 0),
	"planting": Vector3(54, 8, 32),
}

## Size of one repeat of a pattern on the clothes.
const FABRIC_CELL := 25.0

var _errand: Tween
var _hat := Sprite2D.new()
var _layers: Dictionary[StringName, Sprite2D] = {}
var _outfit: Outfit


func _ready() -> void:
	sprite_frames = Sprites.character("farmer")
	centered = false
	offset = -Sprites.FEET
	for part: StringName in [&"head", &"overalls", &"shirt", &"tool"]:
		var layer := Sprite2D.new()
		layer.centered = false
		_layers[part] = layer
		add_child(layer)
	_hat.scale = Vector2.ONE * HAT_SCALE
	_hat.centered = false
	_hat.offset = (HAT_CORNER - HAT_CENTER) / HAT_SCALE
	add_child(_hat)
	frame_changed.connect(_dress)
	animation_changed.connect(_dress)
	play(&"idle")


static func layer_path(part: StringName, pose: String) -> String:
	return LAYERS % ["nohat" if part == &"head" else String(part), pose]


func wear(outfit: Outfit) -> void:
	_outfit = outfit
	_dress()


## Lays the clothes over the frame that is showing.
func _dress() -> void:
	if _outfit == null or _layers.is_empty():
		return
	var shown := sprite_frames.get_frame_texture(animation, frame) as AtlasTexture
	var pose := shown.atlas.resource_path.get_file().get_basename().trim_prefix("farmer_")
	var corner := shown.margin.position - Sprites.FEET
	var hat_art: Texture2D = Outfit.CLOTHES[_outfit.worn[&"hat"]].get("art")
	var is_hatless := hat_art != null and HEADS.has(pose)
	for part in _layers:
		var layer := _layers[part]
		var path := layer_path(part, pose)
		if part == &"head":
			layer.visible = is_hatless
		else:
			var id := _outfit.worn[part]
			layer.visible = not Outfit.is_free(id) and ResourceLoader.exists(path)
			layer.modulate = Outfit.CLOTHES[id]["color"]
			layer.material = Outfit.fabric(id, FABRIC_CELL)
		if layer.visible:
			layer.texture = load(path)
			layer.position = corner
	# The picture with the straw hat makes way for the bare head.
	self_modulate.a = 0.0 if is_hatless else 1.0
	_hat.visible = is_hatless
	if is_hatless:
		var head := HEADS[pose]
		_hat.texture = hat_art
		_hat.position = corner + HAT_CENTER + Vector2(head.x, head.y)
		_hat.rotation_degrees = head.z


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

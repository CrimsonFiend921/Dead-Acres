class_name Sprites
extends RefCounted
## Loads art from the asset pack in assets/sprites/, as described by its
## manifest.json: crop stages, single sprites, and animations.

const ROOT := "res://assets/sprites/"

## Animation frames differ in size, so each is padded onto this canvas with
## the character's feet at FEET. That keeps poses from jumping around.
const CANVAS := Vector2(420, 260)
const FEET := Vector2(210, 250)

## Crops that are not in the asset pack yet.
const OTHER_CROPS := "res://assets/standins/crops/%s_%s.svg"
const STAGES: Array[String] = ["seed_packet", "sprout", "mid", "mature", "harvested"]

## These crops are drawn with twice the detail, so they show at half their size.
const SHARP_CROPS: Array[StringName] = [&"strawberry", &"melon", &"grapes", &"frost_cabbage"]

static var _manifest: Dictionary
static var _characters: Dictionary[String, SpriteFrames] = {}


static func manifest() -> Dictionary:
	if _manifest.is_empty():
		_manifest = (load(ROOT + "manifest.json") as JSON).data
	return _manifest


## `path` is within the asset pack, unless it is a full one.
static func texture(path: String) -> Texture2D:
	return load(path if path.begins_with("res://") else ROOT + path)


## Sprites for one crop, in order: seed packet, sprout, mid, mature, harvested.
static func crop_stages(crop_id: StringName) -> Array[Texture2D]:
	var stages: Array[Texture2D] = []
	if not manifest()["crop_stages"].has(String(crop_id)):
		for stage in STAGES:
			stages.append(load(OTHER_CROPS % [crop_id, stage]))
		return stages
	for path: String in manifest()["crop_stages"][String(crop_id)]:
		stages.append(texture(path))
	return stages


## How much of its own size a crop shows at, next to the first ones.
static func crop_scale(crop_id: StringName) -> float:
	return 0.5 if crop_id in SHARP_CROPS else 1.0


## Builds the SpriteFrames for a character from its manifest animations.
## "farmer_idle" becomes the animation "idle" for the character "farmer".
static func character(id: String) -> SpriteFrames:
	if _characters.has(id):
		return _characters[id]
	var frames := SpriteFrames.new()
	var animations: Dictionary = manifest()["animations"]
	for key: String in animations:
		if not key.begins_with(id + "_"):
			continue
		var info: Dictionary = animations[key]
		var animation := key.trim_prefix(id + "_")
		frames.add_animation(animation)
		frames.set_animation_speed(animation, info["fps"])
		frames.set_animation_loop(animation, info["loop"])
		for path: String in info["frames"]:
			frames.add_frame(animation, _on_canvas(texture(path)))
	frames.remove_animation(&"default")
	_characters[id] = frames
	return frames


static func _on_canvas(source: Texture2D) -> AtlasTexture:
	var padded := AtlasTexture.new()
	padded.atlas = source
	padded.region = Rect2(Vector2.ZERO, source.get_size())
	padded.margin = Rect2(FEET - _find_feet(source.get_image()), CANVAS - source.get_size())
	return padded


## Bottom center of the solid pixels, ignoring the soft shadow around them.
static func _find_feet(image: Image) -> Vector2:
	var left := image.get_width()
	var right := 0
	var bottom := 0
	for y in range(image.get_height() - 1, -1, -1):
		if bottom > 0 and y < bottom - 20:
			break
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.6:
				left = mini(left, x)
				right = maxi(right, x)
				bottom = maxi(bottom, y)
	return Vector2((left + right) / 2.0, bottom)

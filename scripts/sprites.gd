class_name Sprites
extends RefCounted
## Loads art from the asset pack in assets/sprites/, as described by its
## manifest.json: crop stages, single sprites, and animations.

const ROOT := "res://assets/sprites/"

## Animation frames differ in size, so each is padded onto this canvas with
## the character's feet at FEET. That keeps poses from jumping around.
const CANVAS := Vector2(800, 496)
const FEET := Vector2(400, 476)
## The pictures are drawn almost twice as large as the game was laid out for, so
## they show at this part of their size and stay sharp.
const SHARP := 0.525

## These crops came later, at exactly twice their size.
const LATE_CROPS: Array[StringName] = [&"strawberry", &"melon", &"grapes", &"frost_cabbage", &"chili", &"eggplant", &"garlic", &"beet", &"ghost_pepper", &"brain_berry",
	&"artichoke", &"pineapple", &"dragon_fruit"]

static var _manifest: Dictionary
static var _characters: Dictionary[String, SpriteFrames] = {}
## Every picture asked for so far. Something that only looks its picture up while it
## draws doesn't hold on to it, and a picture nobody holds turns into a white box.
static var _kept: Dictionary[String, Texture2D] = {}


static func manifest() -> Dictionary:
	if _manifest.is_empty():
		_manifest = (load(ROOT + "manifest.json") as JSON).data
	return _manifest


## `path` is within the asset pack, unless it is a full one.
static func texture(path: String) -> Texture2D:
	if not _kept.has(path):
		_kept[path] = load(path if path.begins_with("res://") else ROOT + path)
	return _kept[path]


## Sprites for one crop, in order: seed packet, sprout, mid, mature, harvested.
static func crop_stages(crop_id: StringName) -> Array[Texture2D]:
	var stages: Array[Texture2D] = []
	for path: String in manifest()["crop_stages"][String(crop_id)]:
		stages.append(texture(path))
	return stages


## One of them, without loading the others.
static func crop(crop_id: StringName, stage := Plot.Stage.HARVESTED) -> Texture2D:
	return texture(manifest()["crop_stages"][String(crop_id)][stage])


## How much of its own size a crop shows at, next to the first ones.
static func crop_scale(crop_id: StringName) -> float:
	return 0.5 if crop_id in LATE_CROPS else SHARP


## Builds the SpriteFrames for a character from its manifest animations.
## "man_idle" becomes the animation "idle" for the character "man".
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
			frames.add_frame(animation, _on_canvas(texture(path), manifest()["feet"][path]))
	frames.remove_animation(&"default")
	_characters[id] = frames
	return frames


## `feet` is the bottom center of the solid pixels, ignoring the shadow.
static func _on_canvas(source: Texture2D, feet: Array) -> AtlasTexture:
	var padded := AtlasTexture.new()
	padded.atlas = source
	padded.region = Rect2(Vector2.ZERO, source.get_size())
	padded.margin = Rect2(FEET - Vector2(feet[0], feet[1]), CANVAS - source.get_size())
	return padded

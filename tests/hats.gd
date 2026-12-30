extends "res://tests/base.gd"
## Every hat sits on the head of whoever wears it, in every pose.
const HEAD := 89.0


## Whether the picture shows something at this spot.
func is_drawn(picture: Image, x: float, y: float) -> bool:
	var spot := Vector2i(roundi(x), roundi(y))
	return Rect2i(Vector2i.ZERO, picture.get_size()).has_point(spot) and picture.get_pixelv(spot).a > 0.5


func picture_of(who: String, pose: String) -> Image:
	var frames_of: SpriteFrames = Sprites.character(who)
	for animation in frames_of.get_animation_names():
		for i in frames_of.get_frame_count(animation):
			var atlas: Texture2D = frames_of.get_frame_texture(animation, i).atlas
			if atlas.resource_path.get_file().get_basename() == pose:
				var image := atlas.get_image()
				if image.is_compressed(): image.decompress()
				return image
	return null


func _initialize() -> void:
	await start({})
	var clothes = load("res://scripts/clothes.gd"); var zombie_hat = load("res://scripts/zombie_hat.gd")
	var off := []
	for heads: Dictionary in [clothes.HEADS, zombie_hat.HEADS]:
		for pose: String in heads:
			var picture := picture_of(pose.get_slice("_", 0), pose)
			if picture == null: continue
			var head: Vector3 = heads[pose]
			# A little below its top, toward the middle of the head.
			var inside := Vector2(head.x, head.y) + Vector2.DOWN.rotated(deg_to_rad(head.z)) * 16.0
			if not is_drawn(picture, inside.x, inside.y): off.append(pose)
	ok(off.is_empty(), "hats sit on the head in every pose %s" % [off])
	var hats := {}
	hats.merge(load("res://scripts/outfit.gd").CLOTHES); hats.merge(load("res://scripts/zombie_types.gd").CROP_HATS)
	var misfits := []
	for id: StringName in hats:
		var about: Dictionary = hats[id]
		if not about.has("art"): continue
		var art: Texture2D = about["art"]
		var width: float = art.get_width() * clothes.HAT_SCALE * about["size"] / HEAD
		if width > 2.3 or width < 0.7 or not Rect2(Vector2.ZERO, art.get_size()).has_point(about["seat"]): misfits.append(id)
	ok(misfits.is_empty(), "no hat is far too large or too small %s" % [misfits])
	for kind: StringName in load("res://scripts/zombie_types.gd").ALL:
		ok(zombie_hat.SIZES.has(kind) and zombie_hat.HEADS.has("%s_idle" % kind), "%s can wear a hat" % kind)
	# The fork's color stays on the fork: nothing of it lies on the trouser cuffs.
	for spot: Array in [["dig_1", Vector2i(177, 283)], ["plant_2", Vector2i(173, 257)]]:
		var fork: Image = load("res://assets/sprites/farmer/layers/man_tool_%s.png" % spot[0]).get_image()
		if fork.is_compressed(): fork.decompress()
		ok(fork.get_pixelv(spot[1]).a < 0.1, "the fork's color stays off the cuff in %s" % spot[0])
	finish()

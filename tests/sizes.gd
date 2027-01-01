extends "res://tests/base.gd"
## Everyone has the height it should have next to the farmer, and the farmer
## is about as tall as the barn door, a little taller so that the farmer is easy to see.

## The beam over the first barn's door, from the ground, as a part of the picture's width.
const DOOR := 0.248


func _initialize() -> void:
	strolls = false
	var stature: GDScript = load("res://scripts/stature.gd")
	var fighters: GDScript = load("res://scripts/fighter.gd")
	var manifest := Sprites.manifest()
	for id: String in stature.HEIGHTS:
		var pose: String = manifest["animations"][id + ("_sit" if load("res://scripts/pets.gd").LOOKS.has(StringName(id)) else "_idle")]["frames"][0]
		var solid := Sprites.texture(pose).get_image()
		if solid.is_compressed():
			solid.decompress()
		var tall: float = manifest["feet"][pose][1] - solid.get_used_rect().position.y
		ok(absf(tall - stature.DRAWN[id]) <= 8.0, "%s is drawn as tall as noted" % id)
	for type: StringName in load("res://scripts/zombie_types.gd").ALL:
		ok(stature.HEIGHTS.has(String(type)), "%s has a height" % type)
		ok(stature.HEIGHTS[String(type)] <= 1.25, "%s is no giant next to the farmer" % type)

	await start({"guide_done": true, "farmer": "woman", "present_day": "2099-01-01", "level": 10,
		"barn": {"col": 0, "row": 0, "crops": {}}, "army": [Zombie.new(&"shambo").to_save()]})
	var farmer: float = stature.DRAWN["woman"] * absf(farm._farmer.scale.y)
	ok(farmer <= 1.25 * DOOR * load("res://scripts/barn.gd").WIDTH, "the farmer is not much taller than the barn door")
	ok(farmer >= 0.85 * DOOR * load("res://scripts/barn.gd").WIDTH, "the farmer is not much smaller than the door")
	var walker: Node2D = farm._walkers.values()[0]
	ok(absf(stature.DRAWN["shambo"] * walker.scale.y / farmer - 0.95) < 0.02, "a zombie is about as tall as the farmer")

	var stats := {"health": 1.0, "damage": 1.0, "speed": 1.0, "pause": 1.0, "reach": 1.0}
	var guard: Node2D = fighters.farmhand(stats, [], &"man")
	var zombie: Node2D = fighters.from_zombie(Zombie.new(&"shambo"), false)
	ok(absf(stature.DRAWN["man"] * guard._size * 0.95 - stature.DRAWN["shambo"] * zombie._size) < 2.0, "guards and zombies meet eye to eye")
	var thrower: Node2D = fighters.thrower(stats)
	ok(thrower.is_thrower and thrower._sprite.sprite_frames == Sprites.character("thrower"), "the one with the colander throws")
	thrower.free()
	for id: StringName in load("res://scripts/rival.gd").ALL:
		for side in ["", "_wide"]:
			ok(ResourceLoader.exists("res://assets/backdrops/yard_%s%s.webp" % [id, side]), "the farm of %s%s is painted" % [id, side])
	for crop: StringName in load("res://scripts/zombie_types.gd").MUTATIONS:
		ok(load("res://scripts/outfit.gd").CLOTHES.has(StringName("crop_" + crop)), "%s makes a hat" % crop)
	for id: StringName in load("res://scripts/rival.gd").ALL:
		var boss: Dictionary = load("res://scripts/rival.gd").ALL[id].get("boss", {})
		ok(boss.is_empty() or stature.HEIGHTS.has(boss["drawn"]), "the boss of %s is drawn" % id)
	guard.free()
	zombie.free()
	var export := ConfigFile.new()
	export.load("res://export_presets.cfg")
	ok(export.get_value("preset.0.options", "package/name") == "Dead Acres", "phones show the name of the game under its icon")
	# With "nearest", every enlarged picture shows its pixels as hard squares.
	ok(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter") == Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "pictures are enlarged smoothly")
	for season: StringName in Seasons.ORDER:
		for time: String in [Ground.DAY, Ground.NIGHT]:
			ok(load(Ground.path_of(time, season)).get_width() == 2048, "the grass keeps its full size: %s by %s" % [season, time])
	finish()

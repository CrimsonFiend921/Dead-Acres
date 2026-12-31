extends "res://tests/base.gd"
## Each season can have its own grass, once its day and night are both there.

const COLORS := {"day": Color.GREEN, "night": Color.DARK_GREEN, "day_winter": Color.WHITE, "night_winter": Color.SLATE_BLUE, "day_autumn": Color.ORANGE}


func _initialize() -> void:
	var painted := "res://assets/backdrops/grass_%s%s.webp"
	ok(Ground.art == painted, "the pictures are in the backdrops")
	for season in Seasons.ORDER:
		for time: String in [Ground.DAY, Ground.NIGHT]:
			ok(ResourceLoader.exists(Ground.path_of(time, season)), "%s has grass by %s" % [season, time])
	Ground.art = "user://grass_%s%s.res"
	for key: String in COLORS:
		var image := Image.create(8, 8, false, Image.FORMAT_RGB8)
		image.fill(COLORS[key])
		ResourceSaver.save(ImageTexture.create_from_image(image), "user://grass_%s.res" % key)
	ok(Ground.has_own(&"winter") and not Ground.has_own(&"autumn") and not Ground.has_own(&"spring") and not Ground.has_own(&""), "a day without its night doesn't count")
	Seasons.forced = &"autumn"
	await start({"farm_size": 6, "level": 5, "present_day": "2099-01-01", "guide_done": true, "barn": {"col": 0, "row": 0, "crops": {}}})
	var ground: Ground = farm._ground
	ok(is_color(ground._day, "day") and ground._night == null, "usual grass in autumn")
	Seasons.forced = &"winter"
	farm._follow_daylight()
	ok(is_color(ground._day, "day_winter") and ground._night == null, "snow in winter")
	Daylight.forced_hour = 0.0
	farm._follow_daylight()
	ok(is_color(ground._night, "night_winter") and ground._day == null, "and at night")
	Seasons.forced = &"spring"
	farm._follow_daylight()
	ok(is_color(ground._night, "night") and ground._day == null, "usual grass in spring")
	for key: String in COLORS:
		DirAccess.remove_absolute("user://grass_%s.res" % key)
	Ground.art = painted
	finish()


func is_color(grass: Texture2D, key: String) -> bool:
	return grass != null and grass.get_image().get_pixel(4, 4).is_equal_approx(Color8(COLORS[key].r8, COLORS[key].g8, COLORS[key].b8))

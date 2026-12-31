extends "res://tests/base.gd"
## Each season can have its own grass, once its day and night are both there.

const COLORS := {"day": Color.GREEN, "night": Color.DARK_GREEN, "day_winter": Color.WHITE, "night_winter": Color.SLATE_BLUE, "day_autumn": Color.ORANGE}


func _initialize() -> void:
	var painted := "res://assets/backdrops/grass_%s%s.webp"
	ok(Ground.art == painted, "the pictures are in the backdrops")
	for season in Seasons.ORDER:
		for time: String in [Ground.DAY, Ground.NIGHT]:
			ok(ResourceLoader.exists(Ground.path_of(time, season)), "%s has grass by %s" % [season, time])
			ok(seam(load(Ground.path_of(time, season)).get_image()) < 1.5, "%s by %s repeats without a seam" % [season, time])
	ok(Ground.GRASS_SIZE <= 1536.0, "the grass is fine, not large")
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


## How much the grass changes from one edge of the tile to the other, next to how much it changes
## from any pixel to the next. About 1 when nobody can see where the tile ends.
func seam(grass: Image) -> float:
	var last := grass.get_width() - 1
	var over := 0.0
	var inside := 0.0
	for at in range(0, last, 2):
		over += absf(grass.get_pixel(0, at).v - grass.get_pixel(last, at).v) + absf(grass.get_pixel(at, 0).v - grass.get_pixel(at, last).v)
		inside += absf(grass.get_pixel(900, at).v - grass.get_pixel(901, at).v) + absf(grass.get_pixel(at, 900).v - grass.get_pixel(at, 901).v)
	return over / inside

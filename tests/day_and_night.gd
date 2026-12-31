extends "res://tests/base.gd"
## The farm follows the time of day, and so do invasions.


func _initialize() -> void:
	var army := []
	for type: StringName in [&"shambo", &"drizzle", &"brutus"]:
		army.append(Zombie.new(type).to_save())
	var save := {"farm_size": 6, "level": 5, "gold": 100, "army": army, "barn": {"col": 0, "row": 0, "crops": {}}, "present_day": "2099-01-01",
		"plots": [{"col": 3, "row": 3, "state": "GROWING", "crop": "corn", "planted_at": 0, "grow_seconds": 60}],
		"structures": [{"id": "grave", "col": 4, "row": 1, "flipped": false}, {"id": "kitchen", "col": 2, "row": 5, "flipped": false}, {"id": "oak_tree", "col": 5, "row": 4, "flipped": false}]}
	for hour: float in [12.0, 4.2, 6.5, 17.5, 18.5, 23.0]:
		Daylight.forced_hour = hour
		await start(save)
		var dark := Daylight.darkness()
		var ground: Ground = farm._ground
		ok(is_equal_approx(ground.darkness, dark), "%s: darkness %.1f" % [hour, dark])
		ok((ground._day != null) == (dark < 1.0) and (ground._night != null) == (dark > 0.0), "only the pictures that show are loaded")
		ok(farm._sky._drift.visible == Daylight.is_night(), "fireflies only in the dark")
		await shot("d_%d" % int(hour * 10))
		if hour == 12.0 or hour == 23.0:
			var line: Array[Zombie] = farm.army.zombies.slice(0, 3)
			farm._keeper.invade(line)
			await wait(3.0)
			ok(farm._invasion._is_night == Daylight.is_night(), "invasions match the farm")
			await shot("d_battle_%d" % int(hour))
	# The light changes a little at a time, without a jump at any hour. In winter it never gets warm.
	for season: StringName in [&"summer", &"winter"]:
		Seasons.forced = season
		var most := 0.0
		var warmest := -1.0
		for minute in 24 * 60:
			for light: Callable in [Daylight.color, Daylight.land_color, Daylight.darkness]:
				var values := []
				for hour: float in [minute / 60.0, fposmod(minute + 1, 1440) / 60.0]:
					Daylight.forced_hour = hour
					values.append(light.call())
				most = maxf(most, absf(values[0] - values[1]) if values[0] is float else Vector3(values[0].r - values[1].r, values[0].g - values[1].g, values[0].b - values[1].b).length())
			for light: Color in [Daylight.color(), Daylight.land_color()]:
				warmest = maxf(warmest, light.r - light.b)
		ok(most < 0.02, "no jumps in %s: %.3f a minute at most" % [season, most])
		ok((warmest > 0.2) == (season == &"summer") and (season == &"summer" or warmest <= 0.0), "%s: %.2f more red than blue at most" % [season, warmest])
	Seasons.forced = &"summer"
	# The evening comes while the player is on the farm.
	Daylight.forced_hour = 17.9
	teaches = true
	await start(save)
	farm._guide.is_done = true
	ok(not farm._guide.seen.has(&"night") and farm._ground.darkness == 0.0, "still day")
	Daylight.forced_hour = 20.0
	farm._follow_daylight()
	ok(farm._ground.darkness == 1.0 and farm._ground._day == null, "night fell")
	ok(&"night" in farm._guide._queue or farm._guide._tip == &"night", "and is explained the first time")
	finish()

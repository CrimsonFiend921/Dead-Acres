extends "res://tests/base.gd"
## Rain, snow and fog, and what they do.


func _initialize() -> void:
	var counts := {}
	Weather.forced = &""
	Seasons.forced = &""
	for slot in 2000:
		var weather := Weather.at(slot * Weather.SLOT_SECONDS + 5.0)
		counts[weather] = counts.get(weather, 0) + 1
	ok(counts[Weather.CLEAR] > 1100 and counts[Weather.RAIN] > 200 and counts[Weather.SNOW] > 60 and counts[Weather.FOG] > 150, "a mix: %s" % counts)
	ok(Weather.at(1e9) == Weather.at(1e9 + 60.0), "it lasts")
	var plots := [{"col": 3, "row": 3, "state": "GROWING", "crop": "corn",
		"planted_at": Time.get_unix_time_from_system() - 10, "grow_seconds": 300}]
	var save := {"farm_size": 6, "level": 5, "gold": 100, "barn": {"col": 0, "row": 0, "crops": {}}, "plots": plots,
		"present_day": "2099-01-01", "structures": [{"id": "grave", "col": 4, "row": 1, "flipped": false}]}
	for weather: StringName in [Weather.RAIN, Weather.SNOW, Weather.FOG, Weather.CLEAR]:
		Weather.forced = weather
		await start(save)
		await wait(0.5)
		var plot: Plot = farm.plots[Vector2i(3, 3)]
		ok(plot.is_watered == Weather.is_wet() and (plot.seconds_left() < 265) == Weather.is_wet(), "%s: %d seconds left" % [weather, plot.seconds_left()])
		ok(farm._weather_button.visible == (weather != Weather.CLEAR), "button")
		if weather != Weather.CLEAR:
			await click(farm._weather_button.get_global_rect().get_center())
			ok(Weather.TEXTS[weather] in farm._hint.text, farm._hint.text)
		if weather == Weather.FOG:
			farm._keeper.bury(&"shambo")
			ok(farm.structures[Vector2i(4, 1)].seconds_left() <= 102, "sooner in the fog")
		await shot("w_" + weather)
	# The ground shows it too.
	for season: StringName in [&"spring", &"summer", &"autumn", &"winter"]:
		Seasons.forced = season
		Daylight.forced_hour = 22.0 if season == &"summer" else 12.0
		await start(save)
		await wait(1.0)
		ok(farm._sky._drift.visible == (season != &"winter") and (farm._ground.snow > 0.0) == (season == &"winter"), "%s on the farm" % season)
		# Snow on the roofs looked like white edges left by a bad cut.
		ok(farm.barn.material == null and farm.structures.values().all(func(built: Node2D) -> bool: return built.material == null), "nothing is painted over the buildings")
		await shot("w_" + season)
	Seasons.forced = &"summer"
	Daylight.forced_hour = 12.0
	await start(save)
	# It changes while playing.
	Weather.forced = Weather.RAIN
	farm._follow_weather()
	await wait(3.5)
	ok(farm._sky._view.visible and farm._sky._view.modulate.a == 1.0, "faded in")
	ok(farm._ground.puddles > 0.4, "puddles")
	Weather.forced = Weather.CLEAR
	farm._follow_weather()
	await wait(3.5)
	ok(not farm._sky._view.visible and not farm._weather_button.visible, "cleared up")
	ok(farm._ground.puddles == 0.0, "puddles are gone")
	finish()

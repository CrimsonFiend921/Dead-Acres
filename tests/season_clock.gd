extends "res://tests/base.gd"
## Seasons that last a week, and the clock that shows them.

const SAVE := {"farm_size": 7, "level": 5, "gold": 5000, "brains": 20, "present_day": "2099-01-01", "guide_done": true,
	"barn": {"col": 0, "row": 0, "crops": {}}, "records": {"crops_harvested": 5}}


func _initialize() -> void:
	Seasons.forced = &""
	var bias: float = Time.get_time_zone_from_system()["bias"] * 60.0
	var monday := Time.get_unix_time_from_datetime_string("2026-12-28T00:00:00") - bias
	for week in 9:
		var wanted := Seasons.ORDER[(week + 3) % 4]
		var begin := monday + week * 7 * 86400.0
		ok(Seasons.at(begin + 1.0) == wanted and Seasons.at(begin + 7 * 86400.0 - 1.0) == wanted, "week %d is %s" % [week, wanted])
	ok(Seasons.days_until(&"winter", monday + 1.0) == 7 and Seasons.days_until(&"spring", monday + 1.0) == 7
		and Seasons.days_until(&"autumn", monday + 1.0) == 21, "days left on a Monday")
	var sunday := monday + 6.5 * 86400.0
	ok(Seasons.days_until(&"winter", sunday) == 1 and Seasons.days_until(&"spring", sunday) == 1 and Seasons.days_until(&"summer", sunday) == 8, "and on a Sunday")
	ok(is_equal_approx(Seasons.turn(monday + 3.5 * 86400.0), 3.5), "the hand is halfway on Thursday noon")

	Seasons.forced = &"winter"
	await start(SAVE.duplicate(true))
	ok(not "begins" in farm._hint.text, "nothing new on the first day: " + farm._hint.text)
	await shot("c_farm")
	var dial: SeasonDial = farm._season_dial
	var panel: SeasonPanel = farm._season_panel
	await click(dial.get_global_rect().get_center())
	await wait(0.5)
	ok(panel.visible and panel.season == &"winter", "a tap opens it on this season")
	for season in Seasons.ORDER:
		await click(panel.dial.get_global_transform() * panel.dial.spot_of(season))
		await wait(0.2)
		ok(panel.season == season and panel._name.text == Seasons.TITLES[season] and panel._effects.get_child_count() == 5, "shows " + season)
		ok(panel._when.text.begins_with("It is now" if season == &"winter" else "It begins"), panel._when.text)
		await shot("c_" + season)
	await turn(true)
	await wait(0.4)
	await shot("c_wide")
	ok(root.get_visible_rect().encloses(panel._panel.get_global_rect()), "fits sideways")
	panel.dismiss()
	await wait(0.4)
	await shot("c_farm_wide")
	await turn(false)
	await wait(0.4)

	# Spring begins while the shop is open. The window waits until it is closed.
	farm._toggle_menu(&"shop")
	await wait(0.4)
	farm._shop.choose(&"frost_cabbage")
	Seasons.forced = &"spring"
	farm._follow_season()
	await wait(0.2)
	ok(farm._shop._cards[&"strawberry"].visible and not farm._shop._cards[&"frost_cabbage"].visible, "the shop changes its seeds")
	ok(farm._shop.bar._buy.disabled or not farm._shop.bar._buy.is_visible_in_tree(), "and can't sell the old ones")
	ok(not panel.visible, "no window over the shop")
	farm._menu.close()
	await wait(0.6)
	ok(panel.visible and panel._title.text in ["Spring is here!", tr("Spring is here!")] and panel.season == &"spring", "tells about spring: " + panel._title.text)
	await shot("c_news")
	await turn(true)
	await wait(0.4)
	await shot("c_news_wide")
	await turn(false)
	await wait(0.4)
	panel.dismiss()
	await wait(1.0)
	ok(not panel.visible, "only once")
	await click(dial_center())
	await wait(0.4)
	ok(panel._title.text != "Spring is here!", "the clock keeps its own title")
	panel.dismiss()
	await wait(0.4)
	farm._saver.save_on_leaving()
	farm._saver.save_now()
	var saved := SaveFile.read()
	await start(saved.duplicate(true))
	await wait(0.4)
	ok(not farm._season_panel.visible, "nor when the game opens again in the same season")
	# A battle and the placing of something come first.
	Seasons.forced = &"summer"
	farm.mode = farm.Mode.EDIT
	await wait(0.4)
	ok(not farm._season_panel.visible, "it waits while things are moved")
	farm.mode = farm.Mode.WORK
	await wait(0.4)
	ok(farm._season_panel.visible and farm._season_panel.season == &"summer", "then it comes")
	# Two seasons went by with the game closed: only the one now counts.
	Seasons.forced = &"winter"
	await start(saved.duplicate(true))
	await wait(0.4)
	ok(farm._season_panel.visible and farm._season_panel._title.text == "Winter is here!", "told when the player is back")
	farm._season_panel.dismiss()
	await wait(1.0)
	ok(not farm._season_panel.visible and farm.season_week == Seasons.week() and int(SaveFile.read()["season_week"]) == Seasons.week(), "once, and saved")
	# The same season a year later is another one.
	farm.season_week = 40
	await wait(0.4)
	ok(farm._season_panel.visible, "next year's winter is news again")
	# Saves from before the window know the season only.
	var older := SAVE.duplicate(true)
	older["season"] = "winter"
	await start(older)
	await wait(0.4)
	ok(not farm._season_panel.visible, "an older save in its own season stays quiet")
	older["season"] = "autumn"
	await start(older)
	await wait(0.4)
	ok(farm._season_panel.visible, "and hears about the next one")

	# A new farm hears nothing, and the tour comes first.
	teaches = true
	await start({})
	await wait(0.4)
	ok(not farm._season_panel.visible and farm.season_week == Seasons.week(), "nothing on a new farm")
	farm._builder.place_barn(Rect2i(0, 0, 2, 2))
	farm._guide.start_tour()
	Seasons.forced = &"spring"
	await wait(0.4)
	ok(not farm._season_panel.visible, "it waits for the tour")
	farm._guide._queue.clear()
	await wait(0.4)
	ok(farm._season_panel.visible, "and comes after it")
	teaches = false
	finish()


func dial_center() -> Vector2:
	return farm._season_dial.get_global_rect().get_center()

extends "res://tests/base.gd"
## The sentry fence and the wheelbarrow, from the Store to what they bring in.
func _initialize() -> void:
	var now := Time.get_unix_time_from_system()
	var plots := []
	for i in 6:
		plots.append({"col": i, "row": 5, "state": "READY", "crop": "tomato", "planted_at": 0})
	await start({"farm_size": 8, "level": 14, "gold": 20000, "present_day": "2099-01-01", "plots": plots,
		"barn": {"col": 0, "row": 0, "level": 1, "crops": {}}, "barn_level": 1, "tips_seen": ["season_clock", "season_crops", "store", "reminders", "battery", "night", "looking", "land", "brains", "zomb_gro", "farmhand", "weather", "swiping"]})
	GameSettings.set_tutorials(true)
	farm._guide.is_done = true
	farm._toggle_menu(&"shop")
	farm._shop.show_tab("Fences")
	await wait(0.4)
	await shot("sw_fences")
	farm._shop.show_tab("Farm")
	await wait(0.4)
	await shot("sw_decor")
	farm._toggle_menu(&"building")
	farm._building.show_tab("Farm")
	await wait(0.4)
	await shot("sw_build")
	farm._menu.close()
	farm._buy(&"sentry_fence")
	farm._buy(&"wheelbarrow")
	ok(farm.inventory.gold == 11000 and farm.inventory.amount(&"sentry_fence") == 1, "bought for 5000 and 4000")
	farm.placing = &"sentry_fence"
	farm._builder.start_placing(&"sentry_fence")
	farm._builder.move_preview(Vector2i(4, 1))
	await wait(0.3)
	await shot("sw_place")
	await tap("Place")
	await wait(1.2)
	await shot("sw_tip_fence")
	ok(farm.structures.has(Vector2i(5, 2)), "the fence stands on 2 x 2")
	ok(farm._guide.is_visible_in_tree() and "sentry" in farm._guide._text.text, "and a tip explains it")
	await tap("Got it")
	farm._builder.start_placing(&"wheelbarrow")
	farm._builder.move_preview(Vector2i(3, 3))
	await tap("Place")
	await wait(1.2)
	await shot("sw_tip_barrow")
	ok(farm.structures.has(Vector2i(3, 3)), "the wheelbarrow too")
	var sentry: Structure = farm.structures[Vector2i(4, 1)]
	farm._visit(sentry)
	ok("All quiet" in farm._hint.text and farm.inventory.gold == 11000, farm._hint.text)
	sentry.ready_at = now - 1.0
	await wait(0.4)
	await shot("sw_coin")
	farm._visit(sentry)
	await wait(1.2)
	ok(farm.inventory.gold == 11000 + 8 * 112 and not sentry.is_ready() and sentry.seconds_left() > 28000, farm._hint.text)
	await shot("sw_paid")
	var brains: int = farm.inventory.brains
	for i in 4:
		sentry.ready_at = now - 1.0
		farm._visit(sentry)
	ok(farm.inventory.brains == brains + 1, "the fifth one drops a brain: %s" % farm._hint.text)
	for i in 6:
		farm._work(Vector2i(i, 5))
		if i == 4:
			ok("wheelbarrow" in farm._hint.text, farm._hint.text)
	ok(farm.barn.crops[&"tomato"] == 7, "six harvested, seven stored")
	Daylight.forced_hour = 23.0
	farm._follow_daylight()
	await wait(1.0)
	await shot("sw_night")
	sentry.ready_at = now - 1.0
	farm._saver.save_soon()
	farm._saver.save_now()
	await start(SaveFile.read())
	ok(farm.structures[Vector2i(4, 1)].is_ready() and farm.structures.has(Vector2i(3, 3)), "saved and loaded")
	finish()

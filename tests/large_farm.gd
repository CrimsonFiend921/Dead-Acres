extends "res://tests/base.gd"
## Land up to 32 x 32: the Upgrade menu, the view, fields of plots, long lines for the
## farmer, and whether a phone can keep up with a thousand plots.
const SEEN := ["goals", "season_clock", "season_crops", "reminders", "training", "night", "weather", "upgrades", "land", "golden", "endless", "prestige", "zomb_gro", "farmhand", "planted", "battery"]


func save_of(size: int, more := {}) -> Dictionary:
	return {"farm_size": size, "level": 100, "early_level": 0, "gold": 0, "guide_done": true, "present_day": "2099-01-01", "farmer": "man", "barn_level": 3, "tips_seen": SEEN, "trophies": Array(load("res://scripts/trophies.gd").ALL.keys()),
		"barn": {"col": 2, "row": 2, "crops": {}}, "structures": [{"id": "shop", "col": 5, "row": 1, "flipped": false}, {"id": "well", "col": 6, "row": 6, "flipped": false}]}.merged(more, true)


func field(size: int, state: String, crop := "", planted_at := 0.0) -> Array:
	var plots := []
	for col in size:
		for row in size:
			if not Rect2i(2, 2, 2, 2).has_point(Vector2i(col, row)) and Vector2i(col, row) not in [Vector2i(5, 1), Vector2i(6, 6)]:
				plots.append({"col": col, "row": row, "state": state, "crop": crop, "planted_at": planted_at, "grow_seconds": 28800.0})
	return plots


## Milliseconds that something takes on this computer.
func time(what: Callable) -> float:
	var from := Time.get_ticks_usec()
	what.call()
	return (Time.get_ticks_usec() - from) / 1000.0


func frame_time(count := 60) -> float:
	var from := Time.get_ticks_usec()
	await frames(count)
	return (Time.get_ticks_usec() - from) / 1000.0 / count


func _initialize() -> void:
	# Every step has its level and its price.
	var last := Vector2i(1, 0)
	for size: int in Land.sizes():
		ok(Land.level_of(size) >= last.x and Land.price(size) > last.y, "%s from level %d for %d" % [Land.title(size), Land.level_of(size), Land.price(size)])
		last = Vector2i(Land.level_of(size), Land.price(size))
	ok(Land.sizes()[-1] == 32 and Land.level_of(32) == 100 and Land.after(32) == 0, "32 x 32 at level 100 is the end")
	ok(Land.after(10) == 12 and Land.after(11) == 12 and Land.after(12) == 14, "a farm of 11 x 11 goes on too")
	ok(Experience.to_next(40) == 24150 and Experience.to_next(41) == 29300 and Experience.to_next(99) == 328000, "more XP for the late levels: %d" % Experience.to_next(99))

	var late := Experience.new(); late.level = 99; late.points = 123456
	ok(late.title() == "Level 99: 123k / 328k", late.title())

	# Buying it.
	await start(save_of(10, {"level": 39, "gold": 200000, "plots": [{"col": 9, "row": 9, "state": "PLOWED", "crop": "", "planted_at": 0}]}))
	farm._expand(); ok(farm.farm_size == 10, "12 x 12 waits for level 40")
	farm._icons.set_open(true); await wait(0.4); await shot("lf_menu")
	await tap("Upgrade"); await wait(0.4); await shot("lf_locked")
	ok(farm._menu.current == &"upgrade" and find_button("Buy") == null and "higher levels" in farm._upgrades.bar._about.text, farm._upgrades.bar._about.text)
	farm._menu.close(); farm.experience.level = 41; await wait(0.4); farm._toggle_menu(&"upgrade"); await wait(0.4); await shot("lf_buy")
	var room: int = farm.barn.capacity()
	await tap("Buy"); await wait(0.3)
	ok(farm.farm_size == 12 and farm.inventory.gold == 150000 and farm.barn.capacity() == room + 50, farm._hint.text)
	ok(farm.plots.has(Vector2i(9, 9)) and farm.barn_cells.position == Vector2i(2, 2), "everything stays where it was")
	farm._expand(); ok(farm.farm_size == 12, "14 x 14 waits for level 46")
	farm._toggle_menu(&"building"); await wait(0.4); ok(find_button("Field") != null, "fields to place"); await shot("lf_building"); farm._menu.close(); await wait(0.3)

	# A field at a time.
	await start(save_of(16, {"plots": [{"col": 8, "row": 8, "state": "EMPTY", "crop": "", "planted_at": 0}]})); await shot("lf_16")
	farm._builder.start_placing(&"field"); await wait(0.7); await shot("lf_field")
	var fit: int = farm._builder.free_in(farm._marker.cells).size()
	ok(fit == 16 and find_button("Place") != null, farm._hint.text)
	await tap("Place"); await wait(0.7); ok(farm.plots.size() == 17, "16 more plots: %d" % farm.plots.size()); await shot("lf_field_2")
	for i in 40:
		if farm.mode != farm.Mode.PLACE: break
		farm._confirm(); await wait(0.05)
	ok(farm.plots.size() == 256 - 9 and farm.mode == farm.Mode.WORK, "the whole farm: %d. %s" % [farm.plots.size(), farm._hint.text])
	ok(farm._builder.find_spot(Vector2i.ONE) == Ground.NO_CELL and not farm._builder.has_room(), "full")

	# The largest farm, with everything planted.
	var army := []
	for i in 20: army.append(Zombie.new([&"shambo", &"brutus", &"pip", &"drizzle"][i % 4]).to_save())
	var now := Time.get_unix_time_from_system()
	strolls = true
	await start(save_of(32, {"army": army, "plots": field(32, "PLANTED", "garlic", now - 9000)}))
	ok(farm.plots.size() == 1024 - 6, "%d plots" % farm.plots.size())
	await frames(40); ok(farm.plots.values().all(func(plot: Plot) -> bool: return plot.state == Plot.State.GROWING), "all of them grow")
	ok(farm._view.screen_spot(farm.barn.position).distance_to(farm.get_viewport_rect().size / 2.0) < 700, "the barn is in sight"); await shot("lf_32")
	print("frame ms growing ", await frame_time())
	var view: float = farm._camera.zoom.x
	farm._view.zoom_at(Vector2(540, 1200), 0.01); await frames(2); await shot("lf_32_all")
	print("draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	ok(is_equal_approx(farm._view._zoom_for(8), view), "as close as on a small farm")
	var land: Rect2 = farm._ground.backdrop_rect()
	for col: int in [0, 31]:
		for row: int in [0, 31]: ok(land.grow(-200).has_point(FarmMap.to_world(Vector2(col, row))), "corner %d, %d is on the grass" % [col, row])
	for way: Vector2 in [Vector2.LEFT, Vector2.UP, Vector2.RIGHT, Vector2.DOWN]:
		for zoom: float in [0.01, 100.0]:
			farm._view.zoom_at(Vector2(540, 1200), zoom); farm._camera.position += way * 99999; farm._view.keep_in_view(); await frames(2)
			ok(land.grow(1).encloses(farm.get_canvas_transform().affine_inverse() * farm.get_viewport_rect()), "no way past the edge")
			await shot("lf_edge_%s_%s" % [way, zoom > 1.0])
	await turn(true); await wait(0.3); await shot("lf_32_side"); farm._view.zoom_at(Vector2(1200, 540), 0.01); await frames(2); await shot("lf_32_side_all")
	ok(farm._ground.backdrop_rect().encloses(Rect2(farm.get_canvas_transform().affine_inverse() * Vector2.ZERO, farm.get_viewport_rect().size / farm._camera.zoom)), "grass all around"); await turn(false)
	Daylight.forced_hour = 0.0; farm._follow_daylight(); await wait(0.3); await shot("lf_32_night"); Daylight.forced_hour = 12.0; farm._follow_daylight()
	farm._ground.snow = 1.0; await shot("lf_32_snow"); farm._ground.snow = 0.0; farm._ground.puddles = 1.0; await shot("lf_32_rain"); farm._ground.puddles = 0.0
	farm._view.fit_view()
	ok(is_equal_approx(farm._camera.zoom.x, view), "and back")

	# Ripe, and harvested by the farmer.
	for plot: Plot in farm.plots.values(): plot.planted_at = 0.0
	await frames(40); ok(farm._ripe_cells().size() == 1018, "all ripe"); await shot("lf_ripe")
	print("frame ms ripe ", await frame_time())
	var cell := Vector2i(6, 8)
	ok(farm._target_at(farm._view.screen_spot(farm.plots[cell].position + Vector2(0, 5))) == cell, "a tap finds its plot")
	print("target ms ", time(func() -> void: for i in 100: farm._target_at(Vector2(500, 1200))) / 100.0)
	farm.barn.extra_room = 2000; farm._chores.has_pace = true
	print("line up ms ", time(farm._harvest_all)); await shot("lf_line")
	var waiting: int = farm._chores.size()
	ok(waiting == 1018, "%d jobs waiting" % waiting)
	print("frame ms harvest ", await frame_time(120)); await shot("lf_harvest")
	var seconds := 2.0
	while farm._chores.is_busy() and seconds < 400.0: await wait(1.0); seconds += 1.0
	ok(farm.barn.stored() == 1018 and seconds < 180.0, "harvested in %d seconds: %s" % [seconds, farm._hint.text])
	ok(farm.plots.values().all(func(plot: Plot) -> bool: return not plot.is_lined_up), "no marks left")
	farm._level_panel.dismiss(); farm.inventory.add(&"garlic", 1000); farm._seeds.selected = &"garlic"
	print("plant all ms ", time(farm._plant_all)); ok(farm._chores.size() == 2001 and farm._chores.count_planting(&"garlic") == 1000, "plowing and planting until the seeds run out: %d" % farm._chores.size())
	seconds = 0.0
	while farm._chores.is_busy() and seconds < 400.0: await wait(1.0); seconds += 1.0
	ok(seconds < 260.0 and farm.inventory.amount(&"garlic") == 0, "planted in %d seconds, %d seeds left" % [seconds, farm.inventory.amount(&"garlic")])

	# The rest of what looks at every plot.
	print("save ms ", time(func() -> void: farm._saver.save_soon(); farm._saver.save_now()), " check ms ", time(farm._saver.look_for_news), " menus ms ", time(farm._show_inventory))
	print("new ways ms ", time(farm._paths._build)); farm._builder._moving_from = Rect2i(0, 0, 1, 1); farm._moving = farm.plots[Vector2i(0, 0)]; farm._moving.queue_free(); farm._builder.remove(); farm._stop()
	print("changed ways ms ", time(farm._paths.refresh), " a stroll ", time(func() -> void: for i in 20: farm._paths.stroll_spot(farm._farmer.position, farm._luck)) / 20.0,
		" a route ", time(func() -> void: for i in 20: farm._paths.route(Vector2.ZERO, FarmMap.to_world(Vector2(31, 31)), true)) / 20.0)
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.farm_size == 32 and farm.plots.size() == 1017 and farm.plots[Vector2i(31, 31)].crop_id in [&"garlic", &""], "saved")

	# Helpers do it all while the player is away.
	strolls = false; shows_news = true
	army = []
	for type: StringName in [&"shambo", &"brutus", &"pip", &"drizzle"]:
		var zombie := Zombie.new(type); zombie.is_helping = true; army.append(zombie.to_save())
	await start(save_of(32, {"army": army, "saved_at": now - 30000, "plots": field(32, "READY", "garlic")})); await wait(0.5)
	ok(farm._homecoming_panel.visible and farm.barn.stored() == 1018, "the helpers bring in everything: %d" % farm.barn.stored()); await shot("lf_home")
	ok(farm.plots[Vector2i(0, 0)].is_growing() and farm.plots[Vector2i(0, 0)].is_watered, "and plant again")
	farm._homecoming_panel.dismiss(); farm.inventory.gold = 9000000; await wait(0.4)
	print("rich soil ms ", time(func() -> void: farm._care.improve_soil(Soil.RICH, 9999)))
	farm._care.improve_soil(Soil.GOLDEN, 500)
	ok(farm._care.soils()[0] == 0 and farm._care.soils()[2] == 500, "better soil for all plots at once: %s" % [farm._care.soils()])
	farm._view.show_new_land(); await wait(1.0); print("frame ms soils ", await frame_time()); await shot("lf_soils")
	finish()

extends "res://tests/base.gd"
## The player's land and the wild land around it: who stays where, what a tap out there says,
## the forest, and how close the view comes.
func on_land(p: Vector2) -> bool:
	var c: Vector2 = load("res://scripts/paths.gd")._to_points(p) / 4.0
	return minf(c.x, c.y) > -0.51 and maxf(c.x, c.y) < farm.farm_size - 0.49
func plants(only := "") -> Array:
	var all := []
	for forest in farm._forests: for patch in forest._patches.values(): all.append_array(patch._plants)
	return all
func _initialize() -> void:
	strolls = true
	var plots := []
	for c in 6: for r in 6: if c > 1 or r > 1: plots.append({"col": c, "row": r, "state": "EMPTY", "crop": "", "planted_at": 0.0})
	await start({"farm_size": 6, "guide_done": true, "level": 30, "gold": 90000, "farmer": "man", "present_day": "2099-01-01", "owned": {"silo": 2}, "barn": {"col": 0, "row": 0, "crops": {}}, "plots": plots})
	for i in 5: farm.army.add(Zombie.new([&"brutus", &"tommy", &"corny"][i % 3]))
	farm._bring_dog(); farm._bring_cat(); await wait(0.2)
	Engine.time_scale = 4.0
	var lost := 0
	for i in 400:
		await process_frame
		for f in farm.figures(): if not on_land(f.position): lost += 1
	Engine.time_scale = 1.0
	ok(lost == 0, "everyone stays on a farm full of plots (%d)" % lost); await shot("land_full")
	# Messages.
	var outside: Vector2 = at(Vector2i(6, 8))
	farm._hint.text = "-"; await click(outside); ok(farm._hint.text == "-", "a tap on the forest says nothing: " + farm._hint.text)
	await drag(outside, outside + Vector2(60, 60)); ok(farm._hint.text == "-", "nor does looking around")
	farm.plots[Vector2i(5, 5)].queue_free(); farm.plots.erase(Vector2i(5, 5)); farm.layout += 1
	farm._builder.start_placing(&"silo"); await wait(0.8); await click(at(Vector2i(7, 5))); ok("isn't yours" in farm._hint.text, "but it does while placing: " + farm._hint.text); await shot("land_says")
	await drag(at(farm._marker.cells.position), at(Vector2i(8, 5))); ok("isn't yours" in farm._hint.text and farm._marker.cells.position.x == 5, "and while dragging past the edge")
	await drag(at(Vector2i(5, 5)), at(Vector2i(4, 5))); ok("in the way" in farm._hint.text, "and stops back on the farm"); farm._stop()
	farm._builder.start_placing(&"plot"); await wait(0.8); await click(at(Vector2i(7, 5))); ok("isn't yours" in farm._hint.text and farm.placing == &"plot", "plots too"); farm._stop()
	farm._builder.start_editing(); await click(at(Vector2i(3, 5))); farm._hint.text = "-"; await click(at(Vector2i(3, 7))); ok("isn't yours" in farm._hint.text, "and while moving something"); farm._cancel(); farm._stop()
	# The forest.
	var count := plants().size()
	ok(count > 3000 and plants().all(func(p: Array) -> bool: return not on_land(p[1])), "%d plants, none on the farm" % count)
	var gone: Array = farm._forests[1].plant_on(Vector2i(6, 2)); ok(gone in plants(), "something grows beside the farm")
	farm._expand(); await wait(0.3); ok(farm.farm_size == 7 and not gone in plants() and plants().all(func(p: Array) -> bool: return not on_land(p[1])), "new land is cleared")
	ok(farm._forests[1].get_children().any(func(c: Node) -> bool: return c.get("done") != null), "while the player watches"); await shot("land_new"); await wait(1.5)
	ok(farm._forests[1].get_children().all(func(c: Node) -> bool: return c.get("done") == null), "and then it is gone")
	for kind: StringName in farm._forests[0].PLANTS: ok(farm._forests[0].PLANTS[kind]["part"].end.x <= farm._forests[0]._art.get_width(), "%s is in the picture" % kind)
	load("res://scripts/seasons.gd").forced = &"winter"; farm._follow_daylight(); await wait(0.2); farm._season_panel.dismiss(); await wait(0.4)
	ok("winter" in farm._forests[0]._art.resource_path, "with snow in winter"); await shot("land_winter")
	var summer: Texture2D = load("res://assets/sprites/terrain/wild.png"); ok(farm._forests[0]._art.get_size() == summer.get_size(), "in the same places")
	load("res://scripts/seasons.gd").forced = &"summer"; farm._follow_daylight(); ok("winter" not in farm._forests[0]._art.resource_path, "and without it in summer")
	# Closer.
	var middle: Vector2 = farm.get_viewport_rect().size / 2.0
	farm._view.zoom_at(middle, 99.0); ok(is_equal_approx(farm._camera.zoom.x, farm._view.CLOSEST_ZOOM) and farm._view.CLOSEST_ZOOM > 1.5, "zooms in to %.2f" % farm._camera.zoom.x); await shot("land_close")
	await turn(true); ok(farm._camera.zoom.x <= farm._view.CLOSEST_ZOOM + 0.001, "also after turning"); await turn(false)
	# A large farm.
	await start({"farm_size": 32, "guide_done": true, "level": 100, "farmer": "man", "present_day": "2099-01-01"})
	var t := Time.get_ticks_usec(); farm._forests[0]._farm_size = 0; farm._forests[0].surround(32, farm._ground.land_around(32)); print("forest ms ", (Time.get_ticks_usec() - t) / 1000.0)
	farm._view.zoom_at(middle, 0.01); await shot("land_large"); ok(plants().size() > 1000, "%d plants around the largest farm" % plants().size())
	finish()

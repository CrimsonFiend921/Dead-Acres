extends "res://tests/base.gd"
## The game opens close to the farmer, on small and large farms and either way up.
func look(size: int, sideways: bool, name: String) -> void:
	await start({"farm_size": size, "level": 30, "gold": 9000, "guide_done": true, "present_day": "2099-01-01", "farmer": "man", "trophies": Array(load("res://scripts/trophies.gd").ALL.keys()),
		"structures": [{"id": "shop", "col": 1, "row": 0, "flipped": false}],
		"barn": {"col": size - 3, "row": size - 3, "crops": {}}})
	if sideways: await turn(true)
	var screen: Vector2 = farm.get_viewport_rect().size
	var fit: float = farm._view._zoom_for(8)
	ok(farm._camera.zoom.x > fit * 1.3 and farm._camera.zoom.x <= farm._view.MAX_ZOOM + 0.001, "%s: closer, %.2f instead of %.2f" % [name, farm._camera.zoom.x, fit])
	var at: Vector2 = farm._view.screen_spot(farm._farmer.position)
	ok((at - screen / 2.0).abs() < Vector2(screen.x * 0.12, screen.y * 0.12), "%s: on the farmer, %s of %s" % [name, at, screen])
	await shot("open_" + name)
	farm._view.zoom_at(screen / 2.0, 0.01); ok(farm._camera.zoom.x < fit, "%s: and out again" % name)
	if sideways: await turn(false)
func _initialize() -> void:
	opens_close = true
	await look(5, false, "new"); await look(8, false, "middle"); await look(20, false, "large"); await look(8, true, "side"); await look(20, true, "large_side")
	# Placing something keeps the view as close as it is, and shows where it goes.
	await start({"farm_size": 8, "level": 30, "gold": 9000, "guide_done": true, "present_day": "2099-01-01", "farmer": "man", "trophies": Array(load("res://scripts/trophies.gd").ALL.keys()), "owned": {"silo": 1}})
	var close: float = farm._camera.zoom.x
	farm._builder.start_placing(&"silo"); await wait(1.4); await shot("open_place")
	ok(is_equal_approx(farm._camera.zoom.x, close), "placing doesn't zoom out")
	ok(farm.get_viewport_rect().has_point(farm._view.screen_spot(FarmMap.center_of(farm._marker.cells))), "and what is placed is in sight")
	finish()

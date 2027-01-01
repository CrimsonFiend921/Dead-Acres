extends "res://tests/base.gd"
# Real touches through Input, the way a phone sends them.
func touch(p: Vector2, index := 0, hold := 4) -> void:
	var win: Vector2 = root.get_final_transform() * p
	for down in [true, false]:
		var e := InputEventScreenTouch.new(); e.index = index; e.position = win; e.pressed = down
		Input.parse_input_event(e); await frames(hold)
func plant(cell: Vector2i) -> void:
	farm._builder.start_placing(&"plot"); await wait(0.6); await touch(at(cell)); farm._cancel(); await wait(0.2); farm.hold_seed(true)
	print("  placed: ", farm.plots.has(cell), " | ", farm._hint.text.replace("\n", " "))
	await touch(at(cell)); await wait(0.3); await touch(at(cell)); await wait(0.3)
	print("  planted: ", farm.plots[cell].state if farm.plots.has(cell) else -1, " | ", farm._hint.text.replace("\n", " "))
func ripen(cell: Vector2i) -> void:
	farm.plots[cell].planted_at -= 31; await wait(0.3)
func _initialize() -> void:
	# 1. brand-new farm, barn first
	await start({}); farm._builder.start_placing(&"barn"); await wait(0.6)
	await tap("Place"); await wait(0.5); print("barn: ", farm.barn != null)
	var c := Vector2i(2, 2) if not farm.barn_cells.has_point(Vector2i(2,2)) else Vector2i(3, 3)
	await plant(c); await shot("h_grow"); await ripen(c); await shot("h_ripe")
	await touch(at(c)); await wait(0.3)
	ok(farm.records.count(&"crops_harvested") == 1, "new farm, tap the soil: " + farm._hint.text)
	await touch(at(c)); await wait(.3); await touch(at(c)); await wait(0.3); await ripen(c)
	await touch(at(c) + PlotSign.RIPE_CENTER * farm._camera.zoom.x); await wait(0.3)
	ok(farm.records.count(&"crops_harvested") == 2, "tap the green check: " + farm._hint.text.replace("\n"," ")); farm._stop()
	if true:
		await touch(at(c)); await wait(.3); await touch(at(c)); await wait(0.3); await ripen(c)
		await touch(at(c) + Vector2(0,-75) * farm._camera.zoom.x); await wait(0.3)
		ok(farm.records.count(&"crops_harvested") == 3, "tap the crop's face: " + farm._hint.text.replace("\n"," ")); farm._stop()
	# tap a growing crop shows the time, then it goes away
	await touch(at(c)); await wait(.3); await touch(at(c)); await wait(1)
	ok(not farm.plots[c]._sign.visible, "no timer by itself"); await shot("h_quiet"); farm.plots[c].planted_at -= 10; await wait(0.2); await shot("h_quiet2")
	await touch(at(c) + Vector2(0,-60) * farm._camera.zoom.x); await wait(0.2); ok(farm.plots[c]._sign.visible, "tap shows it: " + farm._hint.text); await shot("h_peek")
	await wait(5); ok(not farm.plots[c]._sign.visible, "and it goes away")
	# 2. no barn
	await start({}); await plant(c); await ripen(c); await touch(at(c)); await wait(0.6); await shot("h_nobarn2")
	ok(farm.mode == farm.Mode.PLACE and farm.placing == &"barn", "offers the barn: " + farm._hint.text.replace("\n", " "))
	await tap("Place"); await wait(0.5); ok(farm.barn != null and farm.records.count(&"crops_harvested") == 1, "barn placed, carrot in it: " + farm._hint.text); await shot("h_done")
	# 3. after a pinch whose release got lost
	await start({}); farm._fingers[1] = Vector2(100, 100); await plant(Vector2i(3,3)); ok(farm.plots.has(Vector2i(3,3)) and farm.plots[Vector2i(3,3)].is_growing(), "taps work after a lost finger")
	# 4. saved farm with a full field of ripe carrots, tap each face
	farm._builder.add_barn(Rect2i(0,0,2,2)); 
	for p in farm.plots.values(): p.queue_free()
	farm.plots.clear()
	for x in range(0,4): for y in range(2,4):
		var p = farm._builder.add_plot(Vector2i(x,y)); p.set_state(4, &"carrot")
	await wait(0.2); await shot("h_field"); var n := 0
	for cell in farm.plots.keys():
		await touch(at(cell) + Vector2(0,-60) * farm._camera.zoom.x); await wait(0.1)
	n = farm.plots.values().filter(func(p): return p.state == 4).size()
	ok(n == 0, "every face harvests, left %d" % n)
	for p in farm.plots.values(): p.set_state(4, &"carrot")
	var a: Vector2 = at(Vector2i(0,2)) + Vector2(0,-60)*farm._camera.zoom.x; var b: Vector2 = at(Vector2i(3,2)) + Vector2(0,-60)*farm._camera.zoom.x
	await drag(a, b); ok(farm.plots[Vector2i(0,2)].state != 4 and farm.plots[Vector2i(3,2)].state != 4, "swipe over faces")
	finish()

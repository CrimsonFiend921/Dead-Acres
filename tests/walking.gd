extends "res://tests/base.gd"
# Nobody walks through buildings, fences, decorations or plots, on any farm.
var worst := {}
func plot(c: int, r: int, state := "READY") -> Dictionary: return {"col": c, "row": r, "state": state, "crop": "pumpkin" if state == "READY" else "", "planted_at": 0.0}
# What a spot is on: a building's cells, counted a bit smaller, or a fence that is not being jumped.
func inside(p: Vector2) -> StringName:
	var w := p / (FarmMap.TILE / 2.0); var c := Vector2(w.y + w.x, w.y - w.x) / 2.0; var cell := Vector2i(c.round())
	if farm.structures.has(cell):
		var s = farm.structures[cell]; var off := c - Vector2(cell)
		if s.id == &"gate" and absf((off.x if s.flipped else off.y)) < 0.2: return &""
		return s.id if maxf(absf(off.x), absf(off.y)) < 0.45 else &""
	return &"barn" if farm.barn_cells.has_point(cell) else &""
func watch(seconds: float, what: String) -> void:
	var hits := {}
	for i in int(seconds * 60):
		await process_frame
		for f in farm.figures():
			var on := inside(f.position)
			if on != &"" and f.z_index == 0 and absf(f.scale.y) > 0.9 * absf(f.scale.x): hits[on] = hits.get(on, 0) + 1
	ok(hits.is_empty(), "%s: nobody inside anything %s" % [what, hits])
func put(id: StringName, c: int, r: int, flipped := false) -> void:
	var span: Vector2i = load("res://scripts/structure.gd").CATALOG[id].get("span", Vector2i.ONE)
	farm._builder.add_structure(id, Rect2i(Vector2i(c, r), span), flipped)
func _initialize() -> void:
	strolls = true; takes_time = true
	var plots := []
	for c in range(3, 6): for r in range(4, 7): plots.append(plot(c, r))
	await start({"farm_size": 9, "guide_done": true, "gold": 900, "level": 20, "seeds": {"carrot": 9}, "barn": {"col": 0, "row": 0, "crops": {}}, "plots": plots})
	put(&"farmhouse", 3, 0); put(&"greenhouse", 6, 0); put(&"silo", 0, 3); put(&"well", 2, 5); put(&"windmill", 0, 6); put(&"kitchen", 7, 3); put(&"fountain", 4, 3)
	put(&"oak_tree", 1, 8); put(&"dead_tree", 6, 5); put(&"grave", 7, 5); put(&"grave", 8, 6); put(&"lamp_post", 2, 2); put(&"golden_shambo", 5, 8); put(&"hay_bale", 6, 7); put(&"topiary", 8, 8)
	for i in 8: farm.army.add(Zombie.new([&"brutus", &"tommy", &"corny", &"shambo"][i % 4]))
	farm._show_army(); farm._bring_dog(); await wait(0.5)
	for f in farm.figures(): ok(inside(f.position) == &"", "starts on free ground")
	Engine.time_scale = 3.0
	await watch(12, "a crowded farm"); Engine.time_scale = 1.0; await shot("k_crowd"); Engine.time_scale = 3.0
	for z in farm.army.zombies: z.is_helping = true
	await watch(10, "at work"); Engine.time_scale = 1.0; await shot("k_work")
	# The farmer reaches every plot.
	for c in farm.plots: farm.plots[c].clear_crop() if farm.plots[c].has_method("clear_crop") else null
	for z in farm.army.zombies: z.is_helping = false
	var spots := {}
	for c in farm.plots:
		var takes: float = farm._farmer.work_by(Rect2i(c, Vector2i.ONE), &"dig"); await watch(maxf(1.4, takes + 0.3), "to plot %s" % c); spots[c] = farm._farmer.position
		ok(farm._farmer.position.distance_to(farm.plots[c].position) < 150, "beside the plot %d" % farm._farmer.position.distance_to(farm.plots[c].position))
	# Building where someone stands.
	var f = farm._farmer; f.position = FarmMap.to_world(Vector2(7, 7)); put(&"rock", 7, 7); await wait(1.5)
	ok(inside(f.position) == &"", "steps out of the way")
	var dog = farm.dog; dog._rest(); dog.position = FarmMap.to_world(Vector2(3, 8)); put(&"rock", 3, 8); await wait(1.5); ok(inside(dog.position) == &"", "so does the dog")
	# A pen with a gate, and a plot behind a fence.
	for s in farm.structures.values(): if is_instance_valid(s): s.queue_free()
	farm.structures.clear()
	for c in farm.plots: farm.plots[c].queue_free()
	farm.plots.clear(); farm._builder.add_plot(Vector2i(6, 5))
	for i in range(3, 8):
		if i == 5: put(&"gate", 4, i)
		else: put(&"fence", 4, i)
		put(&"fence", 8, i)
	for i in range(5, 8): put(&"fence", i, 3, true); put(&"fence", i, 7, true)
	await wait(0.2)
	var pen := Rect2i(5, 4, 3, 3); var z = farm._walkers.values()[0]; z.position = FarmMap.to_world(Vector2(5, 4)); z._stroll()
	f.position = FarmMap.to_world(Vector2(2, 6)); f.work_by(Rect2i(6, 5, 1, 1), &"dig"); var opened := false
	for i in 90: await process_frame; opened = opened or farm.structures[Vector2i(4, 5)].is_open; if farm.structures[Vector2i(4, 5)]._opened > 0.9: await shot("k_gate")
	ok(opened and f.position.distance_to(farm.plots[Vector2i(6, 5)].position) < 150, "through the gate")
	await watch(6, "a pen"); await shot("k_pen")
	var g = farm.structures[Vector2i(4, 5)]; farm._builder._lift_structure(g); g.queue_free(); put(&"fence", 4, 5); await wait(1)
	for w in farm._walkers.values(): w._is_working = false; w._rest(); w.position = FarmMap.to_world(Vector2(5.5, 4.0))
	await wait(0.1)
	for w in farm._walkers.values(): w._rest(); w._stroll()
	Engine.time_scale = 3.0; await watch(8, "a closed pen"); Engine.time_scale = 1.0
	ok(farm._walkers.values().all(func(w) -> bool: return pen.has_point(FarmMap.to_cell(w.position))), "zombies stay in a closed pen"); await shot("k_closed")
	f.position = FarmMap.to_world(Vector2(2, 6)); f.work_by(Rect2i(6, 5, 1, 1), &"dig"); var jumped := false
	for i in 90:
		await process_frame
		if f.z_index == 1 and not jumped: jumped = true; await frames(8); await shot("k_jump")
	ok(jumped and f.position.distance_to(farm.plots[Vector2i(6, 5)].position) < 150, "the farmer jumps the fence")
	# Walled in completely.
	for x in range(5, 8): for y in range(4, 7): if Vector2i(x, y) != Vector2i(6, 5): put(&"silo", x, y)
	f.position = FarmMap.to_world(Vector2(2, 6)); await wait(0.3); f.work_by(Rect2i(6, 5, 1, 1), &"dig"); await wait(1.2)
	ok(f.position.distance_to(farm.plots[Vector2i(6, 5)].position) < 150 and is_equal_approx(f.scale.y, absf(f.scale.x)), "even behind walls"); await shot("k_walls")
	await click(at(Vector2i(6, 5))); await wait(2.5); ok(farm.plots[Vector2i(6, 5)].state == Plot.State.PLOWED, "and the job gets done")
	var t := Time.get_ticks_usec()
	for i in 20: farm._paths.stroll_spot(farm._farmer.position, farm._luck)
	print("stroll ms ", (Time.get_ticks_usec() - t) / 20000.0); t = Time.get_ticks_usec(); farm._paths._build(); print("build ms ", (Time.get_ticks_usec() - t) / 1000.0)
	finish()

extends "res://tests/base.gd"
# A player who only does what the hand of a guided first try says.
var last := ""
func say() -> void:
	var t: String = farm._guide._text.text if farm._guide.visible else "-"
	if t != last: print("  > ", t)
	last = t
func follow(id: StringName, until: Callable, limit := 40) -> void:
	for other: StringName in farm._lessons.walks.ALL: if other != id: farm._guide.mark_seen(other)
	farm._guide._queue.clear(); farm._lessons.walks._next_at = 0
	for i in limit:
		if until.call(): break
		await wait(0.4); say()
		if i == 0: ok(farm._lessons.walks.current == id and farm._guide.visible, "%s begins" % id); await shot(String(id))
		if farm._menu.current != &"" and i > 0: await shot("%s_%d" % [id, i])
		if farm._guide.pointer.visible and farm._guide.visible:
			var r: Rect2 = farm._guide.pointer.target
			await click(r.get_center() + (Vector2(0, 14) if r.size == Vector2.ZERO else Vector2.ZERO))
		if not until.call(): farm._guide._queue.clear()
	ok(until.call(), "%s: done by following the hand" % id)
	if id == &"walk_job": ok("job" in farm._zombie_panel._tip.text, "the window says how"); await shot("walk_job_panel"); farm._zombie_panel._job.pressed.emit()
	for step: String in {&"walk_kitchen": ["Cook"], &"walk_greenhouse": ["Buy", "Grow"]}.get(id, []):
		if find_button(step): find_button(step).pressed.emit(); await wait(0.3)
	if id == &"walk_order": farm._order_panel.fill_pressed.emit(0)
	if id == &"walk_feeding": farm._zombie_panel.feed_pressed.emit(farm.army.zombies[0], &"carrot")
	if id == &"walk_goal": farm.goals.collect(farm.goals.reached()[0])
	for d in farm._hud.get_children(): if d is Dialog and d.visible: d.dismiss()
	farm._menu.close(); await wait(0.8); say()
	ok(farm._lessons.walks.current == &"" and farm._guide._tip == id, "and summed up"); farm._guide.mark_seen(id); await wait(0.2)
func open(more := {}) -> void:
	var save := {"farm_size": 6, "guide_done": true, "level": 8, "gold": 500, "farmer": "man", "present_day": "2099-01-01", "records": {"crops_harvested": 30, "gold_earned": 300, "zombies_grown": 3, "invasions_won": 1},
		"barn": {"col": 0, "row": 0, "crops": {"carrot": 30}}, "structures": [{"id": "shop", "col": 3, "row": 0, "flipped": false}], "tips_seen": load("res://scripts/guide.gd").TIPS.keys().filter(func(t: StringName) -> bool: return not t.begins_with("walk_"))}
	await start(save.merged(more, true)); farm._guide.is_done = true; await wait(0.3)
func plot(c: int, r: int, state := "PLOWED", crop := "") -> Dictionary: return {"col": c, "row": r, "state": state, "crop": crop, "planted_at": Time.get_unix_time_from_system(), "grow_seconds": 900.0}
func _initialize() -> void:
	teaches = true; holds_seed = false
	await open({"plots": [plot(2, 4)]})
	await follow(&"walk_seeds", func() -> bool: return farm.plots[Vector2i(2, 4)].crop_id not in [&"", &"carrot"])
	await open({"owned": {"well": 1}, "plots": [plot(2, 4)]})
	await follow(&"walk_build", func() -> bool: return farm._has(&"well"))
	await open(); for i in 3: farm.army.add(Zombie.new(&"shambo"))
	await follow(&"walk_job", func() -> bool: return farm._zombie_panel.visible or farm._zombie_panel.has_tip())
	# Changing a zombie: with nothing but a grave, and with a crop there already.
	for with_crop: bool in [false, true]:
		await open({"structures": [{"id": "shop", "col": 3, "row": 0, "flipped": false}, {"id": "grave", "col": 3, "row": 4, "flipped": false}], "plots": [plot(2, 4, "GROWING", "carrot")] if with_crop else [plot(0, 5)]})
		await follow(&"walk_changing", func() -> bool: return not farm.structures[Vector2i(3, 4)].is_empty())
		ok(farm.structures[Vector2i(3, 4)].mutation != &"", "the first change always works")
		ok(Neighbors.beside(Vector2i(3, 4)).any(func(c: Vector2i) -> bool: return farm.plots.has(c) and farm.plots[c].crop_id != &""), "with a crop beside the grave")
	await open({"farm_size": 5}); await follow(&"walk_land", func() -> bool: return farm.farm_size == 6)
	await open(); await follow(&"walk_goal", func() -> bool: return farm._goals_panel.visible)
	await open({"gold": 700}); await follow(&"walk_pets", func() -> bool: return farm._has(&"dog_house"))
	var with := func(id: String) -> Dictionary: return {"level": 12, "barn": {"col": 0, "row": 0, "crops": {"carrot": 40, "tomato": 20, "corn": 20, "potato": 20, "pumpkin": 20}}, "structures": [{"id": "shop", "col": 3, "row": 0, "flipped": false}, {"id": id, "col": 3, "row": 4, "flipped": false}]}
	await open(with.call("order_board")); var few: Dictionary[StringName, int] = {&"carrot": 2}; farm.orders.list[0]["wants"] = few; await follow(&"walk_order", func() -> bool: return farm._hud.get_children().any(func(d: Node) -> bool: return d is Dialog and d.visible))
	await open(with.call("kitchen")); await follow(&"walk_kitchen", func() -> bool: return farm._hud.get_children().any(func(d: Node) -> bool: return d is Dialog and d.visible))
	await open(with.call("greenhouse")); await follow(&"walk_greenhouse", func() -> bool: return farm._hud.get_children().any(func(d: Node) -> bool: return d is Dialog and d.visible))
	await open(); farm.army.add(Zombie.new(&"shambo")); await follow(&"walk_feeding", func() -> bool: return farm._zombie_panel.visible)
	finish()

extends "res://tests/base.gd"
## Goals without an end, mixed harvests, the one-tap buttons, and the list of what waits.
const TROPHIES := ["green_thumb", "good_neighbor", "raider", "full_house", "master_chef", "zombie_expert", "money_bags", "boss_beater", "harvest_hero", "star_trainer", "land_owner", "legend", "old_hand", "wave_breaker", "courier", "millionaire", "top_rank", "moonstruck", "immortal"]


func count(state: int) -> int: return farm.plots.values().filter(func(p: Node) -> bool: return p.state == state).size()


func _initialize() -> void:
	holds_seed = false
	var army := ["shambo", "brutus", "drizzle"].map(func(kind: String) -> Dictionary: return Zombie.new(StringName(kind)).to_save())
	var plots := range(20).map(func(i: int) -> Dictionary: return {"col": 1 + i % 5, "row": 4 + i / 5, "state": "PLOWED", "crop": "", "planted_at": 0})
	var data := {"farm_size": 10, "level": 30, "gold": 5000, "brains": 5000, "barn_level": 2, "farmer": "man", "army": army, "energy": 100, "trophies": TROPHIES, "guide_done": true, "owned": {"corn": 60, "tomato": 60},
		"barn": {"col": 0, "row": 0, "crops": {}}, "structures": [{"id": "order_board", "col": 8, "row": 0, "flipped": false}, {"id": "shop", "col": 6, "row": 0, "flipped": false}], "plots": plots}
	await start(data)
	# Goals go on after the last step.
	farm.records._counts[&"shambo_wins"] = 200; farm.goals._collected[&"shambos"] = 2
	ok(farm.goals.current(&"shambos")[0] == 10 and farm.goals.extra_round(&"shambos") == 1, "after 5 comes 10")
	farm._open_goals(); farm._goals_panel._show_page(&"goals"); await wait(0.4); await shot("lg_goals")
	var gold: int = farm.inventory.gold; farm._collect_goal(&"shambos")
	ok(farm.inventory.gold - gold == maxi(300, Rewards.crops_worth(15)) and farm.goals.current(&"shambos")[0] == 20, "paid again, then 20")
	for i in 20: farm._collect_goal(&"shambos")
	ok(farm.goals.current(&"shambos")[0] == 320 and not farm.goals.is_reached(&"shambos"), "up to what was reached"); farm._goals_panel.dismiss(); await wait(0.3)
	# Mixed harvest
	ok(MixedHarvest.needs(20) == 1 and MixedHarvest.needs(400) == 20 and MixedHarvest.needs(1000) == 20, "more of each on a large farm")
	var cells: Array = farm.plots.keys(); var crops := [&"carrot", &"corn", &"tomato"]
	var before: float = farm._harvest_bonus(cells[0])
	for i in 3: farm.plots[cells[i]].set_state(Plot.State.READY, crops[i]); farm._work(cells[i])
	ok(farm.mixed_harvest.count() == 3 and "9%" in farm._hint.text and absf(farm._harvest_bonus(cells[0]) - before - 0.09) < 0.001, "three crops, 9%% more: " + farm._hint.text)
	farm.plots[cells[0]].set_state(Plot.State.READY, &"corn"); farm._work(cells[0]); ok(farm.mixed_harvest.count() == 3, "the same one counts once")
	# One-tap buttons
	farm._toggle_menu(&"store"); farm._store.show_tab("Shortcuts"); await wait(0.4); await shot("lg_shortcuts")
	await tap("Harvest, plant & water bundle"); await wait(0.4); await shot("lg_bundle"); ok(farm.shortcuts.price(&"all_shortcuts") == 1200, "all for 1200")
	await tap("Harvest all"); await tap("Buy"); await wait(0.2)
	ok(farm.inventory.brains == 4510 and farm.shortcuts.has(&"harvest_all"), "500 brains for one"); ok(farm.shortcuts.price(&"all_shortcuts") == 800, "800 for the other two")
	farm._buy_shortcut(&"harvest_all"); ok(farm.inventory.brains == 4510, "only once"); farm._menu.close(); await wait(0.6); await shot("lg_one_button")
	for cell: Vector2i in cells: farm.plots[cell].set_state(Plot.State.READY, &"corn")
	await wait(0.7); await shot("lg_ripe"); await tap("Harvest All"); await wait(0.2)
	ok(count(Plot.State.READY) == 0 and count(Plot.State.GROWING) + count(Plot.State.PLANTED) == 0, "one tap harvests everything")
	farm._toggle_menu(&"store"); farm._store.show_tab("Shortcuts"); await wait(0.3); await tap("Harvest, plant & water bundle"); await tap("Buy"); await wait(0.2); farm._menu.close(); await wait(0.7); await shot("lg_round")
	ok(farm.inventory.brains == 3710 and find_button("Harvest All") == null, "one button for all")
	for i in 12: farm.plots[cells[i]].set_state(Plot.State.READY, &"tomato")
	farm._seeds.select(&"corn"); await wait(0.7); await tap("All Shortcuts"); await wait(3.0); await shot("lg_after")
	ok(farm.plots.values().all(func(p: Node) -> bool: return p.is_growing() and p.crop_id == &"corn" and p.is_watered), "harvested, planted and watered")
	farm._chores.has_pace = true; for cell: Vector2i in cells: farm.plots[cell].set_state(Plot.State.READY, &"corn")
	await wait(0.7); await tap("All Shortcuts"); await wait(1.0); Engine.time_scale = 8.0
	for i in 60:
		if farm._chores.is_busy() or not farm._rounds._to_do.is_empty(): await wait(2.0)
	await wait(3.0); Engine.time_scale = 1.0
	ok(farm.plots.values().all(func(p: Node) -> bool: return p.is_growing() and p.is_watered), "also at the farmer's own pace"); farm._chores.has_pace = false
	# What waits
	for i in 5: farm.plots[cells[i]].set_state(Plot.State.READY, &"corn")
	farm.barn.crops.clear(); farm.orders.daily = {}; for id: StringName in farm.CROPS: farm.barn.crops[id] = 15
	await wait(1.2); var lines: Array = farm._waiting.lines().map(func(line: Dictionary) -> String: return line["text"]);
	ok("Crops ready to harvest: 5" in lines and "Orders you can fill: 3" in lines, "it knows"); ok(farm._waiting_button.text == str(lines.size()), "and counts them")
	await tap("Waiting"); await wait(0.5); await shot("lg_waiting"); await tap("Orders you can fill_ 3"); await wait(0.5)
	ok(farm._order_panel.visible and not farm._waiting_panel.visible, "a tap leads there"); farm._order_panel.dismiss(); await wait(0.3)
	await tap("Waiting"); await wait(0.4); await tap("Crops ready to harvest_ 5"); await wait(0.3)
	ok(not farm._waiting_panel.visible, "and to the crops")
	await turn(true); await wait(0.7); await shot("lg_side"); await turn(false)
	for tip in [&"waiting", &"mixed_harvest", &"shortcuts"]: farm._hint.text = Guide.TIPS[tip]; await wait(0.1)
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.shortcuts.has(&"all_shortcuts") and farm._icons.field._buttons[&"all_shortcuts"].visible and farm.mixed_harvest.count() == 3 and farm.goals.current(&"shambos")[0] == 320, "saved")
	var again: Dictionary = load("res://scripts/new_farm.gd").save_of(farm, [] as Array[StringName]); ok(again["shortcuts"].size() == 3, "kept on a new farm")
	finish()

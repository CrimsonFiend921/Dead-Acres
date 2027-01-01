extends "res://tests/base.gd"
## Levels 22 to 40 and what they open up.


func _initialize() -> void:
	var barn := {"col": 0, "row": 0, "crops": {"chili": 5, "tomato": 5, "eggplant": 3, "garlic": 3, "potato": 9, "pumpkin": 3, "corn": 2}}
	var save := {"farm_size": 8, "level": 21, "early_level": 0, "xp": 21290, "gold": 40000, "barn": barn, "barn_level": 2, "present_day": "2099-01-01",
		"plots": [{"col": 3, "row": 3, "state": "READY", "crop": "corn", "planted_at": 0, "grow_seconds": 60},
			{"col": 4, "row": 3, "state": "EMPTY", "crop": "", "planted_at": 0, "grow_seconds": 0}, {"col": 4, "row": 4, "state": "PLOWED", "crop": "", "planted_at": 0, "grow_seconds": 0}, {"col": 3, "row": 4, "state": "EMPTY", "crop": "", "planted_at": 0, "grow_seconds": 0}],
		"structures": [{"id": "kitchen", "col": 2, "row": 5, "flipped": false}]}
	await start(save)
	# The page with every level.
	await click(farm._level.get_global_rect().get_center())
	await wait(0.4)
	ok(farm._levels_panel.visible and farm._levels_panel._page == 2, "a tap on the level opens the page with the next one")
	await shot("l_levels")
	for page in 3:
		await click(farm._levels_panel._turn.get_global_rect().get_center())
		await shot("l_levels_%d" % page)
	farm._levels_panel.dismiss()
	await wait(0.3)
	# Too early for the next land, barn and tool.
	farm._expand()
	farm._upgrade_barn()
	ok(farm.farm_size == 8 and farm.barn.level == 2 and farm.inventory.gold == 40000, "more land and the fourth barn wait for their levels")
	farm._toggle_menu(&"upgrade")
	await wait(0.4)
	ok(farm._upgrades._cards[&"land_9"].disabled and find_button("Buy") == null and farm._upgrades._cards[&"land_9"].is_locked(), "land is locked: " + farm._upgrades.bar._about.text)
	await shot("l_land")
	farm._toggle_menu(&"shop")
	farm._shop.show_tab("Farm")
	await wait(0.4)
	await shot("l_store_11")
	farm._shop.show_tab("Seeds")
	await wait(0.1)
	await shot("l_seeds_11")
	farm._menu.close()
	var brains: int = farm.inventory.brains
	farm._gain_xp(100)
	await wait(0.6)
	ok(farm.experience.level == 22 and farm.inventory.brains == brains + 1, "level 22: %s" % farm.experience.title())
	await shot("l_up")
	farm._level_panel.dismiss()
	farm.inventory.gold = 40000
	farm._expand()
	ok(farm.farm_size == 9 and farm.inventory.gold == 35000, "9 x 9")
	var xp: int = -farm.experience.points
	for level in range(22, 40):
		xp += Experience.to_next(level)
	farm._gain_xp(xp)
	farm.inventory.gold = 35000
	await wait(0.4)
	ok(farm.experience.level == 40 and farm.experience.title().begins_with("Level 40: 0 / 24"), farm.experience.title())
	ok(farm.inventory.brains == brains + 1 + 7 + 2 * 3, "brains for every second level: %d" % (farm.inventory.brains - brains))
	await shot("l_top")
	farm._level_panel.dismiss()
	farm._expand()
	farm._expand()
	farm._upgrade_barn()
	ok(farm.farm_size == 10 and farm.barn.level == 3 and farm.inventory.gold == 10000, "10 x 10 and the Monster barn, %d gold left" % farm.inventory.gold)
	# Everything that is new stands on the farm, by day and at night.
	var spots := {&"lamp_post": Vector2i(4, 6), &"fountain": Vector2i(6, 3), &"windmill": Vector2i(1, 4), &"topiary": Vector2i(6, 6), &"golden_shambo": Vector2i(5, 1)}
	for id: StringName in spots:
		farm._builder.add_structure(id, Rect2i(spots[id], Vector2i.ONE), false)
	await wait(1.0)
	await shot("l_farm")
	Daylight.forced_hour = 22.0
	farm._follow_daylight()
	ok(farm.structures[Vector2i(4, 6)]._light.visible and farm.structures[Vector2i(6, 3)]._light == null, "the lamp shines at night")
	await wait(0.3)
	await shot("l_night")
	Daylight.forced_hour = 12.0
	farm._follow_daylight()
	ok(not farm.structures[Vector2i(4, 6)]._light.visible, "and is off by day")
	# Plant all
	farm._toggle_menu(&"tools")
	await wait(0.4)
	await shot("l_tools")
	await tap("Plant all")
	await wait(1.0)
	ok(farm._bare_cells().is_empty() and farm.plots.size() == 4 and farm._ripe_cells().size() == 1, "all planted: %s" % farm._hint.text)
	# The new crops, from the Store to a dish.
	for id: StringName in [&"chili", &"eggplant", &"garlic"]:
		var before: int = farm.inventory.gold
		farm._buy(id)
		ok(farm.inventory.amount(id) == 5 and farm.inventory.gold == before - Prices.SEED_PACKS[id], "seeds: %s" % id)
		farm._seeds.select(id)
		var cell := Vector2i(7, 2 + [&"chili", &"eggplant", &"garlic"].find(id))
		farm._builder.add_plot(cell)
		farm._work(cell)
		farm._work(cell)
		var plot: Plot = farm.plots[cell]
		ok(plot.crop_id == id and plot.is_growing(), "%s grows" % id)
		plot.planted_at -= 9 * 3600.0
		await frames(3)
		await shot("l_ripe")
		var held: int = farm.barn.crops.get(id, 0)
		farm._work(cell)
		ok(farm.barn.crops[id] == held + 1, "%s harvested" % id)
	farm._toggle_menu(&"seeds")
	await wait(0.4)
	await shot("l_seeds")
	farm._toggle_menu(&"shop")
	farm._shop.show_tab("Seeds")
	await wait(0.4)
	await shot("l_store_seeds")
	farm._shop.show_tab("Decor")
	await wait(0.1)
	await shot("l_store_decor")
	farm._menu.close()
	await click(at(Vector2i(0, 0)))
	await wait(0.4)
	await shot("l_barn")
	farm._barn_panel.dismiss()
	await wait(0.3)
	farm._visit(farm.structures[Vector2i(2, 5)])
	await wait(0.4)
	await tap(farm._kitchen_panel._turn.text)
	await wait(0.1)
	await shot("l_kitchen")
	farm._cook(&"hot_chili")
	var kitchen: Kitchen = farm.structures[Vector2i(2, 5)]
	ok(kitchen.dish == &"hot_chili" and absi(kitchen.seconds_left() - 5400) < 5, "the windmill saves a quarter: %d" % kitchen.seconds_left())
	farm._saver._is_save_due = true
	farm._saver.save_now()
	change_scene_to_file("res://scenes/farm.tscn")
	await frames(4)
	farm = current_scene
	ok(farm.farm_size == 10 and farm.barn.level == 3 and farm.experience.level == 40 and farm.structures[Vector2i(5, 1)].id == &"golden_shambo", "saved")
	finish()

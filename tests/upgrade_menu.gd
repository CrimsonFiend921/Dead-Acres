extends "res://tests/base.gd"
## The Upgrade menu: farmer, buildings and energy, besides land and soil.


func buy(id: StringName) -> void:
	await click(farm._upgrades._cards[id].get_global_rect().get_center()); await wait(0.2)
	await click(farm._upgrades.bar.spot().get_center()); await wait(0.3)


func show(tab: String) -> void:
	if farm._menu.current != &"upgrade":
		farm._toggle_menu(&"upgrade"); await wait(0.4)
	farm._upgrades.show_tab(tab); await wait(0.2)


## How long the farmer takes for all plots.
func harvest_time() -> float:
	for cell: Vector2i in farm.plots:
		farm.plots[cell].soil = 0; farm.plots[cell].set_state(Plot.State.READY, &"carrot")
	farm._harvest_all()
	var seconds := 0.0
	while farm._chores.is_busy() and seconds < 200.0:
		await wait(0.1); seconds += 0.1
	return seconds


func _initialize() -> void:
	var plots := []
	for col in range(2, 7):
		for row in range(3, 7):
			plots.append({"col": col, "row": row, "state": "PLOWED", "crop": "", "planted_at": 0})
	var save := {"farm_size": 10, "level": 7, "early_level": 0, "gold": 1000000, "present_day": "2099-01-01", "plots": plots, "energy": 40, "energy_at": Time.get_unix_time_from_system(),
		"barn": {"col": 0, "row": 0, "crops": {"carrot": 1}}, "structures": [
			{"id": "well", "col": 8, "row": 1, "flipped": false}, {"id": "well", "col": 8, "row": 3, "flipped": false}, {"id": "sentry_fence", "col": 8, "row": 7, "flipped": false}]}
	takes_time = true
	await start(save)
	farm.golden_chance = 0.0
	await show("Farmer"); await shot("um_farmer")
	ok(farm._upgrades._cards[&"boots"].disabled, "nothing for the farmer before level 8")
	await show("Zombies"); ok(farm._upgrades._cards[&"tank"].disabled, "and nothing for the zombies")
	farm._menu.close(); await wait(0.3)
	var slow: float = await harvest_time()
	farm.experience.level = 30; Rewards.level = 30
	await show("Farmer")
	await buy(&"boots"); ok(farm.knacks.step(&"boots") == 1 and farm._farmer.walk_pace == 1.2 and farm.inventory.gold >= 999500, "boots: " + farm._menu._stall.title.text)
	await shot("um_boots"); await buy(&"boots"); await buy(&"boots")
	ok(farm.knacks.step(&"boots") == 3 and farm._upgrades._cards[&"boots"].disabled, "the fourth step waits for level 44")
	farm._learn(&"boots"); ok(farm.knacks.step(&"boots") == 3, "and can't be bought")
	await buy(&"gloves"); await buy(&"gloves"); await buy(&"rake")
	ok(farm.knacks.value(&"rake") == 2, farm.knacks.text(&"rake"))
	farm._menu.close(); await wait(0.3)
	var quick: float = await harvest_time()
	ok(quick < slow * 0.6 and farm.plots.values().all(func(plot: Node) -> bool: return plot.state == Plot.State.EMPTY and not plot.is_lined_up), "%.1f seconds instead of %.1f" % [quick, slow])
	# Plowing and planting in one go, with the most plots at once
	farm.knacks._steps[&"rake"] = 4; farm._plant_all()
	while farm._chores.is_busy(): await wait(0.2)
	ok(farm.plots.values().all(func(plot: Node) -> bool: return plot.is_growing()), "six plots at once, plowed and planted")
	# Zombies
	await show("Zombies"); await shot("um_zombies")
	await buy(&"tank"); await buy(&"soft_graves")
	ok(farm.energy.full == 120 and farm.energy.amount == 40 and farm.energy.speed == 1.15, "120 energy, and it comes back faster")
	ok(farm.energy.seconds_until(41) <= 79, "in %d seconds" % farm.energy.seconds_until(41))
	farm._boost(Boosters.ENERGY); farm.inventory.add_brains(9); farm._boost(Boosters.ENERGY); ok(farm.energy.amount == 120, "full energy is 120 now")
	# Buildings
	await show("Buildings"); await shot("um_locked")
	ok(farm._upgrades._cards[&"barn_1"].visible and not farm._upgrades._cards[&"barn_2"].visible, "one barn at a time")
	await buy(&"barn_1"); ok(farm.barn.level == 1 and farm._upgrades._cards[&"barn_2"].visible, "a big barn")
	ok(farm._upgrades._cards[&"well_2"].disabled and farm._upgrades._cards[&"well_2"]._badge.text == "x2" and not farm._upgrades._cards[&"kitchen_2"].visible, "two wells wait for level 42")
	farm.experience.level = 70; farm._show_inventory()
	await buy(&"well_2"); await shot("um_buildings")
	ok(farm.structures.values().filter(func(it: Structure) -> bool: return it.id == &"well" and it.level == 1).size() == 1, "one of the wells is better")
	ok(farm._upgrades._cards[&"well_3"].visible and farm._upgrades._cards[&"well_2"].visible, "now the two wells differ")
	await buy(&"well_3"); await buy(&"well_2"); await buy(&"well_3"); await buy(&"sentry_fence_2"); await buy(&"sentry_fence_3")
	ok(farm.structures.values().all(func(it: Structure) -> bool: return it.level == 2), "everything is upgraded")
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.knacks.step(&"boots") == 3 and farm._farmer.walk_pace > 1.5 and farm.energy.full == 120 and farm.energy.amount == 120, "saved and loaded")
	for id: StringName in Knacks.ALL: farm.knacks._steps[id] = Knacks.most(id)
	farm.use_knacks(); await show("Farmer"); await shot("um_done")
	ok(farm._upgrades._cards[&"rake"].disabled and farm._upgrades._cards[&"rake"]._note_text.text == "Complete", "all steps done")
	await turn(true); await show("Zombies"); await shot("um_side")
	finish()

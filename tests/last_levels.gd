extends "res://tests/base.gd"
## Wisp, the zombie of level 80, and the zombie hotel of level 90.


## Won already, so that nobody celebrates them here.
const TROPHIES := ["green_thumb", "good_neighbor", "raider", "full_house", "master_chef", "zombie_expert", "money_bags", "boss_beater", "harvest_hero", "star_trainer", "land_owner", "legend", "old_hand", "wave_breaker", "courier", "millionaire", "top_rank", "moonstruck", "immortal"]


func _initialize() -> void:
	var now := Time.get_unix_time_from_system()
	var army := ["wisp", "brutus", "tommy", "shambo", "cobb"].map(func(kind: String) -> Dictionary: return Zombie.new(StringName(kind)).to_save())
	var data := {"farm_size": 10, "level": 80, "gold": 2000000, "barn_level": 3, "farmer": "man", "present_day": "2099-01-01", "army": army, "trophies": TROPHIES, "energy": 100,
		"barn": {"col": 0, "row": 0, "crops": {}}, "structures": [{"id": "grave", "col": 5, "row": 1, "flipped": false}],
		"plots": range(12).map(func(i: int) -> Dictionary: return {"col": 1 + i % 4, "row": 5 + i / 4, "state": "PLOWED", "crop": "", "planted_at": 0})}
	await start(data)
	ok(Unlocks.level_of(&"wisp") == 80 and Unlocks.level_of(&"zombie_hotel") == 90, "their levels")
	farm._toggle_menu(&"zombies"); farm._zombies.show_tab("Bury"); await wait(0.4)
	var card := find_button("Wisp"); var up: Node = card
	while not up is ScrollContainer: up = up.get_parent()
	up.ensure_control_visible(card); await wait(0.2); await tap("Wisp"); await wait(0.2); await shot("ll_bury"); await tap("Buy"); await wait(0.4)
	ok(farm.inventory.gold == 1995000, "Wisp costs 5000")
	var grave: Node = farm.structures[Vector2i(5, 1)]; grave.finish_now(); farm._keeper.visit_grave(grave); await wait(0.5); await shot("ll_rises"); farm._ask_panel.dismiss(); await wait(0.3)
	ok(farm.army.zombies.size() == 6 and farm.army.zombies[-1].type == &"wisp", "a Wisp rises")
	# Golden crops come up more often with Wisp on the field.
	farm.golden_chance = 0.7; farm._seeds.select(&"carrot"); farm.army.zombies[0].is_helping = true
	for cell: Vector2i in farm.plots.keys(): farm._work(cell)
	ok(farm.plots.values().all(func(p: Node) -> bool: return p.is_golden), "half again as many golden crops")
	farm.golden_chance = 0.0; farm._keeper.show_zombie(farm.army.zombies[0]); await wait(0.3); await shot("ll_wisp"); farm._zombie_panel.dismiss(); await wait(0.3)
	# In battle
	farm._keeper.invade(farm.army.zombies.slice(0, 5)); var battle: Node = farm._invasion
	await wait(4.5); await shot("ll_battle"); battle.set_process(false)
	var wisp: Fighter = battle.zombies[0]; wisp._hits_taken = 0; wisp.health = 999.0
	ok([1, 2, 3].map(func(_i: int) -> bool: return wisp.take_damage(5.0) > 0.0) == [true, true, false], "every third hit misses")
	wisp.charge = 1.0; battle.use_move(wisp); ok(battle.hands.all(func(h: Fighter) -> bool: return h.scare > 5.0), "Haunt scares everyone")
	var target: Fighter = battle.zombies[1]; target.most_health = 1e6; target.health = 1e6
	for i in 40: battle._land(battle.hands[0], target)
	var scared: float = 1e6 - target.health; battle.hands[0].scare = 0.0; target.health = 1e6
	for i in 40: battle._land(battle.hands[0], target)
	ok(absf((1e6 - target.health) / scared - 2.0) < 0.3, "scared guards hit half as hard")
	battle.set_process(true); battle._end(true); await wait(2.5); farm._results_panel.dismiss(); await wait(0.3)
	# The hotel
	farm.experience.level = 90; farm._celebrated_level = 90; farm.experience.changed.emit(); await wait(0.3)
	ok(farm.army.capacity == 20, "20 beds")
	farm._toggle_menu(&"shop"); farm._shop.show_tab("Farm"); await wait(0.4); card = find_button("Zombie hotel"); up = card
	while not up is ScrollContainer: up = up.get_parent()
	up.ensure_control_visible(card); await wait(0.2); await tap("Zombie hotel"); await wait(0.2); await shot("ll_shop"); farm._menu.close()
	farm._buy(&"zombie_hotel"); farm._builder.start_placing(&"zombie_hotel"); await wait(0.3); await shot("ll_placing")
	farm._builder.place_structure(Rect2i(6, 4, 3, 3)); await wait(0.5); await shot("ll_hotel")
	ok(farm.structures[Vector2i(8, 6)].id == &"zombie_hotel" and farm.army.capacity == 30, "the hotel makes room for 30")
	farm._toggle_menu(&"zombies"); farm._zombies.show_tab("Army"); await wait(0.4); await shot("ll_army"); farm._menu.close()
	farm._keeper._bury([farm.army.zombies[1]] as Array[Zombie])
	ok(farm.army.zombies[1].seconds_out() <= 7200 * 0.25 * 0.5 + 1, "half the time to get up: %d" % farm.army.zombies[1].seconds_out())
	Daylight.forced_hour = 22.0; farm._follow_daylight(); await wait(0.3); await shot("ll_night"); Daylight.forced_hour = 12.0
	farm._saver._is_save_due = true; farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.army.capacity == 30 and farm.army.zombies.size() == 6, "saved"); ok(now > 0, "done")
	finish()

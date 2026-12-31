extends "res://tests/base.gd"
## The beet of level 46 and the ghost pepper of level 70, and the artichoke, pineapple and dragon fruit around them: from the seed to a dish, a meal and a mutation.


func _initialize() -> void:
	var now := Time.get_unix_time_from_system()
	var barn := {"col": 0, "row": 0, "crops": {"sunflower": 8, "garlic": 4, "potato": 4}}
	await start({"farm_size": 8, "level": 45, "xp": 0, "gold": 40000, "barn": barn, "barn_level": 3, "present_day": "2099-01-01", "guide_done": true,
		"army": [{"type": "brutus", "mutation": "ghost_pepper", "meal": "", "helping": false, "back_at": 0}],
		"plots": [{"col": 4, "row": 4, "state": "PLOWED", "crop": "", "planted_at": 0, "grow_seconds": 0}, {"col": 5, "row": 4, "state": "PLOWED", "crop": "", "planted_at": 0, "grow_seconds": 0}],
		"structures": [{"id": "kitchen", "col": 2, "row": 5, "flipped": false}, {"id": "grave", "col": 5, "row": 5, "flipped": false}]})
	ok(Unlocks.level_of(&"beet") == 46 and not Rewards.best_crops().has(&"beet"), "no beets at level 45")
	ok(Rewards.best_crops()[0] == &"artichoke", "the artichoke is the best until then")
	farm.experience.level = 70; Rewards.level = 70; farm.experience.changed.emit(); await wait(0.3)
	ok(Unlocks.at_level(46).has(&"beet") and Unlocks.at_level(70).has(&"ghost_pepper"), "their levels")
	ok(Rewards.best_crops().slice(0, 3) == [&"ghost_pepper", &"pineapple", &"beet"], "the best crops of level 70")
	# Longer to wait, more for every harvest, and never less for an hour than half of the one before.
	for pair: Array in [[&"garlic", &"artichoke"], [&"artichoke", &"beet"], [&"beet", &"pineapple"], [&"pineapple", &"ghost_pepper"], [&"ghost_pepper", &"dragon_fruit"]]:
		var gains: Array = pair.map(func(id: StringName) -> float: return Prices.CROPS[id] - Prices.SEED_PACKS[id] / 5.0)
		ok(gains[1] > gains[0] * 1.2 and farm.GROW_SECONDS[pair[1]] > farm.GROW_SECONDS[pair[0]], "%s earns %d instead of %d" % [pair[1], gains[1], gains[0]])
	farm._toggle_menu(&"shop"); farm._shop.show_tab("Seeds"); await wait(0.4); await shot("lc_shop"); farm._menu.close()
	for id: StringName in [&"beet", &"ghost_pepper"]:
		farm._buy(id); farm._seeds.select(id)
		var cell := Vector2i(4 if id == &"beet" else 5, 4)
		farm._work(cell); var plot: Plot = farm.plots[cell]
		ok(plot.crop_id == id and plot.is_growing(), "%s grows" % id)
		plot.planted_at -= plot.grow_seconds * 0.6; await frames(3); await shot("lc_mid_%s" % id)
		plot.planted_at = now - 90000.0; await frames(3)
		ok(plot.state == Plot.State.READY, "%s is ripe" % id)
	for id: StringName in [&"artichoke", &"pineapple", &"dragon_fruit"]: ok(ZombieTypes.MUTATIONS.has(id) and ZombieTypes.MEALS.has(id) and Outfit.CLOTHES.has(Outfit.crop_hat(id)), "%s changes, feeds and dresses a zombie" % id)
	await wait(0.4); await shot("lc_ripe")
	farm._toggle_menu(&"seeds"); await wait(0.4); await shot("lc_seeds"); farm._menu.close()
	for x: int in [4, 5]: farm._work(Vector2i(x, 4))
	ok(farm.barn.crops[&"beet"] >= 1 and farm.barn.crops[&"ghost_pepper"] >= 1, "both in the barn")
	farm.barn.crops[&"beet"] += 5; farm.barn.crops[&"ghost_pepper"] += 5
	var kitchen: Kitchen = farm.structures[Vector2i(2, 5)]
	farm._visit(kitchen); await wait(0.3); farm._kitchen_panel._turn.pressed.emit(); await wait(0.2); farm._kitchen_panel._turn.pressed.emit(); await wait(0.2); await shot("lc_kitchen")
	farm._cook(&"ghost_curry"); ok(kitchen.dish == &"ghost_curry", "ghost curry cooks"); farm._kitchen_panel.dismiss(); await wait(0.3)
	for id: StringName in [&"beet_burger", &"ghost_curry"]:
		var worth := 0; var recipe: Dictionary = Recipes.ALL[id]
		for crop: StringName in recipe["wants"]: worth += recipe["wants"][crop] * Prices.CROPS[crop]
		ok(absf(recipe["gold"] / float(worth) - 2.0) < 0.1, "%s sells for twice its crops" % id)
	var brutus: Zombie = farm.army.zombies[0]
	ok(brutus.title() == "Ghostly Brutus" and is_equal_approx(brutus.stat("damage") / ZombieTypes.ALL[&"brutus"]["damage"] / (1.0 + Zombie.farm_strength), 1.6 * Natures.effect(brutus.nature, "damage")), "a ghostly zombie is 60% stronger")
	var pause := brutus.stat("pause"); farm._keeper.show_zombie(brutus); await wait(0.3); await shot("lc_zombie")
	farm._keeper.feed(brutus, &"ghost_pepper"); ok(brutus.stat("pause") < pause * 0.8, "it hits much faster after the meal"); farm._zombie_panel.dismiss(); await wait(0.3)
	farm.army.mutated[&"beet"] = 1; farm._toggle_menu(&"zompedia"); farm._zompedia.show_tab("Mutations"); await wait(0.4); await shot("lc_mutations")
	finish()

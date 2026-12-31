extends "res://tests/base.gd"
## At the last level the player can begin again, a little better off.
func _initialize() -> void:
	var best := Zombie.new(&"brutus"); best.wins = 20; best.training = 7; best.name = "Big Bob"
	await start({"farm_size": 9, "level": 99, "gold": 9000, "brains": 50, "present_day": "2099-01-01", "farmer": "woman", "barn_level": 2, "tips_seen": ["season_clock", "season_crops", "reminders", "night", "goals"],
		"records": {"crops_harvested": 9000, "invasions_won": 80}, "crop_counts": {"corn": 900}, "wins_at": {"pete": 20, "plum": 20, "bristle": 20},
		"barn": {"col": 0, "row": 0, "crops": {}}, "army": [Zombie.new(&"drizzle").to_save(), best.to_save()], "trophies": ["raider", "green_thumb", "legend"],
		"plots": [{"col": 3, "row": 3, "state": "READY", "crop": "corn", "planted_at": 0}]})
	var usual: int = farm.experience.to_next(30)
	farm._settings_panel.open(); await wait(0.4); await shot("nf_settings"); await tap("New farm with a bonus"); await wait(0.5)
	ok(not farm._ask_panel._action.visible, farm._ask_panel._text.text)
	await shot("nf_early"); farm._ask_panel.dismiss(); await wait(0.3)
	farm.experience.level = 100; farm._celebrated_level = 100
	farm._settings_panel.open(); await wait(0.4); await tap("New farm with a bonus"); await wait(0.5); await shot("nf_ask")
	farm.records._counts[&"moon_gold"] = 3
	await click(farm._ask_panel._action.get_global_rect().get_center()); await wait(0.6); await shot("nf_rule"); await tap("Dear seeds"); await wait(0.6); await shot("nf_moon")
	ok(farm._moon_panel.visible and farm._moon_panel._cards[&"moon_gold"].disabled, "a gift to choose, but no fourth golden moon")
	await tap("Wild moon"); ok(farm._moon_panel.visible, "and a second gift"); await shot("nf_second"); await tap("Green moon"); await wait(0.6); await shot("nf_sure")
	await click(farm._ask_panel._action.get_global_rect().get_center()); await wait(1.0)
	farm = current_scene
	farm.golden_chance = 0.0
	ok(farm.experience.level == 1 and farm.plots.is_empty() and farm.barn == null and farm.farm_size == 5, "a new farm, size %d" % farm.farm_size)
	ok(farm.army.zombies.size() == 1 and farm.army.zombies[0].name == "Big Bob" and farm.army.zombies[0].training == 7, "Big Bob came along")
	ok(farm.records.count(&"harvest_moons") == 1 and farm.records.crop_count(&"corn") == 900 and farm.records.wins_at(&"pete") == 0, "the records stay, the neighbors are fresh")
	ok(farm.inventory.amount(&"trophy_gold") == 9 and farm.inventory.amount(&"trophy_bronze") == 4 and farm.inventory.gold < 1000, "the trophies too")
	ok(farm.experience.to_next(30) == roundi(usual * 0.8 / 10) * 10, "levels take a fifth less XP: %d, not %d" % [farm.experience.to_next(30), usual])
	ok(farm.records.count(&"moon_strength") == 1 and is_equal_approx(Zombie.farm_strength, 0.1), "zombies are 10% stronger")
	ok(is_equal_approx(load("res://scripts/new_farm.gd").gold_bonus(farm.records), 0.2 + 0.45), "gold for the moon and for three golden ones")
	ok(farm.records.count(&"moon_growth") == 1 and FarmRules.now == &"dear" and Prices.in_store(&"corn") == 30, "the second gift, and seeds cost twice as much")
	ok(farm.outfit.person == &"woman", "the same farmer")
	await wait(0.4); await shot("nf_new")
	farm._saver.save_soon(); farm._saver.save_now()
	await start(SaveFile.read())
	ok(farm.records.count(&"harvest_moons") == 1 and farm.experience.level == 1 and FarmRules.now == &"dear", "saved")
	farm._icons.set_open(true); await wait(0.4); await shot("nf_menu")
	finish()

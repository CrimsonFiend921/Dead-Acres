extends "res://tests/base.gd"
## From level 50 on the player can prestige: begin again, a little better off.
## Loaded late, because it knows most of the game.
var prestige: GDScript


func _initialize() -> void:
	var best := Zombie.new(&"brutus"); best.wins = 20; best.training = 7; best.name = "Big Bob"
	var home := {"farm_size": 9, "level": 49, "early_level": 0, "gold": 9000, "brains": 50, "present_day": "2099-01-01", "farmer": "woman", "barn_level": 2, "tips_seen": ["season_clock", "season_crops", "reminders", "night", "goals"],
		"records": {"crops_harvested": 9000, "invasions_won": 80}, "crop_counts": {"corn": 900}, "wins_at": {"pete": 20, "plum": 20, "bristle": 20},
		"barn": {"col": 0, "row": 0, "crops": {}}, "army": [Zombie.new(&"drizzle").to_save(), best.to_save()], "trophies": ["raider", "green_thumb", "legend"],
		"owned": {"dog": 1, "dog_house": 1, "lucky_coin": 1, "fountain": 1, "corn": 20}, "pets": {"levels": {"dog": 6}, "going": ["dog"]}, "collection": {"shambo": ["corn"]}, "statues": ["pip"],
		"structures": [{"id": "statue_pip", "col": 5, "row": 5, "flipped": false}, {"id": "frog_pond", "col": 6, "row": 6, "flipped": false}],
		"plots": [{"col": 3, "row": 3, "state": "READY", "crop": "corn", "planted_at": 0}]}
	await start(home)
	var usual: int = farm.experience.to_next(30)
	farm._toggle_menu(&"settings"); await wait(0.4)
	ok(find_button("Prestige") == null and not farm._badge.visible, "a secret until level 50"); farm._settings_panel.dismiss(); await wait(0.3)
	prestige = load("res://scripts/prestige.gd")
	# What it brings, by level.
	for about: Array in [[49, 0, 0], [50, 1, 10], [74, 1, 10], [75, 2, 30], [99, 2, 30], [100, 3, 75]]:
		var reward: Dictionary = prestige.reward(about[0])
		ok(reward.get("moons", 0) == about[1] and reward.get("brains", 0) == about[2], "level %d: %s" % [about[0], reward])
	ok(Unlocks.at_level(50).has(&"prestige"), "the window of level 50 tells about it")
	farm.experience.level = 75; farm._celebrated_level = 75
	farm._toggle_menu(&"settings"); await wait(0.4); await shot("p_settings"); await tap("Prestige"); await wait(0.5); await shot("p_ask")
	farm.records._counts[&"moon_gold"] = 2
	await click(farm._ask_panel._action.get_global_rect().get_center()); await wait(0.6); await shot("p_rule"); await tap("Dear seeds"); await wait(0.6); await shot("p_moon")
	ok(farm._moon_panel.visible and farm._moon_panel._count == 4, "two moons and a rule: four gifts")
	await tap("Golden moon"); ok(farm._moon_panel._cards[&"moon_gold"].disabled, "no fourth golden moon")
	await tap("Wild moon"); await tap("Green moon"); ok(farm._moon_panel.visible, "one more gift"); await shot("p_last"); await tap("Green moon"); await wait(0.6); await shot("p_sure")
	await click(farm._ask_panel._action.get_global_rect().get_center()); await wait(1.0)
	farm = current_scene
	farm.golden_chance = 0.0
	ok(farm.experience.level == 1 and farm.plots.is_empty() and farm.barn == null and farm.farm_size == 5, "a new farm, size %d" % farm.farm_size)
	ok(farm.army.zombies.size() == 1 and farm.army.zombies[0].name == "Big Bob" and farm.army.zombies[0].training == 7, "Big Bob came along")
	ok(farm.records.count(&"prestiges") == 1 and farm.records.count(&"harvest_moons") == 2 and farm.records.crop_count(&"corn") == 900 and farm.records.wins_at(&"pete") == 0, "the records stay, the neighbors are fresh")
	ok(farm.inventory.brains >= 80 and farm.inventory.gold < 1000 and farm.inventory.amount(&"fountain") == 0 and farm.inventory.amount(&"corn") == 0, "brains stay with 30 more, and what gold bought is gone")
	ok([&"lucky_coin", &"frog_pond", &"statue_pip", &"moon_monument"].all(func(id: StringName) -> bool: return farm.inventory.amount(id) == 1), "prizes and statues stay, once each, and the monument is there")
	ok(farm.army.honored == [&"pip"] and farm.army._found.size() > 0, "no second statue, and the collection stays")
	ok(farm.inventory.amount(&"dog") == 1 and farm.dog != null and farm.pets.levels[&"dog"] == 6 and farm.inventory.amount(&"dog_house") == 1, "the dog came along, with its house and its training")
	ok(farm.inventory.amount(&"trophy_gold") >= 1 and farm.inventory.amount(&"trophy_bronze") >= 2, "the trophies too")
	ok(farm.experience.to_next(30) == roundi(usual * 0.6 / 10) * 10, "levels take two fifths less XP: %d, not %d" % [farm.experience.to_next(30), usual])
	ok(farm.records.count(&"moon_strength") == 1 and is_equal_approx(Zombie.farm_strength, 0.1), "zombies are 10% stronger")
	ok(is_equal_approx(prestige.gold_bonus(farm.records), 0.4 + 0.45), "gold for two moons and for three golden ones")
	ok(farm.records.count(&"moon_growth") == 2 and FarmRules.now == &"dear" and Prices.in_store(&"corn") == 30, "two green ones, and seeds cost twice as much")
	ok(farm.outfit.person == &"woman", "the same farmer")
	await wait(0.6)
	ok(farm._ask_panel.visible and not farm.has_prestiged, "a welcome, once"); await shot("p_welcome"); farm._ask_panel.dismiss(); await wait(0.4)
	if farm._ask_panel.visible: farm._ask_panel.dismiss(); await wait(0.4)
	ok(farm._badge.visible and farm._badge._number.text == "1", "the badge says 1"); await shot("p_new")
	await click(farm._badge.get_global_rect().get_center()); await wait(0.4)
	ok(farm._ask_panel.visible and not farm._ask_panel._action.visible, "a tap on it says when the next one is possible"); await shot("p_badge"); farm._ask_panel.dismiss(); await wait(0.3)
	farm._saver.save_soon(); farm._saver.save_now()
	await start(SaveFile.read())
	ok(farm.records.count(&"prestiges") == 1 and farm.experience.level == 1 and FarmRules.now == &"dear" and farm.inventory.amount(&"moon_monument") == 1 and not farm._ask_panel.visible, "saved")
	# Every time the monument gets another piece. It also comes back when it is gone.
	home["records"] = {"prestiges": 4, "harvest_moons": 9}; home["structures"] = [{"id": "moon_monument", "col": 5, "row": 5, "flipped": false}]
	await start(home)
	var monument: Structure = farm.structures[Vector2i(5, 5)]
	ok(monument.level == 3 and farm.inventory.amount(&"moon_monument") == 0, "four pieces, and only one monument"); await shot("p_monument")
	farm._toggle_menu(&"high_score"); await wait(0.4); await shot("p_score"); farm._records_panel.dismiss(); await wait(0.3)
	farm._start_photo(); await wait(0.3); await shot("p_photo"); farm._photo_mode.back(); await wait(0.3)
	var looks := {}
	for count in range(1, 13): looks[Structure.texture(&"moon_monument", prestige.look_of(count))] = true
	ok(looks.size() == 10, "ten looks")
	ok([1, 3, 5, 10].map(prestige.badge).all(func(art: Texture2D) -> bool: return art != null) and prestige.badge(2) == prestige.badge(1) and prestige.badge(12) == prestige.badge(10), "four badges")
	# Farms from before prestiges were counted had one moon for each.
	home["records"] = {"harvest_moons": 3}; home["structures"] = []
	await start(home)
	ok(farm.records.count(&"prestiges") == 3 and farm.inventory.amount(&"moon_monument") == 1, "older farms get theirs")
	finish()

extends "res://tests/base.gd"
## Seeds in order with what they earn, Collect all, and saved lines for invasions.


func _initialize() -> void:
	var army := range(28).map(func(i: int) -> Dictionary: return Zombie.new([&"shambo", &"brutus", &"tommy", &"corny"][i % 4]).to_save())
	var trophies: Array = load("res://tests/long_game.gd").TROPHIES
	var data := {"farm_size": 12, "level": 40, "gold": 2000, "brains": 5, "barn_level": 3, "farmer": "man", "army": army, "energy": 100, "trophies": trophies, "guide_done": true, "owned": {"corn": 40, "garlic": 12},
		"barn": {"col": 0, "row": 0, "crops": {}}, "structures": [{"id": "shop", "col": 6, "row": 0, "flipped": false}], "plots": [{"col": 3, "row": 5, "state": "PLOWED", "crop": "", "planted_at": 0}],
		"counts": {"crops_harvested": 3000, "gold_earned": 60000, "shambo_wins": 50, "wins": 40}}
	await start(data)
	# Seeds
	farm._toggle_menu(&"seeds"); await wait(0.4); await shot("em_seeds")
	var cards: Array = farm._seeds.get_children().filter(func(card: Node) -> bool: return card.visible).map(func(card: Node) -> String: return card.text); print(cards)
	ok(cards.slice(0, 3) == ["Carrot", "Sunflower", "Corn"] and cards.find("Garlic") > cards.find("Pumpkin"), "in the order they open")
	Prices.special = &""; ok(farm._seeds.describe(&"corn") == "5m, +7 gold" and farm._seeds.describe(&"carrot") == "30s, +2 gold", "what a seed earns: " + farm._seeds.describe(&"corn")); farm._menu.close()
	# Collect all
	farm.records._counts.merge({&"harvests": 3000, &"gold_earned": 60000, &"shambo_wins": 50, &"wins": 40}, true)
	var waiting: int = farm.goals.reached().size(); ok(waiting > 1, "%d goals wait" % waiting)
	farm._open_goals(); await wait(0.4); await shot("em_goals"); var gold: int = farm.inventory.gold
	await tap("Collect all"); await wait(0.5); await shot("em_all")
	ok(farm.goals.reached().is_empty() and farm.inventory.gold > gold + 1000 and find_button("Collect all") == null, "all at once: %d" % (farm.inventory.gold - gold)); farm._goals_panel.dismiss(); await wait(0.3)
	# Saved lines
	farm._toggle_menu(&"invasion"); await wait(0.4); await shot("em_lines")
	ok(find_button("Line 1").disabled, "nothing saved yet")
	farm._raid._is_arranged = true; farm._raid._line.zombies.assign(farm.army.zombies.slice(4, 8)); farm._raid._show()
	await tap("Save line"); await shot("em_saving"); await tap("Line 1"); farm._raid._line.zombies.assign(farm.army.zombies.slice(0, 8)); farm._raid._show()
	await tap("Save line"); await tap("Line 2"); await tap("Line 1"); await wait(0.1); await shot("em_line1")
	ok(farm._raid.line() == farm.army.zombies.slice(4, 8), "back to the first"); await tap("Line 2"); ok(farm._raid.line().size() == 8, "and the second")
	farm.army.zombies[5].back_at = Time.get_unix_time_from_system() + 500; await tap("Line 1"); ok(farm._raid.line().size() == 3 and "1 of them" in farm._raid._tip.text, "without the one who is out")
	ok(farm._raid._go.get_global_rect().end.y < root.get_visible_rect().size.y, "the Invade button is on the screen with 28 zombies")
	await turn(true); await wait(0.4); await shot("em_side"); farm._toggle_menu(&"seeds"); await wait(0.4); await shot("em_side_seeds"); await turn(false)
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read()); ok(farm._raid._saved[0].size() == 4 and farm._raid._saved[1].size() == 8 and farm._raid._saved[0][0] == farm.army.zombies[4], "saved")
	finish()

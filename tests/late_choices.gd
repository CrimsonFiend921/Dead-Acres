extends "res://tests/base.gd"
## The order of the day, a new personality, and training from the Upgrade menu.


func _initialize() -> void:
	var army := range(14).map(func(i: int) -> Dictionary: return Zombie.new([&"shambo", &"brutus", &"drizzle"][i % 3]).to_save())
	var plots := range(60).map(func(i: int) -> Dictionary: return {"col": 1 + i % 10, "row": 4 + i / 10, "state": "PLOWED", "crop": "", "planted_at": 0})
	var trophies: Array = load("res://tests/long_game.gd").TROPHIES
	var data := {"farm_size": 12, "level": 40, "gold": 200000, "brains": 50, "barn_level": 2, "farmer": "man", "army": army, "energy": 100, "trophies": trophies, "guide_done": true,
		"barn": {"col": 0, "row": 0, "crops": {}}, "structures": [{"id": "order_board", "col": 8, "row": 0, "flipped": false}, {"id": "shop", "col": 6, "row": 0, "flipped": false}], "plots": plots}
	await start(data)
	var order: Dictionary = farm.orders.daily; print(order)
	ok(farm.orders.has_daily() and order["wants"].size() == 5 and order["wants"].values().all(func(n: int) -> bool: return n == 8), "36 of 60 plots, in five kinds")
	var worth := 0; for id: StringName in order["wants"]: worth += order["wants"][id] * Prices.CROPS[id]
	ok(order["gold"] == worth * 3, "three times the price")
	farm._order_panel.open(farm.orders, farm.barn); await wait(0.4); await shot("lc_orders")
	for id: StringName in order["wants"]: farm.barn.crops[id] = 9
	farm._order_panel.refresh(farm.barn); await wait(0.1); await shot("lc_ready")
	ok(farm._waiting.lines().any(func(line: Dictionary) -> bool: return "Orders" in line["text"]), "listed as waiting")
	var gold: int = farm.inventory.gold; await tap("SendDaily"); await wait(0.2)
	ok(farm.inventory.gold - gold == order["gold"] and farm.inventory.brains >= 52 and not farm.orders.has_daily() and find_button("SendDaily") == null, "sent, paid and gone")
	ok(farm.barn.crops[order["wants"].keys()[0]] == 1, "taken from the barn"); farm._renew_crop_of_day(); ok(not farm.orders.has_daily(), "one a day")
	farm.orders.daily["day"] = "2020-01-01"; farm._renew_crop_of_day(); ok(farm.orders.has_daily(), "a new one tomorrow"); farm._order_panel.dismiss(); await wait(0.3)
	# Personality
	var zombie: Zombie = farm.army.zombies[0]; zombie.nature = &"lazy"; var brains: int = farm.inventory.brains
	farm._keeper.show_zombie(zombie); await wait(0.4); await shot("lc_zombie"); await tap("Personality"); ok(farm.inventory.brains == brains and zombie.nature == &"lazy", "asks first"); await shot("lc_sure")
	await tap("Personality"); await wait(0.2); ok(farm.inventory.brains == brains - 15 and zombie.nature != &"lazy", "another one for 15 brains"); farm._zombie_panel.dismiss(); await wait(0.3)
	# Training
	farm._toggle_menu(&"upgrade"); farm._upgrades.show_tab("Zombies"); await wait(0.4); await shot("lc_training")
	gold = farm.inventory.gold; var price := zombie.training_price(); await click(farm._upgrades._trainees[0].get_global_rect().get_center()); await wait(0.1); await shot("lc_chosen")
	await tap("Buy"); await wait(0.1); farm._upgrades.bar.pressed.emit(); await wait(0.1)
	ok(zombie.training == 2 and farm.inventory.gold < gold - price * 2, "trained twice in a row"); await shot("lc_trained")
	zombie.training = Zombie.training_limit; farm._show_upgrades(); ok(farm._upgrades._trainees[0].disabled and farm._upgrades.chosen.is_empty(), "complete")
	farm.army.remove(farm.army.zombies[13]); farm._show_upgrades(); ok(farm._upgrades._trainees.size() == 13, "gone from the list too"); farm._menu.close()
	farm._hint.text = Guide.TIPS[&"order_of_day"]; await wait(0.1)
	farm._saver.save_now(); await start(SaveFile.read()); ok(farm.orders.has_daily() and farm.orders.daily["wants"].size() == 5, "saved")
	finish()

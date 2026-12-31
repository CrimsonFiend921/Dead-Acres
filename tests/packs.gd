extends "res://tests/base.gd"
# What the packs for real money hold. None of them can be bought yet.
func _initialize() -> void:
	await start({"farm_size": 6, "level": 40, "early_level": 0, "gold": 100, "brains": 5, "guide_done": true, "barn": {"col": 0, "row": 0, "crops": {}}})
	var all := PaidItems.ALL
	ok(all[&"brains_small"]["brains"] == 30 and all[&"brains_medium"]["brains"] == 180 and all[&"brains_large"]["brains"] == 400, "brains")
	# A one-tap button for $1.99 stays the better deal.
	for id in [&"brains_small", &"brains_medium", &"brains_large"]:
		var each: float = float(all[id]["dollars"].substr(1)) / all[id]["brains"]
		ok(each * farm.shortcuts.BRAINS > 1.99 * 5 and each * 1200 > 4.79 * 5, "500 brains cost $%.2f" % (each * 500))
	var golds := []
	for level in [1, 20, 40, 100]:
		Rewards.level = level; golds.append([&"gold_small", &"gold_medium", &"gold_large"].map(PaidItems.gold_in))
	print("    gold at levels 1, 20, 40, 100: ", golds)
	ok(golds[2] == [31500, 115500, 231000] and golds[0][2] < golds[1][2] and golds[2][2] < golds[3][2], "gold grows with the farm"); Rewards.level = 40
	# How it will look.
	var store: Node = load("res://scripts/store_picker.gd").new(); store.setup(true)
	farm._menu.get_parent().add_child(store); store.position = Vector2(20, 500); store.refresh(farm.boosters, farm.inventory, farm.energy, farm.shortcuts, farm.paid_items, farm.pets, 40)
	for tab in ["Brains", "Gold"]:
		store._buttons[tab].pressed.emit(); await wait(0.2); store.chosen = &"brains_large" if tab == "Brains" else &"gold_large"; store.show_choice(); await wait(0.2); await shot("p_" + tab.to_lower())
		ok(find_button("Buy") == null, "can't be bought: %s" % store.bar._about.text)
	# Once a day each.
	var paid = farm.paid_items; paid.count_buy(&"gold_large"); paid.count_buy(&"brains_large")
	ok(not paid.is_left(&"gold_large") and paid.is_left(&"gold_small") and paid.is_left(&"brains_large"), "each gold pack once a day")
	store.show_choice(); await wait(0.1); await shot("p_had"); store.queue_free()
	farm._saver.save_soon(); farm._saver.save_now(); var data := SaveFile.read(); await start(data); paid = farm.paid_items
	ok(not paid.is_left(&"gold_large"), "saved"); paid._day = "2020-01-01"; ok(paid.is_left(&"gold_large"), "back the next day")
	ok(not PaidItems.can_be_bought() and farm.inventory.gold == 100 and farm.inventory.brains == 5, "nothing was sold")
	finish()

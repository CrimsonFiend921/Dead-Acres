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
	var store: Node = farm._store
	for tab in ["Brains", "Gold"]:
		# A tap on the gold or the brains at the top opens them.
		await click((farm._brains if tab == "Brains" else farm._gold).get_global_rect().get_center()); await wait(0.5)
		ok(farm._menu.current == &"store" and store._pages[tab].visible and "Coming soon" in store.bar._about.text, "%s at the top opens its page: %s" % [tab, store.bar._about.text]); await shot("p_%s_page" % tab.to_lower())
		ok(store._cards.keys().filter(func(id: StringName) -> bool: return PaidItems.ALL.has(id)).all(func(id: StringName) -> bool: return store._cards[id]._note_text.text.begins_with("Soon: $")), "every pack says soon")
		store.chosen = &"brains_large" if tab == "Brains" else &"gold_large"; store.show_choice(); await wait(0.2); await shot("p_" + tab.to_lower())
		ok(find_button("Buy") == null, "can't be bought: %s" % store.bar._about.text)
	# Once a day each.
	var paid = farm.paid_items; paid.count_buy(&"gold_large"); paid.count_buy(&"brains_large")
	ok(not paid.is_left(&"gold_large") and paid.is_left(&"gold_small") and paid.is_left(&"brains_large"), "each gold pack once a day")
	store.show_choice(); await wait(0.1); await shot("p_had"); farm._menu.close(); await wait(0.4)
	await click(farm._energy.get_global_rect().get_center()); await wait(0.5)
	ok(farm._menu.current == &"store" and store._pages["Boosters"].visible and store.chosen == farm.boosters.ENERGY, "the energy opens the boosters"); await shot("p_energy")
	store.show_tab("Shortcuts"); await wait(0.3); await shot("p_shortcuts")
	var bundle: Node = store._cards[&"all_shortcuts"]
	ok(bundle._name.get_line_count() == 2 and bundle._name.get_minimum_size().y <= bundle.TWO_LINES.size.y and bundle._name.position.y + bundle._name.size.y <= bundle._plaque.position.y, "the bundle's name fits in two lines")
	await turn(true); await wait(0.3); await shot("p_side"); await turn(false); farm._menu.close(); await wait(0.3)
	farm._saver.save_soon(); farm._saver.save_now(); var data := SaveFile.read(); await start(data); paid = farm.paid_items
	ok(not paid.is_left(&"gold_large"), "saved"); paid._day = "2020-01-01"; ok(paid.is_left(&"gold_large"), "back the next day")
	ok(not PaidItems.can_be_bought() and farm.inventory.gold == 100 and farm.inventory.brains == 5, "nothing was sold")
	finish()

extends "res://tests/base.gd"
# A tap only chooses something. Gold and brains are spent with the Buy button.
func _initialize() -> void:
	await start({"farm_size": 6, "gold": 1000, "brains": 4, "guide_done": true})
	farm.experience.level = 20; farm.inventory.gold = 1000; farm.inventory.brains = 4; farm._builder.place_barn(Rect2i(0, 0, 2, 2)); farm.inventory.changed.emit()
	# Clothes.
	farm._toggle_menu(&"closet"); await wait(0.5); await shot("b_closet")
	for id: StringName in farm.outfit.CLOTHES:
		var about: Dictionary = farm.outfit.CLOTHES[id]
		if about.has("art"): ok(about.has("front") and about.has("seat") and about.has("size"), "%s sits on a head" % id)
	await tap("Party hat"); await wait(0.2); await shot("b_try")
	ok(farm.inventory.gold == 1000 and not farm.outfit.owns(&"hat_party"), "a tap buys nothing")
	ok(not farm.outfit.is_worn(&"hat_party") and farm._menu._mirror._farmer._clothes._outfit.is_worn(&"hat_party"), "only tried on")
	await tap("Buy"); await wait(0.2); await shot("b_bought")
	ok(farm.inventory.gold == 800 and farm.outfit.is_worn(&"hat_party"), "bought and worn")
	ok(find_button("Buy") == null, "nothing left to buy")
	await tap("Crown"); await wait(0.2); await shot("b_poor"); await tap("Buy")
	ok(farm.inventory.brains == 4 and not farm.outfit.owns(&"hat_crown") and find_button("Buy").disabled, "not enough brains")
	await tap("No hat"); ok(farm.outfit.is_worn(&"hat_none"), "own clothes go on right away")
	await tap("Straw hat"); farm._closet.show_tab("Shirts"); await wait(0.1)
	ok(farm._closet.chosen.is_empty() and farm._menu._mirror._farmer._clothes._outfit.is_worn(&"hat_none"), "another tab takes it off again")
	farm._menu.close(); await wait(0.4)
	# The Store.
	farm._toggle_menu(&"shop"); await wait(0.4)
	await tap("Tomato"); await wait(0.1); await shot("b_store")
	ok(farm.inventory.gold == 800 and farm.inventory.amount(&"tomato") == 0, "seeds wait for Buy")
	await tap("Buy"); await tap("Buy")
	ok(farm.inventory.amount(&"tomato") == 2 * Prices.pack_size(&"tomato") and farm.inventory.gold == 800 - 2 * Prices.in_store(&"tomato"), "two packs")
	farm.inventory.gold = 1000; farm.inventory.changed.emit()
	farm._shop.show_tab("Farm"); await wait(0.1); ok(find_button("Buy") == null, "nothing chosen on a new tab")
	farm._toggle_menu(&"upgrade"); await wait(0.4); await shot("b_land"); ok(farm.farm_size == 6 and farm._upgrades.chosen == &"land_7", "land waits")
	farm.inventory.gold = Land.price(7); farm.inventory.changed.emit()
	await tap("Buy"); await wait(0.4); ok(farm.farm_size == 7 and farm.inventory.gold == 0, "land bought %d %d" % [farm.farm_size, farm.inventory.gold])
	# What everything does, with the game's own numbers.
	var of := func(script: String, constant: String) -> Variant: return load("res://scripts/%s.gd" % script).get_script_constant_map()[constant]
	var words := func(id: StringName) -> String: return farm._shop.about(id)
	ok("%d%%" % roundi((1.0 - of.call("neighbors", "WELL_TIME")[0]) * 100) in words.call(&"well") and "%d%%" % roundi(of.call("neighbors", "SCARECROW_BONUS") * 100) in words.call(&"scarecrow"), "well and scarecrow")
	ok("%d%%" % roundi((1.0 - of.call("kitchen", "MILL_TIME")) * 100) in words.call(&"windmill") and of.call("orders", "PAY") == 1.5 and of.call("crop_care", "FEED_BOOST") == 0.5, "windmill, orders and Zomb-Gro")
	ok(" 50 " in words.call(&"silo") and of.call("barn", "SILO_CAPACITY") == 50 and " %d " % of.call("dog", "FINDS_A_DAY") in words.call(&"dog_house"), "silo and dog")
	ok(" %d " % roundi(of.call("sentry_fence", "WATCH_SECONDS")[0] / 3600) in words.call(&"sentry_fence") and " 5 crops" in words.call(&"greenhouse") and Prices.SEED_PACK == 5, "sentry fence and greenhouse")
	ok(words.call(&"rock") == of.call("structure", "ONLY_PRETTY") and words.call(&"lamp_post") == of.call("structure", "ONLY_LIGHT"), "decorations")
	farm.inventory.gold = 0; farm.inventory.changed.emit()
	if farm._menu.current != &"shop": farm._toggle_menu(&"shop"); await wait(0.5)
	for id: StringName in farm._shop._cards:
		if not Seasons.sells(id):
			ok(not farm._shop._cards[id].visible, "no %s in this season" % id)
			continue
		farm._shop.show_item(id); await process_frame
		if not farm._shop._cards[id].disabled:
			ok(farm._shop.bar._about.text.ends_with(words.call(id)) and farm._shop.bar.size.y <= BuyBar.HEIGHT, "described %s" % id)
		if id in [&"sentry_fence", &"well", &"gate"]:
			await wait(0.1); await shot("b_about_%s" % id)
	farm._menu.close(); await wait(0.4)
	# From the Seeds menu to the shop.
	farm._builder.add_structure(&"shop", Rect2i(farm._builder.find_spot(Vector2i.ONE), Vector2i.ONE), false)
	farm.inventory.gold = 1000; farm.inventory.changed.emit()
	farm._toggle_menu(&"seeds"); await wait(0.4); await tap("Corn"); await wait(0.4)
	ok(farm._shop.chosen == &"corn" and farm.inventory.gold == 1000, "chosen in the shop, not bought")
	farm._menu.close(); await wait(0.4)
	# Zombies.
	farm.inventory.add(&"grave"); farm._builder.start_placing(&"grave"); await wait(0.2); farm._builder.confirm() if farm._builder.has_method("confirm") else await tap("Place"); await wait(0.3); farm._stop()
	farm._toggle_menu(&"zombies"); farm._zombies.show_tab("Bury"); await wait(0.4)
	await tap("Shambo"); await wait(0.1); await shot("b_bury"); ok(farm.inventory.gold == 1000, "a corpse waits")
	await tap("Buy"); await wait(0.4)
	ok(farm.inventory.gold < 1000 and farm._menu.current.is_empty(), "buried")
	farm._toggle_menu(&"zombies"); await wait(0.4); await shot("b_army"); farm._menu.close(); await wait(0.3)
	farm._open_barn() if farm.has_method("_open_barn") else farm._barn_panel.open(farm.barn, 9999, {} as Dictionary[StringName, int], 20); await wait(0.4); await shot("b_barn")
	finish()

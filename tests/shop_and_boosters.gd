extends "res://tests/base.gd"
# The shop is a building, and the Store sells boosters. Nothing takes real money.
const C := Vector2i(3, 3)
func shops() -> int: return farm.structures.values().filter(func(s): return s.id == &"shop").size()
func close() -> void: farm._menu.close(); await wait(0.4)
func _initialize() -> void:
	# A farm from before there was a shop to build.
	await start({"farm_size": 6, "level": 12, "gold": 5000, "brains": 20, "guide_done": true, "barn": {"col": 0, "row": 0, "crops": {"tomato": 10}}})
	farm._toggle_menu(&"seeds"); await wait(0.4); await tap("Corn"); await wait(0.5); await shot("s_first")
	ok(farm.placing == &"shop" and farm._menu.current.is_empty() and "free" in farm._hint.text, "no shop yet, so it comes first: " + farm._hint.text)
	await tap("Place"); await wait(0.5); await shot("s_built")
	ok(shops() == 1 and farm.inventory.gold == 5000 and not "Buy more" in farm._hint.text, "built for free: " + farm._hint.text)
	var shop = farm.structures.values().filter(func(s): return s.id == &"shop")[0]
	await click(at(shop.cells.position)); await wait(0.5); await shot("s_open")
	ok(farm._menu.current == &"shop" and farm._menu._title.text == "Shop", "a tap opens it")
	await close()
	farm._toggle_menu(&"building"); await wait(0.4); await shot("s_building")
	ok(farm._building._cards[&"shop"].disabled and farm._building._cards[&"shop"]._note_text.text == "Built", "one is enough"); await close()
	# Moved, but never deleted.
	farm._toggle_edit(); await wait(0.2); await click(at(shop.cells.position)); await wait(0.3); await shot("s_edit")
	ok(farm._moving == shop and find_button("Delete") == null and find_button("Rotate") != null, "can be moved, not deleted")
	await tap("Cancel"); farm._stop(); await wait(0.2)
	farm._saver.save_soon(); farm._saver.save_now(); var data := SaveFile.read()
	await start(data); ok(shops() == 1, "saved")
	# Boosters.
	farm._icons.icon_pressed.emit(&"store"); await wait(0.5); await shot("s_store")
	ok(farm._menu.current == &"store" and find_button("Buy") == null, "the Store opens")
	await tap("Double XP"); await wait(0.1); await shot("s_xp"); ok(not farm.boosters.is_on(&"double_xp") and farm.inventory.brains == 20, "a tap buys nothing")
	await tap("Buy"); await wait(0.1); ok(farm.boosters.is_on(&"double_xp") and farm.inventory.brains == 17, "paid with 3 brains")
	await tap("Buy"); ok(absf(farm.boosters.seconds_left(&"double_xp") - 3600) < 5, "a second one adds its time")
	await tap("Buy"); await tap("Buy"); await wait(0.1); ok(find_button("Buy") == null and farm.inventory.brains == 8, "four at most"); await shot("s_most")
	await tap("Full energy"); await wait(0.1); ok(find_button("Buy") == null, "nothing to refill")
	farm.energy.amount = 30; await wait(0.1); await tap("Buy"); await wait(0.1); ok(farm.energy.amount == 100 and farm.inventory.brains == 6, "energy is back")
	await tap("Good prices"); await tap("Buy"); await tap("Fast crops"); await tap("Buy"); await tap("Quick hands"); await tap("Buy"); await wait(0.2)
	ok(farm.inventory.gold == 5000 - 160 * farm.experience.level, "160 gold for each level")
	for tab in ["Looks", "Brains", "Gold"]:
		farm._store.show_tab(tab); await wait(0.1)
		for id in PaidItems.ALL:
			if PaidItems.ALL[id]["tab"] == tab:
				await tap(PaidItems.ALL[id]["title"]); await wait(0.05)
				ok(farm._store.chosen == id and find_button("Buy") == null and farm._store.bar._words.text.begins_with("Coming soon"), "not for sale: %s" % id)
		await shot("s_" + tab.to_lower())
	ok(not PaidItems.can_be_bought(), "no payments")
	await close(); await wait(0.3); await shot("s_clock")
	ok(farm._icons.clock.get_children().filter(func(row): return row.visible).size() == 4, "four signs under the Store")
	# What they do.
	farm._sell(&"tomato", 1); ok(farm.inventory.gold == 5000 - 160 * farm.experience.level + 27, "a tomato sells for 27")
	farm._barn_panel.open(farm.barn, 0, {} as Dictionary[StringName, int], 12); await wait(0.3); await shot("s_barn")
	ok(farm._barn_panel._rows[&"tomato"]["each"].text == "27 each", "and says so"); farm._barn_panel.dismiss(); await wait(0.3)
	ok(farm._farmer.pace == 2.0, "quick hands")
	farm._builder.add_plot(C).set_state(Plot.State.PLOWED); farm._work(C, true, &"carrot")
	ok(absf(farm.plots[C].grow_seconds - 15.0) < 2.0, "fast crops: %s" % farm.plots[C].grow_seconds)
	var points: int = farm.experience.points; farm.plots[C].set_state(Plot.State.READY, &"carrot"); farm._work(C)
	ok(farm.experience.points == points + 2, "double XP")
	for id in farm.boosters._until: farm.boosters._until[id] -= 5000
	await wait(0.7); ok(farm.boosters.running().size() == 1 and farm._farmer.pace == 1.0 and Prices.boost == 1.0, "they run out")
	farm._saver.save_soon(); farm._saver.save_now(); data = SaveFile.read()
	await start(data); ok(farm.boosters.is_on(&"double_xp") and not farm.boosters.is_on(&"good_prices"), "saved, with the time that is left")
	# A full farm still gets into the shop.
	var full := []
	for col in 5: for row in 5: full.append({"col": col, "row": row, "state": "EMPTY", "crop": "", "planted_at": 0.0})
	await start({"farm_size": 5, "gold": 500, "plots": full})
	farm._open_shop(&"sunflower"); await wait(0.4); ok(farm._menu.current == &"shop", "no room, so the menu opens by itself")
	await start({"farm_size": 6, "level": 3, "gold": 500, "guide_done": true, "barn": {"col": 0, "row": 0, "crops": {}}}); farm._levels_panel.open(farm.experience); await wait(0.4); await shot("s_levels"); farm._levels_panel.dismiss(); await wait(0.3)
	farm._gain_xp(130); await wait(0.6); await shot("s_level4"); farm._level_panel.dismiss()
	finish()

extends "res://tests/base.gd"
## Winning trophies, the shelf, and placing one on the farm.


func _initialize() -> void:
	wins_trophies = true
	await start({"farm_size": 7, "level": 8, "gold": 100, "barn": {"col": 0, "row": 0, "crops": {}}, "present_day": "2099-01-01",
		"records": {"crops_harvested": 249, "orders_filled": 4, "gold_earned": 3000}})
	ok(farm.trophies.won.is_empty() and not farm._ask_panel.visible, "none yet")
	farm.records.add(&"crops_harvested")
	farm._saver.save_soon()
	await wait(0.5)
	await shot("t_won")
	ok(farm._ask_panel.visible and farm.trophies.won.size() == 1 and &"green_thumb" in farm.trophies.won, "250 crops win a trophy")
	await tap("Put it on the farm")
	await wait(0.4)
	ok(farm.placing == &"trophy_bronze", "ready to place")
	await tap("Place")
	await wait(0.8)
	await shot("t_placed")
	ok(farm.structures.values().any(func(s: Structure) -> bool: return s.id == &"trophy_bronze") and farm.inventory.amount(&"trophy_bronze") == 0, farm._hint.text)
	await tap("Menu")
	await wait(0.3)
	await shot("t_menu")
	ok(Rect2(Vector2.ZERO, root.get_visible_rect().size).encloses(farm._icons._panel.get_global_rect()), "the menu fits")
	await tap("Trophies")
	await wait(0.4)
	await shot("t_shelf")
	var size: Vector2 = farm._trophies_panel._panel.size
	ok(farm._trophies_panel.visible and size.y < 1850 and size.x < 1080, "the shelf fits: %s" % size)
	await tap("green_thumb")
	await wait(0.4)
	ok(farm.mode == farm.Mode.WORK and "already" in farm._hint.text, farm._hint.text)
	# Saved, and not won twice. Three at once share one message.
	farm._saver.save_now()
	var saved: Dictionary = SaveFile.read()
	saved["records"]["orders_filled"] = 12
	saved["records"]["gold_earned"] = 20000
	saved["records"]["crops_harvested"] = 2600
	await start(saved)
	await wait(0.4)
	await shot("t_three")
	ok(farm.trophies.won.size() == 4 and farm._new_trophies.is_empty() and farm.inventory.amount(&"trophy_gold") == 1, "three more: %s" % [farm.trophies.won])
	await tap("See them")
	await wait(0.5)
	await shot("t_shelf_4")
	ok(farm._trophies_panel.visible, "the message leads to the shelf")
	farm._trophies_panel.dismiss()
	await wait(0.3)
	farm._toggle_menu(&"building")
	farm._building.show_tab("Decor")
	await wait(0.4)
	ok(farm._building._cards[&"trophy_gold"].visible and farm._building._cards[&"trophy_silver"].visible, "Building offers the ones that aren't placed")
	farm.inventory.use(&"trophy_gold")
	ok(not farm._building._cards[&"trophy_gold"].visible, "and hides them after that")
	farm._menu.close()
	# With the first-time tip on top, in the tallest it gets.
	GameSettings.set_tutorials(true)
	farm._guide.seen.erase(&"trophies")
	farm._guide.is_done = true
	farm._toggle_menu(&"trophies")
	await wait(0.4)
	await shot("t_tip")
	size = farm._trophies_panel._panel.size
	ok(size.y < 1900, "the shelf fits with its tip: %s" % size)
	finish()

extends "res://tests/base.gd"
# The greenhouse, from the Store to crops of another season in the barn.
const C := Vector2i(3, 2)
func inside() -> Vector2: return farm._view.screen_spot(farm.structures[C].position + Vector2(0, -60))
func _initialize() -> void:
	await start({"farm_size": 6, "level": 7, "gold": 1000, "brains": 2, "barn": {"col": 0, "row": 0, "crops": {}}})
	farm._toggle_menu(&"shop"); farm._shop.show_tab("Farm"); await wait(0.4); await shot("g_store")
	await tap("Greenhouse"); await tap("Buy")
	ok(farm.inventory.amount(&"greenhouse") == 1 and farm.inventory.gold == 200, "bought for 800 gold")
	farm._menu.close(); await wait(0.3); farm._toggle_menu(&"building"); await wait(0.4); await shot("g_build")
	await scroll_to(farm._building._cards[&"greenhouse"]); ok(farm._building._cards[&"greenhouse"].get_global_rect().end.y < 1900, "every card fits")
	await tap("Greenhouse"); await wait(0.4); farm._builder.move_preview(C); await shot("g_place"); await tap("Place"); await wait(0.6)
	var house = farm.structures[C]
	ok(farm.structures[C + Vector2i.ONE] == house, "it stands on 2 x 2 tiles")
	await click(inside()); await wait(0.4); await shot("g_panel")
	ok(farm._greenhouse_panel.visible, "a tap shows the four crops")
	await tap("Buy"); await wait(0.6); await shot("g_grow")
	ok(house.making == &"strawberry" and farm.inventory.gold == 170 and house.seconds_left() in [1799, 1800], "strawberries in summer: " + farm._hint.text)
	ok(not house._sign.visible, "no timer by itself")
	await click(inside()); await wait(0.4); await shot("g_ask"); await tap("Use 1 brain"); await wait(0.6); await shot("g_ready")
	ok(house.is_ready() and farm.inventory.brains == 1, "finished with a brain")
	farm._saver.save_now(); var saved: Dictionary = SaveFile.read(); await start(saved); house = farm.structures[C]
	ok(house.making == &"strawberry" and house.is_ready() and house.amount == 5, "saved and loaded")
	farm.barn.crops[&"carrot"] = farm.barn.capacity() - 2
	var xp: int = farm.records.count(&"crops_harvested")
	await click(inside()); await wait(0.3)
	ok(farm.barn.crops[&"strawberry"] == 2 and house.amount == 3 and house.is_ready(), "a full barn leaves the rest inside: " + farm._hint.text)
	await click(inside()); await wait(0.3); ok(house.amount == 3, "and says so: " + farm._hint.text)
	farm.barn.crops[&"carrot"] = 0
	await click(inside()); await wait(0.4); await shot("g_done")
	ok(farm.barn.crops[&"strawberry"] == 5 and house.is_empty() and farm.records.count(&"crops_harvested") == xp + 5, "all 5 in the barn")
	# Own seeds go first
	farm.inventory.add(&"grapes", 6); var gold: int = farm.inventory.gold
	await click(inside()); await wait(0.4); await shot("g_seeds"); farm._greenhouse_panel.grow_pressed.emit(&"grapes"); await wait(0.4)
	ok(farm.inventory.amount(&"grapes") == 1 and farm.inventory.gold == gold and house.making == &"grapes", "own seeds are used first")
	farm._toggle_edit(); farm._tap(C); farm._builder.delete(); ok("grapes" in farm._hint.text, farm._hint.text); farm._toggle_edit()
	# No gold
	house.take_out(); farm.inventory.gold = 10; farm.inventory.use(&"grapes"); await wait(0.3); await click(inside()); await wait(0.4)
	ok(farm._greenhouse_panel.find_children("*", "Button", true, false).filter(func(b): return b.text in ["Grow", "Buy"] and not b.disabled).is_empty(), "nothing to grow without gold or seeds")
	finish()

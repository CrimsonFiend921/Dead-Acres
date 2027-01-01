extends "res://tests/base.gd"
## The kitchen, from the Store to a sold dish.


func _initialize() -> void:
	await start({"farm_size": 6, "level": 5, "gold": 1000, "brains": 2, "present_day": "2099-01-01",
		"barn": {"col": 0, "row": 0, "crops": {"carrot": 12, "tomato": 2}}})
	farm._toggle_menu(&"shop")
	farm._shop.show_tab("Farm")
	await wait(0.4)
	await shot("k_store")
	await tap("Kitchen"); await tap("Buy")
	ok(farm.inventory.amount(&"kitchen") == 1 and farm.inventory.gold == 750, "bought")
	farm._toggle_menu(&"building")
	await wait(0.4)
	await shot("k_build")
	await scroll_to(farm._building._cards[&"kitchen"]); ok(farm._building._cards[&"kitchen"].get_global_rect().end.y < 1900, "the third row fits")
	farm._menu.close()
	farm._builder.start_placing(&"kitchen")
	farm._builder.move_preview(Vector2i(3, 2))
	farm._confirm()
	await wait(0.6)
	var kitchen: Kitchen = farm.structures[Vector2i(3, 2)]
	await click(at(Vector2i(3, 2)))
	await wait(0.4)
	ok(farm._kitchen_panel.visible, "recipes")
	await shot("k_panel")
	await tap("Cook")
	await wait(0.2)
	ok(kitchen.dish == &"juice" and farm.barn.crops[&"carrot"] == 7, "cooking: %s" % kitchen.dish)
	ok(root.get_node("Sound")._voices.any(func(voice: AudioStreamPlayer) -> bool: return voice.stream and voice.stream.resource_path.ends_with("kitchen.wav")), "the pot bubbles")
	await wait(0.4)
	await shot("k_cooking")
	await click(at(Vector2i(3, 2)))
	await wait(0.4)
	await tap("Use 1 brain")
	ok(kitchen.is_ready() and farm.inventory.brains == 1, "finished with a brain")
	await wait(0.5)
	await shot("k_ready")
	farm._saver._is_save_due = true
	farm._saver.save_now()
	change_scene_to_file("res://scenes/farm.tscn")
	await frames(4)
	farm = current_scene
	kitchen = farm.structures[Vector2i(3, 2)]
	ok(kitchen.dish == &"juice" and kitchen.is_ready(), "saved")
	var gold: int = farm.inventory.gold
	await wait(0.3)
	await click(at(Vector2i(3, 2)))
	ok(farm.inventory.gold == gold + 22 and kitchen.is_empty(), farm._hint.text)
	ok(farm.records.count(&"dishes_cooked") == 1, "counted")
	for id: StringName in Recipes.ALL:
		var worth := 0
		for crop: StringName in Recipes.ALL[id]["wants"]:
			worth += Prices.CROPS[crop] * int(Recipes.ALL[id]["wants"][crop])
		ok(Recipes.ALL[id]["gold"] > worth * 1.8 and Recipes.picture(id) != null, "%s pays %d for %d" % [id, Recipes.ALL[id]["gold"], worth])
	finish()

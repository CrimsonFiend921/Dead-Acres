extends "res://tests/base.gd"
func _initialize() -> void:
	# A farm saved by an early version, whose crops have long been ripe.
	save_as(JSON.parse_string(FileAccess.get_file_as_string("res://tests/old_save.json")))
	change_scene_to_file("res://scenes/farm.tscn"); await frames(4); farm = current_scene
	ok(farm.plots.size() == 3 and farm.plots[Vector2i(3,3)].state in [Plot.State.READY] and farm.plots[Vector2i(4,3)].state == Plot.State.PLOWED, "old plots")
	ok(farm.barn != null and farm.barn.crops[&"carrot"] == 4 and farm.inventory.gold == 321, "old barn, gold")
	ok(farm.records.count(&"crops_harvested") == 9, "old harvests")
	ok(farm.outfit.is_worn(&"hat_farm") and farm.dog == null, "old closet")
	print(farm.plots.keys(), farm.plots.values().map(func(p): return p.state))
	print("guide: ", farm._guide.visible, " ", farm._guide._text.text, " | daily ", farm._daily_panel.visible)
	await shot("s5_old"); finish()

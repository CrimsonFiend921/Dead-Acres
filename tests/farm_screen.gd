extends "res://tests/base.gd"
# The wooden counters, bars and signs of the farm screen, also with very large numbers.
func _initialize() -> void:
	await start({"farm_size": 6, "guide_done": true, "gold": 1234567, "brains": 12345, "level": 87, "xp": 9000, "energy": 40, "dog": true, "army": [Zombie.new(&"shambo").to_save()], "barn": {"col": 0, "row": 0, "crops": {}}, "plots": [
		{"col": 3, "row": 3, "state": "READY", "crop": "tomato", "planted_at": 0.0}, {"col": 4, "row": 4, "state": "GROWING", "crop": "pumpkin", "planted_at": Time.get_unix_time_from_system() - 25}],
		"structures": [{"id": "trophy_bronze", "col": 1, "row": 4, "flipped": false}, {"id": "trophy_silver", "col": 2, "row": 5, "flipped": false}, {"id": "trophy_gold", "col": 3, "row": 5, "flipped": false}]})
	await wait(1.0)
	var parts := [farm._level, farm._energy, farm._gold, farm._brains]
	for part in parts: ok(part.get_global_rect().position.x >= 0 and part.get_global_rect().end.x <= 1080, "%s stays on the screen: %s" % [part.name, part.get_global_rect()])
	ok(farm._level.get_global_rect().end.x <= farm._energy.position.x + farm._energy.get_parent().global_position.x and farm._energy.size.x > 200, "nothing overlaps at the top")
	farm._bring_dog(); farm.dog.point_at(Vector2i(1, 2)); await wait(4)
	await click(at(Vector2i(4, 4))); await wait(0.4); await shot("n_farm")
	farm._icons.set_open(true); await wait(0.4); await shot("n_menu"); farm._icons.set_open(false)
	farm.inventory.gold = 50; farm.inventory.brains = 0; farm.inventory.changed.emit(); await wait(0.8); await shot("n_small")
	finish()

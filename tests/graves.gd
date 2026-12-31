extends "res://tests/base.gd"
## The gravestone, and every zombie on its way out of the ground.
func _initialize() -> void:
	var graves := []
	var now := Time.get_unix_time_from_system()
	var types := ["", "shambo", "shroomy", "drizzle", "pip", "shroomy", "brutus", "farmhand", "drizzle"]
	for i in 9:
		graves.append({"id": "grave", "col": 2 + i % 3 * 2, "row": 1 + i / 3 * 2, "flipped": i == 8, "zombie": types[i], "mutation": "",
			"buried_at": now - (100 if i % 2 else 10), "rises_at": now + (100 if i % 3 else 1)})
	await start({"farm_size": 8, "level": 12, "farmer": "man", "present_day": "2099-01-01", "barn": {"col": 0, "row": 6, "crops": {}}, "structures": graves})
	await wait(1.5); await shot("gr_all")
	ok(farm.structures.values().size() == 9 and farm.structures[Vector2i(2, 1)].is_empty(), "nine graves")
	finish()

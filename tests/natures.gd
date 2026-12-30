extends "res://tests/base.gd"
## Every zombie rises with a personality.
func _initialize() -> void:
	var old := Zombie.new(&"brutus").to_save(); old.erase("nature")
	var dreamy := Zombie.new(&"brutus"); dreamy.nature = &"dreamy"; dreamy.mutation = &"pumpkin"; dreamy.name = "Big Bob"; dreamy.back_at = Time.get_unix_time_from_system() + 500
	await start({"farm_size": 7, "level": 12, "gold": 5000, "brains": 3, "present_day": "2099-01-01", "army": [old, dreamy.to_save()], "barn_level": 1,
		"barn": {"col": 0, "row": 0, "crops": {"carrot": 5, "corn": 4, "tomato": 4, "potato": 2, "pumpkin": 1}},
		"structures": [{"id": "grave", "col": 4, "row": 3, "flipped": false, "zombie": "shambo", "mutation": "", "buried_at": 0, "rises_at": 1}]})
	ok(not farm.army.zombies[0].nature.is_empty(), "an old zombie gets one: %s" % farm.army.zombies[0].nature)
	var plain := Zombie.new(&"shambo")
	var health := plain.stat("health"); plain.nature = &"lazy"
	ok(is_equal_approx(plain.stat("health"), health * 1.2), "lazy ones have more health")
	plain.nature = &"hungry"; plain.meal = &"potato"
	ok(is_equal_approx(plain.stat("health"), health * 1.45), "a hungry one gets more out of a potato")
	await click(at(Vector2i(4, 3))); await wait(0.6)
	ok(farm.army.zombies.size() == 3 and not farm.army.zombies[2].nature.is_empty(), farm._ask_panel._text.text)
	await wait(0.3); farm._ask_panel.dismiss(); await wait(1); await shot("na_rise")
	GameSettings.set_tutorials(true)
	farm._keeper.show_zombie(farm.army.zombies[1]); await wait(0.5)
	ok("Dreamy" in farm._zombie_panel._about.text and farm._zombie_panel.has_tip(), "in the panel, with a tip")
	ok(farm._zombie_panel._panel.get_global_rect().size.y < 1900, "fits: %s" % farm._zombie_panel._panel.get_global_rect())
	await shot("na_panel")
	finish()

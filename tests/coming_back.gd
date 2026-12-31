extends "res://tests/base.gd"
## Coming back to a late farm: one dialog at a time, and first-time tips for the newest features.
func _initialize() -> void:
	teaches = true; shows_news = true; wins_trophies = true; has_challenges = true
	var now := Time.get_unix_time_from_system()
	var z := Zombie.new(&"shambo"); z.is_helping = true; z.nature = &"busy"; z.wins = 5
	await start({"farm_size": 8, "level": 100, "gold": 6000, "farmer": "man", "army": [z.to_save(), Zombie.new(&"corny").to_save(), Zombie.new(&"tommy").to_save()], "guide_done": true, "present_day": "2099-01-01", "saved_at": now - 30000,
		"tips_seen": ["season_clock", "season_crops", "reminders", "weather", "night", "zomb_gro", "farmhand"],
		"records": {"gold_earned": 12345678, "crops_harvested": 45678, "zombies_grown": 4, "invasions_won": 4}, "wins_at": {"pete": 3, "plum": 3, "bristle": 1},
		"barn": {"col": 0, "row": 0, "crops": {"corn": 4}}, "plots": [{"col": 3, "row": 3, "state": "GROWING", "crop": "corn", "planted_at": now - 9000, "grow_seconds": 300}]})
	await wait(0.5); await shot("t_home"); ok(farm._homecoming_panel.visible and not farm._ask_panel.visible, "one dialog at a time"); farm._homecoming_panel.dismiss(); await wait(0.6)
	ok(farm._ask_panel.visible, "then the trophies"); farm._ask_panel.dismiss(); await wait(0.5)
	farm._follow_daylight()
	var tips := []
	for i in 4:
		await wait(0.4); await shot("t_tip%d" % i)
		if farm._guide.visible:
			tips.append(farm._guide._tip); await click(farm._guide._got_it.get_global_rect().get_center())
	ok(&"endless" in tips and &"new_farm" in tips, "tips %s" % [tips])
	await wait(2.5)
	finish()

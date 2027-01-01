extends "res://tests/base.gd"
## Crops get stars for many harvests, and golden ones turn up now and then.
func _initialize() -> void:
	await start({"farm_size": 7, "level": 11, "gold": 0, "owned": {"potato": 5}, "present_day": "2099-01-01", "tips_seen": ["goals", "season_clock", "season_crops", "reminders", "training"],
		"crop_counts": {"corn": 49, "carrot": 1700, "tomato": 299, "potato": 5000, "chili": 45}, "records": {"crops_harvested": 7002},
		"barn": {"col": 0, "row": 0, "crops": {}},
		"plots": [{"col": 3, "row": 3, "state": "READY", "crop": "corn", "planted_at": 0}, {"col": 4, "row": 3, "state": "PLOWED", "crop": "", "planted_at": 0}]})
	GameSettings.set_tutorials(true)
	farm._guide.is_done = true
	ok(farm._harvest_bonus(Vector2i(3, 3)) == 0.0, "corn has no star before 50 harvests")
	farm._work(Vector2i(3, 3))
	ok("mastery" in farm._hint.text and farm.inventory.gold == 100, "%s %d gold" % [farm._hint.text, farm.inventory.gold])
	await wait(0.9)
	await shot("ma_star")
	farm._seeds.select(&"potato")
	farm._work(Vector2i(4, 3))
	var plot: Plot = farm.plots[Vector2i(4, 3)]
	ok(is_equal_approx(plot.grow_seconds, 2700.0 * 0.85) and is_equal_approx(farm._harvest_bonus(Vector2i(4, 3)), 0.2 + farm.mixed_harvest.bonus()), "five stars: 15% faster and 20% more gold")
	farm._open_goals()
	await wait(0.3)
	await tap("Mastery")
	await wait(0.4)
	ok(farm._goals_panel._panel.size.y < 1900 and farm._goals_panel._panel.size.x < 1080, "fits: %s" % farm._goals_panel._panel.size)
	await shot("ma_page")
	await click(farm._goals_panel._turn.get_global_rect().get_center())
	await wait(0.2)
	await shot("ma_page_2")
	finish()

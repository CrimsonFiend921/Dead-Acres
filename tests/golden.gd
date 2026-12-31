extends "res://tests/base.gd"
## Now and then a crop turns out golden, and sells for much more.
func _initialize() -> void:
	await start({"farm_size": 7, "level": 6, "gold": 100, "present_day": "2099-01-01", "tips_seen": ["goals", "season_clock", "season_crops", "reminders", "training", "night", "weather"],
		"barn": {"col": 0, "row": 0, "crops": {}},
		"plots": [{"col": 3, "row": 3, "state": "READY", "crop": "corn", "planted_at": 0}, {"col": 4, "row": 3, "state": "READY", "crop": "corn", "planted_at": 0, "golden": true},
			{"col": 3, "row": 4, "state": "READY", "crop": "tomato", "planted_at": 0, "golden": true}, {"col": 4, "row": 4, "state": "READY", "crop": "tomato", "planted_at": 0},
			{"col": 5, "row": 4, "state": "PLOWED", "crop": "", "planted_at": 0}]})
	farm._guide.is_done = true
	await wait(0.5)
	await shot("go_farm")
	var golden: Plot = farm.plots[Vector2i(4, 3)]
	ok(golden._shine != null and farm.plots[Vector2i(3, 3)]._shine == null, "rays stand behind it")
	ok(golden.shines() and not farm.plots[Vector2i(3, 3)].shines(), "one of the two corn plots shines")
	var gold: int = farm.inventory.gold
	farm._work(Vector2i(4, 3))
	ok(farm.inventory.gold == gold + Prices.CROPS[&"corn"] * 10, "%s %d" % [farm._hint.text, farm.inventory.gold - gold])
	ok(farm.records.count(&"golden_crops") == 1 and not golden.is_golden and golden._shine == null, "counted, and the plot is plain again")
	await wait(0.6)
	await shot("go_harvest")
	farm.golden_chance = 1.0
	farm._seeds.select(&"carrot")
	farm._work(Vector2i(5, 4))
	var carrot: Plot = farm.plots[Vector2i(5, 4)]
	ok(carrot.is_golden and not carrot.shines(), "nobody sees it before it is ripe")
	farm._saver.save_soon()
	farm._saver.save_now()
	await start(SaveFile.read())
	ok(farm.plots[Vector2i(5, 4)].is_golden, "saved")
	finish()

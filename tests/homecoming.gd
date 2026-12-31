extends "res://tests/base.gd"
## The player comes back to a farm where a lot went on.
func _initialize() -> void:
	shows_news = true
	var now := Time.get_unix_time_from_system()
	var army := []
	for type in ["shambo", "farmhand", "drizzle", "shroomy"]:
		var zombie := Zombie.new(StringName(type)); zombie.is_helping = type != "shroomy"
		if type == "shambo": zombie.name = "Big Bob"
		if type == "shroomy": zombie.back_at = now - 100
		army.append(zombie.to_save())
	var plots := []
	for i in 6: plots.append({"col": i % 3 + 3, "row": 3 + i / 3, "state": "GROWING", "crop": "corn", "planted_at": now - 9000, "grow_seconds": 300})
	plots.append({"col": 3, "row": 5, "state": "GROWING", "crop": "potato", "planted_at": now - 9000, "grow_seconds": 300})
	var data := {"farm_size": 8, "level": 15, "gold": 100, "army": army, "saved_at": now - 7500, "barn_level": 0, "present_day": "2000-01-01",
		"barn": {"col": 0, "row": 0, "crops": {"carrot": 5}}, "plots": plots, "farmer": "man",
		"structures": [{"id": "grave", "col": 6, "row": 3, "flipped": false, "zombie": "shambo", "mutation": "", "buried_at": 0, "rises_at": 1},
			{"id": "sentry_fence", "col": 4, "row": 0, "flipped": false, "started_at": 0, "ready_at": 1}]}
	await start(data)
	ok(farm._homecoming_panel.visible and farm.barn.stored() == 12, "seven crops are in the barn: %d" % farm.barn.stored())
	ok(farm.plots.values().all(func(plot: Plot) -> bool: return plot.is_growing() and plot.is_watered), "and new ones grow, watered")
	for row in farm._homecoming_panel._list.get_children(): print("     ", row.find_children("*", "Label", true, false)[0].text)
	ok(farm._homecoming_panel._panel.size.y < 1900, "fits: %s" % farm._homecoming_panel._panel.size)
	await wait(0.4); await shot("ho_panel")
	farm._homecoming_panel.dismiss(); await wait(0.4)
	ok(farm._daily_panel.visible, "then the present"); await shot("ho_present")
	data["saved_at"] = now - 60
	await start(data)
	ok(not farm._homecoming_panel.visible, "not after a minute")
	finish()

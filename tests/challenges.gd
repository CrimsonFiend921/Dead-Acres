extends "res://tests/base.gd"
## Three challenges a day, from the first look to the bonus.
func _initialize() -> void:
	has_challenges = true
	var plots := []
	for i in 4:
		plots.append({"col": i, "row": 5, "state": "READY", "crop": "corn", "planted_at": 0})
	await start({"farm_size": 7, "level": 9, "gold": 100, "present_day": "2099-01-01", "plots": plots, "tips_seen": ["goals", "season_clock", "season_crops", "reminders"],
		"barn": {"col": 0, "row": 0, "crops": {}}, "structures": [{"id": "kitchen", "col": 4, "row": 1, "flipped": false}]})
	GameSettings.set_tutorials(true)
	farm._guide.is_done = true
	ok(farm.challenges.tasks.size() == 3 and farm._challenge_keeper._kinds().size() == 5, "three of the five kinds this farm can do")
	# The same three every time.
	farm.challenges.tasks[0].merge({"kind": &"crop", "crop": &"corn", "needs": 3, "from": farm.records.crop_count(&"corn")}, true)
	farm.challenges.tasks[1].merge({"kind": &"dishes", "crop": &"", "needs": 2, "from": farm.records.count(&"dishes_cooked")}, true)
	farm.challenges.tasks[2].merge({"kind": &"water", "crop": &"", "needs": 14, "from": farm.records.count(&"crops_watered")}, true)
	farm._icons.set_open(true)
	await wait(0.3)
	await tap("Goals")
	await wait(0.4)
	ok(farm._goals_panel.shown == &"today" and farm._goals_panel._tip.visible, "today's page opens with its tip")
	ok(farm._goals_panel._panel.size.y < 1900 and farm._goals_panel._panel.size.x < 1080, "fits: %s" % farm._goals_panel._panel.size)
	await shot("ch_new")
	farm._goals_panel.dismiss()
	await wait(0.3)
	for i in 3:
		farm._work(Vector2i(i, 5))
	ok(farm.challenges.waiting() == 1 and "Challenge" in farm._hint.text, farm._hint.text)
	await wait(0.6)
	await shot("ch_hint")
	farm._open_goals()
	await wait(0.4)
	await shot("ch_done")
	var gold: int = farm.inventory.gold
	var xp: int = farm.experience.points
	farm._goals_panel.challenge_pressed.emit(0)
	ok(farm.inventory.gold == gold + 155 and farm.experience.points == xp + 20, "paid 155 gold and 20 XP: %d, %d" % [farm.inventory.gold - gold, farm.experience.points - xp])
	farm._goals_panel.challenge_pressed.emit(0)
	ok(farm.inventory.gold == gold + 155, "only once")
	farm.records.add(&"dishes_cooked", 2)
	farm.records.add(&"crops_watered", 20)
	ok(farm.challenges.waiting() == 3, "two and the bonus")
	farm._saver.save_soon()
	farm._saver.save_now()
	await start(SaveFile.read())
	ok(farm.challenges.waiting() == 3 and farm.challenges.done() == 3, "saved")
	farm._open_goals()
	for i in 3:
		farm._goals_panel.challenge_pressed.emit(i)
	var brains: int = farm.inventory.brains
	farm._goals_panel.bonus_pressed.emit()
	farm._goals_panel.bonus_pressed.emit()
	await wait(0.5)
	ok(farm.inventory.brains == brains + 1 and farm.challenges.waiting() == 0, "one bonus with a brain")
	await shot("ch_all")
	await tap("Goals")
	await wait(0.2)
	await shot("ch_goals")
	ok(farm._goals_panel.shown == &"goals", "the other page has the goals")
	farm._goals_panel.dismiss()
	# The next day, with one finished and not collected.
	farm.challenges.day = "2020-01-01"
	farm.challenges.tasks[0]["is_paid"] = false
	farm.challenges.tasks[0].merge({"kind": &"harvest", "crop": &"", "needs": 1, "from": 0}, true)
	gold = farm.inventory.gold
	farm._open_goals()
	ok(farm.inventory.gold == gold + 155 and farm.challenges.done() == 0, "new ones the next day, and the old one is paid")
	farm.experience.level = 60
	for i in 40:
		farm.challenges.renew(60, [&"crop", &"gold", &"moves", &"orders", &"zombies", &"invasions", &"harvest", &"water"] as Array[StringName], farm._challenge_keeper._crops())
		farm._goals_panel._show_page(&"today")
	await shot("ch_late")
	finish()

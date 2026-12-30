extends "res://tests/base.gd"
## Large numbers are easy to read, and long buttons fit, on a level 100 farm.
func _initialize() -> void:
	has_challenges = true
	var hand := Zombie.new(&"farmhand"); hand.is_helping = true; hand.nature = &"dreamy"; hand.training = 12
	await start({"farm_size": 10, "level": 100, "gold": 1234567, "army": [hand.to_save()], "farmer": "man", "present_day": "2099-01-01",
		"goals": {"gold": 2}, "records": {"gold_earned": 7000, "crops_harvested": 45678}, "barn": {"col": 0, "row": 0, "crops": {}}})
	farm._ask_panel.dismiss(); await wait(0.4)
	farm._open_goals(); farm._goals_panel._show_page(&"today"); await wait(0.4); await shot("lg_today")
	farm._goals_panel._show_page(&"goals"); await wait(0.4); await shot("lg_goals")
	var texts: Array = farm._goals_panel.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	print("     ", texts.filter(func(text: String) -> bool: return "gold" in text or "000" in text))
	farm._goals_panel.dismiss(); await wait(0.3)
	farm._records_panel.open(farm.records, 100); await wait(0.3)
	texts = farm._records_panel.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	ok("45,678" in texts or "45.678" in texts, "High Score numbers"); farm._records_panel.dismiss(); await wait(0.3)
	farm._keeper.show_zombie(farm.army.zombies[0]); await wait(0.4); await shot("lg_zombie")
	var job: Button = farm._zombie_panel._job
	ok(job.get_theme_font(&"font").get_string_size(job.tr(job.text), HORIZONTAL_ALIGNMENT_LEFT, -1, job.get_theme_font_size(&"font_size")).x < job.size.x - 30, "the job fits its button")
	farm._levels_panel.open(farm.experience); await wait(0.4); await shot("lg_levels")
	farm._zombie_panel.dismiss()
	await wait(1.0)
	finish()

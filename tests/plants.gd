extends "res://tests/base.gd"
## The Plants tab of the Zompedia, and the late crops in the goals and in the mastery.
func _initialize() -> void:
	await start({"farm_size": 6, "level": 62, "gold": 0, "present_day": "2099-01-01", "crop_counts": {"artichoke": 24, "corn": 60}, "records": {"crops_harvested": 84},
		"barn": {"col": 0, "row": 0, "crops": {}}, "plots": [{"col": 3, "row": 3, "state": "READY", "crop": "artichoke", "planted_at": 0}]})
	# Goals.
	var shown: Array = farm.goals.sorted(62)
	ok(&"artichokes" in shown and &"pineapples" in shown and &"dragon_fruits" not in shown, "goals for the new crops from their levels on")
	ok(farm.goals.count(&"artichokes") == 24 and not farm.goals.is_reached(&"artichokes"), "24 artichokes so far")
	farm._work(Vector2i(3, 3)); await wait(0.2)
	ok(farm.goals.is_reached(&"artichokes") and farm.goals.collect(&"artichokes") == [25, 1500, 1], "the 25th reaches it")
	# Mastery.
	farm._open_goals(); await wait(0.3); await tap("Mastery"); await wait(0.3)
	ok(farm._goals_panel._crops.size() == farm.CROPS.size(), "every crop has its place in the mastery")
	for page in farm._goals_panel._pages():
		await shot("pl_mastery_%d" % page)
		if page + 1 < farm._goals_panel._pages(): await click(farm._goals_panel._turn.get_global_rect().get_center()); await wait(0.2)
	ok(farm._goals_panel._list.find_children("*", "Label", true, false).all(func(l: Label) -> bool: return not "Dragon" in l.text and not "level" in l.text), "the dragon fruit is a secret")
	farm._goals_panel.dismiss(); await wait(0.3)
	# The Plants tab.
	farm._toggle_menu(&"zompedia"); farm._zompedia.show_tab("Plants"); await wait(0.4); await shot("pl_tab")
	var cards: Dictionary = farm._zompedia._plants
	ok(cards.size() == farm.CROPS.size() and cards[&"dragon_fruit"].is_locked() and cards[&"artichoke"]._note_text.text == "25 harvested", "all crops, with their harvests or in a chained box")
	var screen := root.get_visible_rect()
	for id: StringName in cards:
		cards[id].pressed.emit(); await wait(0.25)
		var fits: bool = screen.encloses(farm._plant_panel._panel.get_global_rect())
		if not fits: ok(false, "%s fits: %s" % [id, farm._plant_panel._panel.get_global_rect()])
		if id in [&"carrot", &"melon", &"dragon_fruit", &"brain_berry", &"potato"]: await shot("pl_%s" % id)
		farm._plant_panel.dismiss(); await wait(0.2)
	var words := func(id: StringName) -> String: return str(farm._plant_panel.needs(id, 62)) + str(farm._plant_panel.gives(id, farm.records, farm.outfit))
	var fruit: String = words.call(&"dragon_fruit")
	ok("Level 80" in fruit and "600 gold for 5" in fruit and "autumn" in fruit and "24h" in fruit and "540 gold" in fruit and "170 XP" in fruit and "Fierce" in fruit and "+100% health" in fruit, fruit)
	ok("only in summer" in words.call(&"melon") and "Free" in words.call(&"carrot") and "Not for sale" in words.call(&"brain_berry") and "Beet burger" in words.call(&"beet"), "seasons, prices and dishes")
	ok("Next star after 15 more" in words.call(&"artichoke"), "and how far the next star is")
	await turn(true); cards[&"potato"].pressed.emit(); await wait(0.4); await shot("pl_wide")
	ok(root.get_visible_rect().encloses(farm._plant_panel._panel.get_global_rect()), "fits sideways")
	finish()

extends "res://tests/base.gd"
## What is left to do after level 100: legend stars, the collection, and the endless rule of the week.


func _initialize() -> void:
	has_week_rule = true
	var trophies: Array = load("res://scripts/trophies.gd").ALL.keys()
	var army := range(6).map(func(i: int) -> Dictionary:
		var zombie := Zombie.new(&"brutus"); zombie.wins = 40; zombie.training = 14; return zombie.to_save())
	army[0]["mutation"] = "corn"; army[1]["mutation"] = "corn"; army[2]["mutation"] = "carrot"; army[3]["mutation"] = "tomato"
	await start({"farm_size": 8, "level": 100, "xp": 0, "gold": 0, "brains": 0, "barn_level": 3, "farmer": "man", "army": army, "energy": 100, "trophies": Array(trophies), "guide_done": true, "present_day": "2099-01-01", "grown": {"brutus": 6, "shambo": 1},
		"wins_at": {"pete": 20, "plum": 20, "bristle": 20}, "records": {"best_wave": 20, "wave_prizes": 2}, "barn": {"col": 0, "row": 0, "crops": {}}, "plots": []})
	# Legend stars
	ok(farm.experience.title() == "Level 100: 0k / 333k" and farm.experience.missing() == 0, farm.experience.title())
	farm._gain_xp(300000); ok(farm.records.count(&"legend_stars") == 0 and farm.experience.progress() > 0.89, "on the way"); farm._gain_xp(50000); await wait(0.5); await shot("fg_star")
	ok(farm.records.count(&"legend_stars") == 1 and farm.inventory.brains == 5 and farm.experience.title() == "Legend 1: 16k / 333k", "a star and 5 brains: " + farm.experience.title())
	ok(farm._ask_panel.visible, "it says so"); farm._ask_panel.dismiss(); await wait(0.3)
	farm._records_panel.open(farm.records, 100); await wait(0.4); await shot("fg_records"); farm._records_panel.dismiss(); await wait(0.3)
	# Collection
	ok(farm.army.found(&"brutus").size() == 3, "those of today count: %s" % [farm.army.found(&"brutus")])
	var zombie := Zombie.new(&"brutus"); zombie.mutation = &"chili"; ok(farm.army.collect(zombie) == 4 and farm.army.collect(zombie) == 0, "the fourth one wins 4 brains, once")
	farm._toggle_menu(&"zompedia"); farm._zompedia.show_tab("Collection"); await wait(0.4); await shot("fg_collection")
	farm._zompedia.collection_pressed.emit(&"brutus"); await wait(0.4); await shot("fg_brutus"); ok(farm._collection_panel.visible and "8" in farm._collection_panel._prize.text, farm._collection_panel._prize.text)
	farm._collection_panel.dismiss(); farm._menu.close(); await wait(0.4)
	# The endless rule of the week
	var week: GDScript = load("res://scripts/endless_week.gd"); week.forced = &"food_fight"
	farm._toggle_menu(&"invasion"); farm._raid.rival = &"endless"; farm._raid._show(); await wait(0.4); await shot("fg_week"); ok("Food fight" in farm._raid._about.text and "wave 5" in farm._raid._about.text, farm._raid._about.text)
	await click(farm._raid._go.get_global_rect().get_center()); await wait(7.0); await shot("fg_fight")
	ok(farm._invasion.hands.all(func(hand: Node) -> bool: return hand.is_far_off()), "everybody throws")
	farm._invasion.wave = 12; farm._go_back(); await wait(2.2); await shot("fg_prize")
	ok("Prize of the week" in farm._results_panel.find_children("*", "Label", true, false).reduce(func(all: String, label: Node) -> String: return all + label.text, "") and farm.endless_week.best == 11 and farm.endless_week.paid == 2, "two prizes: best %d" % farm.endless_week.best)
	ok(farm.endless_week.add(11) == Vector2i.ZERO and farm.endless_week.add(15).y == 4, "each once a week"); farm.endless_week.week -= 1; ok(farm.endless_week.next_prize() == 5, "a new week")
	for id: StringName in week.RULES: week.forced = id; farm._raid._show(); await wait(0.05)
	for rule: StringName in [&"rush", &"iron", &"crowd", &"no_nap"]:
		var battle: Node = load("res://scripts/endless_invasion.gd").new([] as Array[Zombie], 0, rule); print(rule, " ", battle._guards()); battle.free()
	farm._hint.text = Guide.TIPS[&"collection"]; await wait(0.1)
	farm._results_panel.dismiss(); farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.experience.stars == 1 and farm.experience.points > 0 and farm.army.found(&"brutus").size() == 4, "saved")
	finish()

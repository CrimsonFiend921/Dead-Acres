extends "res://tests/base.gd"
## The tour of the screen, the tips for new things, the switch and the page on how to play.
func _initialize() -> void:
	teaches = true
	# A new player sees it while the first crop grows.
	await start({"farm_size": 5, "crops_planted": 1, "farmer": "man", "barn": {"col": 1, "row": 1, "crops": {}}, "plots": [{"col": 3, "row": 3, "state": "PLANTED", "crop": "carrot", "planted_at": Time.get_unix_time_from_system() - 2.0}]})
	await wait(0.5)
	var guide: Node = farm._guide
	var screen: Rect2 = farm.get_viewport_rect()
	for id: StringName in guide.TOUR:
		ok(guide._tip == id and guide.visible and guide.pointer.visible and screen.encloses(guide.pointer.target), "%s at %s" % [id, guide.pointer.target])
		ok(not guide.get_global_rect().intersects(guide.pointer.target), "the note doesn't cover it")
		await shot("tour_" + id)
		await tap("Got it" if id == &"tour_menu" else "Next"); await wait(0.2)
	ok(guide._tip == &"" and guide.TOUR.all(func(id: StringName) -> bool: return id in guide.seen), "and then on with the crop: " + guide._text.text)
	# On its side.
	guide.seen.clear(); guide.start_tour(); await turn(true); screen = farm.get_viewport_rect()
	for id: StringName in guide.TOUR:
		guide.refresh(); await wait(0.2); ok(guide._tip == id and screen.encloses(guide.pointer.target) and not guide.get_global_rect().intersects(guide.pointer.target), "%s sideways" % id)
		await shot("tour_side_" + id); guide.mark_seen(id)
	guide.seen.clear(); guide.start_tour(); guide.refresh(); await tap("Skip the tour"); ok(guide._tip == &"", "or skip it"); await turn(false)
	# New things, at the level that brings them.
	await start({"farm_size": 6, "level": 5, "early_level": 0, "gold": 100, "guide_done": true, "crops_planted": 9, "crops_harvested": 9, "farmer": "man", "records": {"crops_harvested": 9}, "barn": {"col": 1, "row": 1, "crops": {}},
		"structures": [{"id": "shop", "col": 4, "row": 1, "flipped": false}]})
	guide = farm._guide; guide.is_done = true; guide._queue.clear()
	farm._gain_xp(farm.experience.needed() if farm.experience.has_method("needed") else 2000); farm._celebrate_level(); await wait(0.6)
	ok(farm.experience.level >= 6 and &"opened_silo" in guide.waiting() and &"opened_dog_house" in guide.waiting(), "level %d: %s" % [farm.experience.level, guide.waiting()])
	farm._level_panel.dismiss(); await wait(0.6); guide._queue.erase(&"opened_silo"); guide._queue.push_front(&"opened_silo"); guide.refresh(); await wait(0.2)
	ok(guide._tip == &"opened_silo" and guide.pointer.visible, "points at the shop: " + guide._text.text); await shot("tour_new")
	farm._saver._is_save_due = true; farm._saver.save_now(); ok("opened_dog_house" in SaveFile.read()["tips_waiting"], "the others are kept for the next time")
	# The switch. What comes up while it is off doesn't have to be tapped away afterwards.
	farm._settings_panel.open(); await wait(0.4); await shot("tour_settings"); await tap("Tutorials"); farm._settings_panel.dismiss(); await wait(0.5)
	ok(not GameSettings.tutorials() and not guide.visible, "turned off, nothing shows")
	farm.experience.level = 8; farm._celebrated_level = 7; farm._celebrate_level(); await wait(0.4); farm._level_panel.dismiss(); farm._follow_daylight(); await wait(0.4)
	ok(&"opened_kitchen" in guide.waiting() and &"knacks" in guide.waiting(), "missed: %s" % [guide.waiting()])
	farm._settings_panel.open(); await wait(0.4); await tap("Tutorials"); farm._settings_panel.dismiss(); await wait(0.6); await shot("tour_on_again")
	ok(GameSettings.tutorials() and not guide.visible and guide.waiting().is_empty() and "How to play" in farm._hint.text, "turned on, nothing to tap away: " + farm._hint.text)
	for menu: StringName in [&"shop", &"closet", &"zompedia", &"store", &"zombies", &"invasion"]:
		farm._toggle_menu(menu); await wait(0.3); ok(not guide.visible, "nor in the menu %s" % menu); farm._menu.close(); await wait(0.1)
	farm._goals_panel.set_tip(""); farm._open_goals(); await wait(0.3); ok(not farm._goals_panel.has_tip(), "nor in the goals"); farm._goals_panel.dismiss(); await wait(0.3)
	farm._lessons.walks._next_at = 0; await wait(0.4); ok(not guide.visible, "and no guided tour of what could be done already")
	ok(guide.first_time(&"greenhouse") != "" and &"soil" not in guide.seen, "what is still ahead will be explained")
	farm.experience.level = 10; farm._celebrated_level = 9; farm._celebrate_level(); await wait(0.4); farm._level_panel.dismiss(); await wait(0.6)
	ok(guide.visible and String(guide._tip).begins_with("opened_"), "a new level brings its tip: " + guide._text.text); guide._queue.clear(); guide.refresh()
	for sideways: bool in [false, true]:
		await turn(sideways); farm._settings_panel.open(); await wait(0.4); await shot("tour_settings_%s" % sideways)
		find_button("How to play").pressed.emit(); await wait(0.5); await shot("how_to_%s" % sideways)
		var page: Node = farm._settings_panel._how_to
		ok(page.is_visible_in_tree() and page._panel.size.y * page._panel.scale.y <= page.size.y, "how to play fits")
		ok(page.PARTS.size() == HowToSteps.ALL.size(), "steps for every part")
		var early: Array = page.parts(10).map(func(part: Array) -> String: return part[1])
		ok("Pets" in early and "Dishes" in early and "Raids" not in early and "Errands" not in early, "only what level 10 has opened")
		ok(HowToSteps.of("Room for zombies", 17).size() == HowToSteps.of("Room for zombies", 18).size() - 1, "no word about Farmhands before level 18")
		page.dismiss(); Rewards.level = 100; await wait(0.3); page.popup(); await wait(0.5); await shot("how_to_all_%s" % sideways)
		var buttons: Array = page._parts_list.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Step by step")
		ok(buttons.size() == page.PARTS.size(), "a button on every part")
		for i in buttons.size():
			buttons[i].pressed.emit(); await wait(0.3)
			var steps: Node = page._steps; var texts: Array = HowToSteps.ALL[page.PARTS[i][1]]
			if not (steps.visible and steps._steps.get_child_count() == texts.size() and steps._panel.size.y * steps._panel.scale.y <= steps.size.y and steps._panel.scale.x > 0.8):
				ok(false, "%s fits: %s x %s" % [page.PARTS[i][1], steps._panel.size, steps._panel.scale])
			if i in [0, 2, 8, 14]: await shot("steps_%d_%s" % [i, sideways])
			farm._go_back(); await wait(0.2)
			if steps.visible or not page.visible: ok(false, "back closes only the steps")
		page.dismiss(); Rewards.level = 10; await wait(0.3); farm._settings_panel.dismiss(); await wait(0.3)
	finish()

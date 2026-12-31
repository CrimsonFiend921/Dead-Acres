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
	ok(farm.experience.level >= 6 and &"opened_silo" in guide.waiting() and &"opened_dog" in guide.waiting(), "level %d: %s" % [farm.experience.level, guide.waiting()])
	farm._level_panel.dismiss(); await wait(0.6); guide._queue.erase(&"opened_silo"); guide._queue.push_front(&"opened_silo"); guide.refresh(); await wait(0.2)
	ok(guide._tip == &"opened_silo" and guide.pointer.visible, "points at the shop: " + guide._text.text); await shot("tour_new")
	farm._saver._is_save_due = true; farm._saver.save_now(); ok("opened_dog" in SaveFile.read()["tips_waiting"], "the others are kept for the next time")
	for id: StringName in guide.TIPS:
		if id.begins_with(guide.NEW): ok(Unlocks.LEVELS.has(StringName(id.trim_prefix(guide.NEW))), "%s belongs to a level" % id)
	# The switch, which also starts all of it over.
	farm._settings_panel.open(); await wait(0.4); await shot("tour_settings"); await tap("Tutorials"); farm._settings_panel.dismiss(); await wait(0.5)
	ok(not GameSettings.tutorials() and not guide.visible, "turned off, nothing shows")
	farm._settings_panel.open(); await wait(0.4); await tap("Tutorials"); farm._settings_panel.dismiss(); await wait(0.6)
	ok(guide.visible and guide._tip == &"tour_level", "turned on, the tour starts over")
	for sideways: bool in [false, true]:
		await turn(sideways); farm._settings_panel.open(); await wait(0.4); await shot("tour_settings_%s" % sideways)
		find_button("How to play").pressed.emit(); await wait(0.5); await shot("how_to_%s" % sideways)
		var page: Node = farm._settings_panel._how_to
		ok(page.is_visible_in_tree() and page._panel.size.y * page._panel.scale.y <= page.size.y, "how to play fits")
		page.dismiss(); await wait(0.3); farm._settings_panel.dismiss(); await wait(0.3)
	finish()

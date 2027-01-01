extends "res://tests/base.gd"
## Letting zombies go: what comes back, what the player is told, and who stays.


func save_of(army: Array) -> Dictionary:
	return {"farm_size": 7, "level": 20, "gold": 1000, "brains": 3, "present_day": "2099-01-01", "army": army, "barn_level": 1,
		"barn": {"col": 0, "row": 0, "crops": {"carrot": 5}}, "collection": {"brutus": ["pumpkin"]}}


func one(kind: String, more := {}) -> Dictionary:
	var saved := {"type": kind, "mutation": "", "meal": "", "helping": false, "back_at": 0, "wins": 0, "nature": "brave"}
	saved.merge(more, true)
	return saved


func _initialize() -> void:
	# No kind gives back more than a quarter, so growing them to let them go always loses gold.
	for type: StringName in ZombieTypes.ALL:
		var back := ZombieTypes.farewell_gold(type)
		ok(back > 0 and back * 4 <= ZombieTypes.price(type, 0), "%s gives back %d of %d" % [type, back, ZombieTypes.price(type, 0)])
	ok(ZombieTypes.farewell_gold(&"farmhand") == 125, "the last farmhand too")
	await start(save_of([one("shambo"),
		one("brutus", {"mutation": "pumpkin", "name": "Big Bob", "wins": 6, "training": 4, "hat": "hat_straw", "helping": true}),
		one("pip", {"errand": "town", "back_at": Time.get_unix_time_from_system() + 5000}), one("farmhand")]))
	var panel: Node = farm._zombie_panel
	var bob: Zombie = farm.army.zombies[1]
	farm._toggle_menu(&"zombies"); await wait(0.4)
	# A favorite stays.
	farm._keeper.show_zombie(bob); await wait(0.4)
	ok(not bob.is_favorite and not panel._release.disabled, "nobody is a favorite at first")
	await tap("Favorite"); await wait(0.2)
	ok(bob.is_favorite and panel._release.disabled and panel._release.text == "Favorites stay", "a favorite can't be let go")
	ok(panel._panel.get_global_rect().size.y < 1950, "fits: %s" % panel._panel.get_global_rect()); await shot("go_favorite")
	farm._keeper.ask_release(bob); farm._keeper.release(bob); await wait(0.2)
	ok(bob in farm.army.zombies and not farm._ask_panel.visible, "not by any other way")
	ok(Zombie.from_save(bob.to_save()).is_favorite, "it is saved")
	panel.dismiss(); await wait(0.3); await shot("go_menu")
	ok(farm._zombies._slots.get_child(1)._favorite.visible and not farm._zombies._slots.get_child(0)._favorite.visible, "a heart marks it")
	farm._keeper.show_zombie(bob); await wait(0.3); await tap("Favorite"); await wait(0.2)
	# The question lists what is lost.
	panel._release.pressed.emit(); await wait(0.4)
	var told: String = farm._ask_panel._text.text
	ok(farm._ask_panel.visible and "Big Bob" in told and "Glowing" in told and "stars: 3" in told and "training: 4" in told and "Closet" in told, told.replace("\n", " / "))
	ok(farm._ask_panel._action.text == "Let it go for 75 gold", farm._ask_panel._action.text); await shot("go_question")
	farm._ask_panel.dismiss(); await wait(0.3)
	ok(bob in farm.army.zombies and farm.inventory.gold == 1000 and panel.visible, "Close keeps it")
	var earned: int = farm.records.count(&"gold_earned")
	panel._release.pressed.emit(); await wait(0.4); farm._ask_panel._action.pressed.emit(); await wait(0.4)
	ok(bob not in farm.army.zombies and farm.inventory.gold == 1075 and not panel.visible, "gone for 75 gold: %d" % farm.inventory.gold)
	ok(farm.records.count(&"gold_earned") == earned, "which isn't gold earned")
	ok(&"pumpkin" in farm.army.found(&"brutus"), "the Collection keeps it")
	farm._keeper.release(bob); ok(farm.inventory.gold == 1075, "only once")
	# One on an errand has to come home first.
	var runner: Zombie = farm.army.zombies[1]
	farm._keeper.show_zombie(runner); await wait(0.4)
	ok(panel._release.disabled and panel._release.text == "On an errand", "not from an errand"); await shot("go_errand")
	farm._keeper.release(runner); ok(runner in farm.army.zombies, "it still comes back")
	panel.dismiss(); await wait(0.3)
	# One with nothing to lose.
	farm._keeper.show_zombie(farm.army.zombies[0]); await wait(0.3); panel._release.pressed.emit(); await wait(0.4)
	ok(farm._ask_panel._text.text == "It won't come back.", "a plain one loses nothing"); await shot("go_plain")
	farm._ask_panel.dismiss(); panel.dismiss(); await wait(0.3)
	# The tip comes once the others have been told.
	GameSettings.set_tutorials(true); farm._guide.seen.erase(&"favorites")
	for tip: StringName in [&"natures", Zombie.TRAINING, &"zombie"]: farm._guide.mark_seen(tip)
	farm._keeper.show_zombie(farm.army.zombies[0]); await wait(0.3)
	ok(panel.has_tip() and "Favorite" in panel._tip.text, "a tip tells about it: " + panel._tip.text); await shot("go_tip")
	finish()

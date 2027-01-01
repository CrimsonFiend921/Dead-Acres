extends "res://tests/base.gd"
## From level 14, zombies can be trained with gold.
func _initialize() -> void:
	var army := []
	for id: StringName in [&"brutus", &"farmhand", &"drizzle"]:
		var zombie := Zombie.new(id, &"pumpkin" if id == &"brutus" else &"")
		zombie.wins = 7
		army.append(zombie.to_save())
	army[2].erase("training")
	await start({"farm_size": 7, "level": 13, "early_level": 0, "gold": 1000, "army": army, "tips_seen": ["natures", "zombie"], "present_day": "2099-01-01",
		"barn": {"col": 0, "row": 0, "level": 2, "crops": {"carrot": 9, "corn": 9, "tomato": 9, "potato": 9, "pumpkin": 9, "chili": 9, "garlic": 9}}})
	GameSettings.set_tutorials(true)
	var panel: Dialog = farm._zombie_panel
	var zombie: Zombie = farm.army.zombies[0]
	farm._keeper.show_zombie(zombie)
	await wait(0.4)
	ok(not panel._train.visible, "no training before level 14")
	panel.dismiss()
	await wait(0.3)
	farm.experience.level = 14
	farm._guide.seen.assign([&"zombie", &"natures"])
	var health := zombie.stat("health")
	farm._keeper.show_zombie(zombie)
	await wait(0.5)
	await shot("tr_tip")
	ok(panel._train.is_visible_in_tree() and panel._tip.visible, "training and its tip show")
	ok(panel._panel.size.y < 1900 and panel._panel.size.x < 1080, "it fits: %s" % panel._panel.size)
	await click(panel._train.get_global_rect().get_center())
	ok(zombie.training == 1 and farm.inventory.gold == 600 and zombie.stat("health") > health, "trained for 400")
	await click(panel._train.get_global_rect().get_center())
	ok(zombie.training == 2 and farm.inventory.gold == 40, "the next costs 560")
	await click(panel._train.get_global_rect().get_center())
	ok(zombie.training == 2 and farm.inventory.gold == 40, "not without the gold")
	panel.dismiss()
	await wait(0.3)
	farm.inventory.gold = 100000
	for i in 9:
		farm._keeper.train(zombie)
	ok(zombie.training == 10 and farm.inventory.gold == 100000 - 26960, "ten at most, %d gold left" % farm.inventory.gold)
	farm._keeper.show_zombie(zombie)
	await wait(0.4)
	ok(panel._train.disabled and not "train your zombies" in panel._tip.text, "fully trained, and the tip came once")
	await shot("tr_full")
	panel.dismiss()
	farm._level_panel.open(14, Unlocks.at_level(14))
	await wait(0.4)
	await shot("tr_level")
	farm._level_panel.dismiss()
	farm._saver.save_now()
	await start(SaveFile.read())
	ok(farm.army.zombies[0].training == 10 and farm.army.zombies[2].training == 0, "saved")
	finish()

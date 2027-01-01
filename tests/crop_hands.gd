extends "res://tests/base.gd"
## A ripe grave shows the hand of the crop that changed its zombie, which climbs out after the tap.
func _initialize() -> void:
	for crop in ZombieTypes.MUTATIONS:
		ok(ResourceLoader.exists("res://assets/sprites/" + Grave.HAND % crop), "a hand for %s" % crop)
	var graves := []
	for i in 6: graves.append({"id": "grave", "col": 1 + i % 3 * 2, "row": 2 + i / 3 * 2, "flipped": i % 2 == 1})
	await start({"farm_size": 7, "gold": 5000, "level": 20, "barn": {"col": 0, "row": 0, "level": 2, "crops": {}}, "structures": graves})
	farm._level_panel.hide()
	var all: Array = farm.structures.values().filter(func(s): return s is Grave)
	var crops: Array = ["", "carrot", "artichoke", "ghost_pepper", "beet", "sunflower"]
	for i in 6:
		all[i].bury(ZombieTypes.ALL.keys()[i], crops[i], 1000.0)
	for i in 2: all[i].buried_at -= 700.0; all[i].rises_at = all[i].buried_at + 1000.0
	await frames(3)
	ok(all[0]._pose == "emerge_1" and all[1]._pose == "grave", "a changed one doesn't show its head early: %s %s" % [all[0]._pose, all[1]._pose])
	for grave in all: grave.finish_now()
	await wait(0.6); await shot("hands")
	ok(all[0]._pose == "emerge_2", "the usual picture for one no crop has changed")
	ok(all.slice(1).all(func(g): return g._pose == Grave.HAND and g._art == Sprites.texture(Grave.HAND % g.mutation)), "each its own hand")
	# The tap
	var grave: Grave = all[4]
	await click(at(grave.cells.position))
	await frames(4)
	ok(farm.army.zombies.size() == 1 and grave.is_empty() and grave._pose == "emerge_1" and grave._shown == &"brutus", "climbs out: " + grave._pose)
	var walker: FarmZombie = farm._walkers[farm.army.zombies[0]]
	ok(not walker.visible and not farm._ask_panel.visible, "not on the farm yet")
	await shot("climb_1"); await wait(0.5); await shot("climb_2")
	ok(grave._pose == "emerge_2", "then up to the waist")
	await wait(0.6)
	ok(grave._pose.is_empty() and walker.visible and farm._ask_panel.visible, "out, and introduced")
	farm._ask_panel.dismiss()
	# A new corpse right after the tap
	farm._keeper.visit_grave(all[2]); all[2].bury(&"shambo", &"", 500.0); await wait(1.2)
	ok(all[2]._pose == "grave" and all[2]._shown == &"shambo", "buried again while the last one climbs")
	farm._ask_panel.dismiss()
	# Taken away while someone climbs out
	farm._keeper.visit_grave(all[3]); all[3].queue_free(); farm.structures.erase(all[3].cells.position); await wait(1.2)
	ok(farm.army.zombies.size() == 3 and farm.army.zombies.all(func(z): return farm._walkers[z].visible), "everyone is on the farm")
	farm._ask_panel.dismiss()
	farm._keeper.visit_grave(all[0]); await frames(3)
	ok(farm._ask_panel.visible and farm._walkers[farm.army.zombies[3]].visible, "an unchanged one is out at once")
	finish()

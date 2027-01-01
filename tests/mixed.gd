extends "res://tests/base.gd"
## Every zombie has pictures of its own for every crop, the collection shows them, and all 19 win a statue.
const POSES := ["idle", "walk_1", "walk_2", "walk_3", "walk_4", "attack_1", "attack_2", "emerge_1", "emerge_2", "plaque"]


func _initialize() -> void:
	var lacking := []
	for type in ZombieTypes.ALL:
		for crop in ZombieTypes.MUTATIONS:
			for pose: String in POSES:
				if not Sprites.mixed(type, crop, pose): lacking.append("%s %s %s" % [type, crop, pose])
		var statue := StringName(Army.STATUE % type)
		if not (Structure.CATALOG.has(statue) and Structure.texture(statue) and statue in Structure.WON): lacking.append(statue)
	ok(lacking.is_empty(), "every picture is there %s" % [lacking])
	var crops: Array = ZombieTypes.MUTATIONS.keys()
	var army := []
	for type in ZombieTypes.ALL:
		for i in 2:
			var zombie := Zombie.new(type).to_save(); zombie["mutation"] = crops[(army.size() * 5 + i) % 19]; army.append(zombie)
	army[3]["hat"] = "hat_farm"; army[7]["hat"] = "hat_farm"; army[11]["hat"] = "hat_farm"; army[1]["hat"] = "hat_farm"
	var all_but_one := {"shambo": crops.slice(0, 18), "brutus": crops.slice(0, 7), "drizzle": crops}
	await start({"farm_size": 12, "level": 100, "gold": 5000, "brains": 10, "guide_done": true, "present_day": "2099-01-01", "barn_level": 3, "barn": {"col": 0, "row": 0, "crops": {}}, "army": army, "collection": all_but_one,
		"structures": [{"id": "grave", "col": 5, "row": 5, "flipped": false}]})
	# Drizzle was complete before statues existed.
	await wait(0.6)
	ok(farm._ask_panel.visible and farm.inventory.amount(&"statue_drizzle") == 1 and farm.inventory.brains == 60, "an older collection wins its statue when the farm opens")
	await shot("mx_popup_old")
	farm._ask_panel.dismiss(); await wait(0.5)
	ok(not farm._ask_panel.visible and farm.inventory.brains == 60, "only once")
	await shot("mx_farm")
	# Every changed zombie looks like its crop and wears nothing of the crop on top.
	var walkers: Array = farm.army.zombies.map(func(zombie: Zombie) -> FarmZombie: return farm._walkers[zombie])
	ok(farm.army.zombies.all(func(zombie: Zombie) -> bool: return zombie.picture() == Sprites.mixed(zombie.type, zombie.mutation)) and walkers.size() == 14, "their own pictures")
	# Menus show all of them on a shield with their name, and the stars stay below it.
	farm.army.zombies[1].wins = 40; farm._toggle_menu(&"zombies"); await wait(0.4); await shot("mx_plaques")
	var slot: ZombieSlot = farm.find_children("*", "ZombieSlot", true, false).filter(func(found: ZombieSlot) -> bool: return found.zombie == farm.army.zombies[1] and found.is_visible_in_tree())[0]
	ok(slot._portrait.texture == Sprites.mixed(slot.zombie.type, slot.zombie.mutation, "plaque"), "a plaque for one that a crop changed")
	ok(slot.zombie.rank() > 0 and slot._portrait.position.y > -4.0 and slot._portrait.get_rect().end.y <= slot._stars.position.y + 1.0, "its stars are below the name")
	ok(ZombieTypes.ALL.keys().all(func(type: StringName) -> bool: return ZombieTypes.MUTATIONS.keys().all(func(crop: StringName) -> bool:
		var size := Sprites.mixed(type, crop, "plaque").get_size()
		return size.y <= size.x * ZombieTypes.PLAQUE_HEIGHT)), "none is too high")
	farm._menu.close(); await wait(0.3)
	# The gallery
	farm._toggle_menu(&"zompedia"); farm._zompedia.show_tab("Collection"); await wait(0.4); await shot("mx_zompedia")
	farm._zompedia.collection_pressed.emit(&"brutus"); await wait(0.5); await shot("mx_gallery")
	var panel: CollectionPanel = farm._collection_panel
	var count: int = farm.army.found(&"brutus").size()
	ok(panel._cells.get_children().filter(func(cell: Button) -> bool: return not cell.disabled).size() == count, "%d of Brutus can be opened" % count)
	await click(panel._cells.get_child(0).get_global_rect().get_center()); await wait(0.3); await shot("mx_single")
	ok(panel._single.visible and not panel._gallery.visible and panel._large.texture == Sprites.mixed(&"brutus", crops[0]) and panel._name.text == "Crunchy Brutus", "a tap shows it large")
	await tap("Back"); ok(panel._gallery.visible and not panel._single.visible and panel.visible, "and Back leads to the others")
	await turn(true); await wait(0.3); await shot("mx_gallery_side")
	await click(panel._cells.get_child(0).get_global_rect().get_center()); await wait(0.3); await shot("mx_single_side")
	ok(panel._panel.get_global_rect().end.y <= root.get_visible_rect().size.y + 1.0, "it fits on a phone on its side")
	panel.dismiss(); farm._menu.close(); await turn(false); await wait(0.4)
	# The last one climbs out of its grave.
	farm.army.zombies.resize(6)
	var grave: Grave = farm.structures[Vector2i(5, 5)]
	grave.bury(&"shambo", crops[18], 100.0); grave.finish_now(); await wait(0.4)
	farm._keeper.visit_grave(grave); await wait(0.3); await shot("mx_climb")
	ok(farm.inventory.amount(&"statue_shambo") == 0, "not before it is out")
	await wait(1.0); ok(farm._ask_panel.visible and farm.inventory.amount(&"statue_shambo") == 0, "first the new zombie is introduced"); await shot("mx_introduced")
	farm._ask_panel.dismiss(); await wait(0.5); await shot("mx_popup")
	ok(farm._ask_panel.visible and farm.inventory.amount(&"statue_shambo") == 1 and farm.inventory.brains == 110, "then comes the statue with 50 brains: %d" % farm.inventory.brains)
	ok(farm._hud.get_children().any(func(child: Node) -> bool: return child is Confetti), "and confetti")
	await click(farm._ask_panel._action.get_global_rect().get_center()); await wait(0.4)
	ok(farm.placing == &"statue_shambo", "ready to place"); await shot("mx_place")
	farm._stop(); await wait(0.2)
	farm._toggle_menu(&"building"); farm._building.show_tab("Decor"); await wait(0.4); await shot("mx_building")
	ok(farm._building._cards[&"statue_shambo"].visible and not farm._building._cards[&"statue_pip"].visible, "Building offers the won ones, and keeps quiet about the rest")
	ok(farm._building._cards[&"statue_shambo"].get_index() < farm._building._cards[&"hay_bale"].get_index(), "and shows them before what is for sale")
	farm._menu.close()
	# Saved, and kept on a new farm.
	farm._saver.save_now(); var saved: Dictionary = SaveFile.read()
	ok(saved["statues"].size() == 2, "saved: %s" % [saved["statues"]])
	var gifts: Array[StringName] = []
	var fresh: Dictionary = load("res://scripts/prestige.gd").save_of(farm, gifts)
	ok(fresh["statues"].size() == 2 and fresh["owned"]["statue_shambo"] == 1, "a new farm gets them back")
	await start(saved); await wait(0.5)
	ok(not farm._ask_panel.visible and farm.inventory.brains == 110, "no second prize")
	finish()

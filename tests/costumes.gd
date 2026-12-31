extends "res://tests/base.gd"
## Whole costumes from the Closet: trying on, buying, taking off, saving.
func _initialize() -> void:
	var costumes: Script = load("res://scripts/costumes.gd")
	var about := {"farm_size": 6, "gold": 5000, "brains": 310, "level": 8, "guide_done": true, "present_day": "2099-01-01", "farmer": "man"}
	ok(costumes.drawn().size() == costumes.ALL.size(), "every costume is drawn, for the man and the woman")
	var ghost: Image = costumes.portrait(&"ghost", &"man").get_image()
	var most := 0.0
	for x in ghost.get_width(): most = maxf(most, ghost.get_pixel(x, ghost.get_height() / 2).a)
	ok(most > 0.7 and most < 0.9, "the ghost is slightly see-through")
	await start(about)
	farm._toggle_menu(&"closet"); farm._closet.show_tab("Costumes"); await wait(0.4); await shot("costumes_tab")
	ok(farm._closet._costumes[&"zombie"].visible, "the zombie costume is for sale")
	ok(costumes.ALL.keys().all(func(id: StringName) -> bool: return farm._closet._costumes[id].visible and costumes.ALL[id]["brains"] >= 150), "so are all others, for brains")
	farm._closet.choose(&"zombie"); await wait(0.2); await shot("costumes_try")
	ok(farm._menu._mirror._farmer._clothes._outfit.costume == &"zombie", "the mirror shows it")
	ok(farm.outfit.costume.is_empty() and farm.inventory.brains == 310, "trying it on is free")
	farm._closet.bar.pressed.emit(); await wait(0.2)
	ok(farm.outfit.costume == &"zombie" and farm.inventory.brains == 160, "it costs 150 brains")
	ok(not farm._farmer._clothes._hat.visible, "and hides the other clothes")
	farm._dress(&"zombie"); ok(farm.inventory.brains == 160, "only once")
	farm._dress(&"demon"); ok(farm.outfit.costume == &"zombie" and farm.inventory.brains == 160, "too few brains for the demon")
	farm._dress(&"gold"); ok(not farm.outfit.owns(&"gold"), "and for the gold one")
	farm.inventory.add_brains(850)
	for id: StringName in [&"vampire", &"gold"]:
		var before: int = farm.inventory.brains
		farm._closet.choose(id); await wait(0.2); await shot("costumes_%s" % id)
		ok(farm.outfit.costume != id and farm.inventory.brains == before, "%s: one tap only tries it on" % id)
		farm._closet.bar.pressed.emit(); await wait(0.2)
		ok(farm.outfit.costume == id and before - farm.inventory.brains == {&"vampire": 350, &"gold": 500}[id], "%s: Buy pays its price" % id)
	farm._dress(&"zombie")
	farm.outfit.be(&"woman"); ok(farm.outfit.costume == &"zombie", "it is for the man and the woman")
	ok(costumes.portrait(&"zombie", &"woman") != null, "with a picture")
	for pose: StringName in [&"idle", &"walk", &"dig", &"plant", &"pick", &"celebrate", &"jab"]:
		for id: StringName in costumes.ALL:
			for person: StringName in [&"man", &"woman"]:
				if not Sprites.character(costumes.character(id, person)).has_animation(pose): ok(false, "%s %s has no %s" % [id, person, pose])
	farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.outfit.costume == &"zombie" and farm.outfit.owns(&"zombie"), "it is saved")
	farm._dress(&"hat_none"); ok(farm.outfit.costume.is_empty() and farm.outfit.is_worn(&"hat_none"), "clothes take it off")
	farm._dress(&"zombie"); farm._dress(&"no_costume")
	ok(farm.outfit.costume.is_empty() and farm.outfit.worn[&"hat"] == &"hat_none", "taking it off leaves the clothes as they were")
	ok(farm.inventory.brains == 160, "for free")
	finish()

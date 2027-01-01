extends "res://tests/base.gd"
## The dog and the cat: the shop, who goes along, training, looks, the collar and battles.
func _initialize() -> void:
	var all: Script = load("res://scripts/pets.gd")
	for look: StringName in all.LOOKS:
		ok(all.character(look) == String(look) and all.POSES.keys().all(func(pose: StringName) -> bool: return all.pose(look, pose) == pose), "%s has its own pictures" % look)
	for look: StringName in [&"ghost_cat", &"ghost_dog"]:
		var ghost: Image = all.portrait(look).get_image()
		var most := 0.0
		for x in ghost.get_width(): most = maxf(most, ghost.get_pixel(x, ghost.get_height() / 2).a)
		ok(most > 0.7 and most < 0.9, "%s is slightly see-through" % look)
	var zs := []
	for t in ["brutus", "drizzle", "mort", "sprig"]: zs.append(Zombie.new(StringName(t)).to_save())
	var about := {"farm_size": 6, "gold": 5000, "brains": 130, "level": 8, "army": zs, "energy": 100, "guide_done": true, "present_day": "2099-01-01", "farmer": "man",
		"structures": [{"id": "shop", "col": 0, "row": 0, "flipped": false}], "owned": {"dog": 1}}
	await start(about)
	ok(farm.dog != null and farm.cat == null, "an old save has its dog")
	ok(farm.pets.going == [&"dog"], "and it comes along by itself")
	farm._toggle_menu(&"invasion"); await wait(0.4)
	ok(farm._raid._pets.visible and farm._raid._pets.text == "With dog", farm._raid._pets.text); await shot("pets_picker")
	farm._raid._pets.pressed.emit(); await wait(0.4)
	ok(farm._pets_panel.visible, "the button opens the pets"); await shot("pets_panel_1")
	ok(farm._pets_panel._go[&"cat"].text == "Get a cat house", "no cat yet")
	farm._pets_panel._train[&"dog"].pressed.emit()
	ok(farm.pets.levels[&"dog"] == 2 and farm.inventory.gold == 4600, "training costs gold")
	farm._pets_panel._go[&"cat"].pressed.emit(); await wait(0.4)
	ok(farm._shop.chosen == &"cat_house", "the button leads to the cat house in the shop"); await shot("pets_shop")
	farm._shop._buy(&"cat_house"); await wait(0.3)
	ok(farm.cat == null and farm.inventory.gold == 4300, "a cat house costs 300")
	farm.placing = &"cat_house"; farm._builder.place_structure(Rect2i(3, 3, 1, 1)); await wait(0.2)
	ok(farm.cat != null, "the cat moves in when it is placed")
	ok(farm.pets.going == [&"cat"], "one at a time: the new one goes")
	ok("your dog stays home" in farm._hint.text or OS.get_environment("LANGUAGE_TO_TEST") == "es", "and the game says who stays home: %s" % farm._hint.text)
	farm._pets_panel._switches[&"dog"].pressed.emit(); ok(farm.pets.going == [&"dog"], "the switch sends the dog again")
	farm._choose_look(&"tabby"); ok(farm.pets.going == [&"dog"], "a look in the Closet doesn't touch the switch")
	farm._menu.close()
	farm._open_pets(); await wait(0.3); await shot("pets_panel_2")
	var on: Texture2D = load("res://scripts/settings_panel.gd").SWITCH_ON
	var switches: Dictionary = farm._pets_panel._switches
	ok(switches[&"dog"].visible and not farm._pets_panel._go[&"dog"].visible, "a switch says whether the dog fights along")
	ok(switches[&"dog"].icon == on and switches[&"cat"].icon != on, "on for the dog, off for the cat")
	switches[&"dog"].pressed.emit(); ok(farm.pets.going.is_empty() and switches[&"dog"].icon != on, "switched off, it stays home")
	switches[&"cat"].pressed.emit(); switches[&"dog"].pressed.emit()
	ok(switches[&"dog"].icon == on and switches[&"cat"].icon != on, "without the collar, one goes off when the other goes on")
	farm._pets_panel._collar.pressed.emit(); await wait(0.4)
	ok(farm._store.chosen == &"double_collar", "the way to the collar"); await shot("pets_collar")
	ok(farm.inventory.brains == 130, "nothing is paid yet")
	farm._store.bar.pressed.emit(); await wait(0.2)
	ok(farm.pets.has_collar and farm.inventory.brains == 30, "the collar costs 100 brains")
	farm._store.bar.pressed.emit(); ok(farm.inventory.brains == 30, "and only once")
	ok(farm.pets.going.size() == 2, "both go now")
	farm._menu.close()
	# Looks change nothing but the pictures.
	var strong: String = load("res://scripts/pets.gd").effect_text(&"dog", 2)
	farm._choose_look(&"corgi")
	ok(farm.pets.looks[&"dog"] == &"corgi" and farm.inventory.gold == 2800, "a breed costs gold")
	farm._choose_look(&"ghost_cat")
	ok(farm.pets.looks[&"cat"] == &"ghost_cat" and farm.inventory.brains == 10, "a special one costs brains")
	farm.inventory.add_brains(90)
	for golden: StringName in [&"golden_dog", &"golden_cat"]:
		var brains: int = farm.inventory.brains
		farm._choose_look(golden)
		ok(farm.pets.looks[all.LOOKS[golden]["kind"]] == golden and farm.inventory.brains == brains - 50, "%s costs 50 brains" % golden)
	farm._choose_look(&"zombie_dog"); ok(not farm.pets.owns(&"zombie_dog"), "too few brains")
	ok(load("res://scripts/pets.gd").effect_text(&"dog", farm.pets.levels[&"dog"]) == strong, "a look makes nobody stronger")
	farm._choose_look(&"dog"); farm._choose_look(&"tabby"); ok(farm.inventory.gold == 2800, "going back is free")
	# On the farm.
	farm.cat.position = farm.dog.position + Vector2(300, 0)
	ok(farm.cat.covers(farm.cat.position + Vector2(0, -30)) and not farm.cat.covers(farm.dog.position), "a tap on the cat")
	farm._view.zoom_at(Vector2(540, 900), 1.0); await wait(0.5); await shot("pets_farm")
	# In a battle.
	var line: Array[Zombie] = []; line.assign(farm.army.zombies)
	farm._keeper.invade(line); await wait(0.5)
	var battle: Node = farm._invasion
	ok(battle.companions.size() == 2, "both are there")
	ok(battle.companions.all(func(pet: Node) -> bool: return pet._name.is_visible_in_tree() and not pet._name.text.is_empty()), "each with its name")
	await wait(3.0); await shot("pets_battle_1")
	var first: Node = battle.zombies[0]
	ok(is_equal_approx(first.most_health, line[0].stat("health") * 1.06), "the dog gives 6% more health at level 2")
	for f: Node in battle.zombies + battle.hands: f.health = 99999; f.most_health = 99999
	var weak := false; var napped := false; var hurt := false
	Engine.time_scale = 3.0
	for i in 60:
		for f: Node in battle.hands:
			if f.weak > 0.0:
				if not weak: await shot("pets_battle_2")
				weak = true
				ok(is_equal_approx(f.weaker_by, 0.1), "by 10%") if i == 0 else null
		for pet: Node in battle.companions:
			if pet.is_napping():
				if not napped: await shot("pets_battle_nap")
				napped = true
		await wait(0.5)
	Engine.time_scale = 1.0
	ok(weak, "the cat makes guards hit weaker"); ok(napped, "pets take naps")
	battle._end(true); await wait(1.0); await shot("pets_battle_won"); await wait(1.5)
	farm._results_panel.dismiss()
	# Everything is still there the next time, and on a new farm.
	farm._saver.save_soon(); farm._saver.save_now()
	var saved: Dictionary = SaveFile.read()
	load("res://scripts/pets.gd").all_drawn = true
	await start(saved)
	ok(farm.cat != null and farm.pets.has_collar and farm.pets.levels[&"dog"] == 2 and farm.pets.owns(&"corgi") and farm.pets.going.size() == 2, "saved")
	var gifts: Array[StringName] = []
	var fresh: Dictionary = load("res://scripts/prestige.gd").save_of(farm, gifts)
	ok(fresh["pets"]["collar"] and &"corgi" in fresh["pets"]["owned"], "what was bought stays on a new farm")
	farm._toggle_menu(&"closet"); await wait(0.3)
	if farm._closet._looks.size() > 0:
		farm._closet.show_tab("Pets"); await wait(0.2)
	await shot("pets_closet")
	finish()

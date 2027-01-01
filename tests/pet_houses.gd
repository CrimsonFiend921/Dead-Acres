extends "res://tests/base.gd"
## The houses of the dog and the cat, tips for everything a level opens, changed zombies and crop hats.
const BARN := {"col": 0, "row": 6, "crops": {}}
const SHOP := {"id": "shop", "col": 0, "row": 0, "flipped": false}


func _initialize() -> void:
	# Buying a house and placing it.
	await start({"farm_size": 8, "gold": 1000, "level": 8, "guide_done": true, "present_day": "2099-01-01", "farmer": "man", "structures": [SHOP], "barn": BARN})
	var guide_script: Script = load("res://scripts/guide.gd"); var news: Script = load("res://scripts/news.gd"); var pets_script: Script = load("res://scripts/pets.gd")
	for kind: StringName in [&"dog", &"cat"]:
		var house: StringName = pets_script.house_of(kind)
		farm._open_shop(house); await wait(0.4); ok(farm._shop.chosen == house, "the shop sells a %s" % house); await shot("shop_" + house)
		var gold: int = farm.inventory.gold; farm._shop._buy(house); await wait(0.2)
		ok(farm.inventory.gold == gold - 300 and farm.inventory.amount(house) == 1 and farm.inventory.amount(kind) == 0, "it costs 300, and nobody lives in it yet")
		farm._menu.close(); farm._builder.start_placing(house); await wait(0.4); await shot("place_" + house)
		farm._builder.place_structure(Rect2i(3 if kind == &"dog" else 5, 3, 1, 1)); await wait(0.3)
		var pet: Node = farm.dog if kind == &"dog" else farm.cat
		ok(pet != null and kind in farm.pets.going, "the %s moves in" % kind)
		ok(pet.position.distance_to(farm.pets_home(kind)) < 60.0, "it starts at home")
		farm._shop.refresh(farm.inventory, farm.experience.level, farm.farm_size)
		ok(farm._shop._cards[house].disabled, "one %s is enough" % house)
	await wait(0.5); await shot("houses")
	pets_script = null
	# It goes home for a nap, and strolls otherwise.
	var home: Vector2 = farm.pets_home(&"cat"); farm.cat.position = farm.pets_home(&"dog"); farm.cat._run(home, farm.cat._nap); await wait(3.0)
	ok(farm.cat.position.distance_to(home) < 20.0 and farm.cat.sprite_frames != null, "the cat goes home")
	# Training changes the house by itself.
	var cat_house: Node = farm.structures[Vector2i(5, 3)]; var looks := []
	farm.inventory.gold = 1000000; farm._open_pets(); await wait(0.3); await shot("panel")
	for i in 9: farm._pets_panel._train[&"cat"].pressed.emit(); looks.append(cat_house.level)
	ok(looks == [0, 0, 0, 1, 1, 1, 1, 1, 2], "at level 5 and 10 its house looks better %s" % [looks])
	ok(farm.structures[Vector2i(3, 3)].level == 0 and farm.pets.next_house_level(&"dog") == 5, "the dog's house waits for the dog")
	farm._pets_panel.dismiss(); await wait(0.5); await shot("trained")
	# A tap on the house opens the pets.
	farm._visit(cat_house); await wait(0.3); ok(farm._pets_panel.visible, "a tap on the house opens the pets"); farm._pets_panel.dismiss()
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.structures[Vector2i(5, 3)].level == 2 and farm.cat != null and farm.inventory.amount(&"cat_house") == 0, "all of it is saved, without a second house")
	# Deleting a house keeps the animal, and it can be placed again.
	farm._builder.start_editing(); farm._builder.pick_up(Vector2i(5, 3)); farm._builder.delete()
	# Whoever had a pet before gets its house.
	await start({"farm_size": 6, "level": 20, "guide_done": true, "owned": {"dog": 1}, "structures": [SHOP], "barn": BARN})
	ok(farm.inventory.amount(&"dog_house") == 1 and farm.inventory.amount(&"cat_house") == 0 and farm.dog != null, "an old farm gets the dog's house as a gift")
	ok(&"pet_houses" in farm._guide.waiting() or &"pet_houses" in farm._guide.seen, "and hears about it")
	# Every building and everything that does something has a tip, with the way to it.
	var plain := []
	for id: StringName in Unlocks.LEVELS:
		if not DecorSets.is_ready(id): continue
		var is_pretty: bool = load("res://scripts/structure.gd").CATALOG.has(id) and not news.is_building(id)
		if is_pretty or id in farm.CROPS or id in [&"golden_shambo", &"training"]: continue
		if news.ELSEWHERE.has(id):
			if not guide_script.TIPS.has(news.ELSEWHERE[id]): plain.append(id)
			continue
		var words: String = guide_script.words(StringName("opened_" + id))
		if words.count("\n") != 2 or not RegEx.create_from_string("\\d|free|harvests hide").search(words.get_slice("\n", 2)): plain.append(id)
	ok(plain.is_empty(), "everything new says what it does, where it is and what it costs %s" % [plain])
	# What a crop beside a grave does, right where it counts.
	await start({"farm_size": 8, "gold": 1000, "level": 8, "guide_done": true, "farmer": "man", "present_day": "2099-01-01", "barn": BARN, "structures": [SHOP, {"id": "grave", "col": 4, "row": 4, "flipped": false}]})
	var grave: Node = farm.structures[Vector2i(4, 4)]
	farm._visit(grave); await wait(0.4); ok("Plant a crop right beside" in farm._zombies.bar._about.text, farm._zombies.bar._about.text); await shot("bury_none"); farm._menu.close(); await wait(0.3)
	farm._builder.add_plot(Vector2i(4, 5)); var plot: Node = farm.plots[Vector2i(4, 5)]; plot.tap(&"carrot"); plot.tap(&"carrot")
	farm._visit(grave); await wait(0.4); ok("carrot beside this grave can change" in farm._zombies.bar._about.text, farm._zombies.bar._about.text)
	farm._zombies.choose(&"shambo"); await wait(0.2); await shot("bury_carrot"); farm.army.mutated[&"carrot"] = 1
	farm._keeper.bury(&"shambo"); await wait(0.2); ok("With some luck" in farm._hint.text and grave.had_crop, farm._hint.text)
	grave.mutation = &""; grave.finish_now(); farm._visit(grave); ok("didn't change it" in farm._hint.text, farm._hint.text); await wait(0.3)
	for panel in farm._hud.get_children(): if panel is Dialog and panel.visible: panel.dismiss()
	farm._visit(grave); await wait(0.4); ok("25% faster" in farm._zombies.bar._about.text, farm._zombies.bar._about.text); await shot("bury_known"); farm._menu.close()
	# Hats for planting something for the first time.
	ok(not farm.outfit.owns(&"crop_carrot") and farm.outfit.owns(&"hat_farm") and not farm.outfit.owns(&"crop_corn"), "no crop hats yet")
	farm._toggle_menu(&"closet"); await wait(0.4); farm._closet.choose(&"crop_carrot"); await wait(0.2)
	ok(not farm._closet.bar._side.visible and "Plant carrot" in farm._closet.bar._about.text, farm._closet.bar._about.text); await shot("closet"); farm._dress(&"crop_carrot"); ok(not farm.outfit.owns(&"crop_carrot"), "it can't be taken")
	farm._menu.close(); await wait(0.3)
	farm._builder.add_plot(Vector2i(6, 5)); farm._work(Vector2i(6, 5), true, &"carrot"); farm._work(Vector2i(6, 5), true, &"carrot"); await wait(0.2)
	ok(farm.outfit.owns(&"crop_carrot") and "carrot hat" in farm._hint.text, farm._hint.text); await shot("won")
	ok(&"crop_carrot" not in farm.outfit.hats(), "zombies can't borrow it")
	farm._dress(&"crop_carrot"); ok(farm.outfit.is_worn(&"crop_carrot"), "the farmer wears it"); await wait(0.3); await shot("worn")
	await start({"farm_size": 6, "level": 9, "guide_done": true, "farmer": "man", "records": {"crop_corn": 3}, "barn": BARN})
	print(farm.records.crop_count(&"corn")); farm.records.add_crop(&"corn"); farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.outfit.owns(&"crop_corn") and not farm.outfit.owns(&"crop_beet"), "an old farm gets the hats of what it has grown")
	finish()

extends "res://tests/base.gd"
## The sets of decorations: hidden without their pictures, and bought like everything else with them.
var home := {"farm_size": 9, "level": 14, "early_level": 0, "gold": 5000, "guide_done": true, "present_day": "2099-01-01",
	"barn": {"col": 0, "row": 0, "crops": {}}, "structures": [{"id": "shop", "col": 3, "row": 0, "flipped": false}]}


## Other pictures stand in for the ones that are missing, so that the sets show up.
func lend_pictures() -> void:
	var others := Structure.CATALOG.keys().filter(func(id: StringName) -> bool: return DecorSets.set_of(id).is_empty() and Structure.span(id) == Vector2i.ONE)
	var i := 0
	for id in DecorSets.ALL:
		for piece: StringName in DecorSets.ALL[id]["pieces"]:
			if not DecorSets.is_ready(id): Sprites._kept[Structure.CATALOG[piece]["art"]] = Structure.texture(others[i % others.size()])
			i += 1
	for id in DecorSets.ALL: DecorSets._ready[id] = true


func _initialize() -> void:
	# Every piece has all it needs, and each set costs more than the one before.
	var last := 0
	for id in DecorSets.ALL:
		var total := 0
		for piece: StringName in DecorSets.ALL[id]["pieces"]:
			ok(Structure.CATALOG.has(piece) and Prices.STRUCTURES.has(piece) and Unlocks.level_of(piece) == Unlocks.LEVELS[id], "%s has a look, a price and a level" % piece)
			total += Prices.in_store(piece)
		ok(total > last and DecorSets.ALL[id]["pieces"].size() == 6, "%s: %d gold at level %d" % [DecorSets.title(id), total, Unlocks.level_of(id)])
		last = total
	# Without pictures nobody hears of them.
	for id in DecorSets.ALL: DecorSets._ready[id] = false
	await start(home)
	ok(not farm._shop._pages.has("Sets") and not farm._shop._cards.has(&"milk_cans") and not Unlocks.at_level(8).has(&"set_harvest"), "hidden without pictures")
	DecorSets._ready.clear()
	lend_pictures()
	await start(home)
	farm._toggle_menu(&"shop"); await wait(0.4); await tap("Sets"); await wait(0.3); await shot("d_shop")
	ok(farm._shop._set_names[&"set_harvest"].visible and farm._shop._set_names[&"set_graveyard"].visible and not farm._shop._set_names[&"set_picnic"].visible, "only open sets have a name")
	ok(farm._shop._cards[&"lawn_chair"].is_locked() and not farm._shop._cards[&"tiny_crypt"].is_locked(), "the others are locked")
	await tap("Tiny crypt"); await wait(0.3); await shot("d_chosen")
	ok("Graveyard Garden" in farm._shop.bar._about.text and farm.inventory.gold == 5000, "a tap says which set it is from")
	await tap("Buy"); await wait(0.2)
	ok(farm.inventory.gold == 4400 and farm.inventory.amount(&"tiny_crypt") == 1, "bought")
	farm._menu.close(); await wait(0.3)
	farm._toggle_menu(&"building"); await wait(0.4); await tap("Sets"); await wait(0.3); await shot("d_building")
	farm._menu.close(); await wait(0.3)
	farm._builder.start_placing(&"tiny_crypt"); await wait(0.2); farm._builder.confirm() if farm._builder.has_method("confirm") else await tap("Place"); await wait(0.3); farm._stop()
	var stands := func() -> bool: return farm.structures.values().any(func(structure: Node) -> bool: return structure.id == &"tiny_crypt")
	ok(stands.call(), "it stands on the farm")
	farm._saver.save_soon(); farm._saver.save_now(); await start(SaveFile.read())
	ok(stands.call(), "also after saving")
	# A new level tells about its set.
	ok(Unlocks.at_level(24).has(&"set_picnic") and "under Sets, from 600 gold" in load("res://scripts/news.gd").text(&"set_picnic"), "news at level 24")
	ok(Guide.words(&"opened_set_picnic").count("\n") == 2, "with a tip")
	farm._level_panel.open(24, Unlocks.at_level(24)); await wait(0.4); await shot("d_level"); farm._level_panel.dismiss(); await wait(0.3)
	await turn(true)
	farm._toggle_menu(&"shop"); await wait(0.4); await tap("Sets"); await wait(0.3); await shot("d_side")
	farm._menu.close(); await wait(0.3); await turn(false)
	# Farms from before the sets wait for the levels like everyone else.
	home.erase("early_level"); home["level"] = 12
	await start(home)
	ok(Unlocks.level_of(&"set_graveyard") == 14 and Unlocks.level_of(&"tiny_crypt") == 14, "old farms too")
	finish()

extends "res://tests/base.gd"
## How many zombies of each kind the land has room for.
func _initialize() -> void:
	for type: StringName in ZombieTypes.ALL:
		ok(ZombieTypes.ROOM.has(type) and ZombieTypes.most(type, 5) >= 1 and ZombieTypes.most(type, 32) > ZombieTypes.most(type, 5), "%s: %d at first, %d at the end" % [type, ZombieTypes.most(type, 5), ZombieTypes.most(type, 32)])
	ok(ZombieTypes.most(&"shambo", 5) == 4 and ZombieTypes.most(&"brutus", 5) == 1, "4 Shambos, 1 Brutus")
	var graves := []
	for i in 3: graves.append({"id": "grave", "col": 4, "row": i, "flipped": false})
	await start({"farm_size": 5, "guide_done": true, "trophies": Array(load("res://scripts/trophies.gd").ALL.keys()), "level": 30, "gold": 90000, "farmer": "man", "present_day": "2099-01-01", "barn": {"col": 0, "row": 0, "level": 3, "crops": {}}, "structures": graves})
	for i in 3: farm.army.add(Zombie.new(&"shambo"))
	await click(at(Vector2i(4, 0))); await wait(0.5)
	var card: Node = farm._zombies._cards[&"shambo"]
	ok(card._detail.text == "3 of 4", "the card says " + card._detail.text)
	await tap("Shambo"); ok("You have 3 of 4." in farm._zombies.bar._about.text and "More land" in farm._zombies.bar._about.text, farm._zombies.bar._about.text); await shot("limit_room")
	await tap("Buy"); await wait(0.3); ok(farm.structures[Vector2i(4, 0)].type == &"shambo", "the fourth one is buried")
	var gold: int = farm.inventory.gold
	await click(at(Vector2i(4, 1))); await wait(0.5); ok(card._detail.text == "4 of 4", "those in a grave count"); await tap("Shambo"); await shot("limit_full")
	ok(find_button("Buy") == null and "Upgrade" in farm._zombies.bar._about.text, "no Buy button: " + farm._zombies.bar._about.text)
	farm._keeper.bury(&"shambo"); ok(farm.inventory.gold == gold and farm.structures[Vector2i(4, 1)].is_empty(), "and no way around it")
	await tap("Drizzle"); ok(find_button("Buy") != null, "other kinds still fit"); farm._menu.close()
	farm._expand(); await wait(1.5); farm._toggle_menu(&"zombies"); farm._zombies.show_tab("Bury"); await wait(0.3); ok(card._detail.text == "4 of 5", "more land, more room: " + card._detail.text); farm._menu.close()
	# Nobody loses a zombie, not even with too many from before.
	for i in 4: farm.army.add(Zombie.new(&"brutus"))
	farm._saver._is_save_due = true; farm._saver.save_now(); await start(SaveFile.read())
	ok(farm.army.zombies.size() == 7 and farm.army.count(&"brutus") == 4, "all of them stay"); farm._count_graves(); ok(not farm.army.has_room_for(&"brutus") and farm.army.has_room_for(&"drizzle"), "only no more Brutus")
	farm.structures[Vector2i(4, 0)].finish_now(); await wait(0.5); await click(at(Vector2i(4, 0))); await wait(0.3); ok(farm.army.zombies.size() == 8, "who lies in a grave already can rise: " + farm._hint.text); await shot("rise")
	ok("kinds of zombies" in load("res://scripts/land.gd").about(5, 6), load("res://scripts/land.gd").about(5, 6))
	finish()

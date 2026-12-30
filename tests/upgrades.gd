extends "res://tests/base.gd"
## Upgrades for the well, kitchen, greenhouse and sentry fence, and the last two sizes of the farm.
const WELL := Vector2i(6, 6)
const KITCHEN := Vector2i(4, 1)
const HOUSE := Vector2i(7, 0)
const SENTRY := Vector2i(0, 4)


func reload() -> void:
	farm._saver.save_soon(); farm._saver.save_now()
	await start(SaveFile.read())


func buy() -> void:
	await click(farm._ask_panel._action.get_global_rect().get_center())


## Taps a building's own cell, like a player.
func visit(cell: Vector2i) -> void:
	farm._visit(farm.structures[cell])
	await wait(0.5)


func _initialize() -> void:
	var plots := []
	for cell in [[5, 5], [4, 6], [9, 9]]:
		plots.append({"col": cell[0], "row": cell[1], "state": "PLOWED", "crop": "", "planted_at": 0})
	var seen := ["season", "store", "reminders", "battery", "night", "looking", "land", "brains", "zomb_gro", "farmhand", "weather", "swiping", "kitchen", "greenhouse", "brain_berry", "chores", "training"]
	await start({"farm_size": 10, "level": 41, "early_level": 0, "gold": 1000000, "present_day": "2099-01-01", "barn_level": 3, "tips_seen": seen,
		"barn": {"col": 0, "row": 0, "crops": {"carrot": 100}}, "plots": plots, "structures": [
			{"id": "well", "col": 6, "row": 6, "flipped": false}, {"id": "kitchen", "col": 4, "row": 1, "flipped": false},
			{"id": "greenhouse", "col": 7, "row": 0, "flipped": false}, {"id": "sentry_fence", "col": 0, "row": 4, "flipped": false}, {"id": "sentry_fence", "col": 0, "row": 7, "flipped": true}]})
	await visit(WELL)
	ok(not farm._ask_panel.visible and "25%" in farm._hint.text, "no upgrades before level 42: " + farm._hint.text)
	await visit(KITCHEN)
	ok(farm._kitchen_panel.visible and not farm._kitchen_panel._upgrade.visible and not farm._kitchen_panel._amount.visible, "the kitchen is as before")
	farm._kitchen_panel.dismiss(); await wait(0.3)
	farm.experience.level = 42; farm.inventory.gold = 9999
	await visit(WELL)
	ok(farm._ask_panel.visible and farm._ask_panel._action.disabled, "a well costs 10,000 gold: " + farm._ask_panel._action.text)
	farm._ask_panel.dismiss(); await wait(0.3)
	GameSettings.set_tutorials(true); farm._guide.is_done = true
	farm.inventory.gold = 1000000; farm._saver.save_soon(); await wait(0.6)
	ok(farm._guide.is_visible_in_tree() and "upgrade" in farm._guide._text.text, "a tip explains it")
	await shot("u_tip")
	GameSettings.set_tutorials(false)
	await visit(WELL); await shot("u_ask")
	await buy(); await wait(0.5)
	var well: Structure = farm.structures[WELL]
	ok(well.level == 1 and farm.inventory.gold == 990000 and "40%" in farm._hint.text, "bought: " + farm._hint.text)
	farm._work(Vector2i(5, 5))
	ok(is_equal_approx(farm.plots[Vector2i(5, 5)].grow_seconds, 30.0 * 0.6 * (1.0 - Perks.total(Perks.GROWTH, 42))), "40%% faster: %.2f" % farm.plots[Vector2i(5, 5)].grow_seconds)
	ok(Neighbors.find_helper(farm.structures, Vector2i(4, 6), &"well") == Ground.NO_CELL, "two tiles away is too far")
	await visit(WELL); await shot("u_locked")
	ok(farm._ask_panel._action.text == "From level 54" and farm._ask_panel._action.disabled, "the next one waits for its level")
	farm._upgrade(well); ok(well.level == 1, "and can't be bought")
	farm._ask_panel.dismiss(); await wait(0.3)
	farm.experience.level = 70; Rewards.level = 70
	farm._upgrade(well)
	ok(well.level == 2 and farm.inventory.gold == 930000 and Neighbors.find_helper(farm.structures, Vector2i(4, 6), &"well") == WELL, "the best well reaches two tiles")
	farm._upgrade(well); ok(well.level == 2 and farm.inventory.gold == 930000, "there is no fourth level")
	# Deleting keeps the level.
	farm._toggle_edit(); farm._tap(WELL); farm._builder.delete(); farm._cancel(); await wait(0.2)
	ok(not farm.structures.has(WELL) and farm.inventory.next_level(&"well") == 2, "deleted, and its level is kept")
	await reload()
	farm.inventory.add(&"well")
	farm._builder.start_placing(&"well"); farm._builder.move_preview(WELL); await wait(0.3); await shot("u_place")
	ok(farm._marker.glowing.size() == 24, "the light shows how far it reaches: %d" % farm._marker.glowing.size())
	farm._confirm(); await wait(0.3); farm._builder.move_preview(Vector2i(9, 7)); farm._confirm(); await wait(0.3)
	ok(farm.structures[WELL].level == 2 and farm.structures[Vector2i(9, 7)].level == 0, "the best one goes first")
	# Kitchen
	var kitchen: Kitchen = farm.structures[KITCHEN]
	await visit(KITCHEN); await tap("Upgrade"); await wait(0.5); await shot("u_kitchen_ask")
	await buy(); await wait(0.5)
	farm._upgrade(kitchen)
	ok(kitchen.level == 2, "the best kitchen")
	await visit(KITCHEN); await shot("u_kitchen")
	ok(farm._kitchen_panel._portions == 4 and not farm._kitchen_panel._upgrade.visible, "four portions")
	await tap("Portions at a time: 4. Tap to change"); ok(farm._kitchen_panel._portions == 1, "then one")
	await tap("Portions at a time: 1. Tap to change"); await tap("Portions at a time: 2. Tap to change")
	await tap("Cook"); await wait(0.4)
	ok(kitchen.portions == 4 and farm.barn.crops[&"carrot"] == 80, "20 carrots are in the pot")
	await reload(); kitchen = farm.structures[KITCHEN]
	ok(kitchen.level == 2 and kitchen.portions == 4 and kitchen.dish == &"juice", "saved and loaded")
	kitchen.finish_now(); var gold: int = farm.inventory.gold
	await visit(KITCHEN); ok(farm.inventory.gold == gold + 88 and farm.records.count(&"dishes_cooked") == 4, "four dishes sold: " + farm._hint.text)
	# Greenhouse
	var house: Node = farm.structures[HOUSE]
	gold = farm.inventory.gold
	await visit(HOUSE); await tap("Upgrade"); await wait(0.5); await buy(); await wait(0.4)
	await visit(HOUSE); await shot("u_greenhouse")
	farm._grow_inside(&"grapes")
	ok(house.amount == 10 and farm.inventory.gold == gold - 10000 - 60 and house.seconds_left() in [1799, 1800], "ten grapes from two packs")
	farm._upgrade(house); house.finish_now(); await reload(); house = farm.structures[HOUSE]
	ok(house.level == 2 and house.amount == 10, "an upgrade leaves what grows alone")
	await visit(HOUSE); ok(farm.barn.crops[&"grapes"] == 10, "ten in the barn")
	farm.inventory.add(&"melon", 20); gold = farm.inventory.gold; farm._open_greenhouse = house; farm._grow_inside(&"melon")
	ok(house.amount == 20 and farm.inventory.gold == gold and farm.inventory.amount(&"melon") == 0 and house.seconds_left() in [1199, 1200], "twenty melons from own seeds in 20 minutes")
	# Sentry fence
	var sentry: Node = farm.structures[SENTRY]
	var other: Node = farm.structures[Vector2i(0, 7)]
	await visit(SENTRY); await shot("u_sentry"); await buy(); await wait(0.4)
	ok(sentry.level == 1 and sentry.seconds_left() <= 21600, "the next visitor comes sooner")
	farm._upgrade(sentry); sentry.finish_now(); other.finish_now(); gold = farm.inventory.gold
	farm._visit(sentry); await wait(1.2)
	ok(farm.inventory.gold == gold + 24 * 165, "three times the gold: %d" % (farm.inventory.gold - gold))
	ok(not other.is_ready() and other.seconds_left() > 28000, "a second fence waits for the next visitor")
	# Land
	gold = farm.inventory.gold
	farm.experience.level = 49; farm._expand(); ok(farm.farm_size == 10, "11 x 11 waits for level 50")
	farm.experience.level = 50; farm._expand(); ok(farm.farm_size == 11 and farm.inventory.gold == gold - 100000, farm._hint.text)
	farm._expand(); ok(farm.farm_size == 11, "12 x 12 waits for level 70")
	farm.experience.level = 70; farm._expand(); ok(farm.farm_size == 12 and farm.inventory.gold == gold - 400000, farm._hint.text)
	await wait(1.5); await shot("u_land")
	farm._builder.add_plot(Vector2i(11, 11)); farm._toggle_menu(&"shop"); farm._shop.show_tab("Farm"); await wait(0.4)
	ok(farm._shop._land.disabled, "the biggest size"); farm._menu.close()
	await turn(true); await wait(0.6); await shot("u_land_side"); await turn(false)
	await reload(); ok(farm.farm_size == 12 and farm.plots.has(Vector2i(11, 11)), "saved")
	farm._level_panel.open(44, Unlocks.at_level(44)); await wait(0.4); await shot("u_level"); farm._level_panel.dismiss()
	farm.experience.level = 41; farm._levels_panel.open(farm.experience); await wait(0.4); await shot("u_levels"); farm._levels_panel.dismiss()
	# Farms from before keep what they had, but not what is new.
	await start({"farm_size": 6, "level": 40, "gold": 0, "present_day": "2099-01-01"})
	ok(Unlocks.level_of(&"kitchen_2") == 44 and Unlocks.level_of(&"land_11") == 50, "old farms wait for the new things too")
	quit()

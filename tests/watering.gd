extends "res://tests/base.gd"
# Watering a crop and giving it Zomb-Gro, next to the time a tap shows.
const C := Vector2i(3, 3)
func seconds() -> int: return farm.plots[C].seconds_left()
func _initialize() -> void:
	await start({"level": 1, "gold": 200})
	farm._builder.add_barn(Rect2i(0, 0, 2, 2))
	farm._builder.add_plot(C).set_state(Plot.State.PLOWED)
	await click(at(C)); await wait(0.4)
	var care = farm._care
	ok(farm.plots[C].is_growing() and not care.visible, "no buttons by themselves")
	await click(at(C)); await wait(0.3); await shot("w_open")
	ok(farm.plots[C]._sign.visible and care.visible, "a tap shows the time and the watering can")
	ok(not care._feed.visible, "no Zomb-Gro before level 4")
	var before := seconds()
	await click(care.water_spot()); await wait(0.35); await shot("w_water"); await wait(0.1)
	ok(farm.plots[C].is_watered and before - seconds() in [4, 5, 6], "watering saves 15%%: %d to %d" % [before, seconds()])
	ok(care.visible and care._water.disabled, "only once for each crop: " + farm._hint.text)
	await wait(6); ok(not care.visible, "the buttons go away with the time")
	farm.plots[C].planted_at -= 40; await wait(0.3); await click(at(C)); await wait(0.3)
	ok(farm.records.count(&"crops_harvested") == 1 and not farm.plots[C].is_watered and not care.visible, "harvested, and dry again")

	# Zomb-Gro
	await start({"level": 5, "gold": 200, "seeds": {}, "farm_size": 5, "structures": [{"id": "shop", "col": 4, "row": 4, "flipped": false}]})
	farm._builder.add_barn(Rect2i(0, 0, 2, 2))
	var plot = farm._builder.add_plot(C)
	plot.grow_seconds = 2700.0; plot.planted_at = Time.get_unix_time_from_system() - 10; plot.set_state(Plot.State.GROWING, &"potato")
	await wait(0.2); await click(at(C)); await wait(0.3); await shot("w_none")
	care = farm._care
	ok(care._feed.visible and care._bags.text == "+", "no bags yet")
	await click(care._feed.get_global_rect().get_center()); await wait(0.6); await shot("w_store")
	ok(farm._menu.current == &"shop" and farm._shop.is_visible_in_tree(), "the empty bag opens the shop")
	await tap("Zomb-Gro"); await tap("Buy"); await wait(0.3); await shot("w_bought")
	ok(farm.inventory.amount(&"zomb_gro") == 5 and farm.inventory.gold == 125, "5 bags for 75 gold")
	farm._menu.close(); await wait(0.5); await click(at(C)); await wait(0.3)
	await click(care._feed.get_global_rect().get_center()); await wait(0.35); await shot("w_feed"); await wait(0.6)
	ok(plot.is_fed and absi(seconds() - 1340) < 5 and farm.inventory.amount(&"zomb_gro") == 4, "one bag saves half the time: %d" % seconds())
	await click(care._feed.get_global_rect().get_center()); await wait(0.3)
	ok(farm.inventory.amount(&"zomb_gro") == 4, "only one bag for each crop")
	await click(care.water_spot()); await wait(0.9); await shot("w_both")
	ok(absi(seconds() - 935) < 6, "and water on top: %d" % seconds())
	farm._saver.save_now(); var saved: Dictionary = SaveFile.read()
	await start(saved)
	ok(farm.plots[C].is_watered and farm.plots[C].is_fed and farm.inventory.amount(&"zomb_gro") == 4, "saved and loaded")

	# Water all, on a full field with the crops at the edges of the screen
	await start({"level": 9, "gold": 200, "farm_size": 6})
	for x in 6: for y in 6:
		var p = farm._builder.add_plot(Vector2i(x, y))
		p.grow_seconds = 900.0; p.planted_at = Time.get_unix_time_from_system() - 10
		p.set_state(Plot.State.GROWING, [&"tomato", &"corn", &"sunflower", &"melon"][x % 4])
	await wait(0.3)
	for cell: Vector2i in [Vector2i(0, 0), Vector2i(5, 0), Vector2i(0, 5), Vector2i(5, 5)]:
		await click(at(cell)); await wait(0.2)
		var box: Rect2 = farm._care.get_global_rect()
		ok(farm._care._cell == cell and Rect2(Vector2.ZERO, root.get_visible_rect().size).encloses(box), "buttons on the screen at %s" % cell)
		await shot("w_edge_%d%d" % [cell.x, cell.y])
	farm._toggle_menu(&"tools"); await wait(0.5); await shot("w_tools")
	await tap("Water all"); await wait(4.0); await shot("w_all")
	ok(farm._care.dry_cells().is_empty(), "every crop watered: " + farm._hint.text)

	# A new player is led to the watering can
	teaches = true
	await start({}); for id in farm._guide.TOUR: farm._guide.mark_seen(id)
	farm._builder.add_barn(Rect2i(0, 0, 2, 2)); farm._builder.add_plot(C).set_state(Plot.State.PLOWED)
	await click(at(C)); await wait(0.5); await tap("Carrot"); await wait(0.6); await tap("Done"); await wait(0.6); await click(at(C)); await wait(0.4); await shot("w_lesson")
	ok("watering can" in farm._guide._text.text, "the tutorial says: " + farm._guide._text.text)
	await click(farm._care.water_spot()); await wait(0.4)
	ok(farm.plots[C].is_watered and "watering can" not in farm._guide._text.text and &"watering" in farm._guide.seen, "and moves on")
	farm.plots[C].planted_at -= 40; await wait(0.4); await click(at(C)); await wait(0.3)
	ok(farm.records.count(&"crops_harvested") == 1, "and the crop is harvested")
	finish()

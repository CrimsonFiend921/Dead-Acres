extends "res://tests/base.gd"
## The farmer does one plot at a time, seeds run out, and every crop pays off.
func states() -> Array:
	return farm.plots.values().map(func(plot: Plot) -> int: return plot.state)
func _initialize() -> void:
	takes_time = true
	# A new farm, from the first plot to the harvest.
	await start({}); farm._builder.start_placing(&"barn"); await wait(0.6); await tap("Place"); await wait(1.0)
	var c := Vector2i(3, 3)
	farm._builder.start_placing(&"plot"); await wait(0.6); await click(at(c)); farm._cancel(); await wait(1.5)
	await click(at(c)); ok(farm.plots[c].state == 0 and farm.plots[c].is_lined_up, "a tap sends the farmer")
	await click(at(c)); await wait(4.0)
	ok(farm.plots[c].state == 1 and not farm.plots[c].is_lined_up, "a second tap adds nothing: it is plowed, not planted")
	farm.hold_seed(true); await click(at(c)); await wait(3.0); ok(farm.plots[c].is_growing(), "planted with a seed in the hand")
	farm.plots[c].planted_at -= 40; await wait(0.3); await click(at(c)); ok(farm.barn.stored() == 0, "the harvest takes a moment"); await wait(3.0)
	ok(farm.barn.stored() == 1 and farm.experience.points == 1, "then the carrot is in the barn, with XP")
	# A field, swiped over.
	var plots := []
	for i in 4: plots.append({"col": i + 1, "row": 3, "state": "PLOWED", "crop": "", "planted_at": 0})
	await start({"farm_size": 7, "level": 9, "gold": 100, "farmer": "man", "owned": {"corn": 3}, "barn": {"col": 0, "row": 0, "crops": {}}, "plots": plots})
	farm._seeds.select(&"corn"); farm._show_seed()
	await drag(at(Vector2i(1, 3)), at(Vector2i(4, 3)))
	ok(farm._chores.size() == 3, "three corn seeds, three plots in the line"); ok("No corn seeds left" in farm._hint.text, farm._hint.text)
	await wait(0.6); await shot("c_line")
	var most := 0
	var before := 0
	for i in 60:
		await wait(0.1)
		var planted: int = states().filter(func(state: int) -> bool: return state >= 2).size()
		most = maxi(most, planted - before); before = planted
	ok(most == 1 and before == 3, "planted one at a time: %d" % before); await shot("c_planted")
	ok(farm._seeds.selected == &"corn" and farm.inventory.amount(&"corn") == 0 and farm._icons._seed_count.text == "0", "corn stays chosen, with none left")
	await click(at(Vector2i(4, 3))); await wait(1.5)
	ok(farm.plots[Vector2i(4, 3)].state == 1 and farm._menu.current == &"seeds", "nothing can be planted, so the seeds open"); await shot("c_out")
	farm._seeds._choose(&"carrot"); await wait(3.0)
	ok(farm.plots[Vector2i(4, 3)].crop_id == &"carrot", "carrots always work")
	# Harvest all, with a break for editing in the middle.
	for plot in farm.plots.values(): plot.planted_at -= 9999
	await wait(0.4); var points: int = farm.experience.points; farm._harvest_all(); await wait(1.5); farm._toggle_edit(); var stored: int = farm.barn.stored(); await wait(3.0)
	ok(farm.barn.stored() == stored and stored < 4, "waits while the player edits: %d" % stored); farm._toggle_edit(); await wait(8.0)
	ok(farm.barn.stored() == 4 and not farm._chores.is_busy(), "all four harvested: " + farm._hint.text); ok(farm.experience.points > points, "with XP")
	# A plot that goes away, and a barn that fills up.
	for plot in farm.plots.values(): plot.set_state(4, &"corn")
	farm.barn.crops[&"corn"] = farm.barn.capacity() - farm.barn.stored() + farm.barn.crops[&"corn"] - 1
	farm._harvest_all(); farm._chores._line[0]["plot"].queue_free(); farm.plots.erase(farm.plots.find_key(farm._chores._line[0]["plot"])); await wait(8.0)
	ok(farm.barn.stored() == farm.barn.capacity() and not farm._chores.is_busy(), "stops at a full barn: " + farm._hint.text)
	ok(farm.plots.values().all(func(plot: Plot) -> bool: return not plot.is_lined_up), "no marks left")
	# Money and XP.
	for id: StringName in Prices.CROPS:
		var cost: float = Prices.SEED_PACKS.get(id, 0) / float(Prices.SEED_PACK)
		ok(Prices.CROPS[id] > cost and Experience.CROPS[id] > 0, "%s: %s to plant, sells for %d, %d XP" % [id, cost, Prices.CROPS[id], Experience.CROPS[id]])
	await wait(1.0)
	finish()

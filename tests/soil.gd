extends "res://tests/base.gd"
## Rich and golden soil, for one plot and for many at once.
const FIRST := Vector2i(5, 5)


func reload() -> void:
	farm._saver.save_soon(); farm._saver.save_now()
	await start(SaveFile.read())


func push(button: Button) -> void:
	await click(button.get_global_rect().get_center()); await wait(0.5)


func count(soil: int) -> int:
	return farm._care.soils()[soil]


func _initialize() -> void:
	var plots := []
	for col in range(4, 8):
		for row in range(4, 9):
			plots.append({"col": col, "row": row, "state": "PLOWED", "crop": "", "planted_at": 0})
	await start({"farm_size": 10, "level": 35, "early_level": 0, "gold": 100000, "present_day": "2099-01-01", "barn_level": 3, "plots": plots,
		"barn": {"col": 0, "row": 0, "crops": {"carrot": 1}}})
	farm.extra_luck = 0.0; farm.golden_chance = 0.0
	farm._work(FIRST); farm._work(FIRST); await wait(0.3)
	ok(farm._care.visible and not farm._care._soil.visible, "no better soil before level 36")
	farm._toggle_menu(&"upgrade"); farm._upgrades.show_tab("Soil"); await wait(0.4)
	ok(farm._upgrades._cards[&"rich_soil"].disabled, "and the Upgrade menu says so")
	farm._menu.close(); farm.experience.level = 36; await wait(0.4)
	# One plot
	farm._work(FIRST); await wait(0.4); await shot("s_care")
	ok(farm._care._soil.visible, "a growing crop offers it")
	await push(farm._care._soil); await shot("s_one")
	ok(farm._soil_panel.visible and "1500" in farm._soil_panel._one.text, "for this plot: " + farm._soil_panel._one.text)
	await push(farm._soil_panel._one)
	ok(farm.plots[FIRST].soil == Soil.RICH and count(Soil.RICH) == 1 and farm.inventory.gold == 98500, "bought for one: " + farm._hint.text)
	ok(farm.plots[FIRST].is_growing(), "its crop keeps growing")
	# Golden soil waits for its level.
	farm._work(FIRST); await wait(0.3)
	ok(not farm._care._soil.visible, "golden soil waits for level 50")
	farm._care.offer_soil(farm.plots[FIRST]); await wait(0.4)
	await push(farm._soil_panel._cards[Soil.GOLDEN]); await shot("s_locked")
	ok(farm._soil_panel._many.disabled and "50" in farm._soil_panel._many.text and not farm._soil_panel._one.visible, "locked: " + farm._soil_panel._many.text)
	farm._care.improve_soil(Soil.GOLDEN, 1); ok(count(Soil.GOLDEN) == 0, "and can't be bought")
	farm._soil_panel.dismiss(); await wait(0.3)
	farm._care.offer_soil(farm.plots[Vector2i(4, 4)]); await wait(0.3)
	ok(farm._soil_panel._cards[Soil.RICH].button_pressed and not farm._soil_panel._cards[Soil.GOLDEN].button_pressed, "one kind is chosen at a time")
	farm._soil_panel.dismiss(); await wait(0.3)
	# As many as the gold is enough for
	farm.inventory.gold = 7600
	farm._toggle_menu(&"upgrade"); farm._upgrades.show_tab("Soil"); await wait(0.4)
	await push(farm._upgrades._cards[&"rich_soil"]); await shot("s_some")
	ok(farm._upgrades.bar._name.text == "5 of 19 plots" and "7500" in farm._upgrades.bar._buy.text, "some of them: " + farm._upgrades.bar._about.text)
	await push(farm._upgrades.bar._buy)
	ok(count(Soil.RICH) == 6 and farm.inventory.gold == 100 and farm.plots[Vector2i(4, 4)].soil == Soil.RICH, "the closest to the barn first")
	# A few rich plots have a worm, no other soil has one.
	var worms := [0, 0, 0]
	var some := Plot.new()
	for soil in 3:
		some.soil = soil
		for spot in 100:
			some.cell = Vector2i(spot % 10, spot / 10)
			worms[soil] += int(some.has_worm())
	# Stones lie on a few of the plain plots, until they are plowed.
	var stones := [0, 0, 0]
	for soil in 3:
		some.soil = soil
		for spot in 100:
			some.cell = Vector2i(spot % 10, spot / 10)
			some.state = Plot.State.EMPTY
			stones[soil] += int(some.has_stones())
			some.state = Plot.State.PLOWED
			stones[soil] += 100 * int(some.has_stones())
	ok(stones[0] in range(8, 22) and stones[1] == 0 and stones[2] == 0, "stones in a hundred plots: %s" % [stones])
	ok(Soil.STONES.get_size() == Soil.DRY[0].get_size() and Soil.DRY[0].get_size() == Soil.PLOWED[0].get_size(), "all soils have one size")
	some.free()
	ok(worms[0] == 0 and worms[1] in range(5, 15) and worms[2] == 0, "worms in a hundred plots: %s" % [worms])
	farm._care.offer_soil(farm.plots[Vector2i(7, 8)]); await wait(0.4)
	ok(farm._soil_panel._many.disabled, "not enough gold: " + farm._soil_panel._many.text)
	farm._soil_panel.dismiss(); await wait(0.3)
	farm.inventory.gold = 1000000; farm.experience.level = 50
	farm._care.offer_soil(farm.plots[Vector2i(7, 8)]); await wait(0.4); await push(farm._soil_panel._many)
	ok(count(Soil.RICH) == 20 and farm.inventory.gold == 1000000 - 14 * 1500, "all the others")
	farm._care.improve_whole_farm(Soil.GOLDEN, 6); await wait(0.5)
	ok(count(Soil.GOLDEN) == 6 and count(Soil.RICH) == 14, "golden soil for six"); await shot("s_farm")
	# What it does
	farm.extra_luck = 10.0
	farm.plots[FIRST].planted_at = 0.0; await wait(0.5)
	var had: int = farm.barn.crops[&"carrot"]
	farm._work(FIRST)
	ok(farm.barn.crops[&"carrot"] == had + 2, "an extra crop: " + farm._hint.text)
	farm.golden_chance = 0.5
	farm._work(Vector2i(4, 4))
	ok(farm.plots[Vector2i(4, 4)].soil == Soil.GOLDEN and farm.plots[Vector2i(4, 4)].is_golden, "golden crops are twice as likely")
	farm.golden_chance = 0.0
	# It moves with the plot, and is kept when the plot is deleted.
	await reload()
	ok(count(Soil.GOLDEN) == 6 and count(Soil.RICH) == 14, "saved and loaded")
	farm._toggle_edit(); farm._tap(Vector2i(5, 4))
	var soil: int = farm.plots[Vector2i(5, 4)].soil
	farm._builder.move_preview(Vector2i(8, 8)); farm._confirm(); await wait(0.3)
	ok(farm.plots.has(Vector2i(8, 8)) and farm.plots[Vector2i(8, 8)].soil == soil and soil > 0, "moved with its soil")
	farm._tap(Vector2i(8, 8)); farm._builder.delete(); await wait(0.2)
	ok("soil" in farm._hint.text, "deleted: " + farm._hint.text)
	farm._cancel(); await reload()
	farm._builder.start_placing(&"plot"); farm._builder.move_preview(Vector2i(8, 8)); farm._confirm(); await wait(0.3)
	ok(farm.plots[Vector2i(8, 8)].soil == soil, "the next plot gets it: " + farm._hint.text)
	farm._care.improve_soil(Soil.GOLDEN, 99); farm._toggle_menu(&"upgrade"); farm._upgrades.show_tab("Soil"); await wait(0.4); await shot("s_done")
	ok(farm._upgrades._cards[&"rich_soil"].disabled and farm._upgrades._cards[&"golden_soil"].disabled, "nothing left to do")
	farm._menu.close(); await wait(0.3)
	# A tip explains it.
	GameSettings.set_tutorials(true); farm._guide.is_done = true
	farm._guide.seen.assign(Guide.TIPS.keys()); farm._guide.seen.erase(&"soil"); farm._guide._queue.clear(); farm._guide.suggest(&"soil"); await wait(0.6)
	ok(farm._guide.is_visible_in_tree() and ("Upgrade" in farm._guide._text.text or "Mejorar" in farm._guide._text.text), "a tip"); await shot("s_tip")
	GameSettings.set_tutorials(false)
	farm._level_panel.open(50, Unlocks.at_level(50)); await wait(0.4); await shot("s_level"); farm._level_panel.dismiss(); await wait(0.3)
	farm._care.offer_soil(farm.plots[FIRST]); await turn(true); await wait(0.4); await shot("s_side")
	finish()

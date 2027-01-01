extends "res://tests/base.gd"
# The event of the week: themes in turns, what they make better, three steps and the prize.
func _initialize() -> void:
	has_events = true
	var W = load("res://scripts/weekly_events.gd")
	ok(W.week_of(4) == W.week_of(10) and W.week_of(4) == W.week_of(3) + 1, "weeks go from Monday to Sunday")
	var themes := {}
	for i in 6: themes[W.theme_of(2900 + i)] = true
	ok(themes.size() == 6 and W.seconds_left() > 0 and W.seconds_left() <= 7 * 86400, "six themes take turns")
	W.forced = &"fair"
	var plots := []
	for i in 6: plots.append({"col": 2 + i % 3, "row": 3 + i / 3, "state": "READY", "crop": "corn", "planted_at": 0.0})
	var graves := [{"id": "grave", "col": 5, "row": 5, "flipped": false}, {"id": "order_board", "col": 5, "row": 1, "flipped": false}]
	var base := {"farm_size": 7, "gold": 500, "level": 10, "guide_done": true, "barn": {"col": 0, "row": 0, "crops": {"corn": 20}}, "plots": plots, "structures": graves}
	await start(base.merged({"level": 2}, true)); ok(farm.event.id == &"" , "no event before level 4")
	await start(base); farm._guide.is_done = true; GameSettings.set_tutorials(true)
	ok(farm.event.is_on(&"fair") and "Harvest Fair" in farm._hint.text or not tr("Harvest Fair") == "Harvest Fair", "the event begins"); await shot("e_news")
	var points: int = farm.experience.points; farm._work(Vector2i(2, 3)); var gained: int = farm.experience.points - points
	var plain: int = load("res://scripts/experience.gd").CROPS[&"corn"]; ok(gained == ceili(plain * 1.25), "25%% more XP: %d for %d" % [gained, plain])
	farm._open_goals(); await wait(0.3); await tap("Event"); await wait(0.4)
	ok(farm._goals_panel.shown == &"event" and farm._goals_panel._tip.visible, "its page has a tip"); await shot("e_page")
	ok(farm._goals_panel._panel.size.y < 1900 and farm._goals_panel._panel.size.x < 1080, "fits: %s" % farm._goals_panel._panel.size)
	farm._goals_panel.dismiss(); await wait(0.3)
	farm.records.add(&"crops_harvested", 200); farm._work(Vector2i(3, 3)); await wait(0.3); ok("Event reward" in farm._hint.text, farm._hint.text); ok(farm.event.waiting() == 3, "three rewards wait"); await shot("e_hint")
	farm._open_goals(); await wait(0.4); ok(farm._goals_panel.shown == &"event", "the page opens at what waits"); await shot("e_done")
	var gold: int = farm.inventory.gold; await tap("Collect"); await wait(0.3); ok(farm.inventory.gold == gold + 600, "first gold")
	await tap("Collect"); await wait(0.3); ok(farm.inventory.brains == 2, "then brains")
	await tap("Collect"); await wait(0.3); ok(farm.inventory.amount(&"prize_pumpkin") == 1 and farm.event.waiting() == 0, "then the prize"); await shot("e_all"); farm._goals_panel.dismiss()
	farm._saver.save_now(); await start(SaveFile.read()); ok(farm.event.paid == 3 and farm.event.waiting() == 0 and farm.inventory.amount(&"prize_pumpkin") == 1, "saved, and paid only once")
	farm._toggle_menu(&"building"); await wait(0.3); await tap("Decor"); await wait(0.3); ok(find_button("Prize pumpkin") != null and find_button("Lucky coin") == null, "only won prizes are in the menu"); farm._menu.close()
	# A new week, with something left to collect
	farm.event.week -= 1; farm.event.paid = 2; gold = farm.inventory.brains; farm._event_keeper.renew()
	ok(farm.inventory.brains == gold + 5 and farm.event.paid == 0 and farm.event.count() == 0, "the old week pays 5 brains instead of a second prize, and a new one begins")
	# What the others make better
	W.forced = &"market"; await start(base); await wait(0.1); ok(is_equal_approx(Prices.boost, 1.2) and Prices.of_crop(&"corn") == 12, "Market Week")
	W.forced = &"moon"; await start(base.merged({"gold": 5000})); farm._keeper.bury(&"shambo")
	var grave = farm.structures.values().filter(func(s): return s is Grave)[0]; ok(grave.seconds_left() <= 91, "Moon Nights: %d" % grave.seconds_left())
	W.forced = &"rain"; await start(base); farm._saver._restore_plot(farm.plots.values()[0], {"state": "GROWING", "crop": "corn", "grow_seconds": 1000.0, "planted_at": Time.get_unix_time_from_system()})
	farm._care.water(Vector2i(2, 3)); ok(absi(farm.plots.values()[0].seconds_left() - 700) < 5, "Rain Dance: %d" % farm.plots.values()[0].seconds_left())
	W.forced = &"parcels"; await start(base); gold = farm.inventory.gold; farm.orders.list[0]["wants"] = {&"corn": 2}; farm.orders.list[0]["gold"] = 40; farm._order_panel.open(farm.orders, farm.barn); farm._fill_order(0); ok(farm.inventory.gold == gold + 50, "Parcel Rush")
	# Every page, and every prize on the farm
	var prizes := []
	for id in W.ALL:
		W.forced = id; await start(base); farm._open_goals(); await wait(0.3); await tap("Event"); await wait(0.3)
		ok(farm._goals_panel._panel.size.y < 1900 and farm._goals_panel._panel.size.x < 1080, "%s fits" % id); await shot("e_" + id)
	for i in 6: prizes.append({"id": W.PRIZES[i], "col": 1 + i % 3 * 2, "row": 3 + i / 3 * 2, "flipped": false})
	await start({"farm_size": 7, "guide_done": true, "level": 10, "structures": prizes}); ok(W.PRIZES.all(func(id): return farm._has(id)), "all prizes stand"); farm._hint.text = ""; await wait(0.3); await shot("e_prizes")
	finish()

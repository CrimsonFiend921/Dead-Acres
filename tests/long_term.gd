extends "res://tests/base.gd"
## What keeps the game going for months: brains for three wins a day, ranks for the neighbors,
## rewards that grow, the crop of the day, and prizes for endless waves.
func _initialize() -> void:
	has_crop_of_day = true
	var Endless: GDScript = load("res://scripts/endless_invasion.gd")
	var Shop: GDScript = load("res://scripts/shop_picker.gd")
	var zombies := []
	for type in ["brutus", "sprig", "brutus", "farmhand", "drizzle", "sprig", "farmhand", "sprig"]:
		var zombie := Zombie.new(StringName(type)); zombie.wins = 40; zombie.training = 14
		zombies.append(zombie.to_save())
	await start({"farm_size": 9, "level": 40, "early_level": 0, "guide_done": true, "gold": 0, "brains": 0, "army": zombies, "barn_level": 3, "present_day": "2099-01-01",
		"tips_seen": ["season_clock", "season_crops", "reminders", "battery", "endless", "night", "farmhand", "zomb_gro", "planted", "brains", "brain_berry"], "crop_of_day": {"day": "2020-01-01", "crop": "corn"},
		"records": {"invasions_won": 60, "best_wave": 9, "crops_harvested": 500}, "wins_at": {"pete": 20, "plum": 19, "bristle": 20}, "barn": {"col": 0, "row": 0, "crops": {"chili": 10, "potato": 10, "pumpkin": 10}},
		"structures": [{"id": "sentry_fence", "col": 4, "row": 1, "flipped": false}, {"id": "order_board", "col": 7, "row": 0, "flipped": false}]})
	# The crop of the day.
	var today: StringName = farm.crop_of_day.crop
	ok(today in [&"garlic", &"chili", &"pumpkin", &"potato", &"melon", &"tomato", &"eggplant"] and Prices.of_crop(today) == Prices.CROPS[today] * 2 and Prices.of_crop(&"artichoke") == 210, "crop of the day: %s" % today)
	ok("Crop of the day" in farm._hint.text, farm._hint.text)
	var seen := {}
	for i in 60:
		farm.crop_of_day.day = "2020-01-01"
		var before: StringName = farm.crop_of_day.crop
		ok(farm.crop_of_day.renew(40) and farm.crop_of_day.crop != before, "a new one") if i < 2 else farm.crop_of_day.renew(40)
		seen[farm.crop_of_day.crop] = true
	ok(seen.size() == 5 and not farm.crop_of_day.renew(40), "five to choose from, once a day: %s" % [seen.keys()])
	farm.crop_of_day.crop = &"chili"; farm._renew_crop_of_day()
	farm._barn_panel.open(farm.barn, 0, {} as Dictionary[StringName, int], 40)
	await wait(0.4); await shot("lt_barn")
	farm._sell(&"chili", 10); ok(farm.inventory.gold == 1600, "ten chilis for 1600")
	farm._barn_panel.dismiss(); await wait(0.3)
	ok("160" in Shop.about(&"chili"), Shop.about(&"chili"))
	farm.inventory.add(&"chili", 5); farm._toggle_menu(&"seeds"); await wait(0.4); await shot("lt_seeds"); farm._menu.close(); await wait(0.3)
	# Rewards that grow.
	var gold: int = farm.inventory.gold
	var sentry: Structure = farm.structures[Vector2i(4, 1)]
	sentry.ready_at = 1.0; farm._visit(sentry)
	ok(farm.inventory.gold == gold + 8 * 210, farm._hint.text)
	ok(DailyReward.present_at(0)["amount"] == 1050 and DailyReward.present_at(5)["id"] == &"artichoke" and DailyReward.present_at(1)["id"] == &"eggplant", "presents of level 40")
	farm.daily.last_day = ""; farm._offer_present(); await wait(0.4); await shot("lt_present"); farm._daily_panel.dismiss(); await wait(0.3)
	farm.orders.list.clear(); farm.orders.fill_board(40)
	ok(farm.orders.list.all(func(order: Dictionary) -> bool: return order["wants"].keys().all(func(id: StringName) -> bool:
		return id in [&"artichoke", &"garlic", &"eggplant", &"chili", &"pumpkin", &"potato"] and order["wants"][id] >= 8 and order["wants"][id] % 4 == 0)), "large orders for the best crops")
	farm._order_panel.open(farm.orders, farm.barn); await wait(0.4); await shot("lt_orders"); farm._order_panel.dismiss(); await wait(0.3)
	# Ranks, and brains for three wins.
	farm.energy.amount = 100
	farm._show_inventory(); farm._toggle_menu(&"invasion"); await wait(0.4)
	ok(farm._raid._rank.is_visible_in_tree() and farm._raid._rank.text == "Rank 0" and "3 more" in farm._raid._about.text, farm._raid._about.text)
	await tap("Grandpa Plum"); ok(not farm._raid._rank.visible, "no rank after 19 wins")
	await tap("Baron Bristle"); await tap("Rank 0"); ok(farm.records.rank_at(&"bristle") == 1, "rank 1"); await shot("lt_ranks")
	var plain := Rival.stats(&"bristle", 0, 20)
	ok(is_equal_approx(Rival.stats(&"bristle", 0, 20, 5)["health"], plain["health"] * 2.25) and Rival.gold(&"bristle", 20, 4) - Rival.gold(&"bristle", 20) * 2 in [-1, 0, 1], "stronger, and twice the loot at rank 4")
	for win in 4:
		farm.energy.amount = 100
		for zombie: Zombie in farm.army.zombies: zombie.back_at = 0
		var brains: int = farm.inventory.brains
		farm._keeper.invade(farm.army.zombies.duplicate(), &"bristle"); await wait(1.0)
		if win == 0: await shot("lt_rank_battle")
		ok(farm._invasion.rank == 1, "at rank 1")
		farm._invasion._end(true); await wait(2.3)
		ok(farm.inventory.brains == brains + (7 if win < 3 else 0), "win %d: %d brains" % [win + 1, farm.inventory.brains - brains])
		if win >= 2: await shot("lt_win_%d" % (win + 1)); print("     ", farm._results_panel._news.text)
		farm._results_panel.dismiss(); await wait(0.3)
	ok(Rival.open_rank(&"bristle", farm.records) == 2 and farm.records.rank_at(&"bristle") == 1, "three wins open rank 2")
	farm._toggle_menu(&"invasion"); await wait(0.4); ok("tomorrow" in farm._raid._about.text and "brain" not in farm._raid._about.text.get_slice("\n", 0), farm._raid._about.text); await shot("lt_no_brains"); farm._menu.close()
	# An endless invasion after that brings no brains, but its prize.
	farm.energy.amount = 100
	gold = farm.inventory.gold
	var held: int = farm.inventory.brains
	farm._keeper.invade(farm.army.zombies.duplicate(), Endless.ID); await wait(0.5)
	farm._invasion.wave = 22; farm._invasion._end(false); await wait(2.3)
	ok(farm.inventory.brains == held + 15 and farm.inventory.gold == gold + Endless.gold(21) + 60 * 210, "prizes for wave 10 and 20"); await shot("lt_endless"); print("     ", farm._results_panel._news.text)
	farm._results_panel.dismiss(); await wait(0.3)
	ok(farm.records.count(&"wave_prizes") == 2 and farm._keeper._pay_wave_prizes().is_empty(), "only once")
	farm._saver.save_soon(); farm._saver.save_now()
	await start(SaveFile.read())
	ok(farm.brain_days.left() == 0 and farm.crop_of_day.crop == &"chili" and Prices.special == &"chili" and Rival.open_rank(&"bristle", farm.records) == 2 and farm.records.rank_at(&"bristle") == 1, "saved")
	farm.brain_days.day = "2020-01-01"; ok(farm.brain_days.left() == 3, "three again the next day")
	farm._trophies_panel.open(farm); await wait(0.4); await tap("More trophies (1 / 2)"); await wait(0.3); await shot("lt_trophies")
	ok(farm._trophies_panel._shelves.get_child_count() == 3 and farm._trophies_panel._panel.size.y < 1900, "the second page"); farm._trophies_panel.dismiss()
	for tip in [&"crop_of_day", &"brain_days", &"ranks"]: farm._hint.text = Guide.TIPS[tip]; await wait(0.1)
	await start({}); ok(Prices.special.is_empty() and DailyReward.present_at(0)["amount"] == 30 and DailyReward.present_at(2)["amount"] == 60 and Rewards.loot() == 1.0, "a new farm starts as before")
	finish()

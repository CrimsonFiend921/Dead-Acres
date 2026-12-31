extends "res://tests/base.gd"
## The endless invasion, and the neighbors who strike back.
func _initialize() -> void:
	has_raids = true
	var zombies := []
	for type in ["shroomy", "brutus", "drizzle", "brutus", "pip", "shambo"]:
		var zombie := Zombie.new(StringName(type)); zombie.wins = 40; zombie.training = 10
		zombies.append(zombie.to_save())
	var data := {"farm_size": 7, "level": 20, "gold": 0, "brains": 0, "army": zombies, "barn_level": 2, "present_day": "2099-01-01",
		"tips_seen": ["goals", "season_clock", "season_crops", "reminders", "training", "night", "weather", "farmhand", "zomb_gro"], "raid_at": Time.get_unix_time_from_system() + 5000,
		"records": {"invasions_won": 9}, "wins_at": {"pete": 5, "plum": 4}, "barn": {"col": 0, "row": 0, "crops": {}},
		"structures": [{"id": "sentry_fence", "col": 4, "row": 1, "flipped": false}]}
	await start(data)
	farm._toggle_menu(&"invasion"); await wait(0.4)
	ok(farm._raid._farms[&"endless"].disabled, "closed: %s" % farm._raid._farms[&"endless"].text)
	await shot("en_closed")
	farm.records.add_win(&"bristle")
	farm._raid.refresh(farm.army, farm.energy, farm.records)
	await click(farm._raid._farms[&"endless"].get_global_rect().get_center()); await wait(0.2)
	await shot("en_menu")
	await click(farm._raid._go.get_global_rect().get_center())
	ok(farm._invasion != null and farm.energy.amount == 70, "started")
	await wait(5)
	await shot("en_wave")
	Engine.time_scale = 6
	var waited := 0
	while farm._invasion.wave < 6 and waited < 400:
		waited += 1
		await wait(0.5)
		if farm._invasion == null: break
		for fighter in farm._invasion.zombies:
			if fighter.is_dreaming(): fighter.wake()
			elif fighter.is_charged(): farm._invasion.use_move(fighter)
	Engine.time_scale = 1
	ok(farm._invasion != null and farm._invasion.wave == 6, "five waves beaten")
	await wait(3); await shot("en_wave_6")
	farm._go_back(); await wait(2.2)
	ok(farm.records.count(&"best_wave") == 5 and farm.inventory.brains == 1 and farm.inventory.gold == 250, "%d gold, %d brains" % [farm.inventory.gold, farm.inventory.brains])
	await shot("en_results"); farm._results_panel.dismiss(); await wait(0.3)
	if farm._level_panel.visible: farm._level_panel.dismiss()
	for zombie: Zombie in farm.army.zombies: zombie.back_at = 0
	ok(not farm._ask_panel.visible, "no raid yet")
	farm.raids.next_at = 1.0
	await wait(0.5)
	ok(farm._ask_panel.visible and farm.raids.next_at > Time.get_unix_time_from_system() + 60000, "the neighbors are here")
	await shot("ra_ask")
	var energy: int = farm.energy.amount
	await tap("Defend the farm")
	ok("has_fence" in farm._invasion and farm.energy.amount == energy, "free")
	await wait(6); await shot("ra_fight")
	Engine.time_scale = 6
	while farm._invasion: await wait(0.5)
	Engine.time_scale = 1; await wait(0.4)
	ok(farm.records.count(&"raids_beaten") == 1 and farm.army.zombies.all(func(z: Zombie) -> bool: return not z.is_out()), farm._results_panel._news.text)
	await shot("ra_results")
	finish()

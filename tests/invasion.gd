extends "res://tests/base.gd"
func _initialize() -> void:
	var zs := []
	for t in ["brutus","tommy","corny","shroomy","punkin","shambo","shambo","corny","tommy"]:
		var z := Zombie.new(StringName(t)); if t == "corny": z.mutation = &"tomato"
		zs.append(z.to_save())
	zs[8]["back_at"] = Time.get_unix_time_from_system() + 70
	await start({"farm_size": 6, "gold": 100, "level": 8, "army": zs, "barn_level": 1, "energy": 43, "records": {"invasions_won": 6}})
	farm._toggle_menu(&"invasion"); await wait(0.4); await shot("s4_menu")
	ok(farm._raid._line.zombies.size() == 8, "auto line")
	var lr: Rect2 = farm._raid._line.get_global_rect()
	var first: Zombie = farm._raid._line.zombies[0]
	await drag(lr.position + Vector2(60,60), lr.position + Vector2(60+126*3,60))
	ok(farm._raid._line.zombies[3] == first, "dragged to fourth")
	await click(lr.position + Vector2(60,60)); ok(farm._raid._line.zombies.size() == 7, "tap leaves")
	await shot("s4_menu2")
	await tap("Invade for 35 energy"); ok(farm._invasion != null and farm.energy.amount == 8, "started")
	await wait(6); farm._invasion.zombies[0].start_dreaming(); await wait(0.3)
	await shot("s4_a")
	await click(farm._invasion.zombies[0].position + Vector2(56,-240)); ok(not farm._invasion.zombies[0].is_dreaming() and farm._invasion.zombies[0].anger > 0, "woken")
	await wait(5); await shot("s4_b")
	Engine.time_scale = 4
	while farm._invasion: await wait(0.5)
	Engine.time_scale = 1; await wait(0.4)
	await shot("s4_end"); print(farm._results_panel._news.text, farm.inventory.gold, " ", farm.inventory.brains, farm.records._counts)
	farm._results_panel.dismiss()
	farm.energy.amount = 100
	var line: Array[Zombie] = []; for z in farm.army.zombies.slice(0,3): z.back_at = 0; line.append(z)
	farm._keeper.invade(line); await wait(4); farm._invasion.zombies[0].take_damage(999); farm._go_back(); await wait(2.2)
	ok(farm._invasion == null and line[0].is_out() and absf(line[0].seconds_out() - 1800) < 5, "retreat, brutus out %d" % line[0].seconds_out()); await shot("s4_lost")
	ok(Rival.hands(&"pete", 7) == 7, "hands")
	finish()

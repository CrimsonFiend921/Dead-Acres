extends "res://tests/base.gd"
# Zombies that are stronger together.
func _initialize() -> void:
	var T = load("res://scripts/teams.gd")
	var make := func(kinds: Array) -> Array: return kinds.map(func(t): return Zombie.new(StringName(t)).to_save())
	await start({"farm_size": 7, "guide_done": true, "level": 20, "energy": 100, "army": make.call(["shambo", "shambo", "shambo", "shroomy", "tommy", "corny", "punkin", "brutus", "sprig"]), "barn": {"col": 0, "row": 0, "level": 1, "crops": {}}})
	farm._guide.is_done = true; GameSettings.set_tutorials(true)
	farm._toggle_menu(&"invasion"); await wait(0.4); await shot("tm_menu")
	var all: int = farm.army.zombies.size(); ok(all == 9, "nine zombies: %d" % all)
	for id in T.ALL: ok(T.ALL[id]["text"].length() < 50, id)
	farm._raid._line.zombies.clear(); farm._raid.put_first([farm.army.zombies[0], farm.army.zombies[3], farm.army.zombies[4]] as Array[Zombie]); await wait(0.2)
	ok(T.in_line(farm._raid.line()).is_empty() and farm._raid._teams.text == "Teams", "no team yet"); await shot("tm_none")
	await click(farm._raid._teams.get_global_rect().get_center()); await wait(0.4); await shot("tm_panel")
	ok(farm._teams_panel.visible and farm._teams_panel._tip.visible, "the page has a tip"); ok(farm._teams_panel._panel.size.y < 1900 and farm._teams_panel._panel.size.x < 1080, "fits: %s" % farm._teams_panel._panel.size)
	ok(find_button("Wrecking Crew").disabled and not find_button("Salad Bowl").disabled, "only complete teams can go")
	await tap("Salad Bowl"); await wait(0.4)
	ok(farm._raid.line().slice(0, 3).map(func(z): return z.type) == [&"tommy", &"corny", &"punkin"] and T.in_line(farm._raid.line()).has(&"salad"), "the team is first"); await shot("tm_ready")
	await turn(true); farm._keeper.show_teams(); await wait(0.4); await shot("tm_wide"); farm._teams_panel.dismiss(); await turn(false); await wait(0.3)
	ok(T.pick(&"triplets", farm.army.zombies).size() == 3 and T.pick(&"parade", farm.army.zombies).size() == 7, "three of a kind, and seven kinds")
	farm.army.zombies[5].back_at = Time.get_unix_time_from_system() + 900; ok(T.pick(&"salad", farm.army.zombies).is_empty(), "nobody goes while one is knocked out"); farm.army.zombies[5].back_at = 0.0
	# In battle
	var line: Array[Zombie] = [farm.army.zombies[4], farm.army.zombies[5], farm.army.zombies[6], farm.army.zombies[0], farm.army.zombies[3]]
	GameSettings.set_tutorials(false); farm._keeper.invade(line); var inv = farm._invasion; await wait(1.2); await shot("tm_battle")
	ok(inv.teams == [&"salad", &"night"], "two teams: %s" % [inv.teams]); var first = inv.zombies[0]
	ok(is_equal_approx(first.most_health, line[0].stat("health") * 1.15) and is_equal_approx(first.charge_rate, 1.43), "more health, and quicker moves")
	finish()

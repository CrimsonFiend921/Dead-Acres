extends "res://tests/base.gd"
## Zombies who run errands: who goes, what they bring, and how they come home.

const KINDS := ["brutus", "shroomy", "shroomy", "pip", "drizzle", "shambo", "farmhand", "sprig", "farmhand", "sprig", "sprig", "brutus", "shambo"]


func army(extra := {}) -> Array:
	return KINDS.map(func(kind: String) -> Dictionary:
		var saved := {"type": kind, "mutation": "", "meal": "", "helping": false, "back_at": 0, "wins": 15 if kind == "farmhand" else 0, "nature": "brave"}
		saved.merge(extra, true)
		return saved)


func save_of(level: int, zombies: Array, more := {}) -> Dictionary:
	var data := {"farm_size": 8, "level": level, "xp": 0, "gold": 1000, "barn_level": 3, "present_day": "2099-01-01", "guide_done": true,
		"barn": {"col": 0, "row": 0, "crops": {}}, "army": zombies}
	data.merge(more, true)
	return data


func _initialize() -> void:
	await start(save_of(59, army()))
	farm._toggle_menu(&"zombies"); await wait(0.4)
	ok(find_button("Errands") == null and not farm._keeper.send_errand(&"town"), "no errands at level 59")
	farm._menu.close(); farm._gain_xp(Experience.to_next(59)); await wait(1.5)
	if farm._level_panel.visible: await shot("er_level"); farm._level_panel.dismiss(); await wait(0.3)
	farm._toggle_menu(&"zombies"); await wait(0.4); await shot("er_menu")
	await tap("Errands"); await wait(0.4)
	ok(farm._errands_panel.visible, "the panel opens"); await shot("er_panel")
	# The line for the invasion takes the first eight, the farmhand with five stars too. The others are free.
	var line: Array = farm._raid.line()
	ok(line.size() == 8, "eight in the line")
	farm.army.zombies[8].wins = 6
	await tap("Send_town"); await wait(0.2)
	var runner: Zombie = Errands.runner(&"town", farm.army)
	ok(runner == farm.army.zombies[8] and runner.is_out() and absi(runner.seconds_out() - 28800) < 5, "the best free one goes for 8 hours: %s" % runner.title())
	ok(not farm._walkers[runner].visible or farm._walkers[runner].zombie.is_out(), "it left the farm")
	await tap("Send to every place"); await wait(0.2); await shot("er_sent")
	ok(Errands.ALL.keys().all(func(id: StringName) -> bool: return Errands.runner(id, farm.army) != null), "one in every place")
	ok(not farm._keeper.send_errand(&"town"), "only one at a time")
	farm._errands_panel.dismiss(); await wait(0.3); farm._menu.close()
	ok(farm._raid.line().size() == 8 and farm._plan_reminders().any(func(r: Dictionary) -> bool: return "errand" in r["title"]), "the line stays, and the phone will tell")
	farm._keeper.show_zombie(runner); await wait(0.3)
	ok(farm._zombie_panel._wake.disabled and "back in" in farm._zombie_panel._wake.text, "no brain needed: " + farm._zombie_panel._wake.text); await shot("er_zombie")
	farm.inventory.brains = 3; farm._keeper.wake(runner); ok(runner.is_out() and farm.inventory.brains == 3, "a brain doesn't bring it home")
	farm._zombie_panel.dismiss(); await wait(0.3)
	# They come home while the player is there.
	var gold: int = farm.inventory.gold
	for zombie: Zombie in farm.army.zombies: zombie.back_at = 0.0
	await wait(0.6)
	ok(farm._ask_panel.visible and farm.inventory.gold == gold + roundi(Rewards.crops_worth(15) * (1.0 + 0.1 * farm.army.zombies[8].rank())), "gold for %d stars: %d" % [farm.army.zombies[8].rank(), farm.inventory.gold - gold])
	ok(farm.records.count(&"errands_run") == 3 and farm.army.zombies.all(func(z: Zombie) -> bool: return z.errand.is_empty()), "three errands done")
	await shot("er_back"); farm._ask_panel.dismiss(); await wait(0.4)
	ok(not farm._ask_panel.visible, "told once")
	# What the woods hide.
	var bag := Inventory.new()
	for find: Array in [[0.1, &"brains"], [0.55, &"garden_gnome"], [0.9, &"brain_berry"]]:
		var zombie := Zombie.new(&"drizzle"); zombie.errand = &"woods"
		var line_of := Errands.unpack(zombie, bag, find[0])
		ok(bag.brains == 1 if find[1] == &"brains" else bag.amount(find[1]) > 0, "woods: %s" % line_of["text"])
		# As the window shows it. In Spanish this finds a missing translation, whatever the luck was above.
		root.tr(line_of["text"] + ".")
	# And while the player is away.
	var now := Time.get_unix_time_from_system()
	var zombies := army(); zombies[2].merge({"errand": "seed_fair", "back_at": now - 600}, true); zombies[3].merge({"errand": "woods", "back_at": now + 20000}, true); zombies[4].merge({"errand": "moon", "back_at": now + 90000}, true)
	shows_news = true
	await start(save_of(60, zombies, {"saved_at": now - 30000, "farmer": "man", "trophies": farm.trophies.ALL.keys()})); await wait(0.5)
	ok(farm._homecoming_panel.visible and farm.records.count(&"errands_run") == 1 and farm.army.zombies[2].errand == &"", "seeds on coming home"); await shot("er_home")
	ok(farm.army.zombies[3].errand == &"woods" and farm.army.zombies[3].seconds_out() > 19000, "the other one is still out there")
	ok(farm.army.zombies[4].errand == &"" and farm.army.zombies[4].seconds_out() <= 5 * 60, "an unknown errand ends soon")
	finish()

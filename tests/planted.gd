extends "res://tests/base.gd"
# The four zombies that never leave their soil, and the brain berry that nobody sells.
func _initialize() -> void:
	var plots := []
	for i in 6: plots.append({"col": 2 + i % 3, "row": 2 + i / 3, "state": "READY", "crop": "carrot", "planted_at": 0.0})
	var kinds := ["sprig", "rooty", "cobb", "beamer"]
	var army: Array = kinds.map(func(t): return Zombie.new(StringName(t)).to_save())
	var barn := {"col": 0, "row": 0, "crops": {}}
	await start({"farm_size": 7, "guide_done": true, "gold": 9000, "level": 18, "early_level": 18, "barn": barn, "structures": [{"id": "grave", "col": 5, "row": 5, "flipped": false}]})
	ok(kinds.all(func(t): return Unlocks.level_of(StringName(t)) > 18) and Unlocks.level_of(&"brain_berry") == 28, "new kinds wait for their levels on older farms too")
	await start({"farm_size": 7, "guide_done": true, "gold": 9000, "level": 40, "barn": barn, "plots": plots, "structures": [{"id": "grave", "col": 5, "row": 5, "flipped": false}]})
	farm._toggle_menu(&"zombies"); farm._zombies.show_tab("Bury"); await wait(0.4); await shot("p_bury")
	for t in kinds: ok(find_button(ZombieTypes.ALL[StringName(t)]["title"]) != null, "%s is for sale" % t)
	var card := find_button("Beamer"); var up: Node = card
	while not up is ScrollContainer: up = up.get_parent()
	up.ensure_control_visible(card); await wait(0.2); await shot("p_more"); await tap("Beamer"); await wait(0.2); await shot("p_beamer"); await tap("Buy"); await wait(0.4)
	ok(farm.inventory.gold == 7500, "a Beamer costs 1500")
	var grave = farm.structures.values().filter(func(s): return s is Grave)[0]; await shot("p_grave")
	grave.finish_now(); await wait(0.3); await click(farm.get_canvas_transform() * grave.position); await wait(0.5); await shot("p_rises")
	ok(farm.army.zombies.size() == 1 and farm.army.zombies[0].type == &"beamer", "a Beamer rises"); farm._ask_panel.dismiss()
	# Jobs
	await start({"farm_size": 7, "guide_done": true, "gold": 9000, "level": 40, "army": army, "barn": barn, "plots": plots.map(func(p): return p.merged({"crop": "corn"}, true)), "owned": {"carrot": 20}})
	farm.golden_chance = 0.0; farm.rare_chance = 0.0
	var before: int = farm.experience.points; farm._work(farm.plots.keys()[0]); var plain: int = farm.experience.points - before
	farm.army.zombies[3].is_helping = true; farm.army.changed.emit(); before = farm.experience.points; farm._work(farm.plots.keys()[1])
	ok(farm.experience.points - before > plain, "Beamer brings more XP")
	farm.army.zombies[1].is_helping = true; farm.army.changed.emit(); farm.records.add(&"crops_harvested", 9 - farm.records.count(&"crops_harvested"))
	var had: int = farm.inventory.amount(&"corn"); farm._work(farm.plots.keys()[2]); ok(farm.inventory.amount(&"corn") == had + 1, "Rooty digs up a seed at the tenth harvest")
	farm.army.zombies[2].is_helping = true; farm.army.changed.emit(); Engine.time_scale = 6.0
	for i in 60:
		for p in farm.plots.values():
			if p.state == Plot.State.EMPTY: p.set_state(Plot.State.PLOWED)
		if not farm.plots.values().all(func(p): return p.is_growing()): await wait(6)
	Engine.time_scale = 1.0
	ok(farm.plots.values().all(func(p): return p.is_growing()), "Cobb harvests and plants"); await shot("p_farm")
	# The rare seed
	await start({"farm_size": 7, "guide_done": true, "gold": 9000, "level": 40, "barn": barn, "plots": plots})
	farm._toggle_menu(&"seeds"); await wait(0.3); ok(find_button("Brain berry") == null, "nobody sells brain berries"); farm._menu.close()
	farm.golden_chance = 0.0; farm.rare_chance = 1.0; farm._work(farm.plots.keys()[0]); farm.rare_chance = 0.0
	ok(farm.inventory.amount(&"brain_berry") == 1, "a harvest hides a seed"); await wait(0.3); await shot("p_found")
	farm._saver.save_now(); await start(SaveFile.read()); ok(farm.inventory.amount(&"brain_berry") == 1, "the seed is saved")
	farm._toggle_menu(&"seeds"); await wait(0.4); ok(find_button("Brain berry") != null, "now it is in the Seeds menu"); await shot("p_seeds"); farm._menu.close()
	for i in 4: farm._saver._restore_plot(farm.plots.values()[1 + i], {"state": "GROWING" if i < 3 else "READY", "crop": "brain_berry", "grow_seconds": 6 * 3600.0, "planted_at": Time.get_unix_time_from_system() - 6 * 3600.0 * [0.05, 0.5, 0.8, 1.0][i]})
	await wait(0.3); await shot("p_berries")
	var brains: int = farm.inventory.brains; farm._work(farm.plots.keys()[4]); ok(farm.inventory.brains == brains + 1 and farm.barn.stored() > 0, "a brain in every berry"); await wait(0.8); await shot("p_harvest")
	# In battle
	await start({"farm_size": 6, "guide_done": true, "level": 40, "energy": 100, "army": army})
	farm._keeper.invade(farm.army.zombies.duplicate()); var inv = farm._invasion
	for i in 12:
		await wait(0.5)
		for f in inv.zombies: f.health = f.most_health
	inv.set_process(false); while inv.hands.size() < 3: inv._send_hand()
	var z := {}
	for f in inv.zombies: z[f.zombie.type] = f
	for h in inv.hands: h.health = 900.0; h.most_health = 900.0; h.is_down = false; h.armor = 1.0
	z[&"cobb"].health = 10.0; inv._land(z[&"sprig"], inv.hands[0]); ok(z[&"cobb"].health > 10, "Sprig heals the weakest")
	z[&"sprig"].charge = 1.0; inv.use_move(z[&"sprig"]); ok(z[&"cobb"].health > z[&"cobb"].most_health * 0.25, "Spring rain heals more")
	inv.hands[1].health = 900.0; inv._land(z[&"rooty"], inv.hands[1]); ok(900.0 - inv.hands[1].health > z[&"rooty"].damage * 1.3, "Rooty ambushes")
	var tough: float = inv.hands.map(func(h): return h.health).max(); z[&"rooty"].charge = 1.0; inv.use_move(z[&"rooty"]); ok(inv.hands.all(func(h): return h.health < tough), "the bite goes to the toughest")
	z[&"cobb"].charge = 1.0; var sum: float = inv.hands.reduce(func(a, h): return a + h.health, 0.0); inv.use_move(z[&"cobb"]); ok(inv.hands.reduce(func(a, h): return a + h.health, 0.0) < sum - 3 * 20, "Big pop hits everyone")
	z[&"beamer"].charge = 1.0; inv.use_move(z[&"beamer"]); ok(inv.hands.all(func(h): return h.sleep > 0), "Bright light dazzles everyone"); await wait(0.1); await shot("p_battle")
	var day = load("res://scripts/fighter.gd").from_zombie(farm.army.zombies[3], false); var night = load("res://scripts/fighter.gd").from_zombie(farm.army.zombies[3], true)
	ok(is_equal_approx(day.damage, night.damage * 1.5), "Beamer is stronger by day"); day.free(); night.free()
	# Hats
	await start({"farm_size": 6, "guide_done": true, "level": 10}); farm._hud.hide(); farm._farmer.hide()
	for i in 28:
		var type := StringName(kinds[i / 7]); var zombie := Zombie.new(type); zombie.hat = [&"hat_sunny", &"hat_witch", &"hat_chef", &"hat_bunny", &"hat_cozy", &"hat_cowboy", &"hat_flowers"][i % 7]
		var s := AnimatedSprite2D.new(); s.sprite_frames = Sprites.character(type); s.centered = false; s.offset = -Sprites.FEET; s.scale = Vector2.ONE * 0.8; s.z_index = 50
		farm.add_child(s); load("res://scripts/farm_zombie.gd").dress(s, zombie); s.play("idle" if i % 7 < 1 else ("attack" if i % 7 > 4 else "walk")); s.pause(); s.frame = i % 7 - 1 if i % 7 in [1, 2, 3, 4] else (i % 7 - 5 if i % 7 > 4 else 0); s.position = farm._camera.position + Vector2(-450 + (i % 7) * 150, -300 + i / 7 * 260)
	await wait(0.2); await shot("p_hats"); ok(true, "hats on everyone")
	finish()

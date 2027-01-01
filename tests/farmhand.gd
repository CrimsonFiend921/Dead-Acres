extends "res://tests/base.gd"
# The zombie farmhand: costs more each time, three jobs, a long fork, and hats on everyone.
func _initialize() -> void:
	var graves := []
	for i in 3: graves.append({"id": "grave", "col": 1 + i * 2, "row": 6, "flipped": false})
	var plots := [{"col": 3, "row": 3, "state": "EMPTY", "crop": "", "planted_at": 0.0}, {"col": 4, "row": 3, "state": "READY", "crop": "carrot", "planted_at": 0.0}]
	await start({"farm_size": 10, "guide_done": true, "gold": 9000, "level": 58, "barn": {"col": 0, "row": 0, "crops": {}}, "plots": plots, "structures": graves})
	farm._toggle_menu(&"zombies"); farm._zombies.show_tab("Bury"); await wait(0.4)
	await shot("h_menu"); ok(farm._zombies._cards[&"farmhand"]._picture.texture == load("res://scripts/zombie_types.gd").portrait(&"farmhand"), "its portrait is on the card"); await tap("Farmhand"); await tap("Buy"); await wait(0.4)
	ok(farm.inventory.gold == 8500, "the first one costs 500"); farm._keeper.bury(&"farmhand"); farm._keeper.bury(&"farmhand")
	ok(farm.inventory.gold == 8500 - 750 - 1000 and farm.army.count(&"farmhand") == 3, "the next ones 750 and 1000")
	var there: Array = farm.structures.values().filter(func(s): return s is Grave)
	there[0].buried_at -= 1000; there[1].buried_at -= 9000; there[2].finish_now(); await wait(0.3); await shot("h_graves")
	there[0].finish_now(); await click(farm.get_canvas_transform() * there[0].position); await wait(0.4); await shot("h_new")
	ok(farm.army.zombies.size() == 1 and farm._ask_panel.visible, "a farmhand rises"); farm._ask_panel.dismiss(); await wait(0.3)
	farm._saver.save_now(); await start(SaveFile.read()); ok(farm.army.count(&"farmhand") == 3 and farm.army.price(&"farmhand") == 1250, "the price counts those in the graves")
	farm._toggle_menu(&"zombies"); await wait(0.3); await tap("Bury"); await wait(0.3); await shot("h_dearer")
	# No more than the level allows.
	var card: Node = farm._zombies._cards[&"farmhand"]
	ok(card._detail.text == "3 of 3" and card._note_text.text == "Level 78", "the card says %s, %s" % [card._detail.text, card._note_text.text])
	await tap("Farmhand"); await shot("h_limit"); ok(find_button("Buy") == null and "level 78" in farm._zombies.bar._about.text, "no Buy button: " + farm._zombies.bar._about.text)
	farm._menu.close()
	ok(not farm.army.has_room_for(&"farmhand"), "three at level 58")
	var most := []
	for level in [18, 37, 38, 57, 58, 77, 78, 99, 100]: farm.army.level = level; most.append(farm.army.most(&"farmhand"))
	ok(most == [1, 1, 2, 2, 3, 3, 4, 4, 5], "by level: %s" % [most]); farm.army.level = 58
	# One that is gone can be replaced, for the same price again.
	farm.army.add(Zombie.new(&"farmhand")); ok(farm.army.count(&"farmhand") == 4 and ZombieTypes.next_farmhand_level(4) == 100, "a farm with more keeps them")
	farm.army.remove(farm.army.zombies[-1])
	farm.army.buried[&"farmhand"] -= 1; ok(farm.army.has_room_for(&"farmhand") and farm.army.price(&"farmhand") == 1000, "a replacement costs the third one's price again"); farm._count_graves()
	var z = farm.army.zombies[0]; z.is_helping = true; farm.army.changed.emit()
	Engine.time_scale = 6.0; await wait(75); Engine.time_scale = 1.0
	ok(farm.plots.values().all(func(p): return p.is_growing() or p.state == Plot.State.READY) and farm.barn.stored() > 0, "plowed, planted and harvested alone")
	await shot("h_farm")
	# In battle
	var kinds := ["farmhand", "farmhand", "farmhand", "farmhand"]
	await start({"farm_size": 6, "guide_done": true, "level": 10, "energy": 100, "army": kinds.map(func(t): return Zombie.new(StringName(t)).to_save())})
	farm._keeper.invade(farm.army.zombies.duplicate()); var inv = farm._invasion
	for i in 12:
		await wait(0.5)
		for f in inv.zombies: f.health = f.most_health
	inv.set_process(false); var by = inv.zombies[0]
	while inv.hands.size() < 3: inv._send_hand()
	for i in 3: inv.hands[i].health = 900.0; inv.hands[i].most_health = 900.0; inv.hands[i].is_down = false; inv.hands[i].position = by.position + Vector2(150 + i * 90, i * 8)
	inv._land(by, inv.hands[0]); ok(inv.hands[0].health < 900 and inv.hands[1].health < 900 and inv.hands[2].health == 900, "the fork reaches the one behind")
	by.charge = 1.0; inv.use_move(by); ok(inv.hands[2].health < 900, "the charge reaches everyone in front"); await wait(0.1); await shot("h_battle")
	# Every hat on every head
	await start({"farm_size": 6, "guide_done": true, "level": 10}); farm._hud.hide(); farm._farmer.hide()
	var hats: Array = Outfit.of_kind(&"hat"); var row := 0
	for who in ["man", "woman"]:
		for i in hats.size():
			var f := Farmer.new(); f.sprite_frames = Sprites.character(who); farm.add_child(f); f.z_index = 50; f.scale = Vector2.ONE * 0.62
			var o := Outfit.new(); o.person = StringName(who); o.worn[&"hat"] = hats[i]; f.wear(o); f.play(["idle", "plant", "walk"][i % 3]); f.pause()
			f.position = farm._camera.position + Vector2(-440 + (i % 6) * 175, -640 + (row + i / 6) * 215)
		row += 3
	for i in 14:
		var type: StringName = ZombieTypes.ALL.keys()[i % 7]; var zombie := Zombie.new(type); zombie.hat = [&"hat_sunny", &"hat_witch", &"hat_chef", &"hat_bunny", &"hat_cozy", &"hat_cowboy", &"hat_flowers"][(i + i / 7 * 3) % 7]
		var s := AnimatedSprite2D.new(); s.sprite_frames = Sprites.character(type); s.centered = false; s.offset = -Sprites.FEET; s.scale = Vector2.ONE * 0.8; s.z_index = 50
		farm.add_child(s); FarmZombie.dress(s, zombie); s.play("walk" if i > 6 else "idle"); s.pause(); s.position = farm._camera.position + Vector2(-450 + (i % 7) * 150, 670 + i / 7 * 215)
	await wait(0.2); await shot("h_hats"); ok(true, "hats on everyone")
	finish()

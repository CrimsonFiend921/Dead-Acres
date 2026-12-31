extends "res://tests/base.gd"
func _initialize() -> void:
	# daylight maths
	var n := Time.get_unix_time_from_system()
	var mid := n - Daylight._local(n)
	ok(is_equal_approx(Daylight.night_seconds(mid, mid+86400), 11*3600.0), "night 11h")
	ok(absf(Daylight.rises_at(mid+12*3600, 3600) - (mid+13*3600)) < 1, "day unaffected")
	ok(absf(Daylight.rises_at(mid+20*3600, 5000) - (mid+20*3600+4000)) < 1, "night 25%")
	var plots := []
	for i in 3: plots.append({"col":2+i,"row":3,"state":"GROWING","crop":"tomato","planted_at":n-10,"grow_seconds":900.0})
	plots.append({"col":5,"row":5,"state":"EMPTY","crop":"","planted_at":0}); plots.append({"col":4,"row":5,"state":"PLOWED","crop":"","planted_at":0}); plots.append({"col":3,"row":5,"state":"READY","crop":"corn","planted_at":0})
	await start({"farm_size": 7, "gold": 2000, "brains": 2, "level": 8, "xp": 9, "barn": {"col":0,"row":0,"level":0,"crops":{"carrot":40,"tomato":20,"corn":20,"sunflower":20}}, "plots": plots,
		"structures": [{"id":"grave","col":2,"row":4,"flipped":false},{"id":"grave","col":4,"row":1,"flipped":false},{"id":"grave","col":5,"row":1,"flipped":false},{"id":"grave","col":6,"row":1,"flipped":true},{"id":"grave","col":6,"row":3,"flipped":true}]})
	farm._level_panel.hide()
	await click(at(Vector2i(2,4))); await wait(0.4); await shot("s3_bury")
	await tap("Drizzle"); await tap("Buy"); await frames(3)
	var g: Grave = farm.structures[Vector2i(2,4)]
	ok(g.type == &"drizzle" and farm.inventory.gold == 1960, "buried")
	farm._keeper.bury(&"brutus"); farm._keeper.bury(&"shroomy"); farm._keeper.bury(&"shroomy")
	(farm.structures[Vector2i(4,1)] as Grave).buried_at -= 9000
	(farm.structures[Vector2i(5,1)] as Grave).finish_now()
	await wait(0.4); await shot("s3_farm")
	await click(at(Vector2i(2,4))); await wait(0.4); await shot("s3_brain"); await tap("Use 1 brain")
	ok(g.is_ready() and farm.inventory.brains == 1, "brain used")
	g.mutation = &"tomato"
	await click(at(Vector2i(2,4))); await wait(0.4)
	ok(farm.army.zombies.size() == 1 and farm._ask_panel.visible, "raised"); await shot("s3_new"); farm._ask_panel.dismiss()
	var rng := 0
	for t in ZombieTypes.ALL.keys().slice(0, 7):
		var z := Zombie.new(t, [&"", &"pumpkin", &"corn", &""][rng % 4]); rng += 1
		z.is_helping = true; farm.army.add(z)
	farm.army.zombies[2].back_at = n + 500; farm.army.zombies[3].meal = &"potato"; farm.army.changed.emit()
	ok(farm.army.zombies.size() == 8, "8")
	farm._toggle_menu(&"zombies"); farm._zombies.show_tab("Army"); await wait(0.4); await shot("s3_army")
	farm._zombie_panel.open(farm.army.zombies[0], farm.barn, 1); await wait(0.4); await shot("s3_panel")
	ok(find_button("Potato") == null, "no potato to feed")
	await tap("Carrot"); ok(farm.army.zombies[0].meal == &"carrot" and farm.barn.crops[&"carrot"] == 39, "fed")
	farm._zombie_panel.dismiss(); farm._menu.close(); await wait(0.2)
	farm._toggle_menu(&"zompedia"); await wait(0.4); await shot("s3_zompedia"); farm._keeper.describe_mutation(&"potato"); await wait(0.3); await shot("s3_unknown"); farm._ask_panel.dismiss(); farm._menu.close()
	Engine.time_scale = 6.0
	await wait(90)
	Engine.time_scale = 1.0
	var st := {}
	for c in farm.plots: st[c] = [Plot.State.find_key(farm.plots[c].state), farm.plots[c].crop_id, farm.plots[c].is_watered]
	print(st, farm.barn.crops)
	await shot("s3_help")
	farm._light.color = Daylight.color(mid + 22*3600); await shot("s3_night")
	farm._saver._is_save_due = true; farm._saver.save_now(); change_scene_to_file("res://scenes/farm.tscn"); await frames(4); farm = current_scene
	ok(farm.army.zombies.size() == 8 and farm.army.zombies[2].is_out() and farm.army.zombies[0].title() == "Juicy Drizzle" and farm.army.zombies[0].meal == &"carrot", "reload army")
	ok(farm.structures[Vector2i(4,1)].type == &"brutus", "reload grave")
	finish()

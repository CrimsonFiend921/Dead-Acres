extends "res://tests/base.gd"
# The farmer's own pictures for every job, in any clothes, and a stroll with nothing to do.
func _initialize() -> void:
	strolls = true; takes_time = true
	await start({"farm_size": 6, "guide_done": true, "gold": 900, "level": 6, "seeds": {"carrot": 9}, "barn": {"col": 0, "row": 0, "crops": {}}, "plots": [
		{"col": 3, "row": 3, "state": "EMPTY", "crop": "", "planted_at": 0.0}, {"col": 4, "row": 3, "state": "PLOWED", "crop": "", "planted_at": 0.0}, {"col": 2, "row": 4, "state": "READY", "crop": "carrot", "planted_at": 0.0}]})
	var farmer = farm._farmer; var home: Vector2 = farmer.position
	await wait(1.0); ok(farmer.position == home, "rests first")
	farmer._rest_left = 0.0; await wait(0.6)
	ok(farmer.animation == &"walk" and farmer.position != home, "then strolls off"); await shot("w_stroll")
	var seen: Array[StringName] = []
	for cell in [Vector2i(3, 3), Vector2i(4, 3), Vector2i(2, 4)]: await click(at(cell))
	for i in 60:
		await wait(0.1)
		if farmer.animation not in seen: seen.append(farmer.animation); await shot("w_%s" % farmer.animation)
	for pose in [&"dig", &"plant", &"pick", &"celebrate"]: ok(pose in seen, "the picture for: %s" % pose)
	ok(farm.plots[Vector2i(3, 3)].state == Plot.State.PLOWED and farm.plots[Vector2i(4, 3)].is_growing() and farm.plots[Vector2i(2, 4)].state != Plot.State.READY, "a tap calls the farmer back to work")
	farmer._stroll(farmer.position + Vector2(400, 0)); await wait(0.2); farm._builder.choose_placing(&"plot") if farm._builder.has_method("choose_placing") else farm.set("mode", farm.Mode.PLACE)
	await wait(0.2); var here: Vector2 = farmer.position; await wait(0.4); ok(farmer.position == here and farmer.animation == &"idle", "stands still while the player builds")
	farm.mode = farm.Mode.WORK; farm._hud.hide(); farmer.hide()
	var y := 0
	for who in ["man", "woman"]:
		for clothes in [[], [&"hat_none", &"shirt_none"], [&"hat_cowboy", &"shirt_blue", &"overalls_brown", &"tool_gold"], [&"hat_witch", &"overalls_none"]]:
			var x := 0
			for pose in [["dig", 0], ["dig", 1], ["plant", 0], ["plant", 1], ["celebrate", 0]]:
				var f := Farmer.new(); farm.add_child(f); f.z_index = 50; f.scale = Vector2.ONE * 0.62; var o := Outfit.new(); o.person = StringName(who)
				for id in clothes: o.worn[Outfit.CLOTHES[id]["kind"]] = id
				f.wear(o); f.stop(); f.animation = pose[0]; f.frame = pose[1]; f._clothes._follow(); f.position = farm._camera.position + Vector2(-420 + x * 205, -660 + y * 205); x += 1
			y += 1
	await shot("w_clothes")
	finish()

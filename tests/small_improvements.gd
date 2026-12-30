extends "res://tests/base.gd"
func _initialize() -> void:
	var zs := []
	for t in ["brutus","tommy","corny","shambo"]: zs.append(Zombie.new(StringName(t)).to_save())
	zs[0].erase("name")
	await start({"farm_size":5,"level":8,"gold":500,"barn":{"col":0,"row":0,"level":1,"crops":{"carrot":30,"corn":3}},"crops_planted":5,"army":zs,"present_day":"2099-01-01","structures":[{"id":"order_board","col":0,"row":3,"flipped":false}],
		"plots":[{"col":3,"row":3,"state":"GROWING","crop":"corn","planted_at":Time.get_unix_time_from_system()-900,"matched":true},{"col":2,"row":3,"state":"GROWING","crop":"corn","planted_at":Time.get_unix_time_from_system()-900,"matched":true}],
		"orders":[{"from":"Old Pete","wants":{"carrot":6,"corn":4},"gold":50,"xp":5,"opens_at":0},{"from":"Aunt Bramble","wants":{"carrot":2},"gold":5,"xp":1,"opens_at":0},{"from":"Cousin Gus","wants":{"tomato":2},"gold":5,"xp":1,"opens_at":0}]})
	farm._celebrated_level = 8
	await click(at(Vector2i(3,3))); await wait(0.25); await shot("t7_float"); ok(farm.find_children("*","FloatingText",false,false).size() == 2, "floats"); 
	farm._barn_panel.open(farm.barn, farm.inventory.gold, farm._kept_crops(), farm.experience.level); await wait(0.3); await shot("t7_barn")
	farm.orders.daily = {}; farm._barn_panel.refresh(farm.barn, farm.inventory.gold, farm._kept_crops(), farm.experience.level); await tap("Sell all but orders for 44 gold"); ok(farm.barn.crops[&"carrot"] == 8 and farm.barn.crops[&"corn"] == 4, "kept %s" % farm.barn.crops); farm._barn_panel.dismiss()
	root.gui_release_focus(); var g: int = farm.inventory.gold
	farm._toggle_menu(&"shop"); await wait(0.4); await tap("Packs at a time: 1. Tap to change"); await shot("t7_store"); await tap("Sunflower"); await tap("Buy"); ok(farm.inventory.amount(&"sunflower") == 25 and farm.inventory.gold == g - 50, "25 seeds"); farm._menu.close(); await wait(0.3)
	var z: Zombie = farm.army.zombies[0]
	farm._zombie_panel.open(z, farm.barn, 0); await wait(0.3); farm._zombie_panel._name.text = "Big Bob"; await shot("t7_name"); farm._zombie_panel.dismiss(); ok(z.title() == "Big Bob", "named")
	var line: Array[Zombie] = farm.army.zombies.duplicate(); load("res://scripts/invasion.gd").is_fast = false
	farm._keeper.invade(line); await wait(0.3); await tap("1x"); ok(load("res://scripts/invasion.gd").is_fast, "fast"); await wait(5); await shot("t7_fight")
	Engine.time_scale = 5
	while farm._invasion: await wait(0.5)
	Engine.time_scale = 1; await wait(0.4); await shot("t7_results"); ok(farm._results_panel.visible, "results"); farm._results_panel.dismiss()
	farm._settings_panel.open(); await wait(0.3); await tap("Vibration: on"); ok(not GameSettings.vibrates(), "buzz off"); await shot("t7_set"); await tap("Vibration: off"); farm._settings_panel.dismiss()
	farm._saver._is_save_due = true; farm._saver.save_now(); change_scene_to_file("res://scenes/farm.tscn"); await frames(4); farm = current_scene
	ok(farm.army.zombies.any(func(a): return a.title() == "Big Bob"), "name saved"); finish()

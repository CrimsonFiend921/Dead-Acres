extends "res://tests/base.gd"
# The phone on its side: battles and the first screen.
func fits(part: Control, name: String) -> void:
	var room := root.get_visible_rect(); var r := part.get_global_rect()
	ok(part.is_visible_in_tree() and r.position.x >= -0.5 and r.position.y >= -0.5 and r.end.x <= room.size.x + 0.5 and r.end.y <= room.size.y + 0.5, "%s fits: %s" % [name, r])
	await shot("l_" + name)
func dialog(d: Dialog, name: String) -> void:
	await wait(0.4); await fits(d._panel, name)
	if d._scroll.get_v_scroll_bar().max_value > d._scroll.size.y + 1: print("  scrolls ", name, " ", d._scroll.get_v_scroll_bar().max_value, " in ", d._scroll.size.y)
	d.dismiss(); await wait(0.2)
func _initialize() -> void:
	var now := Time.get_unix_time_from_system(); var zs := []
	for t in ["brutus","drizzle","pip","shambo","shroomy","shroomy","shambo","drizzle"]: zs.append(Zombie.new(StringName(t)).to_save())
	var plots := []; var crops := ["carrot","corn","tomato","potato","sunflower","pumpkin"]
	for i in 12: plots.append({"col":2+i%4,"row":3+i/4,"state":"GROWING","crop":crops[i%6],"planted_at":now-(999999 if i<6 else 20)})
	await start({"farm_size":7,"level":20,"xp":100,"gold":123456,"brains":5,"guide_done":true,"barn":{"col":0,"row":0,"level":1,"crops":{"carrot":30,"corn":3,"tomato":5,"potato":4,"pumpkin":2,"garlic":1,"chili":1}},"army":zs,"energy":60,"present_day":"2099-01-01",
		"structures":[{"id":"order_board","col":0,"row":3,"flipped":false},{"id":"grave","col":6,"row":0,"flipped":false},{"id":"well","col":3,"row":0,"flipped":false},{"id":"oak_tree","col":6,"row":6,"flipped":false},{"id":"farmhouse","col":4,"row":0,"flipped":false}],"plots":plots,
		"records":{"crops_harvested":120,"gold_earned":470,"zombies_grown":4,"invasions_won":4,"wins_pete":5,"wins_plum":5,"wins_bristle":5}})
	farm._celebrated_level = 20; await wait(0.5); await turn(false); var zoom: float = farm._camera.zoom.x
	await turn(true); await wait(0.5)
	# A battle that turns twice.
	farm._keeper.invade(farm.army.zombies.duplicate()); await wait(6); await shot("l_fight")
	var yard = load("res://scripts/rival_yard.gd").new(); yard.rival = &"pete"; yard.size = Vector2(1080, 1920)
	ok(yard.painted() != null, "Old Pete's farm is painted"); yard.free()
	var inv = farm._invasion; var alive: int = inv.zombies.size(); var pete = inv.hands[0]; var health: float = pete.health
	var apart: float = inv.zombies[0].position.x - pete.position.x
	await turn(false); ok(absf(inv.zombies[0].position.x - pete.position.x - apart) < 40 and inv.zombies.size() >= alive and pete.health <= health, "the battle goes on upright")
	ok(inv.zombies.all(func(f) -> bool: return f.position.x > -100 and f.position.x < 1180), "everyone is there"); await shot("l_fight_upright")
	await turn(true); await wait(1); await shot("l_fight_2"); inv._end(true); await wait(2.5); await dialog(farm._results_panel, "results")
	SaveFile.path = "user://x.json"
	change_scene_to_file("res://scenes/intro.tscn"); await wait(1.0); await shot("l_intro")
	for b in current_scene._buttons.get_children(): await fits(b, "intro_" + b.name)
	await fits(current_scene._logo, "intro_logo"); current_scene._settings_panel.open(); await dialog(current_scene._settings_panel, "intro_settings")
	current_scene._show_records(); await dialog(current_scene._records_panel, "records")
	await turn(false); await wait(0.2); await shot("l_intro_upright"); finish()

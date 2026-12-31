extends "res://tests/base.gd"
# The phone on its side: every window fits.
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
	farm._kitchen_panel.open(farm.barn, 20); await dialog(farm._kitchen_panel, "kitchen")
	farm._greenhouse_panel.open(farm.inventory, load("res://scripts/greenhouse.gd").new(Rect2i(0, 0, 2, 2), false), true); await dialog(farm._greenhouse_panel, "greenhouse")
	farm._goals_panel.open(farm.goals, farm.challenges, farm.event, false, farm.records, farm.experience.level); await dialog(farm._goals_panel, "goals")
	farm._barn_panel.open(farm.barn, farm.inventory.gold, farm._kept_crops(), farm.experience.level); await wait(0.3)
	await turn(false); ok(farm._barn_panel.visible, "the barn stays open"); await fits(farm._barn_panel._panel, "barn_upright"); await turn(true); await dialog(farm._barn_panel, "barn")
	farm._zombie_panel.open(farm.army.zombies[0], farm.barn, 5); await dialog(farm._zombie_panel, "zombie")
	farm._order_panel.open(farm.orders, farm.barn); await dialog(farm._order_panel, "orders")
	farm._levels_panel.open(farm.experience); await dialog(farm._levels_panel, "levels")
	farm._settings_panel.open(); await dialog(farm._settings_panel, "settings")
	farm._level_panel.open(4, [&"silo", &"dog_house"] as Array[StringName]); await dialog(farm._level_panel, "level")
	farm._daily_panel.open(farm.daily); await dialog(farm._daily_panel, "daily")
	farm._trophies_panel.open(farm); await dialog(farm._trophies_panel, "trophies")
	farm._farmer_panel.popup(); await dialog(farm._farmer_panel, "farmer")
	finish()

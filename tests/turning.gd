extends "res://tests/base.gd"
# The phone on its side: every screen fits, and turning it loses nothing.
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
	for t in ["brutus","tommy","corny","shambo","punkin","shroomy","shambo","tommy"]: zs.append(Zombie.new(StringName(t)).to_save())
	var plots := []; var crops := ["carrot","corn","tomato","potato","sunflower","pumpkin"]
	for i in 12: plots.append({"col":2+i%4,"row":3+i/4,"state":"GROWING","crop":crops[i%6],"planted_at":now-(999999 if i<6 else 20)})
	await start({"farm_size":7,"level":20,"xp":100,"gold":123456,"brains":5,"guide_done":true,"barn":{"col":0,"row":0,"level":1,"crops":{"carrot":30,"corn":3,"tomato":5,"potato":4,"pumpkin":2,"garlic":1,"chili":1}},"army":zs,"energy":60,"present_day":"2099-01-01",
		"structures":[{"id":"order_board","col":0,"row":3,"flipped":false},{"id":"grave","col":6,"row":0,"flipped":false},{"id":"well","col":3,"row":0,"flipped":false},{"id":"oak_tree","col":6,"row":6,"flipped":false},{"id":"farmhouse","col":4,"row":0,"flipped":false}],"plots":plots,
		"records":{"crops_harvested":120,"gold_earned":470,"zombies_grown":4,"invasions_won":4,"wins_pete":5,"wins_plum":5,"wins_bristle":5}})
	farm._celebrated_level = 20; await wait(0.5); await turn(false); var zoom: float = farm._camera.zoom.x
	await turn(true); await wait(0.5)
	ok(root.get_visible_rect().size.x > root.get_visible_rect().size.y, "sideways %s" % root.get_visible_rect().size); await shot("l_farm")
	for part: Control in [farm._level, farm._energy, farm._gold, farm._brains, farm._icons._store, farm._icons._planks, farm._icons._seed_button]: await fits(part, "part")
	for corner in [Vector2(-0.5, -0.5), Vector2(6.5, -0.5), Vector2(-0.5, 6.5), Vector2(6.5, 6.5)]:
		ok(root.get_visible_rect().has_point(farm._view.screen_spot(FarmMap.to_world(corner))), "the corner %s of the farm shows" % corner)
	farm._icons.set_open(true); await wait(0.3); await fits(farm._icons._panel, "planks"); farm._icons.set_open(false); await wait(0.3)
	for m in [&"seeds",&"building",&"tools",&"zombies",&"invasion",&"closet",&"shop",&"store",&"zompedia"]:
		farm._menu.close(); await wait(0.3); farm._toggle_menu(m); await wait(0.5); await fits(farm._menu, "menu_" + m)
		var page: Control = farm._menu._pages[m].get_child(0)
		ok(page.size.x <= farm._menu._pages[m].size.x and page.size.y <= farm._menu._pages[m].size.y, "%s is %s in %s" % [m, page.size, farm._menu._pages[m].size])
		ok(farm._gold.get_global_rect().end.x <= farm._menu.get_global_rect().position.x and farm._level.size.x > 200, "the gold shows beside it")
	farm._menu.close(); for id in [&"double_xp", &"good_prices", &"fast_crops", &"quick_hands"]: farm.boosters.start(id)
	await wait(0.7); ok(not farm._icons.clock.get_global_rect().intersects(farm._icons._planks.get_global_rect()) and farm._icons.clock.get_child_count() == 4, "four boosters fit above the planks"); await fits(farm._icons.clock, "boosters")
	# Turning with a menu open, then buying.
	farm._toggle_menu(&"shop"); await wait(0.5); farm._shop.show_tab("Farm"); await wait(0.1); await tap("Well"); await shot("l_buy")
	await turn(false); await wait(0.2); ok(farm._menu.current == &"shop" and farm._shop.chosen == &"well", "the shop stays open when the phone turns"); await fits(farm._menu, "store_upright")
	ok(is_equal_approx(farm._camera.zoom.x, zoom), "the same view as before %f %f" % [farm._camera.zoom.x, zoom])
	await turn(true); var gold: int = farm.inventory.gold; await tap("Buy"); ok(farm.inventory.gold == gold - 100, "bought sideways"); farm._menu.close(); await wait(0.4)
	# Placing something while the phone turns.
	farm._builder.start_placing(&"well"); await wait(0.2); farm._builder.move_preview(Vector2i(6, 3)); await wait(0.1); await fits(farm._actions, "placing")
	await turn(false); ok(farm.mode == farm.Mode.PLACE and farm._marker.cells.position == Vector2i(6, 3), "still placing"); await turn(true)
	await tap("Place"); ok(farm.structures.has(Vector2i(6, 3)), "placed"); farm._stop(); await wait(0.3)
	finish()

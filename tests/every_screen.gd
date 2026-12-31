extends "res://tests/base.gd"
## Opens every menu, tab and dialog, and checks that it fits on the screen.


## Whether everything in the open dialog is on the screen.
func fits(dialog: Dialog, name: String) -> void:
	await wait(0.3)
	var room := root.get_visible_rect().size
	var size: Vector2 = dialog._panel.size
	ok(dialog.visible and size.x <= room.x and size.y <= room.y, "%s is %s" % [name, size])
	await shot("u_" + name)
	dialog.dismiss()


func _initialize() -> void:
	var now := Time.get_unix_time_from_system()
	var zs := []
	for t in ["brutus","drizzle","pip","shambo","shroomy","shroomy"]: zs.append(Zombie.new(StringName(t)).to_save())
	var plots := []; var crops := ["carrot","corn","tomato","potato","sunflower","pumpkin"]
	for i in 12: plots.append({"col":2+i%4,"row":3+i/4,"state":"GROWING","crop":crops[i%6],"planted_at":now-(999999 if i<6 else 20),"matched":true})
	await start({"farm_size":7,"level":9,"xp":100,"gold":1234,"brains":5,"barn":{"col":0,"row":0,"level":1,"crops":{"carrot":30,"corn":3}},"army":zs,"energy":60,"present_day":"2099-01-01",
		"structures":[{"id":"order_board","col":0,"row":3,"flipped":false},{"id":"grave","col":6,"row":0,"flipped":false},{"id":"well","col":3,"row":0,"flipped":false},{"id":"oak_tree","col":6,"row":6,"flipped":false},{"id":"scarecrow","col":0,"row":5,"flipped":false}],"plots":plots,
		"records":{"crops_harvested":120,"gold_earned":470,"zombies_grown":4,"invasions_won":4}})
	farm._celebrated_level = 9
	await wait(1); await shot("u_farm")
	for m in [&"seeds",&"building",&"tools",&"zombies",&"invasion",&"closet",&"shop",&"store",&"zompedia"]:
		farm._menu.close(); await wait(0.3); farm._toggle_menu(m); await wait(0.5); await shot("u_" + m)
		var page: Control = farm._menu._pages[m].get_child(0)
		ok(page.size.x <= 1064 and page.size.y <= farm._menu._pages[m].size.y, "%s is %s in %s" % [m, page.size, farm._menu._pages[m].size])
		if page is CardTabs:
			for tab: String in page._pages:
				page.show_tab(tab); await wait(0.1); await shot("u_%s_%s" % [m, tab])
	farm._menu.close(); await wait(0.3)
	farm._kitchen_panel.open(farm.barn, 9)
	await fits(farm._kitchen_panel, "kitchen")
	farm._greenhouse_panel.open(farm.inventory, load("res://scripts/greenhouse.gd").new(Rect2i(0, 0, 2, 2), false), true)
	await fits(farm._greenhouse_panel, "greenhouse")
	farm._goals_panel.open(farm.goals, farm.challenges, farm.event, false, farm.records, farm.experience.level); await fits(farm._goals_panel, "goals")
	farm._barn_panel.open(farm.barn, farm.inventory.gold, farm._kept_crops(), farm.experience.level); await fits(farm._barn_panel, "barn")
	farm._zombie_panel.open(farm.army.zombies[0], farm.barn, 5); await fits(farm._zombie_panel, "zombie")
	farm._order_panel.open(farm.orders, farm.barn); await fits(farm._order_panel, "orders")
	farm._levels_panel.open(farm.experience); await fits(farm._levels_panel, "levels")
	farm._settings_panel.open(); await fits(farm._settings_panel, "settings")
	farm._level_panel.open(4, [&"silo", &"dog_house"] as Array[StringName]); await fits(farm._level_panel, "level")
	farm._daily_panel.open(farm.daily); await fits(farm._daily_panel, "daily")
	farm._keeper.invade(farm.army.zombies.duplicate()); await wait(4); await shot("u_fight"); farm._invasion._end(true); await wait(2.5); await shot("u_results"); farm._results_panel.dismiss()
	SaveFile.path = "user://x.json"
	change_scene_to_file("res://scenes/intro.tscn"); await wait(1.5); await shot("u_intro"); finish()
